"""Confronto 59. Passare PDF originale 2027 e cartella dell'esportazione anonima."""
import csv
import hashlib
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path
import fitz

pdf, export = map(Path, sys.argv[1:])
digest = '33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae'
assert hashlib.sha256(pdf.read_bytes()).hexdigest() == digest
printed = Counter()
with fitz.open(pdf) as doc:
    for number, page in enumerate(doc, 1):
        words = page.get_text('words')
        for x, y, _, _, word, *_ in words:
            if not (50 < x < 72 and re.match(r'^(?:J|I1|I2)-\d+', word)):
                continue
            row = sorted((w for w in words if abs(w[1]-y)<4), key=lambda w:w[0])
            def part(a, b):
                return ' '.join(w[4] for w in row if a <= w[0] < b)
            printed[number, part(233,451), part(451,557), part(557,702), part(765,795), part(192,233)] += 1
assert sum(printed.values()) == 776
templates = json.loads((export/'ob_judging_sheet_templates.json').read_text())
saved = {}
copies = 0
for sheet in templates:
    meta = sheet['metadata'] or {}
    d = meta.get('foi_italia_op_lookup59')
    if not d:
        continue
    base = meta['foi_italia_op_table53']
    assert d['sha256'] == base['sha256'] == digest
    assert sheet['taxon_id'] == d['taxon_id'] == base['taxon_id']
    assert d['scientific'] == base['scientific']
    assert sheet['is_current'] and sheet['official_sheet'] and sheet['organization_id']=='FOI'
    assert d['standard_confirmed'] is False
    assert [r[:3] for r in d['rows']] == [r[:3] for r in base['rows']]
    assert saved.setdefault(d['taxon_id'],(d,base)) == (d,base)
    copies += 1
assert len(saved)==380 and copies==385
entries = []
matches = defaultdict(set)
for tid, (d, base) in saved.items():
    for (name, new, page, label), (_, _, _, size, years) in zip(d['rows'],base['rows']):
        key = (page, name, new, label, size, str(years))
        assert printed[key] == 1, key
        printed[key] -= 1
        if label:
            matches[label].add(tid)
        entries.append([tid,d['scientific'],str(page),name,new,label])
assert len(entries)==762 and sum(printed.values())==14
assert len(matches)==749 and sum(len(s)>1 for s in matches.values())==2
for e in entries:
    e.append('VUOTO' if not e[-1] else 'PIÙ SPECIE' if len(matches[e[-1]])>1 else 'UNA SPECIE')
with open('docs/foi/2026-12-29-block59-nomi.csv', encoding='utf-8') as file:
    assert sorted(list(csv.reader(file))[1:])==sorted(entries)
print('762 righe, 755 nomi italiani, 749 distinti, 2 omonimie tra specie, 385 griglie')
