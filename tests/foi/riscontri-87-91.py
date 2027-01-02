"""Verifica il registro dei blocchi 87–91 con un export anonimo. Con gli originali controlla anche le impronte."""
import argparse
import csv
import hashlib
import json
import re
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
pages, _ = json.JSONDecoder().raw_decode(text.split("const obFOIPages87=", 1)[1])
items = records("87-91-documenti")
profiles = records("88-91-varieta")
register = {r["ID versione"]: r for r in items}
assert len(items) == len(register) == len(versions) == 202
assert register.keys() == versions.keys()
assert len({v["taxon_id"] for v in versions.values()}) == 120
assert len(pages) == 30 and pages.keys() <= register.keys()
assert sum(bool(d["year"]) for d in pages.values()) == 8
assert sum(len(d["info"]) for d in pages.values()) == 107
assert sum(bool(d["forms"]) for d in pages.values()) == 11
assert sum(len(d["forms"]) for d in pages.values()) == len(profiles) == 395
assert Counter(r["Blocco"] for r in profiles) == {"88":35, "89":297, "90":47, "91":16}
assert len({(r["ID versione"], r["Voce del fascicolo"]) for r in profiles}) == 395

matches = []
for key, v in versions.items():
    r, d, meta = register[key], pages.get(key, {}), v["metadata"]
    assert meta["foi_italia_review"]["state"] == r["Stato controllo FOI"] == "FOI_SOURCE_REVIEW_REQUIRED"
    assert r["Nome scientifico"] == (taxa[v["taxon_id"]]["scientific_name"] or "")
    assert len(d.get("forms", ())) == int(r["Profili aggiunti"])
    assert len(d.get("info", ())) == int(r["Paragrafi aggiunti"])
    pdf = next((val for field, val in meta.items() if field.startswith("foi_italia_pdf_block")), {})
    if not pdf.get("sha256"):
        assert not d and not r["SHA-256 del PDF"] and v["source_id"] in {
            "src:foi:archive:scheda_harzer.jpg", "src:foi:timbrado:club-published-standard"
        }
        continue
    pair = (pdf["document"], pdf["sha256"])
    assert pair == (r["File o fonte"], r["SHA-256 del PDF"])
    assert re.fullmatch(r"[a-f0-9]{64}", pair[1])
    if args.originali:
        assert pair in files, f"Originale diverso o assente per {key}: {pair[0]}"
    matches.append(pair)
    if d:
        assert (d["file"], d["sha"]) == pair
        assert d["name"] == r["Nome scientifico"] and d["id"] == v["taxon_id"]
        assert d["ref"] == v["source_id"] and d["edition"] == pdf["edition"]
        assert d["page"] == pdf["pages"] and pdf["full_validation"] is False
        assert d["versionState"] == v["status"] and d["sourceState"] == sources[v["source_id"]]["status"]
        if d["year"]:
            assert str(d["year"][0]) in r["Edizione o anno di redazione"]
            assert 0 < d["year"][1] <= int(r["Pagine del PDF"])
assert len(matches) == 198 and len(set(matches)) == 65

for row in profiles:
    key = row["ID versione"]
    d = pages[key]
    assert row["Nome scientifico"] == d["name"] and row["Fascicolo FOI"] == d["file"]
    assert row["Edizione o anno di redazione"] == register[key]["Edizione o anno di redazione"]
    pg = int(row["Pagina iniziale"])
    assert 0 < pg <= int(register[key]["Pagine del PDF"])
    labels = row["Altri termini di ricerca"]
    expected = [row["Voce del fascicolo"], pg, row["Sintesi OrniAlleva"],
                labels.split(" | ") if labels else [], "fulvo" if "bozza" in row["Avvertenza"] else ""]
    assert expected in d["forms"], (key, expected[0])

print("202 riferimenti · 107 paragrafi · 395 profili · 8 anni di redazione")
print("198 confronti su 65 PDF distinti" if args.originali else "Verifica interna. Originali non forniti.")
