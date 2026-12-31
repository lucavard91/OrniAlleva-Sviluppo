"""Confronta l'esportazione anonima, i registri 68–71 e i prospetti integrati.
Dalla radice del progetto eseguire python3 tests/foi/riscontri-70.py data
La verifica delle pagine originali è separata in prospetti-68.py e elenco-69.py.
"""
from collections import Counter
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import sys

export = Path(sys.argv[1])
docs = Path("docs/foi")


def rows(name):
    with (docs / name).open(encoding="utf-8", newline="") as file:
        return list(csv.reader(file))[1:]


def table(name):
    return json.loads((export / (name + ".json")).read_text(encoding="utf-8"))


html = Path("index.html").read_text(encoding="utf-8")
books = json.loads(re.search(r"^const obFOIBooks68=(.*?);$", html, re.M | re.S)[1])
labels = {"C": "Campionati", "O": "Tipo A", "B": "Tipo B"}
pages = {(b, n): p for b, book in books.items() for p, n, label in book if label}
assert set(books) == set(labels) and len(pages) == 158
taxa = {r["id"]: r["scientific_name"] for r in table("ob_taxa") if r["active"]}
source, = [r for r in table("ob_sources") if (r.get("metadata") or {}).get("foi_italia_op_ctn70")]
assert source["id"] == "src:foi:op:ctn-categorie-2026-12-31"
assert (source["organization_id"], source["status"], source["url"]) == (
    "FOI", "VERIFIED", "https://www.ctnop.it/categorie/")
info = source["metadata"]["foi_italia_op_ctn70"]
assert info["season"] == 2026 and info["issuer"] == "FOI" and info["checked_on"] == "2026-12-31"
assert all(info[k] is False for k in ("scoring", "admission_confirmed", "standard_confirmed"))
entries = info["entries"]
fields = ("level", "id", "species", "forms", "years", "sheet", "ancestral", "pairs")
canonical = [[e[k] for k in fields] for e in entries]
digest = sha256(json.dumps(canonical, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()
assert digest in html and len(entries) == 20
assert not any(t.get("source_id") == source["id"] for t in table("ob_judging_sheet_templates"))

before = rows("2026-12-30-block68-da-verificare.csv")
after = rows("2026-12-31-block70-verifica-27.csv")
pending = {r[0]: r for r in after}
assert len(pending) == len(after) == len(before) == 27
assert [r[:2] for r in after] == [r[:2] for r in before]
assert all(taxa[r[0]] == r[1] for r in after)
assert Counter(r[2] for r in after) == {"APERTO": 20, "GRAFIA": 4, "PARZIALE": 2, "STORICO": 1}
listed = rows("2026-12-30-block69-elenco.csv")
assert len(listed) == 776
direct, separate, spelling, results = {}, set(), set(), []
for e in entries:
    level, taxon, species, forms, years, sheet, ancestral, pairs = [e[k] for k in fields]
    if taxon:
        assert taxon not in direct and taxa[taxon] == species and forms
        direct[taxon] = e
    elif level == "SOLO_CTN":
        assert not species and not forms
        spelling.add(pairs[0][2])
    else:
        assert not species and forms
        separate.update(f[0] for f in forms)
    assert (sheet == "H") == (species == "Deroptyus accipitrinus")
    for name, page, cage in forms:
        match, = [r for r in listed if r[0] == name and r[7] == taxon]
        assert [int(match[2]), match[6], int(match[5])] == [page, cage, years]
    assert [r[0] for r in pairs] == (["C", "O", "B", "B"] if pairs[0][2] == "Aratinga jandaya"
                                     else ["C", "O", "B"])
    for book, n, term, cage in pairs:
        assert n % 2 == 1
        results.append([level, taxon, species, " | ".join(f[0] for f in forms), term,
                        labels[book], "Ancestrale" if ancestral else "Ancestrale e mutati",
                        f"J-{n}", f"J-{n + 1}", str(pages[book, n]), cage, str(years), sheet, source["url"]])

assert len(results) == 61 and results == rows("2026-12-31-block70-71-selettore.csv")
assert len(direct) == 5 and sum(len(e["forms"]) for e in direct.values()) == 12
assert len(separate) == 12 and separate == {r[0] for r in listed if not r[7]}
assert spelling == {r[3] for r in after if r[2] == "GRAFIA"} | {"Amazona auropaliata"}
assert pending.keys() & direct.keys() == {r[0] for r in after if r[2] in ("PARZIALE", "STORICO")}
for key in pending.keys() & direct.keys():
    e = direct[key]
    assert pending[key][2] == {"FORMA": "PARZIALE", "STORICO": "STORICO"}[e["level"]]
    assert all(r[2] == pending[key][3] for r in e["pairs"])
    assert len(e["forms"]) == (1 if e["level"] == "FORMA" else 7)
assert len(pending.keys() - direct.keys()) == 24
assert [r[10] for r in results if "macgillivrayi" in r[3]] == ["3", "2", "3"]
print("OK · 20 voci, 61 risposte, 12 righe separate, 5 grafie da verificare")
print("27 specie · 2 rinvii parziali, 1 confronto storico, 24 senza rinvio")
