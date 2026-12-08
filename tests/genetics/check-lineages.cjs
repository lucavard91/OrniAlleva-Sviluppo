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

(async()=>{
 const auto={AA:['A','A'],Aa:['A','a'],aa:['a','a']};
 const maleZ={ZZ:['Z','Z'],ZmZ:['Z','Zm'],ZmZm:['Zm','Zm']},femaleZ={ZW:['Z','W'],ZmW:['Zm','W']};
 const summary=[];
 for(const [species,mutation] of [['Psittacula krameri','Edged Dominante'],['Padda','Ino'],["Becco d'argento",'Pastello'],['Becco di piombo','Pastello']]){
  const rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
  const before=records.length,negBefore=negative;
  const fixtures=species==='Padda'?[['feo_agata','Feomelanico Agata identificato','ASR']]:species==='Psittacula krameri'?[['','','SLID']]:[['ar','Pastello autosomico recessivo','AR'],...(species==='Becco di piombo'?[['sl','Pastello recessivo legato al sesso','SLR']]:[])];
  for(const [id,label,model] of fixtures){
   const prefix=id?id+'|':'';
   const options=sex=>model==='AR'?Object.keys(auto):model==='ASR'?Object.keys(auto).flatMap(a=>Object.keys(sex==='M'?maleZ:femaleZ).map(z=>a+';'+z)):Object.keys(sex==='M'?maleZ:femaleZ);
   for(const male of options('M'))for(const female of options('F')){
    const expected=new Map();
    const add=(sex,ph,g,c,p)=>{const k=[sex,(label?label+': ':'')+ph,prefix+g,c].join('|');expected.set(k,(expected.get(k)||0)+p);};
    if(model==='AR'){
     for(const a of auto[male])for(const b of auto[female]){const g=[a,b].sort().join('');add('Maschi e femmine',g==='aa'?'Mutato':'Non mutato',g,g==='Aa'?'Portatore':'No',25);}
    }else{
     const [am,zm]=model==='ASR'?male.split(';'):['AA',male], [af,zf]=model==='ASR'?female.split(';'):['AA',female];
     for(const a of auto[am])for(const b of auto[af])for(const z of maleZ[zm])for(const w of femaleZ[zf]){
      const g=[a,b].sort().join(''),sex=w==='W'?'Femmina':'Maschio',copies=(z==='Zm'?1:0)+(w==='Zm'?1:0),mut=sex==='Femmina'?copies===1:copies===2;
      const zg=sex==='Femmina'?z+'W':copies===2?'Zm/Zm':copies===1?'Zm/Z':'Z/Z';
      let ph,c;
      if(model==='ASR'){ph=g==='aa'?(mut?'Feomelanico Agata':'Feomelanico'):(mut?'Agata':'Ancestrale');c=[g==='Aa'?'Feomelanico':'',sex==='Maschio'&&copies===1?'Agata':''].filter(Boolean).join(' + ')||'No';}
      else if(model==='SLID'){ph=sex==='Femmina'?(mut?'Mutata emizigote':'Non mutata'):copies===2?'Doppio fattore':copies===1?'Singolo fattore':'Non mutato';c='—';}
      else {ph=sex==='Femmina'?(mut?'Mutata':'Non mutata'):(mut?'Mutato':'Non mutato');c=sex==='Maschio'&&copies===1?'Portatore':'No';}
      add(sex,ph,model==='ASR'?g+';'+zg:zg,c,6.25);
     }
    }
    await run(rule,prefix+male,prefix+female,[...expected].map(([k,p])=>k+'|'+String(p).replace('.',',')+'%'));
   }
   await negatives(rule,prefix+options('M')[0],prefix+options('F')[0]);
   if(id)for(const bad of ['AA','ar|?','sl|?','wrong|AA',prefix+'AA|extra',prefix+'ZW'])await run(rule,bad,prefix+options('F')[0],null);
  }
  if(species==='Becco di piombo'){
   for(const a of Object.keys(auto))for(const z of Object.keys(femaleZ))await run(rule,'ar|'+a,'sl|'+z,null);
   for(const z of Object.keys(maleZ))for(const a of Object.keys(auto))await run(rule,'sl|'+z,'ar|'+a,null);
  }
  if(species==="Becco d'argento")await run(rule,'sl|ZZ','sl|ZW',null);
  if(species==='Padda'){
   assert(context.v21Options('LIN','M',rule).every(o=>!o.t.includes('Blu')&&!o.t.includes('Cannella')));
   await run(rule,'feo_agata|Aa;ZmZ','mascherato|Aa;ZmW',null);
  }
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 const result={parsedScripts:parsed,positiveCases:records.length,negativeCases:negative,summary,records};
 fs.writeFileSync(process.argv[3]||'database/audits/20261208_lineages_results.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({...result,records:undefined}));
})().catch(error=>{console.error(error);process.exit(1)});
