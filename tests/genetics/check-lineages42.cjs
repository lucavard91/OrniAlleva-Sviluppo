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

const fixtures=[["Agapornis fischeri", "Ala Grigia", [["sl_greywing", "Ala Grigia dominante legata al sesso", "SLID"]]], ["Forpus coelestis", "Fallow", [["dun", "Dun Fallow", "AR"]]], ["Forpus coelestis", "Pezzato", [["recessive", "Pezzato recessivo", "AR"], ["dominant", "Pezzato dominante", "AD"]]], ["Nymphicus hollandicus", "Argento Bordato", [["dominant_edged", "Dominant Edged / Argento dominante", "ID"]]], ["Nymphicus hollandicus", "Fallow", [["bronze", "Bronze Fallow", "AR"]]], ["Ondulato di colore", "Fallow", [["german", "Fallow tedesco / Bronze", "AR"], ["english", "Fallow inglese", "AR"]]], ["Diamante di Gould", "Dorso Giallo", [["pastel", "Pastello europeo identificato", "SLID"]]], ["Neophema elegans", "Fallow", [["bronze", "Bronze Fallow", "AR"], ["pale", "Pale Fallow", "AR"], ["dun", "Dun Fallow", "AR"]]], ["Neophema pulchella", "Fallow", [["bronze", "Bronze Fallow", "AR"], ["pale", "Pale Fallow", "AR"]]], ["Neophema splendida", "Fallow", [["bronze", "Bronze Fallow", "AR"], ["pale", "Pale Fallow", "AR"], ["dun", "Dun Fallow", "AR"]]], ["Neopsephotus bourkii", "Fallow", [["bronze", "Bronze Fallow", "AR"], ["pale", "Pale Fallow", "AR"]]], ["Diamante Mandarino", "Eumo", [["european", "Eumo europeo identificato", "AR"]]]];

(async()=>{
 const auto={AA:['A','A'],Aa:['A','a'],aa:['a','a']};
 const maleZ={ZZ:['Z','Z'],ZmZ:['Z','Zm'],ZmZm:['Zm','Zm']},femaleZ={ZW:['Z','W'],ZmW:['Zm','W']};
 const summary=[];
 for(const [species,mutation,lines] of fixtures){
  const rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);assert.equal(rule.inheritance,'LIN');
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
  const before=records.length,negBefore=negative;
  const expectedOptions={M:['?'],F:['?']};
  for(const [id,label,model] of lines){
   const options=sex=>model==='SLID'?Object.keys(sex==='M'?maleZ:femaleZ):Object.keys(auto);
   for(const sex of ['M','F'])expectedOptions[sex].push(...options(sex).map(g=>id+'|'+g));
   for(const male of options('M'))for(const female of options('F')){
    const expected=new Map();const add=(sex,ph,g,c,p)=>{const k=[sex,label+': '+ph,id+'|'+g,c].join('|');expected.set(k,(expected.get(k)||0)+p);};
    if(model==='SLID'){
     for(const a of maleZ[male])for(const b of femaleZ[female]){
      const sex=b==='W'?'Femmina':'Maschio',copies=(a==='Zm'?1:0)+(b==='Zm'?1:0);
      const g=sex==='Femmina'?a+'W':copies===2?'Zm/Zm':copies===1?'Zm/Z':'Z/Z';
      const ph=sex==='Femmina'?(copies?'Mutata emizigote':'Non mutata'):copies===2?'Doppio fattore':copies===1?'Singolo fattore':'Non mutato';
      add(sex,ph,g,'—',25);
     }
    }else{
     for(const a of auto[male])for(const b of auto[female]){
      const g=[a,b].sort().join('');let ph,c='—';
      if(model==='AR'){ph=g==='aa'?'Mutato':'Non mutato';c=g==='Aa'?'Portatore':'No';}
      if(model==='AD')ph=g==='aa'?'Non mutato':'Mutato';
      if(model==='ID')ph={AA:'Doppio fattore',Aa:'Singolo fattore',aa:'Non mutato'}[g];
      add('Maschi e femmine',ph,g,c,25);
     }
    }
    await run(rule,id+'|'+male,id+'|'+female,[...expected].map(([k,p])=>k+'|'+p+'%'));
   }
   await negatives(rule,id+'|'+options('M')[0],id+'|'+options('F')[0]);
   for(const bad of ['AA','?','wrong|AA',id+'|?',id+'|AA|extra',id+'|ZW',id+'|ZmW'])await run(rule,bad,id+'|'+options('F')[0],null);
  }
  for(const sex of ['M','F'])assert.deepEqual(Array.from(context.v21Options('LIN',sex,rule),x=>x.v).sort(),expectedOptions[sex].sort());
  // Every valid genotype from one line must be rejected against every other line.
  for(const m of expectedOptions.M.filter(x=>x!=='?'))for(const f of expectedOptions.F.filter(x=>x!=='?'))if(m.split('|')[0]!==f.split('|')[0]){
   await run(rule,m,f,null);assert.equal(context.v21LineageRows(m,f,rule),null);assert.equal(context.v22RowsFor(rule,m,f),null);
  }
  // Unrecognized inheritance must never fall back to a recessive result.
  const invalid={inheritance:'LIN',lineages:[{id:'bad',inheritance:'UNSUPPORTED'}]};assert.equal(context.v21LineageRows('bad|AA','bad|aa',invalid),null);
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 const result={parsedScripts:parsed,positiveCases:records.length,negativeCases:negative,summary,records};
 fs.writeFileSync(process.argv[3]||'database/audits/20261208_lineages42_results.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({...result,records:undefined}));
})().catch(error=>{console.error(error);process.exit(1)});
