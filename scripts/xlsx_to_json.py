#!/usr/bin/env python3
"""xlsx -> Resources/universities.json
Колонки по порядку: ГОСБ, Вуз, Населенный пункт, Адрес, сегмент, холдинг,
численность преподавателей, студентов, в Сбере. Необязательно: колонки
"широта" и "долгота" (иначе координаты ищутся по адресу на устройстве)."""
import json, sys, openpyxl

src = sys.argv[1] if len(sys.argv) > 1 else "data/vuzy.xlsx"
dst = sys.argv[2] if len(sys.argv) > 2 else "Resources/universities.json"

def to_int(v):
    try: return int(float(str(v).replace(" ", "").replace(",", ".")))
    except Exception: return 0
def to_str(v): return "" if v is None else str(v).strip()
def to_float(v):
    try: return float(str(v).replace(",", "."))
    except Exception: return None

ws = openpyxl.load_workbook(src, data_only=True).active
rows = list(ws.iter_rows(values_only=True))
head = [to_str(h).lower() for h in rows[0]]
lat_i = next((i for i, h in enumerate(head) if h.startswith("широт")), None)
lon_i = next((i for i, h in enumerate(head) if h.startswith("долгот")), None)

out = []
for r in rows[1:]:
    if not r or not to_str(r[1]): continue
    out.append({
        "id": len(out) + 1,
        "gosb": to_str(r[0]), "name": to_str(r[1]), "city": to_str(r[2]),
        "address": to_str(r[3]), "segment": to_str(r[4]), "holding": to_str(r[5]),
        "teachers": to_int(r[6]), "students": to_int(r[7]), "sber": to_int(r[8]),
        "lat": to_float(r[lat_i]) if lat_i is not None else None,
        "lon": to_float(r[lon_i]) if lon_i is not None else None,
    })
json.dump(out, open(dst, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(f"{len(out)} вузов -> {dst}")
