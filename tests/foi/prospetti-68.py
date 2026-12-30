"""Confronta le coppie FOI 2026 e le due forme del conuro con i PDF.
Dalla radice del progetto eseguire python3 tests/foi/prospetti-68.py workpdf data
La rilevazione interattiva CTN è registrata separatamente dal riscontro nei PDF.
"""
import csv
from collections import Counter, defaultdict
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import sys

folder, export = map(Path, sys.argv[1:])
docs = Path("docs/foi")
html = Path("index.html").read_text(encoding="utf-8")


def pages(name, digest):
    pdf = folder / name
    assert sha256(pdf.read_bytes()).hexdigest() == digest, name
    return subprocess.check_output(["pdftotext", "-layout", str(pdf), "-"]).decode().split("\f")


def register(name):
    with (docs / name).open(encoding="utf-8", newline="") as f:
        return list(csv.reader(f))[1:]


digests = {r[0]: r[1] for r in register("2026-12-29-originali-concorsi.csv")}
books = json.loads(re.search(r"^const obFOIBooks68=(.*?);$", html, re.S | re.M)[1])
assert set(books) == {"C", "O", "B"}
lookup = {}
for book, start, count, filename in (
        ("C", 217, 100, "CATEGORIE-CAMPIONATI-2026_def.pdf"),
        ("O", 35, 20, "CATEGORIE-ORNITOLOGICHE-2026-bis-(1).pdf"),
        ("B", 53, 38, "CATEGORIE-ONDULATI-PSITTACIDI-2026-TIPO-B(1).pdf")):
    rows = []
    for p, page in enumerate(pages(filename, digests[filename]), 1):
        for line in page.splitlines():
            match = re.fullmatch(r"J-(\d+) (.*) J-(\d+)", " ".join(line.split()))
            if not match or int(match[1]) < start:
                continue
            team, label, single = match.groups()
            assert int(team) == start + 2 * len(rows) and int(single) == int(team) + 1
            rows.append([p, int(team), label])
            lookup[book, p, "J-" + team, "J-" + single] = label
    assert len(rows) == count and rows == books[book]

table = pages("Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf",
              "33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae")
previous = {r[0]: r for r in register("2026-12-30-block67-da-verificare.csv")}
pending = {r[0]: r for r in register("2026-12-30-block68-da-verificare.csv")}
assert len(previous) == 37 and len(pending) == 27 and sum(bool(r[2]) for r in pending.values()) == 4
assert all(previous[k] == row[:-1] for k, row in pending.items())
records = defaultdict(list)
for row in register("2026-12-30-block68-riscontri.csv"):
    records[row[0]].append(row)
assert len(records) == 10 and records.keys() == previous.keys() - pending.keys()

templates = json.loads((export / "ob_judging_sheet_templates.json").read_text())
seen, stats, groups = set(), Counter(), {}
for t in templates:
    m, tid = t.get("metadata") or {}, t["taxon_id"]
    scope = m.get("foi_italia_op_scope58")
    key = m.get("foi_italia_op_alias68")
    if scope or m.get("foi_italia_efi_scope60"):
        refs = (scope or m.get("foi_italia_efi_group54") or {}).get("refs", [])
        ct = m.get("foi_italia_op_show67") or m.get("foi_italia_op_show66") or {}
        total = len(refs) + int(bool(ct.get("ctn"))) + len((key or {}).get("refs", []))
        if m.get("foi_italia_organetto_block49"):
            total += 11
        assert groups.setdefault(tid, total) == total
    if not key:
        continue
    assert tid in records and tid not in seen and tid == key["taxon_id"]
    seen.add(tid)
    name, selector = previous[tid][1:3]
    assert [name, selector] == [key["scientific"], key["selector"]]
    assert scope["group"] == "APERTO" and scope["refs"] == []
    assert key["standard_confirmed"] is False and key["admission_confirmed"] is False
    assert key["source"] == "https://www.ctnop.it/categorie/" and key["season"] == 2026
    assert m["foi_italia_grid_block32"]["column"] == key["sheet"]
    assert t["source_id"] == "src:foi:psittacidi:scheda-2022"
    stats[key["scope"]] += 1
    stats[key["sheet"]] += 1
    assert len(key["refs"]) == len(records[tid])
    for ref, row in zip(key["refs"], records[tid]):
        book, page, stamm, single = ref
        assert row[1:4] == [name, selector, key["scope"]]
        assert row[5:12] == [str(key["page"]), {"C": "Campionati", "O": "Tipo A", "B": "Tipo B"}[book],
                            str(page), stamm, single, lookup[tuple(ref)], key["sheet"]]
        if key["tsn"]:
            assert row[4].endswith("search_value=" + str(key["tsn"]))
        else:
            assert name == "Cyanoliseus patagonus" and "solo" in row[12].lower()
        stats[book] += 1
    lines = [" ".join(line.split()) for line in table[key["page"] - 1].splitlines()]
    if name == "Aratinga auricapillus":
        assert len(key["forms"]) == 2 and m["foi_italia_op_table53"]["rows"] == []
        for form, it, size, years, cage in key["forms"]:
            assert any(line.endswith(f" {years} {form} {it} 6 {cage} {size}") for line in lines), form
            stats["forme"] += 1
    else:
        assert not key["forms"] and any(name in line for line in lines), name
assert seen == records.keys() and stats == dict(SINONIMO=9, CONFRONTO_STORICO=1, G=8, H=2, C=10, O=2, B=3, forme=2)
assert len(groups) == 338 and sum(groups.values()) == 599
assert {tid for tid, count in groups.items() if not count} == pending.keys()
print("Coppie nei prospetti", len(lookup), "riscontri", dict(stats), "riferimenti di gara", sum(groups.values()))
