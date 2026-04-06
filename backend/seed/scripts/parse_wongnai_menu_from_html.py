#!/usr/bin/env python3
"""
Parse Wongnai HTML (saved page with window._wn) into seed store menus JSON.

Output shape matches seed/raw/stores/starbucks-kaset.json → "menus"[]:
  { "topic", "food_category_name", "items": [{ "name", "description", "price", "image_local"? }], "attributes": [] }

Which saves work?
  • Restaurant **เมนู** tab, e.g. …/restaurants/<slug>/menu — embeds businessMenuGroups + menuItemsPage.data
    (seed/raw/html/korn.html is this shape.)
  • Restaurant **overview** tab only (…/restaurants/<slug>) — often has businessMenuGroups.value == [] and no
    menu rows in the HTML (seed/raw/html/lhorkwian.html): **nothing to extract** unless you re-save the /menu page.
  • City / home / non-restaurant pages — no menu payload (seed/raw/html/aimem.html).

If group-based extraction yields **zero** items, the script can optionally fall back to
businessFavouritesMenuGroups.value.menuWithPhotos (member-favourite dishes). Disable with --no-fallback-favourites.

By default skips the topic "เมนูแนะนำ" so you can keep that block manually in the store JSON.

Note: HTML usually contains only the first page per group; groups with pagination may be incomplete.

Usage:
  python3 seed/scripts/parse_wongnai_menu_from_html.py \\
    --input seed/raw/html/korn.html \\
    --output seed/raw/stores/p-korn-menus-from-html.json \\
    --wrap-menus-key \\
    --image-prefix stores/<your-store>/menus

  # Also save images under seed/raw (same layout as seed_db --assets-root seed/raw):
  python3 seed/scripts/parse_wongnai_menu_from_html.py ... --download-images

For a **full** store file (metadata + menus like starbucks-kaset.json), use:
  seed/scripts/build_wongnai_store_from_html.py
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

# Optional: map menu group title → food_category_name (fallback: --default-food-category)
TOPIC_TO_FOOD_CATEGORY: dict[str, str] = {
    "อาหารทะเล": "อาหารทะเล",
    "เมนูปลาแซลมอน": "อาหารทะเล",
    "หอยลาย หอยแมลงภู่": "อาหารทะเล",
}


def extract_window_wn_json(html: str) -> dict[str, Any]:
    m = re.search(r"window\._wn\s*=\s*(\{)", html)
    if not m:
        raise ValueError("window._wn = {...} not found in HTML")

    i = m.start(1)
    depth = 0
    j = i
    while j < len(html):
        c = html[j]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                j += 1
                break
        j += 1
    else:
        raise ValueError("unbalanced braces while parsing window._wn")

    return json.loads(html[i:j])


def price_from_item(item: dict[str, Any]) -> int | float | None:
    p = item.get("price")
    if not isinstance(p, dict):
        return None
    raw: float | None = None
    if p.get("exact") is not None:
        raw = float(p["exact"])
    else:
        mn, mx = p.get("min"), p.get("max")
        if mn is not None and mx is not None:
            raw = (float(mn) + float(mx)) / 2
        elif mn is not None:
            raw = float(mn)
        elif mx is not None:
            raw = float(mx)
    if raw is None:
        return None
    if raw == int(raw):
        return int(raw)
    return raw


def photo_download_url(content_url: str) -> str:
    """Prefer a fixed max-width variant for seed assets (Wongnai CDN)."""
    u = content_url.strip()
    u = re.sub(r"/p/_-x_/", "/p/800x0/", u)
    u = re.sub(r"/p/\d+x\d+/", "/p/800x0/", u)
    return u


def item_to_seed_row(
    raw: dict[str, Any],
    image_prefix: str,
    include_image_local: bool,
) -> tuple[dict[str, Any] | None, str | None]:
    """Returns (row, remote image URL to download) or (None, None)."""
    name = (raw.get("name") or raw.get("primaryName") or "").strip()
    if not name:
        return None, None
    price = price_from_item(raw)
    if price is None:
        return None, None

    desc = raw.get("description")
    if desc is None:
        desc = ""
    else:
        desc = str(desc).strip()

    row: dict[str, Any] = {
        "name": name,
        "description": desc,
        "price": price,
    }
    dl_url: str | None = None
    if include_image_local:
        photo = raw.get("photo")
        if isinstance(photo, dict) and photo.get("photoId"):
            pid = str(photo["photoId"])
            row["image_local"] = f"{image_prefix.rstrip('/')}/{pid}.jpg"
            cu = photo.get("contentUrl")
            if isinstance(cu, str) and cu.startswith("http"):
                dl_url = photo_download_url(cu)
    return row, dl_url


def safe_join_under_root(root: Path, rel_posix: str) -> Path:
    """Resolve rel_posix under root; reject path traversal."""
    parts = [p for p in rel_posix.split("/") if p and p != "."]
    if ".." in parts or parts and parts[0] == "":
        raise ValueError(f"unsafe image path: {rel_posix!r}")
    root_r = root.resolve()
    out = root_r.joinpath(*parts).resolve()
    try:
        out.relative_to(root_r)
    except ValueError as e:
        raise ValueError(f"path escapes assets root: {rel_posix!r}") from e
    return out


def download_menu_images(
    jobs: list[tuple[str, Path]],
    *,
    force: bool,
    timeout: float,
) -> tuple[int, int]:
    """
    jobs: (url, dest_path). Skips existing files unless force.
    Returns (ok_count, fail_count).
    """
    ua = "Mozilla/5.0 (compatible; ku-food-seed/1.0; +https://example.invalid)"
    ok, fail = 0, 0
    seen_dest: set[Path] = set()
    for url, dest in jobs:
        if dest in seen_dest:
            continue
        seen_dest.add(dest)
        if dest.exists() and not force:
            ok += 1
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        req = urllib.request.Request(url, headers={"User-Agent": ua})
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                data = resp.read()
            dest.write_bytes(data)
            ok += 1
        except (urllib.error.URLError, OSError, ValueError) as e:
            print(f"warn: download failed {url} -> {dest}: {e}", file=sys.stderr)
            fail += 1
    return ok, fail


def menu_row_count(menus: list[dict[str, Any]]) -> int:
    return sum(len(m.get("items") or []) for m in menus if isinstance(m, dict))


def store_path_hint(store: dict[str, Any]) -> str:
    loc = store.get("loc")
    if isinstance(loc, dict):
        p = loc.get("path") or loc.get("firstPath")
        if isinstance(p, str) and p:
            return p
    return "(unknown)"


def empty_menu_help(store: dict[str, Any]) -> str:
    return (
        "No menu rows in this HTML. Wongnai usually only inlines the full menu on the restaurant "
        '"เมนู" tab. Save the page from:\n'
        "  https://www.wongnai.com/restaurants/<slug>/menu\n"
        f"This file's loc.path looks like: {store_path_hint(store)}"
    )


def build_menus_from_favourites(
    data: dict[str, Any],
    *,
    topic: str,
    default_food_category: str,
    image_prefix: str,
    include_image_local: bool,
) -> tuple[list[dict[str, Any]], list[tuple[str, str]]]:
    """Single menu block from businessFavouritesMenuGroups.value.menuWithPhotos."""
    store = data.get("store")
    if not isinstance(store, dict):
        return [], []

    bf = store.get("businessFavouritesMenuGroups") or {}
    val = bf.get("value")
    if not isinstance(val, dict):
        return [], []
    rows_raw = val.get("menuWithPhotos")
    if not isinstance(rows_raw, list):
        return [], []

    items: list[dict[str, Any]] = []
    download_jobs: list[tuple[str, str]] = []
    for raw in rows_raw:
        if not isinstance(raw, dict):
            continue
        row, dl = item_to_seed_row(raw, image_prefix, include_image_local)
        if row:
            items.append(row)
            if dl and row.get("image_local"):
                download_jobs.append((dl, str(row["image_local"])))

    if not items:
        return [], []

    food_cat = TOPIC_TO_FOOD_CATEGORY.get(topic, default_food_category)
    return (
        [
            {
                "topic": topic,
                "food_category_name": food_cat,
                "items": items,
                "attributes": [],
            }
        ],
        download_jobs,
    )


def build_menus(
    data: dict[str, Any],
    *,
    skip_topics: set[str],
    default_food_category: str,
    image_prefix: str,
    include_image_local: bool,
    include_empty_groups: bool,
) -> tuple[list[dict[str, Any]], list[tuple[str, str]]]:
    store = data.get("store")
    if not isinstance(store, dict):
        raise ValueError("invalid _wn: missing store")

    bmg = store.get("businessMenuGroups") or {}
    groups = bmg.get("value")
    if not isinstance(groups, list):
        groups = []

    out: list[dict[str, Any]] = []
    download_jobs: list[tuple[str, str]] = []  # (url, image_local posix path)

    for g in groups:
        if not isinstance(g, dict):
            continue
        topic = (g.get("name") or "").strip()
        if not topic or topic in skip_topics:
            continue

        mip = g.get("menuItemsPage") or {}
        rows_raw = mip.get("data")
        if not isinstance(rows_raw, list):
            rows_raw = []

        items: list[dict[str, Any]] = []
        for raw in rows_raw:
            if not isinstance(raw, dict):
                continue
            row, dl = item_to_seed_row(raw, image_prefix, include_image_local)
            if row:
                items.append(row)
                if dl and row.get("image_local"):
                    download_jobs.append((dl, str(row["image_local"])))

        if not items and not include_empty_groups:
            continue

        food_cat = TOPIC_TO_FOOD_CATEGORY.get(topic, default_food_category)
        out.append(
            {
                "topic": topic,
                "food_category_name": food_cat,
                "items": items,
                "attributes": [],
            }
        )

    return out, download_jobs


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--input",
        "-i",
        type=Path,
        default=Path("seed/raw/html/korn.html"),
        help="Path to saved Wongnai HTML",
    )
    ap.add_argument(
        "--output",
        "-o",
        type=Path,
        help="Write JSON here (default: stdout)",
    )
    ap.add_argument(
        "--skip-topic",
        action="append",
        default=[],
        metavar="NAME",
        help='Topic title to exclude (repeatable). Default: "เมนูแนะนำ"',
    )
    ap.add_argument(
        "--default-food-category",
        default="อาหารไทย",
        help='food_category_name when topic is not in TOPIC_TO_FOOD_CATEGORY (default: "%(default)s")',
    )
    ap.add_argument(
        "--image-prefix",
        default="stores/p-korn-kaset/menus",
        help='Prefix for image_local paths under seed/raw (default: %(default)s)',
    )
    ap.add_argument(
        "--no-image-local",
        action="store_true",
        help="Omit image_local on items",
    )
    ap.add_argument(
        "--include-empty-groups",
        action="store_true",
        help="Emit menu blocks with zero items (e.g. empty Exclusive Menu)",
    )
    ap.add_argument(
        "--wrap-menus-key",
        action="store_true",
        help='Wrap as {"menus": [...]} instead of raw array',
    )
    ap.add_argument(
        "--download-images",
        action="store_true",
        help="Download item photos into --assets-root (paths match image_local)",
    )
    ap.add_argument(
        "--assets-root",
        type=Path,
        default=Path("seed/raw"),
        help="Root for local files (same as seed_db --assets-root; default: %(default)s)",
    )
    ap.add_argument(
        "--force-redownload",
        action="store_true",
        help="Re-download even if file already exists",
    )
    ap.add_argument(
        "--download-timeout",
        type=float,
        default=45.0,
        help="Per-image HTTP timeout in seconds (default: %(default)s)",
    )
    ap.add_argument(
        "--no-fallback-favourites",
        action="store_true",
        help="Do not use menuWithPhotos when businessMenuGroups yields zero items",
    )
    ap.add_argument(
        "--favourites-topic",
        default="เมนูแนะนำโดยสมาชิก",
        metavar="TITLE",
        help="Topic name when using favourites fallback (default: %(default)s)",
    )
    ap.add_argument(
        "--fail-if-empty",
        action="store_true",
        help="Exit with code 2 when no menu items were extracted",
    )
    args = ap.parse_args()

    if args.download_images and args.no_image_local:
        ap.error("--download-images requires image_local (do not pass --no-image-local)")

    skip = set(args.skip_topic) if args.skip_topic else set()
    if not skip:
        skip.add("เมนูแนะนำ")

    html = args.input.read_text(encoding="utf-8", errors="replace")
    wn = extract_window_wn_json(html)
    store = wn.get("store")
    if not isinstance(store, dict):
        print("error: window._wn has no store object", file=sys.stderr)
        return 2

    menus, download_jobs = build_menus(
        wn,
        skip_topics=skip,
        default_food_category=args.default_food_category,
        image_prefix=args.image_prefix,
        include_image_local=not args.no_image_local,
        include_empty_groups=args.include_empty_groups,
    )

    if not args.no_fallback_favourites and menu_row_count(menus) == 0:
        fb_menus, fb_jobs = build_menus_from_favourites(
            wn,
            topic=args.favourites_topic,
            default_food_category=args.default_food_category,
            image_prefix=args.image_prefix,
            include_image_local=not args.no_image_local,
        )
        if fb_menus:
            menus = fb_menus
            download_jobs = fb_jobs
            print(
                f"note: used favourites fallback ({args.favourites_topic}, {menu_row_count(menus)} items)",
                file=sys.stderr,
            )

    if menu_row_count(menus) == 0:
        print(f"warn: {empty_menu_help(store)}", file=sys.stderr)
        if args.fail_if_empty:
            return 2

    if args.download_images:
        root = args.assets_root
        if not root.is_absolute():
            root = (Path.cwd() / root).resolve()
        resolved: list[tuple[str, Path]] = []
        for url, rel in download_jobs:
            dest = safe_join_under_root(root, rel)
            resolved.append((url, dest))
        ok, fail = download_menu_images(
            resolved,
            force=args.force_redownload,
            timeout=args.download_timeout,
        )
        print(f"images: {ok} ok, {fail} failed -> {root}", file=sys.stderr)

    payload: list | dict = menus
    if args.wrap_menus_key:
        payload = {"menus": menus}

    text = json.dumps(payload, ensure_ascii=False, indent=2) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(text, encoding="utf-8")
    else:
        sys.stdout.write(text)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
