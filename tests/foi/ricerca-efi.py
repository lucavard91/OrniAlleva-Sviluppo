"""Verifica riproducibile con pdftotext -layout. Parametri: cartella originale EFI e dati del catalogo."""
from pathlib import Path
import csv
import hashlib
import json
import re
import subprocess
import sys
import unicodedata

archive, export = map(Path, sys.argv[1:3])
prefix = Path("docs/foi/2026-12-29-block60")
def load(table):
    return json.loads((export / f"ob_{table}.json").read_text(encoding="utf-8"))

def norm(text):
    return " ".join(re.findall("[a-z0-9]+", unicodedata.normalize("NFKD", text).lower()))

def report(name, rows):
    path = prefix.with_name(prefix.name+"-"+name+".csv")
    with path.open("w", newline="", encoding="utf-8") as out:
        csv.writer(out, lineterminator="\n").writerows(rows)

taxa = {t["id"]: t for t in load("taxa") if t["group_code"] == "EFI" and t["active"]}
sources = {x["id"] for x in load("sources") if x["organization_id"]=="FOI"}
for v in load("standard_versions"):
    if (v["is_current"] and v["source_id"] in sources and
            (v["metadata"] or {}).get("foi_italia_review", {}).get("state") in
            ["FOI_SOURCE_REVIEW_REQUIRED", "FOI_VIGENTE_VERIFICATO"] and
            not (v["metadata"] or {}).get("foi_italia_pdf_block60")):
        taxa.pop(v["taxon_id"], None)
assert len(taxa) == 42
pdfs = sorted(archive.rglob("*.pdf"), key=lambda f:f.name)
assert len(pdfs) == 114
register = [["ID", "Fascicolo", "SHA-256", "Pagine", "Pagine con almeno 10 parole estratte"]]
pages = {}
for i, path in enumerate(pdfs,1):
    raw = subprocess.check_output(["pdftotext", "-layout", str(path), "-"]).decode()
    pp = raw.split("\f")[:-1]
    assert pp
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    register.append([i, path.name, digest, len(pp), sum(len(norm(p).split()) >= 10 for p in pp)])
    for number, page in enumerate(pp, 1):
        pages[f"{i}/{number}"] = " "+norm(page)+" "
    if path.name == "Diamante_Zebrato_scheda.pdf":
        assert digest == "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48"
        for no, words in enumerate([["aidemosyne modesta","agata","10 11","bavetta","carnicino","rosato"],
                                    ["50 60","difetti","condizioni generali","anno 2008","piumaggio","portamento"]],1):
            assert all(" "+w+" " in pages[f"{i}/{no}"] for w in words)
        modesto = i

hits = [["ID taxon", "Nome", "Binomio", "Altre denominazioni cercate", "Riscontri testuali (file/pagina)", "Esito nel corpus"]]
for t in sorted(taxa.values(),key=lambda x:x["scientific_name"]):
    names = [t["scientific_name"],t["common_name"],*t["aliases"]]
    if t["scientific_name"] == "Aidemosyne modesta":
        names.append("Emblema modesta")
    if t["scientific_name"] == "Spinus notatus":
        names.append("Lucherino pettonero")
    terms = [" "+norm(n)+" " for n in names]
    matches = [k for k,page in pages.items() if any(q in page for q in terms)]
    found = t["scientific_name"]=="Aidemosyne modesta"
    if found:
        assert f"{modesto}/1" in matches
    hits.append([t["id"],t["common_name"],t["scientific_name"]," | ".join(names[2:])," ".join(matches),
                 "Fascicolo CTN IEI 2008, edizione da confermare" if found else "Testo individuale da cercare"])
report("fascicoli", register)
report("specie", hits)
print(f"{len(taxa)} taxa, {len(pdfs)} PDF, {len(pages)} pagine, {sum(x[-1] for x in register[1:])} con almeno 10 parole estratte")
for row in hits[1:]:
    if row[-2]:
        print(row[1],row[-2])
