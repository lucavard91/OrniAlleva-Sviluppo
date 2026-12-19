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
  obPaginaVisibile:()=>'',
  console:{...console,error(...args){if(args[1]?.message!=='offline')console.error(...args);}}, permissions: [], databaseError: null,
  maleSubject: null, femaleSubject: null,
  v235SelectedSubject: sex => sex === 'M' ? context.maleSubject : context.femaleSubject,
  sb: {from: table => {assert.equal(table,'ob_global_genetic_safety_v1');return {select:()=>({eq:()=>({limit:async()=>({data:context.permissions,error:context.databaseError})})})};}}
};
vm.createContext(context);
const handlerStart=html.indexOf('  const button=document.getElementById("v21GenCalcola");');
const handlerEnd=html.indexOf('\n  });',handlerStart)+6;
const core = [
slice('const V21_GENETIC_RULES = [','];')+'];',
slice('function v232InheritanceLabel','function v232StatusLabel'),
slice('function v21MutationMatches','let v21CatalogTaxa'),
slice('function v21Pct','function v21SearchChoices'),
slice('function obDomesticCanaryName','function obCatalogSelectionForSubject'),
slice('function v22Norm(','function v22SubjectLabel'),
slice('function obNumberedBlueSpecies','const v34BlueUnknown'),
slice('function v235Precheck','function v235ShowPrecheck'),
slice('function v22ConditionalWhiteScenarios','function v235SelectedSubject'),
html.slice(handlerStart,handlerEnd),
'globalThis.rules = V21_GENETIC_RULES;'
].join('\n');
vm.runInContext(core,context);
context.t=x=>x;context.v222OrnithoName=x=>x;
vm.runInContext(html.slice(html.indexOf('window.v21RenderCalc=function(rows,rule,target='),html.indexOf('  function rebindOverrides()',html.indexOf('window.v21RenderCalc=function(rows,rule,target='))),context);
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

// Independent complete Mendelian probability fixtures; no engine-derived expectations.
const fixtures={
 'AA|AA':{AA:100},'AA|Aa':{AA:50,Aa:50},'AA|aa':{Aa:100},
 'Aa|AA':{AA:50,Aa:50},'Aa|Aa':{AA:25,Aa:50,aa:25},'Aa|aa':{Aa:50,aa:50},
 'aa|AA':{Aa:100},'aa|Aa':{Aa:50,aa:50},'aa|aa':{aa:100}
};
(async()=>{
 const summary=[];
 for(const [species,mutation,model] of [['Agapornis fischeri','Faccia Arancio','AR'],['Parrocchetto petto rosso','Blu','AAL']]){
  const rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);assert.equal(rule.inheritance,model);
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];const before=records.length,negBefore=negative;
  const codes=model==='AR'?{AA:'AA',Aa:'Aa',aa:'aa'}:{AA:'WT/WT',Aa:'WT/blue1',aa:'blue1/blue1'};
  for(const [pair,outcome] of Object.entries(fixtures)){
   const [m,f]=pair.split('|');
   const expected=Object.entries(outcome).map(([g,p])=>['Maschi e femmine',model==='AR'?(g==='aa'?'Mutato':'Non mutato'):(g==='aa'?'Blu':'Ancestrale'),codes[g],g==='Aa'?(model==='AR'?'Portatore':'blue1'):'No',p+'%'].join('|'));
   await run(rule,codes[m],codes[f],expected);
  }
  await negatives(rule,codes.Aa,codes.Aa);
  for(const sex of ['M','F'])assert.deepEqual(Array.from(context.v21Options(model,sex,rule),x=>x.v).sort(),['?',...Object.values(codes)].sort());
  if(model==='AAL')for(const bad of ['WT/blue2','blue2/blue2','blue1/blue2','WT/blue3','blue3/blue3','blue1/blue3','blue2/blue3']){
   await run(rule,bad,codes.Aa,null);await run(rule,codes.Aa,bad,null);
   assert.equal(context.v21AutosomalAlleles(bad,codes.Aa,rule),null);
  }
  if(model==='AR'){
   assert(context.v21FindRule(species,'Orange Face')===rule);
   assert(!context.v21MutationMatches(rule,'Yellow Face'));
   assert(context.v21FindRule('Agapornis personatus',mutation)!==rule);
  }
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 const result={parsedScripts:parsed,positiveCases:records.length,negativeCases:negative,summary,records};
 fs.writeFileSync(process.argv[3]||'database/audits/20261219_v97_runtime_results.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({...result,records:undefined}));
})().catch(error=>{console.error(error);process.exit(1)});
