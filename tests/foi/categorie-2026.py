"""Uso dalla radice del progetto con Python 3 e pdftotext.
python3 tests/foi/categorie-2026.py /cartella/pdf /cartella/export
Controlla impronte e presenza delle coppie di codici sulla stessa riga e pagina.
Non verifica per deduzione l'ammissibilità del soggetto.
"""
from pathlib import Path
import csv
import hashlib
import json
import re
import subprocess
import sys
from collections import Counter

pdfs, export = map(Path, sys.argv[1:3])
index = Path("docs/foi/2026-12-29-originali-concorsi.csv")
books = {}
with index.open(encoding="utf-8") as f:
    for name, digest, *_ in list(csv.reader(f))[1:]:
        path = pdfs / name
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(f"Originale diverso da quello esaminato, {name}")
        tag = {"CATEGORIE-CAM": "C", "CATEGORIE-ORN": "O", "CATEGORIE-OND": "B"}.get(name[:13])
        if name.startswith("COLORE-ALTERNATIVA-"):
            tag = name.split("-")[2]
        if not tag:
            continue
        text = subprocess.check_output(["pdftotext", "-layout", str(path), "-"]).decode()
        books[tag] = (digest, [[" ".join(r.split()) for r in page.splitlines()] for page in text.split("\f")])
if set(books) != set("COB123"):
    raise ValueError(f"Tabelle incomplete {list(books)}")

counts = Counter()
seen = set()
def verify(block, entry):
    for book, page, team, individual, _ in entry.get("refs", []):
        rows = books[book][1][page - 1]
        hits = [row for row in rows if row.startswith(team + " ") and row.endswith(" " + individual)]
        if len(hits) != 1:
            raise ValueError((entry["name"], book, page, team, individual, len(hits)))
        if entry.get("couple") and not any(l.startswith(entry["couple"] + " ") and "COPPIA" in l for l in rows):
            raise ValueError(entry)
        if re.sub(r"\d+$", lambda m: str(int(m[0]) + 1), team) != individual:
            if (book, page, team, individual, entry["name"]) != ("C", 9, "E319", "E330", "Rasmi Persian"):
                raise ValueError(("Sequenza inattesa", hits))
            print("Codice stampato anomalo da verificare", book, page, team, individual)
        counts[block] += 1
        seen.add((book, page, team, individual))

for table, block, key in [
    ("standard_versions", 50, "foi_italia_op_block50"),
    ("exhibition_variants", 51, "foi_italia_categories51"),
    ("standard_versions", 52, "foi_italia_canary52"),
]:
    path = export / ("ob_" + table + ".json")
    for record in json.loads(path.read_text(encoding="utf-8")):
        doc = (record.get("metadata") or {}).get(key)
        if not doc:
            continue
        for tag, digest in (doc.get("tables") or doc.get("documents") or {}).items():
            if books[tag][0] != digest:
                raise ValueError((table, record["id"], tag))
        for entry in doc.get("entries", [doc]):
            verify(block, entry)

species = {}
templates = json.loads((export / "ob_judging_sheet_templates.json").read_text())
for row in templates:
    op = (row["metadata"] or {}).get("foi_italia_op_scope58")
    if op:
        verify(58, dict(op, name=op["scientific"]))
    doc = (row["metadata"] or {}).get("foi_italia_efi_group54")
    if doc:
        if species.setdefault(row["taxon_id"], doc) != doc:
            raise ValueError("Griglie non coerenti")
for doc in species.values():
    verify(54, doc)
    if doc["age_exception"]:
        for tag, page in [("O", 10), ("C", 18)]:
            if doc["scientific"] not in " ".join(books[tag][1][page - 1]):
                raise ValueError(doc["scientific"])
if counts != {50: 772, 51: 389, 52: 843, 54: 217, 58: 350}:
    raise ValueError(counts)
print("Coppie per blocco", dict(counts), "totale", sum(counts.values()), "distinte per prospetto e pagina", len(seen))

