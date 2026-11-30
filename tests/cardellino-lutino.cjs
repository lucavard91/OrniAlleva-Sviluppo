const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync(require('node:path').join(__dirname,'../index.html'),'utf8');
const c={v22Norm:x=>String(x||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase(),v235SelectedSubject:()=>null};vm.createContext(c);
let start=html.indexOf('const V21_GENETIC_RULES = ');vm.runInContext(html.slice(start,html.indexOf('\n];',start)+3)+';this.rule=V21_GENETIC_RULES.find(r=>r.species==="Cardellino"&&r.mutation==="Lutino");',c);
vm.runInContext(html.slice(html.indexOf('function v21GametesAutosomal'),html.indexOf('function v21RenderCalc')),c);
start=html.indexOf('function v235Precheck');vm.runInContext(html.slice(start,html.indexOf('\nfunction ',start+1)),c);
assert(c.rule.requiresExplicitGenotypes);assert.equal(c.rule.inheritance,'SLR');
const cases=[['ZZ','ZW',[0,0]],['ZZ','ZmW',[0,0]],['ZmZ','ZW',[.25,0]],['ZmZ','ZmW',[.25,.25]],['ZmZm','ZW',[.5,0]],['ZmZm','ZmW',[.5,.5]]];
for(const [m,f,[fm,mm]] of cases){const rows=c.v21SexLinked(m,f);assert.equal(rows.filter(r=>r.sex==='Femmina'&&r.phenotype==='Mutata').reduce((n,r)=>n+r.p,0),fm);assert.equal(rows.filter(r=>r.sex==='Maschio'&&r.phenotype==='Mutato').reduce((n,r)=>n+r.p,0),mm);assert(rows.filter(r=>r.sex==='Femmina').every(r=>r.carrier==='No'));}
c.v22SpeciesCompatible=()=>true;c.obSameCatalogSpecies=()=>true;
for(const trait of ['Agata','Mascherato','Satiné','Isabella']){c.v235SelectedSubject=sex=>sex==='M'?{sesso:'Maschio',specie:'Cardellino',mutazione:trait}:null;assert.equal(c.v235Precheck(c.rule).ok,false);}
c.v235SelectedSubject=()=>null;assert.equal(c.v235Precheck(c.rule).ok,true);
console.log('PASS: Cardellino Lutino, 6 crosses and 4 incompatible-parent checks; single trait only');
