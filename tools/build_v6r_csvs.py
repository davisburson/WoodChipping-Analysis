"""Write the four Chipping_V6R R_Input CSVs from an .xlsx copy of the workbook.

Reads the workbook's cached (last-calculated) values with openpyxl and adds the
fleet-attrition columns and parameter rows exactly as
workbook_changes_fleet_attrition.md specifies, computing them from the same
SpareParts / Parameters / Lifetimes cells the new formulas point at. Use it
until those additions exist in the sheet itself. After that, plain per-tab CSV
downloads from Google Sheets give the same files and this script is not needed.

Usage (from the repo root):
    python tools/build_v6r_csvs.py "path/to/Chipping_V6R.xlsx" [output_dir]

Needs openpyxl. If the workbook already has the new columns/rows, they are
taken from the sheet instead of being computed here.
"""
import csv
import os
import sys

import openpyxl

PREFIX = "Chipping_V6R - "
NEW_TOOL_COLS = ["units_per_tool", "spare_units", "non_binding", "wear_applies"]
CHARGE_HR_PLACEHOLDER = 1.0      # Lifetimes L37 until sourced
CHARGERS_PLACEHOLDER = 1         # Lifetimes L38 until sourced


def rows(ws):
    """Non-blank rows (first cell filled) of a sheet, as lists of values."""
    return [list(r) for r in ws.iter_rows(values_only=True) if r[0] not in (None, "")]


def fmt(v):
    """Full precision, no thousands separators, integers without '.0'."""
    if v is None:
        return ""
    if isinstance(v, float):
        return str(int(v)) if v.is_integer() and abs(v) < 1e15 else repr(v)
    return str(v)


def write(out_dir, tab, header, body):
    path = os.path.join(out_dir, f"{PREFIX}R_Input_{tab}.csv")
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows([fmt(v) for v in r] for r in body)
    print(f"wrote {path} ({len(body)} rows)")


def main(xlsx, out_dir):
    wb = openpyxl.load_workbook(xlsx, data_only=True)

    # ---- R_Input_Tools: rows 2-28 map 1:1 to SpareParts Section B rows 37-63
    sp = wb["SpareParts"]
    pools = {}
    for r in range(16, 33):                       # Section A pool table
        pid = sp.cell(r, 1).value
        if pid:
            g = lambda c: sp.cell(r, c).value or 0
            pools[pid] = {"spare_units": g(5) + g(8) + g(12),   # E + H + L
                          "non_binding": g(17), "wear_applies": g(18)}
    tools = rows(wb["R_Input_Tools"])
    header = [h for h in tools[0] if h]
    have_new = all(c in header for c in NEW_TOOL_COLS)
    body = []
    for i, r in enumerate(tools[1:]):
        if have_new:
            body.append(r[:len(header)])
            continue
        sp_row = 37 + i
        if sp.cell(sp_row, 1).value != r[0] or sp.cell(sp_row, 3).value != r[5]:
            sys.exit(f"R_Input_Tools row {i + 2} ({r[0]}, {r[5]}) does not match SpareParts row {sp_row}")
        p = pools[r[5]]
        body.append(r[:9] + [sp.cell(sp_row, 5).value, p["spare_units"], p["non_binding"], p["wear_applies"]])
    if not have_new:
        header = header[:9] + NEW_TOOL_COLS
    write(out_dir, "Tools", header, body)

    # ---- R_Input_Global_Parameters (+ 4 rows if the sheet lacks them)
    gp = rows(wb["R_Input_Global_Parameters"])
    body = [r[:3] for r in gp[1:]]
    present = {str(r[0]).strip() for r in body}
    extra = [
        ["wear_state_installed", wb["Parameters"]["C57"].value, "fraction"],
        ["battery_runtime_hr", wb["Lifetimes"]["D29"].value, "hr/charge"],
        ["battery_charge_hr", CHARGE_HR_PLACEHOLDER, "hr/charge"],
        ["battery_chargers_per_tool", CHARGERS_PLACEHOLDER, "chargers/tool"],
    ]
    body += [e for e in extra if e[0] not in present]
    write(out_dir, "Global_Parameters", gp[0][:3], body)

    # ---- Pathways, Scenarios: as exported
    pw = rows(wb["R_Input_Pathways"])
    write(out_dir, "Pathways", pw[0][:10], [r[:10] for r in pw[1:]])
    sc = rows(wb["R_Input_Scenarios"])
    write(out_dir, "Scenarios", sc[0][:4], [r[:4] for r in sc[1:]])


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else ".")
