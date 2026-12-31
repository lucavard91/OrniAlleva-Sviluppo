"""Eseguire dalla radice con python3 tests/foi/riscontri-83.py cartella_export."""
import csv
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path
from urllib.parse import urlparse

def rows(name):
    with Path('docs/foi/2026-12-31-block75-81-'+name+'.csv').open(encoding='utf-8') as f:
        return list(csv.reader(f))[1:]

def load(name):
    return json.loads((Path(sys.argv[1])/('ob_'+name+'.json')).read_text(encoding='utf-8'))

web, pdf, register = map(rows, ('fonti','fascicoli','specie'))
assert len(web)==len({x[2] for x in web})==83
assert all(int(x[0])==i and urlparse(x[2]).hostname=='www.foi.it' for i,x in enumerate(web))
assert len(pdf)==len({x[1] for x in pdf})==138
assert all(re.fullmatch('[0-9a-f]{64}',x[2]) for x in pdf)
assert Counter(x[0] for x in pdf)=={'efi':115,'op':23}
assert sum(int(x[3]) for x in pdf)==661
assert len(register)==len({x[4] for x in register})==338
species={x['id']:x for x in load('taxa') if x['active']}
scopes=defaultdict(list)
for t in load('judging_sheet_templates'):
    if not t['is_current']:
        continue
    m=t['metadata'] or {}
    d=m.get('foi_italia_efi_scope60') or m.get('foi_italia_op_scope58')
    if d:
        assert d['taxon_id']==t['taxon_id'] and d['issuer']=='FOI'
        assert d['standard_confirmed'] is False and d['category_confirmed'] is False
        scopes[t['taxon_id']].append((d['scientific'],d['state']))
assert set(scopes)=={x[4] for x in register}
for i,(block,group,name,scientific,key,n,state,page,terms,ids,refs) in enumerate(register):
    assert int(block)==75+i//50 and terms
    assert species[key]['scientific_name']==scientific and species[key]['common_name']==name
    assert int(n)==(2 if group=='EFI' else 1)
    assert scopes[key]==[(scientific,state)]*int(n)
    assert not ids or all(0<=int(k)<len(web) for k in ids.split(' | '))
assert sum(map(len, scopes.values()))==379
print(len(register),'specie · 379 griglie · 138 fascicoli · 83 pagine web')
print(Counter(x[6] for x in register))
