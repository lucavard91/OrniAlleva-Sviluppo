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
// Fixtures are transcribed from the cited species-specific phenotype tables,
// independently of the application's registry. A missing pair is intentionally unknown.
const fixtures=[
 ['Amazzone fronte blu','Parblue Italiano',['WT','blue1','blue2'],{'blue1/blue1':'Parblue Italiano','blue1/blue2':'Parblue Italiano','blue2/blue2':'Parblue Italiano'}],
 ['Parrocchetto petto rosso','Blu',['WT','blue1','blue2','blue3'],{'blue1/blue1':'Blu','blue2/blue2':'Blu','blue3/blue3':'Blu','blue1/blue2':'Parblue','blue1/blue3':'Parblue','blue2/blue3':'Parblue'}],
 ...['Parblue Aqua','Turchese'].map(name=>['Psittacula eupatria',name,['WT','blue1','blue2','blue3'],{'blue1/blue1':'Blu','blue1/blue2':'Blu','blue2/blue2':'Blu','blue1/blue3':'Turchese','blue2/blue3':'Aqua'}])
];
(async()=>{
 const input=JSON.parse(fs.readFileSync('database/audits/20261207_batch350_new.json'));
 // Catalog spellings are asserted below, rather than inferred from a fuzzy match.
 const eup=input.filter(x=>x.specie==='Psittacula eupatria');
 assert.deepEqual(eup.map(x=>x.mutazione).sort(),['Parblue Aqua','Turchese'].sort());
 const summary=[];
 for(const [species,mutation,alleles,colors] of fixtures){
  const rule=context.rules.find(x=>x.species===species&&x.mutation===mutation);assert(rule);
  const table={'WT/WT':'Ancestrale',...Object.fromEntries(alleles.slice(1).map(a=>['WT/'+a,'Ancestrale'])),...colors};
  assert.deepEqual(JSON.parse(JSON.stringify(rule.phenotypes)),table);
  const genotypes=Object.keys(table);
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
  const before=records.length,negBefore=negative;
  for(const male of genotypes)for(const female of genotypes){
   const expected=new Map();let unknown=false;
   for(const paternal of male.split('/'))for(const maternal of female.split('/')){
    const pair=[paternal,maternal].sort((a,b)=>alleles.indexOf(a)-alleles.indexOf(b));
    const g=pair.join('/');if(!(g in table)){unknown=true;continue;}
    const carrier=pair[0]==='WT'&&pair[1]!=='WT'?pair[1]:'No';
    const key='Maschi e femmine|'+table[g]+'|'+g+'|'+carrier;expected.set(key,(expected.get(key)||0)+25);
   }
   await run(rule,male,female,unknown?null:[...expected].map(([k,p])=>k+'|'+p+'%'));
  }
  const m=genotypes[0],f=genotypes[1],perms=context.permissions;
  for(const [mg,fg] of [['?',f],[m,'?'],['invalid',f],['blue4/blue4',f],['WT/blue1/blue2',f],['ZW',f]])await run(rule,mg,fg,null);
  context.permissions=[];await run(rule,m,f,null);context.permissions=perms;
  context.databaseError=new Error('offline');await run(rule,m,f,null);context.databaseError=null;
  context.maleSubject={specie:'Specie estranea',sesso:'Maschio'};await run(rule,m,f,null);context.maleSubject=null;
  context.femaleSubject={specie:species,sesso:'Maschio'};await run(rule,m,f,null);context.femaleSubject=null;
  for(const sex of ['M','F']){
   assert.equal(context.v22KnownGenotype({specie:species,mutazione:mutation,portatore_di:'blue1'},rule,sex),'?');
   assert.deepEqual(Array.from(context.v21Options('AAL',sex,rule),o=>o.v).sort(),['?',...genotypes].sort());
  }
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 for(const [species,mutation,second] of [['Cardellino','Satiné','Lutino'],['Ciuffolotto','Pastello Bruno','Pastello'],['Organetto','Pastello Bruno','Pastello'],['Verdone','Satiné','Lutino']]){
  const rule=context.rules.find(x=>x.species===species&&x.mutation===mutation);assert(rule);
  const phenotype={BA:'Ancestrale',bA:'Bruno',Ba:second,ba:mutation},hs=Object.keys(phenotype);
  assert.deepEqual(JSON.parse(JSON.stringify(rule.haplotypeNames)),phenotype);
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
  const before=records.length,negBefore=negative;
  for(let i=0;i<4;i++)for(let j=i;j<4;j++)for(const female of hs){
   const a=hs[i],b=hs[j],male=a+'/'+b;
   if(a[0]!==b[0]&&a[1]!==b[1]){await run(rule,male,female+'/W',null);continue;}
   const expected=new Map();
   for(const paternal of [a,b]){
    const ph=(paternal[0]==='b'&&female[0]==='b'?'b':'B')+(paternal[1]==='a'&&female[1]==='a'?'a':'A');
    const carrier=[paternal[0]!==female[0]?'Bruno':'',paternal[1]!==female[1]?second:''].filter(Boolean).join(' + ')||'No';
    for(const key of ['Femmina|'+phenotype[paternal]+'|'+paternal+'/W|No','Maschio|'+phenotype[ph]+'|'+[paternal,female].sort().join('/')+'|'+carrier])expected.set(key,(expected.get(key)||0)+25);
   }
   await run(rule,male,female+'/W',[...expected].map(([k,p])=>k+'|'+p+'%'));
  }
  const perms=context.permissions;
  for(const [m,f] of [['?','ba/W'],['ba/ba','?'],['ZmZm','ZmW'],['ba/BA','BA/W'],['Ba/bA','BA/W'],['ba/ba','ba/ba'],['invalid','ba/W']])await run(rule,m,f,null);
  context.permissions=[];await run(rule,'ba/ba','ba/W',null);context.permissions=perms;
  context.databaseError=new Error('offline');await run(rule,'ba/ba','ba/W',null);context.databaseError=null;
  for(const trait of rule.excludedParentTraits){context.maleSubject={specie:species,sesso:'Maschio',mutazione:trait};await run(rule,'ba/ba','ba/W',null);context.maleSubject=null;}
  for(const sex of ['M','F'])assert.equal(context.v22KnownGenotype({specie:species,mutazione:mutation},rule,sex),'?');
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 const result={parsedScripts:parsed,positiveCases:records.length,negativeCases:negative,summary,records};
 fs.writeFileSync(process.argv[3]||'database/audits/20261207_batch350_complex_results.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({...result,records:undefined}));
})().catch(error=>{console.error(error);process.exit(1)});
