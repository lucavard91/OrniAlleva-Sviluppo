"""Dalla radice usare python3 tests/foi/ambito-op.py cartella_fascicoli cartella_prospetti cartella_export."""
import csv
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
from collections import defaultdict, Counter

archive, books, export = map(Path, sys.argv[1:])
folder = Path("docs/foi")


def read(name):
    with (folder / ("2026-12-29-block58-" + name + ".csv")).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def require(ok, label):
    if not ok:
        raise ValueError(label)


def extract(path):
    return subprocess.check_output(["pdftotext", "-layout", str(path), "-"]).decode().split("\f")[:-1]


files = {hashlib.sha256(p.read_bytes()).hexdigest(): p for p in archive.rglob("*.pdf")}
pages = {}
by_name = {}
words, names = defaultdict(set), defaultdict(set)
for r in read("fascicoli"):
    num = r["N."]
    digest = r["SHA-256"]
    by_name[r["File FOI"]] = (num, digest)
    txt = extract(files[digest])
    require(len(txt) == int(r["Pagine"]), num)
    for p, page in enumerate(txt, 1):
        key = num + "/" + str(p)
        pages[key] = " ".join(page.lower().split())
        tokens = re.findall(r"\b[a-z]+\b", pages[key])
        for word in set(tokens):
            words[word].add(key)
        for x, y in zip(tokens, tokens[1:]):
            names[x + " " + y].add(key)
require((len(by_name), len(pages)) == (23, 343), "Corpus incompleto")

with (folder / "2026-12-29-originali-concorsi.csv").open(encoding="utf-8") as f:
    digests = {r["Originale FOI"]: r["SHA-256"] for r in csv.DictReader(f)}
for name, digest in digests.items():
    if name.startswith(("CATEGORIE-CAM", "CATEGORIE-OND", "CATEGORIE-ORN")):
        require(hashlib.sha256((books / name).read_bytes()).hexdigest() == digest, name)
elenco = books / "Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf"
require(hashlib.sha256(elenco.read_bytes()).hexdigest() == "33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae", "Edizione CTN")
italian = [[" ".join(line.split()) for line in page.splitlines()] for page in extract(elenco)]
categories = defaultdict(list)
for r in read("prospetti"):
    categories[r["Gruppo"]].append([r["Prospetto"], int(r["Pagina"]), r["Stamm"], r["Singolo"], r["Ambito"]])

table = json.loads((export / "ob_judging_sheet_templates.json").read_text(encoding="utf-8"))
sheets = {x["id"]: x for x in table if (x.get("metadata") or {}).get("foi_italia_op_scope58")}
tested, forms, links = set(), set(), 0
totals = Counter()
for row in read("psittaciformi"):
    sid, t, name = row["ID scheda"], row["ID taxon"], row["Nome in app"]
    sheet = sheets[sid]
    d = sheet["metadata"]["foi_italia_op_scope58"]
    listed = sheet["metadata"]["foi_italia_op_table53"]["rows"]
    require(t not in tested and sheet["taxon_id"] == d["taxon_id"] == t and d["scientific"] == name, name)
    tested.add(t)
    require(d["standard_confirmed"] is False and d["category_confirmed"] is False, name)
    require(d["state"] == row["Esito documentale"] and d.get("note", "") == row["Precisazione"], name)
    totals[d["state"]] += 1
    expected = {name}
    for record in listed:
        for col in record[:2]:
            pieces = col.split()
            if len(pieces) >= 2 and "." not in pieces[1]:
                expected.add(" ".join(pieces[:2]))
    require(expected == set(row["Binomi verificati"].split(" | ")), name)
    forms.update(expected)
    exact = set().union(*(names[x.lower()] for x in expected))
    stems = set().union(*(words[x.lower().split()[1]] for x in expected))
    require(exact == set(filter(None, row["Binomio nel corpus (file/pagina)"].split(" | "))), name)
    require(stems - exact == set(filter(None, row["Solo epiteto (file/pagina)"].split(" | "))), name)
    require(bool(exact) == (d["state"] in ("OMISSIONE_EDIZIONE", "GRAFIA_DA_VERIFICARE")), name)
    if d.get("document"):
        num, digest = by_name[d["document"]]
        page = pages[num + "/" + str(d["page"])]
        require(digest == d["sha256"] and d["edition"].split()[0] in page and str(d["page"]) == row["Pagina di confronto"], name)
        if d["state"] == "OMISSIONE_EDIZIONE":
            pos = page.index(name.lower() + " ")
            require("non è possibile presentare lo standard" in page[pos:pos+250], name)
        else:
            tokens = {"Psittacula eques": ["p. echo tipo selvatico"],
                      "Forpus spengeli": ["xanthopterygius spengeli", "non è possibile presentare lo standard"],
                      "Cyanoramphus cookii": ["novaezelandiae cooki", "remiganti primarie", "rosso scuro"],
                      "Cyanoramphus saissetti": ["novaezelandiae saisseti", "petto, ventre più giallastre"],
                      "Pyrrhura snethlageae": ["snethlegeae e lucida", "non è possibile presentare lo standard"]}
            require(all(term in page for term in tokens[name]), name)
    group = d["group"]
    require(d["refs"] == categories[group] and group == row["Gruppo da consultare"], name)
    if group == "LORI":
        label = row["Nome italiano di riscontro"]
        require(label.split()[0] in ("Lori", "Lorichetto", "Loricolo", "Tricoglosso"), label)
        require(any(" " + full + " " in line and " " + label + " " in line
                    for full, _, p, _, _ in listed for line in italian[p-1]), name)
    elif group != "APERTO":
        require(name.split()[0].upper() in group.split("_"), name)
    links += len(d["refs"])

require((len(sheets), len(tested), len(forms), links, totals["OMISSIONE_EDIZIONE"]) == (297, 297, 330, 350, 12), totals)
print("23 fascicoli, 343 pagine, 330 binomi, 297 modelli, 350 rinvii", dict(totals))

