#!/usr/bin/env python3
"""
Build one seed store JSON (same shape as seed/raw/stores/starbucks-kaset.json) from:
  • Wongnai **restaurant / overview** HTML (store metadata)
  • Wongnai **menu** HTML (…/restaurants/<slug>/menu with businessMenuGroups)

Store metadata is taken in order:
  1) window._wn → store.business.value (when non-empty; typical saved overview page)
  2) Else application/ld+json with @type Restaurant (typical when business.value is empty)

Menus are parsed with the same rules as parse_wongnai_menu_from_html.py.

If the menu HTML **title** looks like a menu page but `window._wn.store.loc.path` is still a **city** path
(e.g. /9681-…), the saved file has **no** `businessMenuGroups` — open the real …/restaurants/<slug>/menu URL,
wait for the list to load, then save again (or use “Save complete page” after a full load).

Usage (from repo root):
  python3 seed/scripts/build_wongnai_store_from_html.py \\
    --store-html seed/raw/html/aimem_store.html \\
    --menu-html seed/raw/html/korn.html \\
    --output seed/raw/stores/my-store.json \\
    --slug aimem-ku \\
    --download-images

  # Auto slug from business.url / ld+json @id when --slug omitted (Wongnai path segment).

  # Menus from parse_wongnai_menu_from_html output (single file, all groups):
  python3 seed/scripts/build_wongnai_store_from_html.py \\
    --store-html seed/raw/html/aimem_store.html \\
    --menu-json seed/raw/stores/aimem-menus.json \\
    -o seed/raw/stores/aimem.json --slug aimem --download-images

  # Optional: --menu-html plus --menu-json → HTML only enriches address/hours/slug; menus come from JSON.

  # With --menu-html: cover image, display name, and store_category_names prefer the menu page
  # (fresher business.value). Address/geo/hours still merge store-first. Use --no-prefer-menu-html-display to disable.

  # Custom asset layout (paths are relative to --assets-root, default seed/raw), e.g. starbucks/image:
  python3 seed/scripts/build_wongnai_store_from_html.py \\
    --store-html ... --menu-html ... \\
    -o seed/raw/starbucks/starbucks-kaset.json \\
    --slug starbucks \\
    --menu-image-prefix starbucks/image \\
    --store-image-local starbucks/store.jpg \\
    --download-images
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path
import copy
from typing import Any
from urllib.parse import unquote, urlparse

# Sibling module (run as python3 seed/scripts/this_script.py)
from parse_wongnai_menu_from_html import (
    build_menus,
    build_menus_from_favourites,
    download_menu_images,
    extract_window_wn_json,
    menu_row_count,
    photo_download_url,
    safe_join_under_root,
)

DEFAULT_COHORT = {
    "age_18_24": 0.45,
    "age_25_34": 0.35,
    "age_35_44": 0.15,
    "age_45_plus": 0.05,
}

SCHEMA_DAY_TO_DOW = {
    "sunday": 0,
    "monday": 1,
    "tuesday": 2,
    "wednesday": 3,
    "thursday": 4,
    "friday": 5,
    "saturday": 6,
}


def _ua_request(url: str, timeout: float) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (compatible; ku-food-seed/1.0)"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def download_store_cover(url: str, dest: Path, *, timeout: float, force: bool) -> bool:
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and not force:
        return True
    u = photo_download_url(url)
    try:
        dest.write_bytes(_ua_request(u, timeout))
        return True
    except (urllib.error.URLError, OSError, ValueError) as e:
        print(f"warn: store cover download failed {u} -> {dest}: {e}", file=sys.stderr)
        return False


def iter_ld_json_blobs(html: str) -> list[Any]:
    out: list[Any] = []
    for m in re.finditer(
        r'<script[^>]+type=["\']application/ld\+json["\'][^>]*>([\s\S]*?)</script>',
        html,
        re.I,
    ):
        raw = m.group(1).strip()
        if not raw:
            continue
        try:
            out.append(json.loads(raw))
        except json.JSONDecodeError:
            continue
    return out


def _types(obj: dict[str, Any]) -> list[str]:
    t = obj.get("@type")
    if t is None:
        return []
    if isinstance(t, str):
        return [t]
    if isinstance(t, list):
        return [str(x) for x in t]
    return []


def walk_ld_nodes(obj: Any) -> list[dict[str, Any]]:
    """Flatten @graph and top-level objects into a list of dict nodes."""
    if isinstance(obj, dict):
        if "@graph" in obj and isinstance(obj["@graph"], list):
            nodes: list[dict[str, Any]] = []
            for x in obj["@graph"]:
                nodes.extend(walk_ld_nodes(x))
            return nodes
        return [obj]
    return []


def find_restaurant_node(html: str) -> dict[str, Any] | None:
    for blob in iter_ld_json_blobs(html):
        for node in walk_ld_nodes(blob):
            types = {x.lower() for x in _types(node)}
            if "restaurant" in types or "foodestablishment" in types:
                return node
    return None


def _time_to_rfc3339(hhmm: str) -> str:
    hhmm = hhmm.strip()
    m = re.match(r"^(\d{1,2}):(\d{2})$", hhmm)
    if not m:
        raise ValueError(hhmm)
    h, mi = int(m.group(1)), int(m.group(2))
    return f"1970-01-01T{h:02d}:{mi:02d}:00+07:00"


def opening_hours_from_ld(specs: list[dict[str, Any]]) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    seen: set[int] = set()
    for spec in specs:
        if not isinstance(spec, dict):
            continue
        days = spec.get("dayOfWeek") or spec.get("dayofweek")
        if days is None:
            continue
        if not isinstance(days, list):
            days = [days]
        opens = spec.get("opens")
        closes = spec.get("closes")
        if not opens or not closes:
            continue
        ot, ct = _time_to_rfc3339(str(opens)), _time_to_rfc3339(str(closes))
        for d in days:
            label = str(d).lower()
            if "schema.org" in label:
                label = label.rsplit("/", 1)[-1]
            dow = SCHEMA_DAY_TO_DOW.get(label)
            if dow is None:
                continue
            if dow in seen:
                continue
            seen.add(dow)
            rows.append({"day_of_week": dow, "open_time": ot, "close_time": ct})
    rows.sort(key=lambda r: (r["day_of_week"] + 7) % 7)
    return rows


def opening_hours_from_bv_hours(hours: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """
    Wongnai business.value.hours: day 1..7 with Sunday=1 .. Saturday=7 (observed on sample pages).
    Map to seed day_of_week 0=Sunday .. 6=Saturday => dow = day - 1.
    """
    rows: list[dict[str, Any]] = []
    seen: set[int] = set()
    for h in hours:
        if not isinstance(h, dict):
            continue
        d = h.get("day")
        if d is None:
            continue
        try:
            wn_day = int(d)
        except (TypeError, ValueError):
            continue
        if wn_day < 1 or wn_day > 7:
            continue
        dow = wn_day - 1
        if dow in seen:
            continue
        seen.add(dow)
        fr, to = h.get("from"), h.get("to")
        if not fr or not to:
            continue
        rows.append(
            {
                "day_of_week": dow,
                "open_time": _time_to_rfc3339(str(fr)),
                "close_time": _time_to_rfc3339(str(to)),
            }
        )
    rows.sort(key=lambda r: (r["day_of_week"] + 7) % 7)
    return rows


def address_from_business_value(bv: dict[str, Any]) -> str:
    c = bv.get("contact") or {}
    if not isinstance(c, dict):
        return ""
    a = c.get("address") or {}
    if not isinstance(a, dict):
        return ""
    street = (a.get("street") or "").strip()
    hint = (a.get("hint") or "").strip()
    city = a.get("city") or {}
    city_name = city.get("name") if isinstance(city, dict) else None
    parts = [street]
    if city_name:
        parts.append(str(city_name))
    line = " ".join(p for p in parts if p).strip()
    if hint:
        if line:
            return f"{line} ({hint})"
        return hint
    return line


def categories_from_business_value(bv: dict[str, Any]) -> list[str]:
    cats = bv.get("categories")
    if not isinstance(cats, list):
        return []
    out: list[str] = []
    for c in cats:
        if isinstance(c, dict) and c.get("name"):
            out.append(str(c["name"]).strip())
    return [x for x in out if x]


def store_meta_from_business_value(bv: dict[str, Any]) -> dict[str, Any]:
    name = (bv.get("displayName") or bv.get("name") or "").strip()
    branch = bv.get("branch") or {}
    if isinstance(branch, dict) and branch.get("primary"):
        b = str(branch["primary"]).strip()
        if b and b not in name:
            name = f"{name} {b}".strip()

    lat = bv.get("lat")
    lng = bv.get("lng")
    try:
        lat_f = float(lat) if lat is not None else None
        lng_f = float(lng) if lng is not None else None
    except (TypeError, ValueError):
        lat_f, lng_f = None, None

    addr = address_from_business_value(bv)
    cats = categories_from_business_value(bv)
    hours_src = bv.get("hours")
    open_custom: list[dict[str, Any]] = []
    if isinstance(hours_src, list) and hours_src:
        open_custom = opening_hours_from_bv_hours(hours_src)

    rating = bv.get("rating")
    try:
        stars = float(rating) if rating is not None else None
    except (TypeError, ValueError):
        stars = None
    if stars is None:
        stat = bv.get("statistic") or {}
        if isinstance(stat, dict) and stat.get("rating") is not None:
            try:
                stars = float(stat["rating"])
            except (TypeError, ValueError):
                stars = None

    # defaultPhoto = avatar/header on menu page (matches visible store image); main/cover are often a different banner.
    image_url: str | None = None
    for key in ("defaultPhoto", "mainPhoto", "coverPhoto"):
        photo = bv.get(key)
        if not isinstance(photo, dict):
            continue
        cu = photo.get("contentUrl")
        if isinstance(cu, str) and cu.startswith("http"):
            image_url = cu
            break

    return {
        "prefix_name": name,
        "address_prefix": addr,
        "latitude_center": lat_f,
        "longitude_center": lng_f,
        "store_category_names": cats if cats else ["อาหารไทย"],
        "open_hours_custom": open_custom,
        "review_avg_stars": stars,
        "_cover_url": image_url,
    }


def store_meta_from_ld(node: dict[str, Any]) -> dict[str, Any]:
    name = (node.get("name") or "").strip()
    addr_obj = node.get("address") or {}
    street = ""
    hint = ""
    region = ""
    if isinstance(addr_obj, dict):
        street = (addr_obj.get("streetAddress") or "").strip()
        hint = (addr_obj.get("addressLocality") or "").strip()
        region = (addr_obj.get("addressRegion") or "").strip()
    line = " ".join(x for x in [street, region] if x).strip()
    if hint:
        address_prefix = f"{line} ({hint})" if line else hint
    else:
        address_prefix = line

    geo = node.get("geo") or {}
    lat_f = lng_f = None
    if isinstance(geo, dict):
        try:
            lat_f = float(geo["latitude"])
            lng_f = float(geo["longitude"])
        except (KeyError, TypeError, ValueError):
            pass

    cuisine = node.get("servesCuisine")
    cats: list[str] = []
    if isinstance(cuisine, str) and cuisine.strip():
        cats = [cuisine.strip()]
    elif isinstance(cuisine, list):
        cats = [str(x).strip() for x in cuisine if str(x).strip()]

    specs = node.get("openingHoursSpecification") or []
    open_custom: list[dict[str, Any]] = []
    if isinstance(specs, list) and specs:
        open_custom = opening_hours_from_ld(specs)

    stars = None
    agg = node.get("aggregateRating") or {}
    if isinstance(agg, dict) and agg.get("ratingValue") is not None:
        try:
            stars = float(agg["ratingValue"])
        except (TypeError, ValueError):
            stars = None

    img = node.get("image")
    image_url: str | None = None
    if isinstance(img, str) and img.startswith("http"):
        image_url = img
    elif isinstance(img, list) and img and isinstance(img[0], str):
        image_url = img[0]

    return {
        "prefix_name": name,
        "address_prefix": address_prefix,
        "latitude_center": lat_f,
        "longitude_center": lng_f,
        "store_category_names": cats if cats else ["อาหารไทย"],
        "open_hours_custom": open_custom,
        "review_avg_stars": stars,
        "_cover_url": image_url,
    }


def slug_from_business_value(bv: dict[str, Any]) -> str | None:
    for key in ("shortUrl", "url", "rUrl"):
        u = bv.get(key)
        if not isinstance(u, str):
            continue
        m = re.search(r"restaurants/([^/?#]+)", u)
        if m:
            return unquote(m.group(1))
    return None


def slug_from_ld(node: dict[str, Any]) -> str | None:
    i = node.get("@id")
    if not isinstance(i, str):
        return None
    path = urlparse(i).path or i
    m = re.search(r"restaurants/([^/?#]+)", path)
    if m:
        return unquote(m.group(1))
    return None


def suggested_wongnai_menu_page_urls(html: str) -> list[str]:
    """Extract likely /restaurants/.../menu URLs embedded in the HTML (breadcrumbs, og, links)."""
    found: set[str] = set()
    for m in re.finditer(
        r"https://www\.wongnai\.com/(restaurants/[^\"'>\s]+)",
        html,
    ):
        seg = m.group(1).rstrip("/")
        if seg.endswith("/menu"):
            found.add("https://www.wongnai.com/" + seg)
        elif "/menu/items/" in seg:
            base = seg.split("/menu/items/")[0] + "/menu"
            found.add("https://www.wongnai.com/" + base)
    return sorted(found)


def load_menus_from_json_file(path: Path) -> list[dict[str, Any]]:
    """
    Load menus from:
      • a JSON array of menu blocks (same as seed store \"menus\"), or
      • {\"menus\": [ ... ]} (e.g. output of parse_wongnai_menu_from_html.py --wrap-menus-key).
    """
    raw = json.loads(path.read_text(encoding="utf-8"))
    if isinstance(raw, list):
        menus = raw
    elif isinstance(raw, dict) and isinstance(raw.get("menus"), list):
        menus = raw["menus"]
    else:
        raise ValueError(
            f"{path}: expected a JSON array of menu objects or {{\"menus\": [...]}}"
        )
    if not menus:
        return []
    return copy.deepcopy(menus)


def rewrite_menu_image_local_prefix(menus: list[dict[str, Any]], new_prefix: str) -> None:
    """In-place: set each items[].image_local to new_prefix/<basename> when image_local is set."""
    p = new_prefix.rstrip("/")
    for block in menus:
        if not isinstance(block, dict):
            continue
        for it in block.get("items") or []:
            if not isinstance(it, dict):
                continue
            il = it.get("image_local")
            if not isinstance(il, str) or not il.strip():
                continue
            base = il.strip().split("/")[-1]
            it["image_local"] = f"{p}/{base}"


def print_empty_menu_diagnosis(menu_html: str, wn_menu: dict[str, Any]) -> None:
    st = wn_menu.get("store")
    if not isinstance(st, dict):
        return
    loc = st.get("loc") or {}
    path = loc.get("path") or loc.get("firstPath") or ""
    try:
        path_dec = unquote(path) if path else ""
    except Exception:
        path_dec = path or ""
    bmg = (st.get("businessMenuGroups") or {}).get("value")
    n_groups = len(bmg) if isinstance(bmg, list) else 0

    parts = [
        "no menu rows: businessMenuGroups is empty or missing in this HTML.",
        f"  window._wn.store.loc.path = {path_dec!r}  (groups={n_groups})",
    ]
    looks_city = "/restaurants/" not in (path or "") and bool(path)
    looks_menu_title = "เมนู" in menu_html[:8000] or "/menu" in menu_html[:12000]
    if looks_city and looks_menu_title:
        parts.append(
            "  Likely cause: page was saved while the SPA router still pointed at a **city/hub** path; "
            "the visible menu UI is not reflected in window._wn."
        )
    hints = suggested_wongnai_menu_page_urls(menu_html)
    if hints:
        parts.append("  Try saving HTML after opening (fully loaded):")
        for u in hints[:4]:
            parts.append(f"    {u}")
    print("warn: " + "\n".join(parts), file=sys.stderr)


def default_menu_image_prefix(slug: str) -> str:
    return f"stores/{slug}/menus"


def default_store_image_local(slug: str) -> str:
    return f"stores/{slug}/store.jpg"


def resolve_slug(
    bv_a: dict[str, Any],
    ld_a: dict[str, Any] | None,
    bv_b: dict[str, Any],
    ld_b: dict[str, Any] | None,
    explicit: str | None,
) -> str:
    if explicit and explicit.strip():
        return explicit.strip()
    for bv, ld in ((bv_a, ld_a), (bv_b, ld_b)):
        if len(bv) > 3:
            s = slug_from_business_value(bv)
            if s:
                return s
        if ld:
            s = slug_from_ld(ld)
            if s:
                return s
    raise ValueError(
        "Could not derive --slug from HTML; pass e.g. --slug my-store "
        "(default image paths: stores/<slug>/store.jpg and stores/<slug>/menus/; "
        "override with --store-image-local / --menu-image-prefix)."
    )


def build_store_json(
    *,
    store_meta: dict[str, Any],
    slug: str,
    store_image_local: str,
    menus: list[dict[str, Any]],
    store_type: str,
    open_hours_profile: str,
    review_probability: float,
) -> tuple[dict[str, Any], str | None]:
    sm = dict(store_meta)
    cover_url = sm.pop("_cover_url", None)

    row: dict[str, Any] = {
        "store_type": store_type,
        "prefix_name": sm.get("prefix_name") or "ร้าน",
        "address_prefix": sm.get("address_prefix") or "",
        "latitude_center": sm.get("latitude_center") or 0.0,
        "longitude_center": sm.get("longitude_center") or 0.0,
        "store_category_names": sm.get("store_category_names") or ["อาหารไทย"],
        "open_hours_profile": open_hours_profile,
        "store_image_local": store_image_local,
        "customer_cohort_weights": dict(DEFAULT_COHORT),
        "review_probability": review_probability,
        "menus": menus,
    }
    oc = sm.get("open_hours_custom") or []
    if isinstance(oc, list) and oc:
        row["open_hours_custom"] = oc
    ras = sm.get("review_avg_stars")
    if ras is not None:
        row["review_avg_stars"] = float(ras)
    return row, cover_url


def store_meta_from_html(html: str) -> tuple[dict[str, Any], dict[str, Any], dict[str, Any] | None]:
    """Returns (meta, business.value, ld_restaurant_or_none)."""
    wn = extract_window_wn_json(html)
    st = wn.get("store")
    if not isinstance(st, dict):
        raise ValueError("window._wn.store missing")
    bv = (st.get("business") or {}).get("value")
    if not isinstance(bv, dict):
        bv = {}
    ld = find_restaurant_node(html)
    if len(bv) > 3 and (bv.get("name") or bv.get("displayName")):
        return store_meta_from_business_value(bv), bv, ld
    if ld:
        return store_meta_from_ld(ld), bv, ld
    return {}, bv, ld


def merge_store_meta(primary: dict[str, Any], secondary: dict[str, Any]) -> dict[str, Any]:
    """Fill missing/empty fields in primary from secondary (same restaurant; menu page may have richer hours)."""
    out = dict(primary)
    for k, v in secondary.items():
        if k == "_cover_url":
            if not out.get("_cover_url") and v:
                out[k] = v
            continue
        if k == "open_hours_custom":
            cur = out.get("open_hours_custom")
            if not isinstance(cur, list) or cur:
                continue
            if isinstance(v, list) and v:
                out["open_hours_custom"] = v
            continue
        cur = out.get(k)
        empty = cur is None or cur == "" or cur == []
        if k in ("latitude_center", "longitude_center") and cur is None:
            empty = True
        if empty and v not in (None, "", []):
            out[k] = v
    return out


def overlay_menu_html_display_meta(
    store_meta: dict[str, Any], meta_m: dict[str, Any], bv_m: dict[str, Any]
) -> None:
    """
    When both store and menu HTML are used: prefer the **menu** page for cover photo, display name,
    and store categories (Wongnai menu tab often has fresher business.value than an old overview save).
    Address / geo / hours still come from merge_store_meta(store first, menu fills gaps).
    In-place update of store_meta.
    """
    cu = meta_m.get("_cover_url")
    if isinstance(cu, str) and cu.strip().startswith("http"):
        store_meta["_cover_url"] = cu.strip()

    pn = meta_m.get("prefix_name")
    if isinstance(pn, str) and pn.strip():
        store_meta["prefix_name"] = pn.strip()

    bv_cats = categories_from_business_value(bv_m)
    if bv_cats:
        store_meta["store_category_names"] = bv_cats
        return

    mm_cats = meta_m.get("store_category_names")
    if not isinstance(mm_cats, list) or not mm_cats:
        return
    normalized = [str(x).strip() for x in mm_cats if str(x).strip()]
    if not normalized:
        return
    # Menu JSON-LD path often falls back to ["อาหารไทย"] when cuisine missing; do not replace richer store categories.
    if normalized == ["อาหารไทย"]:
        return
    store_meta["store_category_names"] = normalized


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--store-html", type=Path, required=True, help="Saved Wongnai restaurant (overview) HTML")
    ap.add_argument(
        "--menu-html",
        type=Path,
        default=None,
        help="Saved Wongnai …/menu HTML (parse menus + optional extra store fields)",
    )
    ap.add_argument(
        "--menu-json",
        type=Path,
        default=None,
        help="Menus only: JSON list or {\"menus\":[...]} (e.g. from parse_wongnai_menu_from_html --wrap-menus-key)",
    )
    ap.add_argument(
        "--menu-image-prefix",
        type=str,
        default="",
        metavar="PREFIX",
        help="Menu image_local prefix PREFIX/<file> (default: stores/<slug>/menus). "
        "Used for HTML menus, --menu-json rewrite, and files under --assets-root.",
    )
    ap.add_argument(
        "--store-image-local",
        type=str,
        default="",
        metavar="REL",
        help="store_image_local path (default: stores/<slug>/store.jpg). Download goes under --assets-root.",
    )
    ap.add_argument(
        "--no-rewrite-menu-image-paths",
        action="store_true",
        help="With --menu-json: do not change image_local paths in the file",
    )
    ap.add_argument("-o", "--output", type=Path, required=True, help="Output store JSON path")
    ap.add_argument(
        "--slug",
        type=str,
        default="",
        help="Short folder key when deriving default image paths (stores/<slug>/…); override paths with "
        "--menu-image-prefix / --store-image-local",
    )
    ap.add_argument("--store-type", default="both", help="store_type field (default: %(default)s)")
    ap.add_argument(
        "--open-hours-profile",
        default="lunch_dinner_peak",
        help="Used when open_hours_custom is empty (default: %(default)s)",
    )
    ap.add_argument(
        "--default-food-category",
        default="อาหารไทย",
        help="Menu food_category_name fallback (default: %(default)s)",
    )
    ap.add_argument("--skip-topic", action="append", default=[], metavar="NAME")
    ap.add_argument("--no-fallback-favourites", action="store_true")
    ap.add_argument("--include-empty-groups", action="store_true")
    ap.add_argument("--no-image-local", action="store_true")
    ap.add_argument("--download-images", action="store_true")
    ap.add_argument(
        "--assets-root",
        type=Path,
        default=Path("seed/raw"),
        help="Root for downloaded images; file path = assets-root / image_local from JSON (default: %(default)s)",
    )
    ap.add_argument("--force-redownload", action="store_true")
    ap.add_argument("--download-timeout", type=float, default=45.0)
    ap.add_argument("--review-probability", type=float, default=0.65)
    ap.add_argument("--fail-if-empty-menus", action="store_true")
    ap.add_argument(
        "--no-prefer-menu-html-display",
        action="store_true",
        help="Do not override store cover/name/categories with values from --menu-html (legacy merge only)",
    )
    args = ap.parse_args()

    if args.menu_html is None and args.menu_json is None:
        ap.error("Provide --menu-html and/or --menu-json")

    store_html = args.store_html.read_text(encoding="utf-8", errors="replace")
    menu_html = ""
    meta_m: dict[str, Any] = {}
    bv_m: dict[str, Any] = {}
    ld_m: dict[str, Any] | None = None

    if args.menu_html is not None:
        menu_html = args.menu_html.read_text(encoding="utf-8", errors="replace")
        try:
            meta_m, bv_m, ld_m = store_meta_from_html(menu_html)
        except ValueError as e:
            print(f"error: menu HTML: {e}", file=sys.stderr)
            return 2

    try:
        meta_s, bv_s, ld_s = store_meta_from_html(store_html)
    except ValueError as e:
        print(f"error: store HTML: {e}", file=sys.stderr)
        return 2

    store_meta = merge_store_meta(meta_s, meta_m)
    if args.menu_html is not None and not args.no_prefer_menu_html_display:
        overlay_menu_html_display_meta(store_meta, meta_m, bv_m)
        print(
            "note: store cover, name, and categories prefer --menu-html when present",
            file=sys.stderr,
        )

    if not store_meta.get("prefix_name"):
        print(
            "error: no store name (try overview page with business.value or Restaurant ld+json; "
            "or pass the same menu HTML for both --store-html and --menu-html).",
            file=sys.stderr,
        )
        return 2

    try:
        slug = resolve_slug(bv_s, ld_s, bv_m, ld_m, args.slug or None)
    except ValueError as e:
        print(f"error: {e}", file=sys.stderr)
        return 2

    menu_prefix = (args.menu_image_prefix or "").strip() or default_menu_image_prefix(slug)
    store_img_local = (args.store_image_local or "").strip() or default_store_image_local(slug)
    menus: list[dict[str, Any]] = []
    dl_jobs: list[tuple[str, str]] = []

    if args.menu_json is not None:
        try:
            menus = load_menus_from_json_file(args.menu_json)
        except (OSError, json.JSONDecodeError, ValueError) as e:
            print(f"error: --menu-json: {e}", file=sys.stderr)
            return 2
        if not args.no_rewrite_menu_image_paths:
            rewrite_menu_image_local_prefix(menus, menu_prefix)
        print(f"note: menus loaded from {args.menu_json}", file=sys.stderr)
    else:
        skip = set(args.skip_topic) if args.skip_topic else set()
        if not skip:
            skip.add("เมนูแนะนำ")

        wn_menu = extract_window_wn_json(menu_html)
        menus, dl_jobs = build_menus(
            wn_menu,
            skip_topics=skip,
            default_food_category=args.default_food_category,
            image_prefix=menu_prefix,
            include_image_local=not args.no_image_local,
            include_empty_groups=args.include_empty_groups,
        )
        if not args.no_fallback_favourites and menu_row_count(menus) == 0:
            fb_menus, fb_jobs = build_menus_from_favourites(
                wn_menu,
                topic="เมนูแนะนำโดยสมาชิก",
                default_food_category=args.default_food_category,
                image_prefix=menu_prefix,
                include_image_local=not args.no_image_local,
            )
            if fb_menus:
                menus = fb_menus
                dl_jobs = fb_jobs
                print("note: menus from favourites fallback", file=sys.stderr)

        if menu_row_count(menus) == 0:
            print_empty_menu_diagnosis(menu_html, wn_menu)
            if args.fail_if_empty_menus:
                return 2

    if menu_row_count(menus) == 0:
        print("warn: menus are empty (check JSON or HTML source)", file=sys.stderr)
        if args.fail_if_empty_menus:
            return 2

    payload, cover_url = build_store_json(
        store_meta=dict(store_meta),
        slug=slug,
        store_image_local=store_img_local,
        menus=menus,
        store_type=args.store_type,
        open_hours_profile=args.open_hours_profile,
        review_probability=args.review_probability,
    )

    if args.download_images:
        root = args.assets_root
        if not root.is_absolute():
            root = (Path.cwd() / root).resolve()
        if cover_url and not args.no_image_local:
            dest = safe_join_under_root(root, store_img_local)
            download_store_cover(cover_url, dest, timeout=args.download_timeout, force=args.force_redownload)
        if not args.no_image_local:
            resolved: list[tuple[str, Path]] = []
            for url, rel in dl_jobs:
                resolved.append((url, safe_join_under_root(root, rel)))
            ok, fail = download_menu_images(
                resolved, force=args.force_redownload, timeout=args.download_timeout
            )
            print(f"images: menu {ok} ok, {fail} failed -> {root}", file=sys.stderr)

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {args.output} (slug={slug}, menu_items={menu_row_count(menus)})", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
