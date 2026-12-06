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
  console: {log:console.log,error(){}}, permissions: [], databaseError: null,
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
html.slice(handlerStart,handlerEnd),
'globalThis.rules = V21_GENETIC_RULES;'
].join('\n');
vm.runInContext(core,context);
context.t=x=>x;context.v222OrnithoName=x=>x;
vm.runInContext(html.slice(html.indexOf('window.v21RenderCalc=function(rows,rule){'),html.indexOf('  function rebindOverrides()',html.indexOf('window.v21RenderCalc=function(rows,rule){'))),context);
context.v21RenderCalc=context.window.v21RenderCalc;
const slrProb=[[.5,0,0,.5,0],[0,.5,0,.5,0],[.25,.25,0,.25,.25],[0,.25,.25,.25,.25],[0,.5,0,0,.5],[0,0,.5,0,.5]];
const slrLabels=['Maschio|Non mutato|Z/Z|No','Maschio|Non mutato|Zm/Z|Portatore','Maschio|Mutato|Zm/Zm|No','Femmina|Non mutata|ZW|No','Femmina|Mutata|ZmW|No'];
const arProb=[[1,0,0],[.5,.5,0],[0,1,0],[.5,.5,0],[.25,.5,.25],[0,.5,.5],[0,1,0],[0,.5,.5],[0,0,1]];
const labels={
  AR:['Maschi e femmine|Non mutato|AA|No','Maschi e femmine|Non mutato|Aa|Portatore','Maschi e femmine|Mutato|aa|No'],
  ID:['Maschi e femmine|Doppio fattore|AA|—','Maschi e femmine|Singolo fattore|Aa|—','Maschi e femmine|Non mutato|aa|—'],
  ADL:['Maschi e femmine|Omozigote letale|AA|—','Maschi e femmine|Bianco dominante|Aa|—','Maschi e femmine|Non mutato|aa|—']
};
const records=[];
let negative=0;
async function run(rule,male,female,expected,species=rule.species,mutation=rule.mutation){
  for(const [suffix,value] of Object.entries({Specie:species,Mutazione:mutation,Maschio:male,Femmina:female}))elements['v21Gen'+suffix].value=value;
  const box=elements.v21GenRisultato;box.innerHTML='';box.textContent='';
  await elements.v21GenCalcola.click();
  if(expected===null){assert(box.textContent && !box.innerHTML,JSON.stringify({mutation,male,female,box}));negative++;return;}
  const actual=[...box.innerHTML.matchAll(/<tr><td>([^<]*)<\/td><td>([^<]*)<\/td><td>([^<]*)<\/td><td>([^<]*)<\/td><td><b>([^<]*)<\/b><\/td><\/tr>/g)].map(row=>row.slice(1).join('|')).sort();
  assert.deepEqual(actual,expected.slice().sort(),JSON.stringify({species,mutation,male,female,text:box.textContent}));
  if(rule.inheritance==='ID'){for(const label of ['Singolo fattore','Doppio fattore'])if(actual.some(row=>row.includes(label)))assert(box.innerHTML.includes(label.toUpperCase()+' — '+rule.mutation.toUpperCase()));}
  if(rule.inheritance==='SLID'){
    assert(!actual.some(row=>row.includes('Portatore')));
    for(const label of ['Singolo fattore','Doppio fattore','Mutata emizigote'])if(actual.some(row=>row.includes(label)))assert(box.innerHTML.includes(label.toUpperCase()));
  }
  if(rule.note)assert(box.innerHTML.includes(rule.note));
  records.push({species,mutation,male,female,expected:actual});
}
(async()=>{
  const batch=JSON.parse(fs.readFileSync(process.argv[3] || 'database/audits/20261204_batch51.json'));
  const selected=batch.map(entry=>{const rule=context.v21FindRule(entry.specie,entry.mutazione);assert(rule,JSON.stringify(entry));assert.equal(rule.inheritance,entry.model);return rule;});
  assert.equal(new Set(selected).size,batch.length);
  const permissions=process.argv[5]?JSON.parse(fs.readFileSync(process.argv[5])):batch.map(row=>({specie:row.specie,mutazione:row.mutazione,previsione_autorizzata:true}));
  context.permissions=permissions;
  labels.AD=['Maschi e femmine|Mutato|AA|—','Maschi e femmine|Mutato|Aa|—','Maschi e femmine|Non mutato|aa|—'];
  for(let n=0;n<selected.length;n++){
    const rule=selected[n],entry=batch[n];
    const linked=['SLR','SLID'].includes(rule.inheritance);
    const male=linked?['ZZ','ZmZ','ZmZm']:['AA','Aa','aa'];
    const female=linked?['ZW','ZmW']:male;
    let index=0;
    for(const m of male)for(const f of female){
      const probabilities=linked?slrProb[index++]:arProb[['AA','Aa','aa'].indexOf(m)*3+['AA','Aa','aa'].indexOf(f)];
      const descriptions=rule.inheritance==='SLID'?['Maschio|Non mutato|Z/Z|—','Maschio|Singolo fattore|Zm/Z|—','Maschio|Doppio fattore|Zm/Zm|—','Femmina|Non mutata|ZW|—','Femmina|Mutata emizigote|ZmW|—']:rule.inheritance==='SLR'?slrLabels:rule.inheritance==='ADL'?['Maschi e femmine|Omozigote letale|AA|—','Maschi e femmine|'+(rule.dominantPhenotype||'Bianco dominante')+'|Aa|—','Maschi e femmine|'+(rule.normalPhenotype||'Non mutato')+'|aa|—']:labels[rule.inheritance];
      const expected=descriptions.flatMap((row,i)=>probabilities[i]?[row+'|'+probabilities[i]*100+'%']:[]);
      const unsupported=(rule.inheritance==='ADL'&&(m==='AA'||f==='AA'))||(rule.supportedCrosses&&!rule.supportedCrosses.some(([a,b])=>a===m&&b===f));
      await run(rule,m,f,unsupported?null:expected,entry.specie,entry.mutazione);
    }
    await run(rule,'?',female[0],null);
    await run(rule,male[0],'?',null);
    await run(rule,'INVALID',female[0],null);
    await run(rule,male[0],'INVALID',null);
    context.permissions=[];await run(rule,male[0],female[0],null);
    context.permissions=permissions;context.databaseError=new Error('offline');
    await run(rule,male[0],female[0],null);context.databaseError=null;
    context.maleSubject={specie:'Specie estranea al catalogo',sesso:'Maschio'};
    await run(rule,male[0],female[0],null);context.maleSubject=null;
  }
  const summary={parsedScripts:parsed,associations:selected.length,positiveCases:records.length,negativeCases:negative,status:'PASS'};
  if(process.argv[4])fs.writeFileSync(process.argv[4],JSON.stringify(summary,null,2)+'\n');
  console.log(JSON.stringify(summary));
})().catch(error=>{console.error(error);process.exit(1)});
