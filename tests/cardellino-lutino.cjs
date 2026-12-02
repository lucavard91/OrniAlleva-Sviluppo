const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const path = require('node:path');
const html = fs.readFileSync(path.join(__dirname, '../index.html'), 'utf8');
const context = vm.createContext({});
const start = html.indexOf('const V21_GENETIC_RULES =');
vm.runInContext(html.slice(start, html.indexOf('\n];', start) + 3) + ';this.rules=V21_GENETIC_RULES;', context);
vm.runInContext(html.slice(html.indexOf('function v21CardellinoAlleles'), html.indexOf('function v21FillSelect')), context);
for (const mutation of ['Agata','Mascherato','Lutino']) {
  const rule = context.rules.find(r => r.species === 'Cardellino' && r.mutation === mutation);
  assert(rule.requiresExplicitGenotypes);
  assert.equal(rule.inheritance, 'ZAL');
}
const alleles = ['Ancestrale','Agata','Mascherato','Lutino'];
let crosses = 0;
for (const male of context.v21Options('ZAL','M').slice(1)) {
  for (const maternal of alleles) {
    const expected = new Map();
    for (const paternal of male.v.split('/')) {
      const pair = [paternal,maternal].sort((a,b) => alleles.indexOf(a)-alleles.indexOf(b));
      for (const genotype of [paternal+'/W',pair.join('/')]) {
        expected.set(genotype,(expected.get(genotype)||0)+0.25);
      }
    }
    const rows = context.v21CardellinoAlleles(male.v,maternal+'/W');
    assert.equal(rows.length,expected.size);
    for (const row of rows) {
      assert.equal(row.p,expected.get(row.genotype));
      assert.equal(row.sex,row.genotype.endsWith('/W')?'Femmina':'Maschio');
      if(row.sex==='Femmina')assert.equal(row.carrier,'No');
    }
    crosses++;
  }
}
for (const [m,f] of [['?','Lutino/W'],['Lutino/Lutino','?'],['ZZ','ZW'],['Lutino/Lutino','Lutino/Lutino']]) {
  assert.equal(context.v21CardellinoAlleles(m,f),null);
}
console.log(JSON.stringify({crosses,blocked:4}));
