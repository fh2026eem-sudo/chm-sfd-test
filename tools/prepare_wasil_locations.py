#!/usr/bin/env python3
"""Convert the Wasil location workbook into a stable, repeatable CSV catalog."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
from collections import Counter
from pathlib import Path
from typing import Any

from openpyxl import load_workbook

COLUMNS = ("المحافظة", "المديرية", "العزلة", "القرية/الحي")
LEVELS = ("governorate", "district", "subdistrict", "village")
SOURCE_KEY = "wasil_locations_workbook"


def clean(value: Any) -> str:
    if value is None:
        return ""
    return str(value).strip()


def stable_id(path: tuple[str, ...]) -> str:
    digest = hashlib.sha256("\x1f".join(path).encode("utf-8")).hexdigest()[:24]
    return f"loc-{digest}"


def write_csv(path: Path, headers: list[str], rows: list[dict[str, Any]]) -> None:
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=headers, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workbook", type=Path, help="Input .xlsx workbook")
    parser.add_argument("--sheet", default=None, help="Sheet name (default: first sheet)")
    parser.add_argument("--output-dir", type=Path, default=Path("."))
    args = parser.parse_args()

    workbook = load_workbook(args.workbook, read_only=True, data_only=True)
    if args.sheet and args.sheet not in workbook.sheetnames:
        raise SystemExit(f"Sheet not found: {args.sheet}. Available: {', '.join(workbook.sheetnames)}")
    sheet = workbook[args.sheet] if args.sheet else workbook[workbook.sheetnames[0]]

    iterator = sheet.iter_rows(values_only=True)
    try:
        header = [clean(value) for value in next(iterator)]
    except StopIteration:
        raise SystemExit("The selected worksheet is empty")
    missing_columns = [column for column in COLUMNS if column not in header]
    if missing_columns:
        raise SystemExit("Missing required columns: " + ", ".join(missing_columns))
    indexes = [header.index(column) for column in COLUMNS]

    nodes: dict[tuple[str, ...], dict[str, Any]] = {}
    incomplete: list[dict[str, Any]] = []
    exact_rows: Counter[tuple[str, ...]] = Counter()
    source_rows = 0

    for excel_row, row in enumerate(iterator, start=2):
        values = tuple(clean(row[index] if index < len(row) else None) for index in indexes)
        if not any(values):
            continue
        source_rows += 1
        exact_rows[values] += 1
        missing = [COLUMNS[i] for i, value in enumerate(values) if not value]
        if missing:
            incomplete.append({
                "source_file_row": excel_row,
                "governorate": values[0],
                "district": values[1],
                "subdistrict": values[2],
                "village_neighborhood": values[3],
                "missing_fields": "، ".join(missing),
            })

        # Only create a level when its complete parent chain is present.
        for level_index, level in enumerate(LEVELS):
            path = values[: level_index + 1]
            if not all(path):
                break
            parent_path = path[:-1]
            nodes.setdefault(path, {
                "location_id": stable_id(path),
                "parent_location_id": stable_id(parent_path) if parent_path else "",
                "location_type": level,
                "name_ar": path[-1],
                "source_key": SOURCE_KEY,
                "source_file_row": excel_row,
            })

    order = {level: index for index, level in enumerate(LEVELS)}
    catalog = sorted(nodes.values(), key=lambda item: (order[item["location_type"]], item["location_id"]))
    args.output_dir.mkdir(parents=True, exist_ok=True)
    catalog_path = args.output_dir / "wasil_locations_catalog.csv"
    incomplete_path = args.output_dir / "wasil_locations_incomplete_rows.csv"
    summary_path = args.output_dir / "wasil_locations_quality_summary.json"

    write_csv(catalog_path,
              ["location_id", "parent_location_id", "location_type", "name_ar", "source_key", "source_file_row"],
              catalog)
    write_csv(incomplete_path,
              ["source_file_row", "governorate", "district", "subdistrict", "village_neighborhood", "missing_fields"],
              incomplete)

    counts = Counter(item["location_type"] for item in catalog)
    summary = {
        "source_file": args.workbook.name,
        "sheet": sheet.title,
        "source_rows": source_rows,
        "exact_duplicate_rows_removed": sum(count - 1 for count in exact_rows.values() if count > 1),
        "incomplete_rows_for_review": len(incomplete),
        "catalog_nodes": len(catalog),
        "counts_by_level": {level: counts[level] for level in LEVELS},
        "catalog_file": catalog_path.name,
        "incomplete_file": incomplete_path.name,
        "identity_rule": "loc- + first 24 hex chars of SHA-256 over UTF-8 path components joined by U+001F",
    }
    summary_path.write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
