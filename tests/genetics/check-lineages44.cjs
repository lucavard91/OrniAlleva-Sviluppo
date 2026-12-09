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

// Explicit gamete fixtures exclude the phase-dependent double heterozygote.
const gametes={
 'AA;AA':['AB'], 'AA;Aa':['AB','Ab'], 'AA;aa':['Ab'],
 'Aa;AA':['AB','aB'], 'Aa;aa':['Ab','ab'],
 'aa;AA':['aB'], 'aa;Aa':['aB','ab'], 'aa;aa':['ab']
};
(async()=>{
 const summary=[];
 const cases=[['Kakariki fronte rossa','Chiaro a Occhi Scuri','double_pied','DEC da due pezzature identificate','A2R'],['Parrocchetto monaco','Grigio Dominante','european_grey','Grigio europeo a dominanza incompleta identificato','ID']];
 for(const [species,mutation,id,label,model] of cases){
  const rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);assert.equal(rule.inheritance,'LIN');
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];const before=records.length,negBefore=negative;
  const allowed=model==='A2R'?Object.keys(gametes):['AA','Aa','aa'];
  for(const male of allowed)for(const female of allowed){
   const exp=new Map();const add=(ph,g,c,p)=>{const k=['Maschi e femmine',label+': '+ph,id+'|'+g,c].join('|');exp.set(k,(exp.get(k)||0)+p);};
   if(model==='A2R'){
    const mg=gametes[male],fg=gametes[female];
    for(const a of mg)for(const b of fg){
     const first=[a[0],b[0]].sort().join(''),second=[a[1],b[1]].sort().join('');
     const ph=first==='aa'?(second==='bb'?'Pezzato recessivo':'Ancestrale'):(second==='bb'?'Chiaro a occhi scuri (DEC)':'Pezzato dominante');
     add(ph,first+';'+second.replaceAll('B','A').replaceAll('b','a'),second==='Bb'?'Pezzato recessivo':'No',100/(mg.length*fg.length));
    }
   }else{
    const g={AA:['A','A'],Aa:['A','a'],aa:['a','a']};
    for(const a of g[male])for(const b of g[female]){const k=[a,b].sort().join('');add({AA:'Doppio fattore',Aa:'Singolo fattore',aa:'Non mutato'}[k],k,'—',25);}
   }
   assert.equal([...exp.values()].reduce((a,b)=>a+b),100);
   await run(rule,id+'|'+male,id+'|'+female,[...exp].map(([k,p])=>k+'|'+p+'%'));
  }
  await negatives(rule,id+'|'+allowed[0],id+'|'+allowed[0]);
  for(const bad of ['wrong|AA','AA',id+'|?',id+'|AA|extra',id+'|aa;AA;extra',id+'|AA;bad'])await run(rule,bad,id+'|'+allowed[0],null);
  if(model==='A2R'){
   for(const g of [...allowed,'Aa;Aa']){
    for(const [m,f] of [['Aa;Aa',g],[g,'Aa;Aa']]){
     await run(rule,id+'|'+m,id+'|'+f,null);assert.equal(context.v21AutosomalPair(m,f,rule.lineages[0]),null);assert.equal(context.v22RowsFor(rule,id+'|'+m,id+'|'+f),null);
    }
   }
   for(const bad of ['aa','aA;AA','AA;bb','ZZ;ZW','?;AA','Aa;Aa;AA'])assert.equal(context.v21AutosomalPair(bad,'aa;AA',rule.lineages[0]),null);
   const option=context.v21Options('LIN','M',rule).find(x=>x.v===id+'|Aa;Aa');assert(option.t.includes('calcolo bloccato'));
   await run(rule,'double_pied|AA;aa','double_pied|aa;AA',['Maschi e femmine|DEC da due pezzature identificate: Pezzato dominante|double_pied|Aa;Aa|Pezzato recessivo|100%']);
  }
  const expectedOptions=['?',...allowed.map(g=>id+'|'+g),...(model==='A2R'?[id+'|Aa;Aa']:[])].sort();
  for(const sex of ['M','F'])assert.deepEqual(Array.from(context.v21Options('LIN',sex,rule),x=>x.v).sort(),expectedOptions);
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 const result={parsedScripts:parsed,positiveCases:records.length,negativeCases:negative,summary,records};
 fs.writeFileSync(process.argv[3]||'database/audits/20261209_lineages44_results.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({...result,records:undefined}));
})().catch(error=>{console.error(error);process.exit(1)});
