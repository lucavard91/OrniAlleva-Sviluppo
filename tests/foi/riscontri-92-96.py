"""Verifica il registro dei blocchi 92–96 con un export anonimo. Con gli originali controlla anche le impronte."""
import argparse
import csv
import hashlib
import json
import zipfile
from collections import Counter
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("export", type=Path)
parser.add_argument("originali", nargs="*", type=Path, help="Fascicoli FOI in formato PDF o ZIP")
args = parser.parse_args()
root = Path(__file__).resolve().parents[2]


def records(name):
    with (root / "docs" / "foi" / f"2027-01-02-block{name}.csv").open(encoding="utf-8", newline="") as src:
        return list(csv.DictReader(src))


def by_id(table):
    rows = json.loads((args.export / f"ob_{table}.json").read_text(encoding="utf-8"))
    return {row["id"]: row for row in rows}


def fingerprint(stream):
    digest = hashlib.sha256()
    for chunk in iter(lambda: stream.read(1024 * 1024), b""):
        digest.update(chunk)
    return digest.hexdigest()


# Solo lettura. Non si estraggono file dall'archivio.
files = set()
for path in args.originali:
    if path.suffix.lower() == ".pdf":
        with path.open("rb") as src:
            files.add((path.name, fingerprint(src)))
    else:
        with zipfile.ZipFile(path) as archive:
            for info in archive.infolist():
                if info.filename.lower().endswith(".pdf"):
                    with archive.open(info) as src:
                        files.add((Path(info.filename).name, fingerprint(src)))

sources = by_id("sources")
taxa = by_id("taxa")
versions = {
    key: v for key, v in by_id("standard_versions").items()
    if v["is_current"] and v["status"] != "SUPERSEDED"
    and sources.get(v["source_id"], {}).get("organization_id") == "FOI"
    and (v.get("metadata") or {}).get("foi_italia_review", {}).get("state")
    in ("FOI_SOURCE_REVIEW_REQUIRED", "FOI_VIGENTE_VERIFICATO")
}
text = (root / "index.html").read_text(encoding="utf-8")
pages, _ = json.JSONDecoder().raw_decode(text.split("const obFOIPages92=", 1)[1])
previous, _ = json.JSONDecoder().raw_decode(text.split("const obFOIPages87=", 1)[1])
sheets = [t for t in by_id("judging_sheet_templates").values() if t["is_current"] and t["official_sheet"]]
sizes, profiles = records("92-misure"), records("93-95-profili")
index = {row["ID versione"]: row for row in sizes}
assert len(sizes) == len(index) == len(pages) == 86
assert index.keys() == pages.keys() <= versions.keys()
assert len({d["id"] for d in pages.values()}) == 86
assert len({d["sha"] for d in pages.values()}) == 22
assert sum("°" in d["pose"] for d in pages.values()) == 82
assert len({r["ID versione"] for r in profiles}) == 9
assert Counter(r["Blocco"] for r in profiles) == {"93": 19, "94": 39, "95": 29}
assert sum(len(d["forms"]) for d in pages.values()) == len(profiles) == 87
assert sum(len(f[3]) for d in pages.values() for f in d["forms"]) == 70
assert not any(k in previous and d["forms"] for k, d in pages.items())
assert Counter(r["Esito"] for r in sizes) == {
    "Concorde": 63, "Divergente": 20, "Denominazione da verificare": 2, "Senza misura autonoma": 1
}
expected = {("Gabbie_OndulatiPsittacidi.pdf", "f01bf5d1c3737a403b8fdbddbbf45afa1be6836c84ef3a009e6599fc8d244b15")}
for key, d in pages.items():
    r, v, t = index[key], versions[key], taxa[d["id"]]
    pdf = next(v["metadata"][name] for name in ("foi_italia_pdf_block34", "foi_italia_pdf_block35")
               if name in v["metadata"])
    assert v["taxon_id"] == d["id"] and t["active"]
    assert t["scientific_name"] == d["name"] == r["Nome scientifico"]
    assert t["common_name"] == r["Voce in app"]
    assert v["status"] == d["versionState"] and v["source_id"] == d["ref"]
    assert sources[d["ref"]]["status"] == d["sourceState"]
    assert pdf["sha256"] == r["SHA256 PDF"] == d["sha"]
    assert pdf["document"] == r["PDF FOI"] == d["file"]
    assert pdf["pages"] == r["Pagine PDF"] == d["page"]
    assert pdf["edition"] == r["Edizione nel PDF"] == d["edition"]
    expected.add((d["file"], d["sha"]))
    assert r["Fascicolo cm"] == (d["length"] or "") and r["Portamento e ambito"] == d["pose"]
    row = d["row"]
    assert r["Elenco CTN cm"] == (row[3] if row else "")
    assert r["Denominazione CTN"] == (row[0] if row else "")
    assert r["Pagina elenco"] == (str(row[2]) if row else "")
    if not row:
        assert r["Esito"] == "Denominazione da verificare"
    elif not d["length"]:
        assert r["Esito"] == "Senza misura autonoma"
    else:
        assert r["Esito"] == ("Concorde" if row[3] == d["length"] else "Divergente")
    group = [s for s in sheets if s["taxon_id"] == d["id"]]
    assert group
    for sheet in group:
        m = sheet["metadata"]["foi_italia_op_table53"]
        assert m["issuer"] == "FOI" and m["standard_confirmed"] is False
        assert m["taxon_id"] == d["id"] and m["scientific"] == d["name"]
        assert m["edition"] == "2026-06-26" and m["valid_from"] == "2026-07-15"
        assert m["sha256"] == "33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae"
        if row:
            assert m["scope"] != "VERIFICA" and m["rows"].count(row) == 1
        else:
            assert m["scope"] == "VERIFICA" and m["rows"] == []
    descriptions = [x for x in profiles if x["ID versione"] == key]
    assert len(descriptions) == len(d["forms"])
    for x, (label, page, body, aliases, scope) in zip(descriptions, d["forms"]):
        for field in ("Voce in app", "Nome scientifico", "PDF FOI", "Edizione nel PDF"):
            assert x[field].split() == r[field].split()
        assert x["Profilo"] == label and int(x["Pagina PDF"]) == page
        assert x["Sintesi in app"] == body and x["Sottospecie indicata"] == scope
        assert x["Nomi alternativi"] == " | ".join(aliases) and x["Intestazione"]
print("86 confronti · 87 nuovi profili · 70 nomi alternativi · 9 specie")
if args.originali:
    assert expected <= files, sorted(expected - files)
    print(f"{len(expected)} PDF con nome e impronta confermati, compresa la tavola delle gabbie")
