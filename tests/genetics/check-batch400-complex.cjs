const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const html = fs.readFileSync(process.argv[2] || 'index.html', 'utf8');
const scripts = [...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)];
let parsed = 0;
for (const [, attrs, source] of scripts) {
  if (!source.trim() || /application\/ld\+json/.test(attrs)) continue;
  new vm.Script(source);
  parsed++;
}
const slice = (a, b) => {
  const start = html.indexOf(a);
  const end = html.indexOf(b, start);
  assert(start >= 0 && end > start, a);
  return html.slice(start, end);
};
const elements = {};
for (const suffix of ['Specie','Mutazione','Maschio','Femmina','Risultato','Calcola']) {
  elements['v21Gen' + suffix] = { value: '', innerHTML:'', textContent:'', setAttribute(){},scrollIntoView(){},focus(){},addEventListener(name, callback){this.click=callback;} };
}
const context = {
  document: {getElementById: id => elements[id]},
  window: {}, esc: value => value, v221gt: value => value, v1811Lingua:'it',
  console:{...console,error(...args){if(args[1]?.message!=='offline')console.error(...args);}}, permissions: [], databaseError: null,
  maleSubject: null, femaleSubject: null,
  v235SelectedSubject: sex => sex === 'M' ? context.maleSubject : context.femaleSubject,
  sb: {from: table => {assert.equal(table,'ob_global_genetic_safety_v1');return {select:()=>({eq:()=>({limit:async()=>({data:context.permissions,error:context.databaseError})})})};}}
};
vm.createContext(context);
const handlerStart=html.indexOf('document.getElementById("v21GenCalcola")?.addEventListener');
const handlerEnd=html.indexOf('\n  });',handlerStart)+6;
const core = [
slice('const V21_GENETIC_RULES = [','];')+'];',
slice('function v232InheritanceLabel','function v232StatusLabel'),
slice('function v21MutationMatches','let v21CatalogTaxa'),
slice('function v21Pct','function v21SearchChoices'),
slice('function obDomesticCanaryName','function obCatalogSelectionForSubject'),
slice('function v22Norm(','function v22SubjectLabel'),
slice('function v235Precheck','function v235ShowPrecheck'),
slice('function v22RowsFor','function v235SelectedSubject'),
html.slice(handlerStart,handlerEnd),
'globalThis.rules = V21_GENETIC_RULES;'
].join('\n');
vm.runInContext(core,context);
context.t=x=>x;context.v222OrnithoName=x=>x;
vm.runInContext(html.slice(html.indexOf('window.v21RenderCalc=function(rows,rule){'),html.indexOf('  function rebindOverrides()',html.indexOf('window.v21RenderCalc=function(rows,rule){'))),context);
context.v21RenderCalc=context.window.v21RenderCalc;
const records=[];
let negative=0;
async function run(rule,male,female,expected,species=rule.species,mutation=rule.mutation){
  for(const [suffix,value] of Object.entries({Specie:species,Mutazione:mutation,Maschio:male,Femmina:female}))elements['v21Gen'+suffix].value=value;
  const box=elements.v21GenRisultato;box.innerHTML='';box.textContent='';
  await elements.v21GenCalcola.click();
  if(expected===null){assert(box.textContent && !box.innerHTML,JSON.stringify({mutation,male,female,box}));negative++;return;}
  const actual=[...box.innerHTML.matchAll(/<tr><td>([^<]*)<\/td><td>([^<]*)<\/td><td>([^<]*)<\/td><td>([^<]*)<\/td><td><b>([^<]*)<\/b><\/td><\/tr>/g)].map(row=>row.slice(1).join('|')).sort();
  assert.deepEqual(actual,expected.slice().sort(),JSON.stringify({species,mutation,male,female,text:box.textContent}));
  const secondary=context.v22RowsFor(rule,male,female);assert(secondary);
  const secondaryTable=Array.from(secondary,r=>[r.sex,r.phenotype,r.genotype,r.carrier==='Sì'?'Portatore':r.carrier,context.v21Pct(r.p)].join('|')).sort();
  assert.deepEqual(secondaryTable,expected.slice().sort());
  records.push({species,mutation,male,female,expected:actual});
}
// Phenotypes transcribed from the source tables, not read from the app registry.
const fixtures=[
 ...['Agapornis fischeri','Agapornis nigrigenis'].flatMap(s=>['Blu 1','Blu 2'].map(n=>[s,n,['WT','blue1','blue2'],{'WT/WT':'Ancestrale','WT/blue1':'Ancestrale','WT/blue2':'Ancestrale','blue1/blue1':'Blu 1','blue1/blue2':'Parblue (Blue1Blue2)','blue2/blue2':'Blu 2'},['blue1/blue2']])),
 ...[['Faccia Dorata','goldenface'],['Faccia Gialla Tipo 1','blue2'],['Faccia Gialla Tipo 2','yellowface2']].map(([n,a])=>['Ondulato di colore',n,['blue1',a],{'blue1/blue1':'Faccia bianca (serie blu)',['blue1/'+a]:n+' SF',[a+'/'+a]:a==='blue2'?'Faccia bianca (Tipo 1 DF)':n+' DF'},[]]),
 ['Psittacula cyanocephala','Aqua',['WT','blue3'],{'WT/WT':'Ancestrale','WT/blue3':'Ancestrale','blue3/blue3':'Aqua'},[]]
];
async function negatives(rule,m,f){
 const species=rule.species,mutation=rule.mutation,perms=context.permissions;
 for(const [a,b] of [['?',f],[m,'?'],['invalid',f],[m,'invalid'],[m+';extra',f],['blue4/blue4',f]])await run(rule,a,b,null);
 context.permissions=[];await run(rule,m,f,null);context.permissions=perms;
 context.databaseError=new Error('offline');await run(rule,m,f,null);context.databaseError=null;
 context.maleSubject={specie:'Specie estranea',sesso:'Maschio'};await run(rule,m,f,null);context.maleSubject=null;
 context.femaleSubject={specie:species,sesso:'Maschio'};await run(rule,m,f,null);context.femaleSubject=null;
 for(const trait of rule.excludedParentTraits||[]){
  context.maleSubject={specie:species,sesso:'Maschio',mutazione:trait};await run(rule,m,f,null);context.maleSubject=null;
 }
 for(const sex of ['M','F'])assert.equal(context.v22KnownGenotype({specie:species,mutazione:mutation,portatore_di:mutation},rule,sex),'?');
}
(async()=>{
 const summary=[];
 for(const [species,mutation,alleles,table,blocked] of fixtures){
  const rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);
  assert.deepEqual(JSON.parse(JSON.stringify(rule.phenotypes)),table);
  const genotypes=Object.keys(table);context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
  const before=records.length,negBefore=negative;
  for(const male of genotypes)for(const female of genotypes){
   if(blocked.includes(male)||blocked.includes(female)){await run(rule,male,female,null);assert.equal(context.v21AutosomalAlleles(male,female,rule),null);continue;}
   const expected=new Map();
   for(const a of male.split('/'))for(const b of female.split('/')){
    const pair=[a,b].sort((a,b)=>alleles.indexOf(a)-alleles.indexOf(b)),g=pair.join('/');
    const carrier=pair[0]==='WT'&&pair[1]!=='WT'?pair[1]:'No';
    const key='Maschi e femmine|'+table[g]+'|'+g+'|'+carrier;expected.set(key,(expected.get(key)||0)+25);
   }
   await run(rule,male,female,[...expected].map(([k,p])=>k+'|'+p+'%'));
  }
  for(const sex of ['M','F'])assert.deepEqual(Array.from(context.v21Options('AAL',sex,rule),o=>o.v).sort(),['?',...genotypes.filter(g=>!blocked.includes(g))].sort());
  await negatives(rule,genotypes[0],genotypes[1]);
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 for(const species of ['Cardinalino del Venezuela','Lucherino europeo']){
  const mutation='Pastello Bruno',rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);
  assert.equal(context.v21FindRule(species,'Isabella'),rule);
  assert.notEqual(context.v21FindRule(species,'Bruno + Agata'),rule);
  const phenotype={BA:'Ancestrale',bA:'Bruno',Ba:'Pastello',ba:'Pastello Bruno'},hs=Object.keys(phenotype);
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
  const before=records.length,negBefore=negative;
  for(let i=0;i<4;i++)for(let j=i;j<4;j++)for(const female of hs){
   const a=hs[i],b=hs[j],male=a+'/'+b;
   if(a[0]!==b[0]&&a[1]!==b[1]){await run(rule,male,female+'/W',null);continue;}
   const expected=new Map();
   for(const paternal of [a,b]){
    const ph=(paternal[0]==='b'&&female[0]==='b'?'b':'B')+(paternal[1]==='a'&&female[1]==='a'?'a':'A');
    const carrier=[paternal[0]!==female[0]?'Bruno':'',paternal[1]!==female[1]?'Pastello':''].filter(Boolean).join(' + ')||'No';
    for(const key of ['Femmina|'+phenotype[paternal]+'|'+paternal+'/W|No','Maschio|'+phenotype[ph]+'|'+[paternal,female].sort().join('/')+'|'+carrier])expected.set(key,(expected.get(key)||0)+25);
   }
   await run(rule,male,female+'/W',[...expected].map(([k,p])=>k+'|'+p+'%'));
  }
  await negatives(rule,'ba/ba','ba/W');
  for(const [m,f] of [['ba/BA','BA/W'],['Ba/bA','BA/W'],['ba/ba','ba/ba']])await run(rule,m,f,null);
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 // Independent fixture: explicit gametes at the autosomal Blue locus and Z-Cinnamon.
 // Each mating is checked through the real Calcola handler and the secondary calculator.
 const species='Rosella cremisi',mutation='Cannella-Blu';
 const rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);
 const auto={AA:['A','A'],Aa:['A','a'],aa:['a','a']};
 const maleZ={ZZ:['Z','Z'],ZmZ:['Z','Zm'],ZmZm:['Zm','Zm']},femaleZ={ZW:['Z','W'],ZmW:['Zm','W']};
 context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
 const before=records.length,negBefore=negative;
 for(const a of Object.keys(auto))for(const z of Object.keys(maleZ))for(const b of Object.keys(auto))for(const w of Object.keys(femaleZ)){
  const expected=new Map();
  for(const am of auto[a])for(const af of auto[b])for(const zm of maleZ[z])for(const zf of femaleZ[w]){
   const ag=[am,af].sort().join(''),sex=zf==='W'?'Femmina':'Maschio';
   const copies=(zm==='Zm'?1:0)+(zf==='Zm'?1:0),cinnamon=sex==='Femmina'?copies===1:copies===2;
   const zg=sex==='Femmina'?zm+'W':copies===2?'Zm/Zm':copies===1?'Zm/Z':'Z/Z';
   const ph=ag==='aa'?(cinnamon?'Cannella-Blu':'Blu'):(cinnamon?'Cannella':'Ancestrale');
   const carrier=[ag==='Aa'?'Blu':'',sex==='Maschio'&&copies===1?'Cannella':''].filter(Boolean).join(' + ')||'No';
   const key=sex+'|'+ph+'|'+ag+';'+zg+'|'+carrier;expected.set(key,(expected.get(key)||0)+6.25);
  }
  await run(rule,a+';'+z,b+';'+w,[...expected].map(([k,p])=>k+'|'+String(p).replace('.',',')+'%'));
 }
 await negatives(rule,'Aa;ZmZ','Aa;ZmW');
 for(const [m,f] of [['Aa;ZW','Aa;ZmW'],['aa;ZmZm','Aa;ZmZ'],['Aa','Aa;ZmW'],['aa;ZZ;extra','AA;ZW']]){await run(rule,m,f,null);assert.equal(context.v21AutosomalSexLinked(m,f),null);}
 summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 const result={parsedScripts:parsed,positiveCases:records.length,negativeCases:negative,summary,records};
 fs.writeFileSync(process.argv[3]||'database/audits/20261207_batch400_complex_results.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({...result,records:undefined}));
})().catch(error=>{console.error(error);process.exit(1)});
