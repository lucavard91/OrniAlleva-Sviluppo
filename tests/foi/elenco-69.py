"""Eseguire dalla radice con la cartella degli originali FOI e quella dell'esportazione anonima."""
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import sys

import fitz


def encoded(record):
    return json.dumps(record, ensure_ascii=False, separators=(",", ":"))


originals, export = map(Path, sys.argv[1:])
source_id = "src:foi:op:elenco-2026-06-26"
source, = [s for s in json.loads((export / "ob_sources.json").read_text()) if s["id"] == source_id]
source_data = source["metadata"]["foi_italia_op_index69"]
assert source_data["id"] == source_id and source["organization_id"] == source_data["issuer"] == "FOI"
assert source["status"] == "VERIFIED" and source_data["valid_from"] == "2026-07-15"
assert all(source_data[k] is False for k in ("standard_confirmed", "admission_confirmed", "scoring"))
assert source_data["document"] == "Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf"
pdf = originals / source_data["document"]
assert sha256(pdf.read_bytes()).hexdigest() == source_data["sha256"] == "33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae"
printed = set()
with fitz.open(pdf) as document:
    assert "15/07/2026" in document[0].get_text() and "26/06/2026" in document[0].get_text()
    for page in document:
        words = page.get_text("words")
        for x, y, _, _, marker, *_ in words:
            if not (50 < x < 72 and re.match(r"^(J|I1|I2)-\d+", marker)):
                continue
            line = sorted((w for w in words if abs(w[1] - y) < 4), key=lambda w: w[0])

            def cell(start, end):
                return " ".join(w[4] for w in line if start <= w[0] < end)

            # I nomi aggiornati distinguono due righe di Forpus con la stessa grafia iniziale.
            key = (cell(233, 451), cell(451, 557), page.number + 1, cell(557, 702),
                   cell(765, 795), int(cell(192, 233)), cell(747, 765))
            assert key not in printed
            printed.add(key)

assert len(printed) == 776
by_taxon = {}
for template in json.loads((export / "ob_judging_sheet_templates.json").read_text()):
    metadata = template["metadata"] or {}
    names = metadata.get("foi_italia_op_lookup59")
    alias = metadata.get("foi_italia_op_alias68")
    taxon = template["taxon_id"]
    rows = []
    if names:
        base = metadata["foi_italia_op_table53"]
        cages = metadata["foi_italia_op_show66"]
        assert names["taxon_id"] == cages["taxon_id"] == base["taxon_id"] == taxon
        assert base["sha256"] == names["sha256"] == cages["sha256"] == source_data["sha256"]
        assert len(names["rows"]) == len(base["rows"]) == len(cages["cages"])
        ctn = (metadata.get("foi_italia_op_show67") or cages).get("ctn")
        for name, measure, cage in zip(names["rows"], base["rows"], cages["cages"]):
            assert name[:3] == measure[:3] and cage[:2] == [name[0], name[2]]
            warning = ctn["cage"] if ctn and ctn["cage"] != cage[2].replace(".", "") else ""
            rows.append(name + measure[3:] + [cage[2], taxon, warning])
    elif alias and alias["forms"]:
        assert alias["scientific"] == "Aratinga auricapillus" and alias["page"] == 4
        for form, italian, size, years, cage in alias["forms"]:
            rows.append([form, "", 4, italian, size, years, cage, taxon, ""])
    if rows:
        assert template["is_current"] and template["official_sheet"] and template["organization_id"] == "FOI"
        assert by_taxon.setdefault(taxon, rows) == rows

catalog = [row for sublist in by_taxon.values() for row in sublist]
assert len(by_taxon) == 381 and len(catalog) == 764
assert len(source_data["rows"]) == 12
catalog.extend(row + ["", ""] for row in source_data["rows"])
assert len(catalog) == 776 and {tuple(row[:7]) for row in catalog} == printed
assert len({row[0].split()[0].lower() for row in catalog}) == 82
assert sum(bool(row[8]) for row in catalog) == 9 and sum(not row[3] for row in catalog) == 7
digest = sha256(encoded(sorted(catalog, key=encoded)).encode()).hexdigest()
assert digest == source_data["catalog_sha256"] and digest in Path("index.html").read_text()
with Path("docs/foi/2026-12-30-block69-elenco.csv").open(encoding="utf-8", newline="") as f:
    rows = list(csv.reader(f))[1:]
expected = [list(map(str, r)) + ["Collegata" if r[7] else "Solo elenco"] for r in catalog]
assert sorted(expected) == sorted(rows)
print("Voci CTN", len(catalog), "specie collegate", len(by_taxon), "solo elenco", len(source_data["rows"]))
