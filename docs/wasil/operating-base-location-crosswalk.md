# Operating-base geographic reference crosswalk

Source workbook: `CHM_SFD_قالب قاعدة التشغيل المحدث26 نوفمبر(1).xlsx`, sheet `مرجع_المواقع`.

## Verified source shape

The worksheet has exactly four columns: `المحافظة`, `المديرية`, `العزلة`, `القرية/الحي`, and 17,014 data rows. It does **not** contain official code columns or a source index column. The generator preserves the original Excel row number as `source_excel_row`.

Quality scan:
- 10 distinct governorate names
- 135 distinct district names
- 396 distinct subdistrict names
- 16,807 distinct village/neighborhood names
- 10 duplicate full rows
- 1 incomplete row (village/neighborhood missing)

## Generated IDs

`tools/prepare_wasil_operating_base_locations.py` creates stable internal IDs for each hierarchy level:
`loc-` + first 24 hex characters of SHA-256 over the hierarchy path joined with U+001F.

These IDs are **internal stable identifiers**, not official administrative codes. Do not label them as government-issued codes. Do not infer missing hierarchy values.

## Rebuild

```bash
python -m pip install openpyxl
python tools/prepare_wasil_operating_base_locations.py "./CHM_SFD_قالب قاعدة التشغيل المحدث26 نوفمبر(1).xlsx" --sheet "مرجع_المواقع" --output-dir "./wasil-operating-base-locations"
```

Outputs:
- `wasil_operating_base_location_code_crosswalk.csv`
- `wasil_operating_base_location_review_rows.csv`
- `quality_summary.json`

The crosswalk is a source-reference mapping and must be reconciled with the broader Wasil canonical catalog before any database import. In particular, do not overwrite canonical location names or source provenance simply because a name appears in this workbook.
