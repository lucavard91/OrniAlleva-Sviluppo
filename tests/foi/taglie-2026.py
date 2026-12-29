"""Dalla radice del progetto usare python3 tests/foi/taglie-2026.py documento.pdf cartella_export"""
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import sys

pdf, export = map(Path, sys.argv[1:3])
digest = "33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae"
if hashlib.sha256(pdf.read_bytes()).hexdigest() != digest:
    raise ValueError("Il PDF non corrisponde all’edizione controllata")
text = subprocess.check_output(["pdftotext", "-layout", str(pdf), "-"]).decode()
pages = [[" ".join(l.split()) for l in p.splitlines()] for p in text.split("\f")]
if "valido dal 15/07/2026" not in text or text.count("»") != 776 * 3:
    raise ValueError("Edizione o numero di righe diverso")
table = json.loads((export / "ob_judging_sheet_templates.json").read_text())
docs = {}
for row in table:
    d = (row["metadata"] or {}).get("foi_italia_op_table53")
    if not d:
        continue
    if row["taxon_id"] != d["taxon_id"] or d["sha256"] != digest or docs.setdefault(d["taxon_id"], d) != d:
        raise ValueError(row["id"])
visited = Counter()
for d in docs.values():
    for name, new, p, size, years in d["rows"]:
        hits = [i for i, line in enumerate(pages[p - 1])
                if f" {years} {name} " in line and line.endswith(" " + size) and new in line]
        if len(hits) != 1:
            raise ValueError((p, name, size, years))
        visited[p, hits[0]] += 1
with open("docs/foi/2026-12-29-block53-da-verificare.csv", encoding="utf-8") as f:
    for page, genus, species, sub, new, _ in list(csv.reader(f))[1:]:
        name = " ".join(x for x in (genus, species, sub) if x)
        p = int(page)
        hits = [i for i, line in enumerate(pages[p - 1]) if " " + name + " " in line and new in line and "»" in line]
        if len(hits) != 1:
            raise ValueError((p, name))
        visited[p, hits[0]] += 1
if len(docs) != 383 or sum(len(d["rows"]) for d in docs.values()) != 762 or len(visited) != 776 or max(visited.values()) != 1:
    raise ValueError("Copertura o duplicati")
print("776 righe del PDF verificate, 762 collegate e 14 separate")

