#!/usr/bin/env python3
"""
build_kanjivg_db.py
-------------------
Parses assets/data/kanjivg.xml and produces assets/data/kanjivg.db.

Schema
------
CREATE TABLE kanji (
    hex        TEXT PRIMARY KEY,   -- 5-digit lowercase hex, e.g. "065e5"
    character  TEXT NOT NULL,       -- the actual Unicode character, e.g. "日"
    strokes    INTEGER NOT NULL,    -- number of <path> elements (= stroke count)
    svg_inner  TEXT NOT NULL        -- inner XML of the <kanji> element (all <g>/<path> children)
);

Run from the project root:
    python3 scripts/build_kanjivg_db.py
"""

import sqlite3
import sys
import os
import xml.etree.ElementTree as ET

# ---------------------------------------------------------------------------
# Paths (relative to project root)
# ---------------------------------------------------------------------------
PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
XML_PATH = os.path.join(PROJECT_ROOT, "assets", "data", "kanjivg.xml")
DB_PATH  = os.path.join(PROJECT_ROOT, "assets", "data", "kanjivg.db")

KVG_NS   = "http://kanjivg.tagaini.net"
ID_PREFIX = "kvg:kanji_"


def elem_to_string(elem: ET.Element) -> str:
    """Return a compact XML string for an element, keeping kvg: namespace prefix."""
    return ET.tostring(elem, encoding="unicode")


def count_paths(elem: ET.Element) -> int:
    """Count all <path> descendants (= strokes)."""
    return sum(1 for _ in elem.iter("path"))


def inner_xml(elem: ET.Element) -> str:
    """Return the concatenated XML of all direct children of <kanji>."""
    parts = []
    for child in elem:
        parts.append(elem_to_string(child))
    return "\n".join(parts)


def build_db():
    print(f"Parsing {XML_PATH} …")
    try:
        tree = ET.parse(XML_PATH)
    except FileNotFoundError:
        print(f"ERROR: {XML_PATH} not found. Run from the project root.", file=sys.stderr)
        sys.exit(1)

    root = tree.getroot()

    # Remove existing DB so we start clean
    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)

    con = sqlite3.connect(DB_PATH)
    cur = con.cursor()

    cur.execute("""
        CREATE TABLE kanji (
            hex        TEXT PRIMARY KEY,
            character  TEXT NOT NULL,
            strokes    INTEGER NOT NULL,
            svg_inner  TEXT NOT NULL
        )
    """)

    # Index for quick character → row lookup
    cur.execute("CREATE INDEX idx_character ON kanji(character)")

    rows = []
    skipped = 0

    for kanji_el in root.iter("kanji"):
        kanji_id = kanji_el.get("id", "")
        if not kanji_id.startswith(ID_PREFIX):
            skipped += 1
            continue

        hex_code = kanji_id[len(ID_PREFIX):]          # e.g. "065e5"
        try:
            code_point = int(hex_code, 16)
        except ValueError:
            skipped += 1
            continue

        character  = chr(code_point)
        stroke_cnt = count_paths(kanji_el)
        svg        = inner_xml(kanji_el)

        rows.append((hex_code, character, stroke_cnt, svg))

        if len(rows) % 1000 == 0:
            print(f"  … processed {len(rows)} kanji", end="\r", flush=True)

    print(f"\nInserting {len(rows)} kanji into DB …")
    cur.executemany(
        "INSERT INTO kanji (hex, character, strokes, svg_inner) VALUES (?,?,?,?)",
        rows,
    )
    con.commit()

    # Compact the DB
    cur.execute("VACUUM")
    con.close()

    db_size = os.path.getsize(DB_PATH) / 1024 / 1024
    print(f"Done. {len(rows)} kanji written.")
    print(f"Skipped {skipped} elements without a valid kvg:kanji_ id.")
    print(f"Output: {DB_PATH}  ({db_size:.2f} MB)")


if __name__ == "__main__":
    build_db()
