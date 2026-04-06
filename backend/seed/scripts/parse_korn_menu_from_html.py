#!/usr/bin/env python3
"""Deprecated wrapper: use parse_wongnai_menu_from_html.py instead."""

from __future__ import annotations

import importlib.util
import sys
from pathlib import Path


def _main() -> int:
    here = Path(__file__).resolve().parent
    target = here / "parse_wongnai_menu_from_html.py"
    print(
        "warn: parse_korn_menu_from_html.py was renamed to parse_wongnai_menu_from_html.py",
        file=sys.stderr,
    )
    spec = importlib.util.spec_from_file_location("parse_wongnai_menu_from_html", target)
    if spec is None or spec.loader is None:
        print(f"error: cannot load {target}", file=sys.stderr)
        return 2
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return int(mod.main())


if __name__ == "__main__":
    raise SystemExit(_main())
