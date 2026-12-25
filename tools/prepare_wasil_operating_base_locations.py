#!/usr/bin/env python3
"""Build stable Wasil location IDs from the CHM-SFD operating-base workbook."""
from __future__ import annotations
import argparse
import csv
import hashlib
import json
from collections import Counter
from pathlib import Path
from openpyxl import load_workbook

HEADERS = [
    "source_excel_row", "governorate_name", "governorate_id",
    "district_name", "district_id", "subdistrict_name", "subdistrict_id",
    "village_name", "village_id", "row_status",
]

def stable_id(path: list[str]) -> str:
    raw = "\x1f".join(path).encode("utf-8")
    return "loc-" + hashlib.sha256(raw).hexdigest()[:24]

def build(input_file: Path, sheet_name: str, output_dir: Path) -> dict:
    wb = load_workbook(input_file, data_only=True, read_only=True)
    if sheet_name not in wb.sheetnames:
        raise ValueError(f"Sheet not found: {sheet_name}")
    ws = wb[sheet_name]
    headers = [str(v or "").strip() for v in next(ws.iter_rows(min_row=1, max_row=1, values_only=True))]
    expected = ["المحافظة", "المديرية", "العزلة", "القرية/الحي"]
    if headers[:4] != expected:
        raise ValueError(f"Unexpected headers: {headers}; expected {expected}")

    output_dir.mkdir(parents=True, exist_ok=True)
    counts = [set() for _ in range(4)]
    seen: Counter[tuple[str, ...]] = Counter()
    review = []
    total = 0
    csv_path = output_dir / "wasil_operating_base_location_code_crosswalk.csv"
    review_path = output_dir / "wasil_operating_base_location_review_rows.csv"

    with csv_path.open("w", encoding="utf-8-sig", newline="") as out:
        writer = csv.writer(out)
        writer.writerow(HEADERS)
        for excel_row, raw in enumerate(ws.iter_rows(min_row=2, values_only=True), start=2):
            values = [(str(v).strip() if v is not None else "") for v in raw[:4]]
            values += [""] * (4 - len(values))
            ids, path = [], []
            for name in values:
                if name:
                    path.append(name)
                    ids.append(stable_id(path))
                else:
                    ids.append("")
            key = tuple(values)
            seen[key] += 1
            status = "incomplete" if not all(values) else ("duplicate" if seen[key] > 1 else "complete")
            for i, name in enumerate(values):
                if name:
                    counts[i].add(name)
            writer.writerow([excel_row, values[0], ids[0], values[1], ids[1],
                             values[2], ids[2], values[3], ids[3], status])
            if status != "complete":
                review.append([excel_row, status, *values])
            total += 1

    with review_path.open("w", encoding="utf-8-sig", newline="") as out:
        writer = csv.writer(out)
        writer.writerow(["excel_row", "status", *expected])
        writer.writerows(review)

    summary = {
        "source_file": input_file.name, "source_sheet": sheet_name,
        "source_rows": total, "unique_governorates": len(counts[0]),
        "unique_districts": len(counts[1]), "unique_subdistricts": len(counts[2]),
        "unique_villages": len(counts[3]),
        "incomplete_rows": sum(1 for r in review if r[1] == "incomplete"),
        "duplicate_rows": sum(1 for r in review if r[1] == "duplicate"),
        "code_method": "loc- + first 24 hex chars of SHA-256 over hierarchy path joined by U+001F",
        "warning": "Generated internal IDs, not official source-issued administrative codes.",
    }
    (output_dir / "quality_summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    return summary

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("workbook", type=Path)
    parser.add_argument("--sheet", default="مرجع_المواقع")
    parser.add_argument("--output-dir", type=Path, default=Path("wasil-operating-base-locations"))
    args = parser.parse_args()
    print(json.dumps(build(args.workbook, args.sheet, args.output_dir), ensure_ascii=False, indent=2))
