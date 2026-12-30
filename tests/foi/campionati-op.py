"""Eseguire dalla radice con le cartelle dei PDF 2026 e dell'esportazione anonima."""
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

import fitz

docs = Path("docs/foi")
pdfs, data = map(Path, sys.argv[1:])
champ = pdfs / "CATEGORIE-CAMPIONATI-2026_def.pdf"
book = pdfs / "Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf"
digest = "33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae"
assert hashlib.sha256(book.read_bytes()).hexdigest() == digest
assert hashlib.sha256(champ.read_bytes()).hexdigest() == "d31b52070dd32baa0c0a5ce8567b00208cb93ef548af9fd27181d2be688632b9"
pages = subprocess.check_output(["pdftotext", "-layout", str(champ), "-"]).decode().split("\f")
categories = {
    "J-415": (25, "J-416", "Grandi pappagalli"),
    "J-319": (24, "J-320", "Altri parrocchetti australiani"),
}
for stamm, (p, single, name) in categories.items():
    assert f"{stamm} {name.upper()} ANCESTRALI E MUTATI {single}" in " ".join(pages[p-1].split())

# Le tre colonne dell'elenco con intestazione 2025 non alimentano i codici del 2026.
printed = {}
with fitz.open(book) as doc:
    assert "15/07/2026" in doc[0].get_text()
    assert sum(1 for word in doc[0].get_text("words") if word[4] == "2025" and word[0] < 192) == 3
    for page in doc:
        words = page.get_text("words")
        for x, y, _, _, token, *_ in words:
            if not (50 < x < 72 and re.match(r"^(?:J|I1|I2)-\d+", token)):
                continue
            line = sorted((w for w in words if abs(w[1]-y)<4), key=lambda w:w[0])
            def part(a, b):
                return " ".join(w[4] for w in line if a <= w[0] < b)
            key = (part(233,451), part(451,557), page.number+1, part(557,702),
                   part(765,795), int(part(192,233)))
            assert key not in printed
            printed[key] = part(747,765)
assert len(printed) == 776

with (docs / "2026-12-30-block66-campionati.csv").open(encoding="utf-8") as f:
    responses = list(csv.reader(f))[1:]
live = {r[0]:r for r in responses if r[0]}
assert len(live) == 37 and len(responses) == 38
assert [r[1] for r in responses if not r[0]] == ["Amazona auropaliata"]
templates = json.loads((data/"ob_judging_sheet_templates.json").read_text())
unique = {}
checked = Counter()
for t in templates:
    m = t["metadata"] or {}
    doc = m.get("foi_italia_op_show66")
    if not m.get("foi_italia_op_lookup59"):
        assert doc is None
        continue
    tid = t["taxon_id"]
    assert doc["taxon_id"] == tid and doc["sha256"] == digest
    assert doc["admission_confirmed"] is False and doc["standard_confirmed"] is False
    assert doc["scientific"] == m["foi_italia_op_lookup59"]["scientific"]
    assert t["is_current"] and t["official_sheet"] and t["organization_id"] == "FOI"
    assert unique.setdefault(tid, doc) == doc
    checked["griglie"] += 1
    if tid in live:
        assert m["foi_italia_op_scope58"]["group"] == "APERTO"
        assert m["foi_italia_grid_block32"]["column"] == live[tid][6]

for tid, doc in unique.items():
    sample = next(t for t in templates if t["taxon_id"] == tid and (t["metadata"] or {}).get("foi_italia_op_show66"))
    m = sample["metadata"]
    labels, measures = m["foi_italia_op_lookup59"]["rows"], m["foi_italia_op_table53"]["rows"]
    assert len(labels) == len(measures) == len(doc["cages"])
    assert ("ctn" in doc) == (tid in live)
    different = 0
    for n, scale, row in zip(labels, measures, doc["cages"]):
        cage = printed.pop(tuple(n+scale[3:]))
        assert row == [n[0], n[2], cage] and n[:3] == scale[:3]
        checked["righe"] += 1
        if tid in live:
            assert scale[4] == int(live[tid][7])
            different += int(cage.replace(".","") != live[tid][8])
    if tid not in live:
        continue
    _, species, team, single, group, p, sheet, years, cage, status = live[tid]
    assert species == doc["scientific"]
    assert categories[team] == (int(p), single, group.split(" · ")[0])
    assert group.endswith(" · ancestrali e mutati")
    assert doc["ctn"] == {"season":2026, "source":"https://www.ctnop.it/categorie/", "sheet":sheet,
                           "years":int(years), "cage":cage, "pair":["C",int(p),team,single,group]}
    assert status == ("CONFRONTARE LE SOTTOSPECIE" if different else "RISCONTRO")
    checked["divergenze"] += different
    checked[sheet] += 1
assert len(unique) == 380 and len(printed) == 14
assert checked == Counter(griglie=385, righe=762, G=22, H=15, divergenze=4)
print("Campionati CTN OP 2026", dict(checked))
