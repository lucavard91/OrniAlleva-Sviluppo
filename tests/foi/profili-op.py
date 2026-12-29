"""Eseguire python3 tests/foi/profili-op.py cartella_pdf_foi cartella_export. Richiede pdftotext."""
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

folder, export = map(Path, sys.argv[1:])
index = Path(__file__).resolve().parents[2] / 'docs/foi/2026-12-29-block55-profili.csv'
matrix = {(r['Specie'], r['Voce di concorso 2026']): r for r in csv.DictReader(index.open(encoding='utf-8'))}
rows = json.loads((export / 'ob_standard_versions.json').read_text(encoding='utf-8'))
docs = [v['metadata']['foi_italia_op_descriptions55'] for v in rows
        if (v.get('metadata') or {}).get('foi_italia_op_descriptions55')]
needed = {d['sha256'] for d in docs}
pages = {}
for path in folder.rglob('*.pdf'):
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    if digest in needed:
        raw = subprocess.check_output(['pdftotext', '-layout', str(path), '-']).decode()
        pages[digest] = raw.split('\f')
        if pages.keys() == needed:
            break

def check(cond, ref):
    if not cond:
        raise ValueError(ref)

def flat(t):
    return ' '.join(t.split())

def name_key(t):
    return flat(t.upper().replace('.', '').replace('*', '').replace('-', ' '))

def title_name(t, species):
    genus, sp = species.upper().split()
    prefix = r'^' + genus[0] + r'\.?\s*' + (r'R\.' if sp == 'ROSEICOLLIS' else sp) + r'\s+'
    k = name_key(re.sub(prefix, '', t))
    k = re.sub(r'^(.*) EUWING$', r'EUWING \1', k)
    return {'OPALINO INO AVORIO': 'AVORIO OPALINO INO', 'AVORIO BLU FACCIA BIANCA': 'AVORIO BLU FB',
            'VERDE MISTY (DOPPIO FATTORE)': 'MISTY VERDE DF'}.get(k, k)

check(len(docs) == 8 and len(pages) == 7 and pages.keys() == needed, 'Fascicoli mancanti o differenti')
stats = Counter()
for d in docs:
    pdf = pages[d['sha256']]
    species = d['scientific']
    row = next(v for v in rows if v['id'] == d['version_id'])
    mapping = row['metadata']['foi_italia_op_block50']
    expected = {r['name'] for r in mapping['entries'] if r['state'] == 'VOCE' and not r.get('variant_id')}
    names = [p['name'] for p in d['profiles']] + d['pending']
    check(expected == set(names) and len(names) == len(expected), species)
    check(d['sha256'] == mapping['sha256'] and row['taxon_id'] == d['taxon_id'] and
          d['full_validation'] is False and d['issuer'] == 'FOI', species)
    for n in d['pending']:
        check(matrix.pop((species, n))['Caratteri'] == '0', n)
        stats['sospesi'] += 1
    for p in d['profiles']:
        ref = (species, p['name'])
        m = matrix.pop(ref)
        start, end = p['page'], p['end']
        check((m['Fascicolo'], m['Edizione interna'], m['Intestazione']) ==
              (d['document'], d['edition'], p['title']), ref)
        check((int(m['Pagina iniziale']), int(m['Pagina finale'])) == (start, end), ref)
        check(start > 1 and start <= end <= start + 1 and end <= len(pdf), ref)
        check(title_name(p['title'], species) == name_key(p['name']), ref)
        page = pdf[start - 1]
        lines = [flat(re.sub(r'\s{3,}\d+\s*$', '', s)) for s in page.splitlines()]
        check(lines.count(p['title']) == 1, ref)
        check(d['edition'] in flat(page), ref)
        span = '\n'.join(lines[lines.index(p['title'])+1:] + pdf[start:end])
        span = re.split(r'(?m)^\s*(?:[AF]\.\s*|A\s+)(?:R\.|[A-Z]{5,})\s+', span)[0]
        block = flat(re.sub(r'\b\d{1,2}\b(?!%)', '', span)).replace('- ', '-')
        parts = dict(p['items'])
        check(len(parts) == len(p['items']) == int(m['Caratteri']) and len(parts) >= 4, ref)
        check(not re.search(r'\b(punti|squalifica|esclusione)\b', str(parts), re.I), ref)
        if 'Pezzature' in parts:
            check('pezzature di colore ' + parts['Pezzature'] in block and '50%' in block
                  and 'simmetrie' in block and 'stacco netto' in block, ref)
            stats['pezzati'] += 1
        elif any('Femmina' in x for x in parts):
            check('MASCHIO' in block and 'FEMMINA' in block and any('Maschio' in x for x in parts), ref)
            stats['dimorfismo'] += 1
        elif 'Codrione' in parts:
            check(parts['Codrione'] in block and 'Becco' in block and 'Zampe' in block and 'Remiganti' in block, ref)
        else:
            check(ref == ('Agapornis roseicollis', 'Albino') and 'pupilla carminio' in block, ref)
        check(p.get('fault', '') == m['Difetto segnalato'], ref)
        if p.get('fault'):
            check('penalizzat' in block, ref)
            stats['difetti'] += 1
        stats['profili'] += 1
        stats['caratteri'] += len(parts)
check(not matrix and stats == Counter(profili=244, caratteri=1364, difetti=93, pezzati=46,
                                     dimorfismo=11, sospesi=9), stats)
print('Fascicoli verificati', len(pages), 'specie', len(docs), dict(stats))

