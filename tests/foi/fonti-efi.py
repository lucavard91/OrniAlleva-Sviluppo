"""Eseguire python3 tests/foi/fonti-efi.py cartella_pdf_foi cartella_export con pdftotext disponibile."""
from collections import Counter
from pathlib import Path
import csv
import hashlib
import json
import re
import subprocess
import sys

folder, export = map(Path, sys.argv[1:])
path = Path(__file__).resolve().parents[2] / 'docs/foi/2026-12-29-block57-fonti.csv'
rows = list(csv.DictReader(path.open(encoding='utf-8')))
versions = {v['id']: v for v in json.loads((export / 'ob_standard_versions.json').read_text())}
criteria = {c['id']: c for c in json.loads((export / 'ob_standard_criteria.json').read_text())
            if (c.get('metadata') or {}).get('foi_italia_page57')}

def check(ok, context):
    if not ok:
        raise ValueError(context)

def norm(s):
    return re.sub(r'-\s+', '', ' '.join(s.lower().split()))

def page_range(expr):
    for part in expr.split(','):
        limits = part.split('–')
        yield from range(int(limits[0]), int(limits[-1]) + 1)

files = {}
needed = {r['Impronta SHA-256'] for r in rows}
for pdf in folder.rglob('*.pdf'):
    digest = hashlib.sha256(pdf.read_bytes()).hexdigest()
    if digest in needed:
        files[digest] = subprocess.check_output(['pdftotext', '-layout', str(pdf), '-']).decode().split('\f')
        if files.keys() == needed:
            break
check(len(files) == 12 and files.keys() == needed, 'Fascicoli originali mancanti o diversi')
check(len(criteria) == len(rows) == 108, 'Numero criteri')
items, scopes, proofs, taxa = {}, Counter(), set(), set()
for r in rows:
    cid = r['Criterio']
    c = criteria.pop(cid)
    d = c['metadata']['foi_italia_page57']
    version = versions[c['standard_version_id']]
    source = versions[d['source_version_id']]
    ref = source['metadata']['foi_italia_pdf_block34']
    check(c['criterion_name'] == r['Voce'] and d['criterion_id'] == cid, cid)
    check(version['id'] == d['version_id'] == r['Versione'] and version['title'] == r['Titolo'], cid)
    check(d['taxon_id'] == version['taxon_id'] == source['taxon_id'], cid)
    check(source['organization_id'] == version['organization_id'] == 'FOI' and d['full_validation'] is False, cid)
    check(ref['document'] == d['document'] == c['metadata']['source_document'] == r['Fascicolo'], cid)
    check(ref['edition'] == d['edition'] == r['Edizione interna'], cid)
    check(ref['sha256'] == d['sha256'] == r['Impronta SHA-256'], cid)
    check(d['pages'] == r['Pagine'] and d['scope'] == r['Ambito'], cid)
    check((source['id'] != version['id']) == (d['scope'] == 'COMMON'), cid)
    scopes[d['scope']] += 1
    proofs.add(version['id'])
    taxa.add(version['taxon_id'])
    pdf = files[ref['sha256']]
    span = norm(' '.join(pdf[n-1] for n in page_range(d['pages'])))
    for phrase in r['Riscontri nel PDF'].split('|'):
        check(phrase and phrase in span, (cid, phrase))
    code = r['Numero avviso 08/04/2026']
    if code:
        check(int(code) == d['publication_item'] and d['scope'] != 'COMMON', cid)
        check(items.setdefault(int(code), version['id']) == version['id'], cid)
    else:
        check('publication_item' not in d, cid)
    check((d.get('non_judgment') or d.get('admission') or d.get('qualification') or '') == r['Precisazione'], cid)
    if d.get('qualification'):
        other = files[version['metadata']['foi_italia_pdf_block34']['sha256']]
        check(d['exception_page'] == 10 and 'albino' in norm(other[9]) and
              'taglie leggermente inferiori' in norm(other[9]) and '26 e 30' in span, cid)
    if d.get('non_judgment'):
        check('irreversibile' in span and 'non giudizio' in span and d['scope'] == 'SPECIES', cid)
    if d.get('admission'):
        check('fenotipo mutato' in span and 'ibrido' in span and '26/04/2020' in span, cid)
check(not criteria and scopes == Counter(COMMON=56, VARIETY=32, SPECIES=20), scopes)
check(set(items) == set(range(1, 17)) and len(set(items.values())) == 16, items)
check(len(proofs) == 19 and len(taxa) == 4, proofs)
print('EFI', len(files), 'originali,', len(proofs), 'versioni,', len(rows), 'rinvii,', dict(scopes))

