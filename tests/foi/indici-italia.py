"""Confronto riproducibile fra catalogo, quattro elenchi e fascicoli OP. Solo lettura dei dati."""
import csv
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
from collections import Counter, defaultdict

data, archive, lists = map(Path, sys.argv[1:4])
docs = Path("docs/foi")


def check(ok, where):
    if not ok:
        raise ValueError(where)


def table(name):
    return json.loads((data / ("ob_" + name + ".json")).read_text(encoding="utf-8"))


def rows(pattern):
    with next(docs.glob(pattern)).open(encoding="utf-8") as f:
        return list(csv.DictReader(f))


def norm(text):
    return " ".join(text.lower().replace("’", "'").split())


# Le sezioni F ed E contengono anche gruppi. Un esempio tra parentesi
# è confrontato per intero. I nomi di gruppi non vengono estesi alle specie.
index = json.loads(lists.read_text(encoding="utf-8"))
check({k: len(v) for k, v in index.items()} == {"OP": 89, "F": 25, "E": 37, "T": 11},
      "Indice aggiornato, riesaminare i nomi")
# L'impronta riguarda le voci ordinate, senza le note successive al trattino.
expected = {
    "F": "60bf6e595b8d8a3d660bc195b8c8844bd82e3c7cfc350e60a1e8dde893715ced",
    "E": "c514f73958f550e08f816f3b624ef054363d9b9fede54f829a6688b4d3a9ac60",
    "T": "ba84b3fc6e8b111b26a5aad1e85ad6afe319e90ca56f6379757d91a9cdf0291c",
    "OP": "e068b3386572a5191ed8f0a05b2aa19d10db44a8903dbd4be478fca5bc20a67c",
}
for code, digest in expected.items():
    text = "\n".join(sorted(norm(s.split(" –")[0]) for s in index[code]))
    check(hashlib.sha256(text.encode()).hexdigest() == digest, "Riesaminare l’elenco " + code)
efi = defaultdict(set)
for section in ("E", "F", "T"):
    for line in index[section]:
        efi[norm(line)].add(section)
        if line.startswith("Genere "):
            for name in line.split("(", 1)[1].split(")")[0].split(","):
                efi[norm(name)].add(section)
op = [norm(s.split(" –")[0]) for s in index["OP"]]
binomials = {" ".join(s.split()[:2]) for s in op}
check((len(set(op)), len(binomials)) == (88, 64), "Indice OP")
taxa = {t["id"]: t for t in table("taxa") if t["active"]}
sources = {s["id"] for s in table("sources") if s["organization_id"] == "FOI"}
with_ref = {v["taxon_id"] for v in table("standard_versions")
            if v["is_current"] and v["status"] != "SUPERSEDED" and v["source_id"] in sources
            and (v.get("metadata") or {}).get("foi_italia_review", {}).get("state")
            in ("FOI_SOURCE_REVIEW_REQUIRED", "FOI_VIGENTE_VERIFICATO")}
pending = set(taxa) - with_ref
check((len(taxa), len(with_ref), len(pending)) == (458, 120, 338), "Versioni o taxa cambiati")
op58 = {r["ID taxon"]: r for r in rows("*block58-psittaciformi.csv")}
efi60 = {r["ID taxon"]: r for r in rows("*block60-specie.csv")}
check(set(op58) | (set(efi60) - with_ref) == pending, "Disallineamento con i blocchi 58 e 60")
sheets = defaultdict(list)
for s in table("judging_sheet_templates"):
    if (s["is_current"] and s["official_sheet"] and s["organization_id"] == "FOI"
            and s["status"] == "VERIFIED" and s["taxon_id"] in pending):
        sheets[s["taxon_id"]].append(s)
check(set(sheets) == pending, "Specie senza griglia")
# Controllare le due sottospecie separatamente, senza trattare un'altra
# sottospecie già in catalogo come un abbinamento valido.
catalogue = {norm(t["scientific_name"] or "") for t in taxa.values()}
catalogue.update(norm(t["scientific_name"] or "") for t in table("taxon_forms"))
pdfs = {p.name: p for p in archive.rglob("*.pdf")}
digests = {x["File FOI"]: x["SHA-256"] for x in rows("*block58-fascicoli.csv")}
unlinked = rows("*block53-da-verificare.csv")
special = [
    ("barnardius zonarius macgillivrayi", "Barnardius", "b. zonarius macgillivrayi", "5"),
    ("platycercus adscitus adscitus", "Platycercus", "platycercus a. adscitus", "14"),
]
for name, genus, heading, page in special:
    check(name in op and name not in catalogue, name)
    check(any(r["Pagina"] == page and norm(r["Genere"]) == genus.lower()
              and norm((r["Specie"] + " " + r["Sottospecie"]).replace("z.", "zonarius"))
              == name.split(" ", 1)[1] for r in unlinked), name)
    pdf = pdfs["CTN_OP_STANDARD_" + genus + "_2025.pdf"]
    check(hashlib.sha256(pdf.read_bytes()).hexdigest() == digests[pdf.name], pdf)
    txt = subprocess.check_output(["pdftotext", "-layout", "-f", "3", "-l", "3", str(pdf), "-"])
    check(heading + " tipo selvatico" in norm(txt.decode()), heading)

result, counts = [], Counter()
originals, distinct = set(), set()
for tid in sorted(pending, key=lambda x: (taxa[x]["group_code"], taxa[x]["common_name"])):
    tax = taxa[tid]
    sci = tax["scientific_name"]
    is_op = tid in op58
    group = "OP" if is_op else "EFI"
    check(len(sheets[tid]) == (1 if is_op else 2), sci)
    m = sheets[tid][0]["metadata"]
    key = "foi_italia_op_scope58" if is_op else "foi_italia_efi_scope60"
    d = m[key]
    check(all(s["metadata"][key] == d for s in sheets[tid]), sci)
    check(d["taxon_id"] == tid and d["scientific"] == sci and not d["standard_confirmed"], sci)
    mention = m.get("foi_italia_scope_block43", {})
    codes = d["refs"] if is_op else m.get("foi_italia_efi_group54", {}).get("refs", [])
    detail = "Nessun nome individuale riscontrato"
    if is_op:
        names = {norm(n) for n in re.split(r"\s*\|\s*", op58[tid]["Binomi verificati"])}
        check(norm(sci) in names and not names.intersection(binomials), sci)
        originals.update(op58[tid]["Binomi verificati"].split(" | "))
        distinct.update(names)
        if mention:
            check(d["state"] == "SOLO_ECHO" and norm(mention["label"]) in op, sci)
            detail = "Solo echo, nome e rango da verificare"
    else:
        forms = [tax["common_name"], *tax["aliases"], *efi60[tid]["Altre denominazioni cercate"].split("|")]
        hits = {sec for x in forms for sec in efi.get(norm(x), set())}
        check(hits == ({mention["section"]} if mention else set()), (sci, hits))
        if mention:
            check(mention["section"] in efi[norm(mention["label"])], sci)
            detail = "Nome presente"
    counts[group] += 1
    counts["indice_" + group] += bool(mention)
    counts["griglie"] += len(sheets[tid])
    counts["con_rinvii"] += bool(codes)
    counts["rinvii"] += len(codes)
    counts[d["state"]] += 1
    evidence = " · ".join([d["document"], "p. " + str(d["page"])]) if d.get("document") else ""
    kind = ("Gruppo OP" if codes else "Nessun rinvio OP") if is_op else m.get(
        "foi_italia_efi_group54", {}).get("scope", "Storico Organetto, blocco 49")
    result.append([group, tax["common_name"], sci, tid, detail, mention.get("section", ""),
                   mention.get("label", ""), d["state"], evidence, len(sheets[tid]), kind,
                   len(codes), " | ".join(f"{r[0]} p. {r[1]} · {r[2]} / {r[3]}" for r in codes)])
check(len(originals) == 330 and len(distinct) == 329, "Grafie OP")
check({s for s in originals if norm(s) == "micropsitta meeki"} == {"Micropsitta Meeki", "Micropsitta meeki"}, "Maiuscole")
check([counts[k] for k in ("OP", "EFI", "indice_EFI", "indice_OP", "griglie", "con_rinvii", "rinvii")]
      == [297, 41, 22, 1, 379, 178, 451], counts)
with (docs / "2026-12-30-block62-ricerca.csv").open("w", newline="", encoding="utf-8") as f:
    out = csv.writer(f, lineterminator="\n")
    out.writerow(["Sezione", "Nome in app", "Nome scientifico", "ID taxon", "Riscontro negli elenchi",
                  "Indice", "Nome richiamato", "Esito nei fascicoli esaminati", "Pagina di riscontro",
                  "Griglie", "Ambito dei rinvii", "Rinvii", "Prospetti 2026 · stamm / singolo"])
    out.writerows(result)
print(dict(counts))
