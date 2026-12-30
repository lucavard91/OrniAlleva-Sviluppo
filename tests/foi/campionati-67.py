"""Controllo delle risposte CTN OP 2026, dei PDF e del catalogo esportato.
Dalla radice eseguire python3 tests/foi/campionati-67.py archive workpdf data
"""
from collections import Counter, defaultdict
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import sys


def pages(path, digest):
    assert hashlib.sha256(path.read_bytes()).hexdigest() == digest, path
    source = subprocess.check_output(["pdftotext", "-layout", str(path), "-"]).decode()
    return [" ".join(page.split()) for page in source.split("\f")]


archive, folder, export = map(Path, sys.argv[1:])
champ = pages(folder / "CATEGORIE-CAMPIONATI-2026_def.pdf",
              "d31b52070dd32baa0c0a5ce8567b00208cb93ef548af9fd27181d2be688632b9")
grid = pages(next(archive.rglob("Psittacidi_2022.pdf")),
             "0fa08c5bc1a806c19631fecdf27c114f816cdbffceecf5fb53b029723e97ee86")[0]
assert all(t in grid for t in ('Scheda "G"', 'Scheda "H"', "Piumaggio (15 punti)",
                               "Piumaggio (10 punti)", "Ciuffo (5 punti)"))
catalog = json.loads((export / "ob_judging_sheet_templates.json").read_text())
pending, attached, previous, efi, direct = {}, {}, set(), set(), {}
for entry in catalog:
    m = entry["metadata"] or {}
    tid = entry["taxon_id"]
    current = m.get("foi_italia_op_show67")
    op = m.get("foi_italia_op_scope58")
    if op or m.get("foi_italia_efi_scope60"):
        base = op or m.get("foi_italia_efi_group54") or {}
        if base.get("refs"):
            assert direct.setdefault(tid, base["refs"]) == base["refs"]
        if m.get("foi_italia_organetto_block49"):
            efi.add(tid)
    if (m.get("foi_italia_op_show66") or {}).get("ctn"):
        previous.add(tid)
    elif op and op["group"] == "APERTO":
        assert tid not in pending
        pending[tid] = m
    if current:
        assert tid not in attached and current["taxon_id"] == tid
        assert entry["source_id"] == "src:foi:psittacidi:scheda-2022"
        attached[tid] = current
assert len(previous) == 37 and len(efi) == 1 and len(pending) == 122
assert len(direct) == 178 and sum(map(len, direct.values())) == 451
assert set(attached) <= pending.keys()
assert len(set(direct) | previous | efi | set(attached)) == 301

observed = defaultdict(list)
results, statuses, categories = set(), Counter(), Counter()
with Path("docs/foi/2026-12-30-block67-campionati.csv").open(encoding="utf-8") as f:
    for tid, taxon, name, team, single, label, page, sheet, column, years, cage, status in list(csv.reader(f))[1:]:
        m = pending[tid]
        assert taxon == m["foi_italia_op_scope58"]["scientific"]
        assert column == m["foi_italia_grid_block32"]["column"] and column in ("G", "H")
        if not name:
            assert not any([team, single, label, page, sheet, years, cage])
            assert tid not in attached and status.startswith("SOSPESO")
            assert tid not in observed
            observed[tid] = []
            statuses["senza nome esatto"] += 1
            continue
        assert name not in results and column == "G"
        results.add(name)
        renamed = taxon == "Aratinga nenday"
        if renamed:
            assert name == "Nandayus nenday" and m["foi_italia_op_table53"]["rows"] == [[name, taxon, 12, "29", 3]]
        else:
            assert name == taxon or name.startswith(taxon+" ")
        assert label.endswith(" · ancestrali e mutati")
        assert f"{team} {label.replace(' · ', ' ').upper()} {single}" in champ[int(page)-1]
        doc = attached[tid]
        assert doc["issuer"] == "FOI" and doc["scientific"] == taxon
        assert doc["standard_confirmed"] is doc["admission_confirmed"] is False
        rows = m["foi_italia_op_table53"]["rows"]
        if status.startswith("SOSPESO"):
            assert name == "Amazona farinosa festiva" and all(name != r[0] for r in rows)
            statuses["fuori elenco"] += 1
            continue
        names = [taxon] if name == taxon else [r[0] for r in rows]
        assert name in names and all(r[4] == int(years) for r in rows)
        mismatch = sheet != column
        assert mismatch == (taxon == "Deroptyus accipitrinus")
        assert doc["ctn"] == {
            "season": 2026, "source": "https://www.ctnop.it/categorie/", "sheet": sheet,
            "years": int(years), "cage": cage.replace(".", ""), "pair": ["C", int(page), team, single, label],
            "names": names, "check_sheet": mismatch,
        }
        cages = m["foi_italia_op_show66"]["cages"]
        diff = sum(r[2].replace(".", "") != doc["ctn"]["cage"] for r in cages)
        expected = ("SCELTA ESPLICITA G O H" if mismatch else "CONFRONTARE LE GABBIE" if diff
                    else "NOMENCLATURA CTN · pagina 12" if renamed else "SOLO SOTTOSPECIE" if name != taxon else "RISCONTRO")
        assert status == expected
        if tid not in observed:
            categories[team] += 1
            statuses["gabbie discordanti"] += diff
        statuses["nomi collegati"] += 1
        observed[tid].append(name)
assert set(observed) == set(pending)
for tid, doc in attached.items():
    assert sorted(observed[tid]) == sorted(doc["ctn"]["names"])
assert len(results) == 96 and len(attached) == 85
assert categories == {"J-319": 35, "J-411": 9, "J-413": 23, "J-415": 18}
assert statuses == {"senza nome esatto": 37, "fuori elenco": 1, "gabbie discordanti": 5, "nomi collegati": 95}
print("Nuove categorie", dict(categories), dict(statuses))
