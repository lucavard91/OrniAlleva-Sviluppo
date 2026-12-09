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

// Independent Punnett fixtures: no expectations are read from runtime rule metadata.
const fixtures=[
 ['Ondulato di colore','Lacewing',[['cinnamon_ino','Lacewing da Cannella-Ino identificato','LINKED']]],
 ['Diamante di Gould','Bruno',[['cinnamon','Bruno / Cinnamon identificato','SLR']]],
 ['Tortora diamantina','Isabella',[['topaz','Topazio (già Agata / Isabel) identificato','AR']]],
 ['Diamante Mandarino','Argento Dominante',[['dominant_silver','Argento dominante su base grigia','AD_LIMITED']]],
 ['Diamante Mandarino','Crema Dominante',[['dominant_fawn','Crema da Diluito dominante + Bruno','AD_SLR']]],
 ['Ondulato di colore','Fulvo',[['german','Fulvo / Fallow tedesco identificato','AR'],['english','Fulvo / Fallow inglese identificato','AR']]]
];
const alleles={AA:['A','A'],Aa:['A','a'],aa:['a','a']};
const mz={ZZ:['Z','Z'],ZmZ:['Z','Zm'],ZmZm:['Zm','Zm']},fz={ZW:['Z','W'],ZmW:['Zm','W']};
const haps=['BA','bA','Ba','ba'],maleH=haps.flatMap((x,i)=>haps.slice(i).map(y=>x+'/'+y)),femaleH=haps.map(x=>x+'/W');
const hapNames={BA:'Ancestrale',bA:'Cannella',Ba:'Ino',ba:'Lacewing (Cannella-Ino)'};
const genotypes=(model,sex)=>model==='LINKED'?(sex==='M'?maleH:femaleH):model==='SLR'?Object.keys(sex==='M'?mz:fz):model==='AD_SLR'?['aa','Aa'].flatMap(a=>Object.keys(sex==='M'?mz:fz).map(z=>a+';'+z)):model==='AD_LIMITED'?['aa','Aa']:Object.keys(alleles);
function expected(model,m,f){
 const table=new Map();const add=(sex,ph,g,c,p)=>{const key=[sex,ph,g,c].join('|');table.set(key,(table.get(key)||0)+p);};
 if(model==='LINKED'){
  if(['BA/ba','bA/Ba'].includes(m))return null;
  for(const a of m.split('/'))for(const b of f.split('/')){
   const female=b==='W',cin=(a[0]==='b'&&(female||b[0]==='b')),ino=(a[1]==='a'&&(female||b[1]==='a'));
   const carries=female?[]:[...(a[0]!==b[0]?['Cannella']:[]),...(a[1]!==b[1]?['Ino']:[])];
   add(female?'Femmina':'Maschio',hapNames[(cin?'b':'B')+(ino?'a':'A')],female?a+'/W':[a,b].sort().join('/'),carries.join(' + ')||'No',25);
  }
 }else if(model==='SLR'){
  for(const a of mz[m])for(const b of fz[f]){
   const female=b==='W',mutants=(a==='Zm')+(b==='Zm');
   add(female?'Femmina':'Maschio',female?(mutants?'Mutata':'Non mutata'):(mutants===2?'Mutato':'Non mutato'),female?a+'W':['Z/Z','Zm/Z','Zm/Zm'][mutants],!female&&mutants===1?'Portatore':'No',25);
  }
 }else if(model==='AD_SLR'){
  const [am,zm]=m.split(';'),[af,zf]=f.split(';');if(am==='Aa'&&af==='Aa')return null;
  for(const a of alleles[am])for(const b of alleles[af])for(const x of mz[zm])for(const y of fz[zf]){
   const ag=[a,b].sort().join(''),female=y==='W',copies=(x==='Zm')+(y==='Zm'),zg=female?x+'W':['Z/Z','Zm/Z','Zm/Zm'][copies];
   const silver=ag!=='aa',fawn=female?copies===1:copies===2;
   add(female?'Femmina':'Maschio',silver?(fawn?'Crema dominante':'Argento dominante'):(fawn?'Bruno':'Ancestrale'),ag+';'+zg,!female&&copies===1?'Bruno':'No',6.25);
  }
 }else{
  if(model==='AD_LIMITED'&&m==='Aa'&&f==='Aa')return null;
  for(const a of alleles[m])for(const b of alleles[f]){
   const g=[a,b].sort().join('');add('Maschi e femmine',model==='AR'?(g==='aa'?'Mutato':'Non mutato'):(g==='aa'?'Non mutato':'Mutato'),g,model==='AR'?(g==='Aa'?'Portatore':'No'):'—',25);
  }
 }
 return [...table].map(([key,p])=>{assert(p>0&&p<=100);return {key,p};});
}
(async()=>{
 const summary=[];
 for(const [species,mutation,lines] of fixtures){
  const rule=context.rules.find(r=>r.species===species&&r.mutation===mutation);assert(rule);assert.equal(rule.inheritance,'LIN');
  context.permissions=[{specie:species,mutazione:mutation,previsione_autorizzata:true}];
  const before=records.length,negBefore=negative,options={M:['?'],F:['?']};
  for(const [id,label,model] of lines){
   for(const sex of ['M','F'])options[sex].push(...genotypes(model,sex).map(g=>id+'|'+g));
   for(const m of genotypes(model,'M'))for(const f of genotypes(model,'F')){
    const exp=expected(model,m,f);
    if(exp)assert.equal(exp.reduce((n,r)=>n+r.p,0),100);
    const rows=exp?.map(({key,p})=>{const [sex,ph,g,c]=key.split('|');return [sex,label+': '+ph,id+'|'+g,c,context.v21Pct(p/100)].join('|');})||null;
    await run(rule,id+'|'+m,id+'|'+f,rows);
    if(!exp){assert.equal(context.v21LineageRows(id+'|'+m,id+'|'+f,rule),null);assert.equal(context.v22RowsFor(rule,id+'|'+m,id+'|'+f),null);}
   }
   const m=options.M.find(x=>x.startsWith(id+'|')),f=options.F.find(x=>x.startsWith(id+'|'));
   await negatives(rule,m,f);
   for(const bad of ['AA','wrong|AA',id+'|?',id+'|invalid',id+'|AA|extra',id+'|ZZ;ZW;extra'])await run(rule,bad,f,null);
   if(model==='AD_LIMITED')for(const [a,b] of [[id+'|AA',f],[m,id+'|AA']])await run(rule,a,b,null);
   if(model==='AD_SLR')for(const auto of ['AA','invalid'])for(const z of Object.keys(mz))for(const fzv of Object.keys(fz)){
    await run(rule,id+'|'+auto+';'+z,id+'|aa;'+fzv,null);
    await run(rule,id+'|aa;'+z,id+'|'+auto+';'+fzv,null);
   }
   if(model==='LINKED')for(const bad of ['ba/BA','Ba/bA','BA/ba/ba','BA/W','BA/xx'])await run(rule,id+'|'+bad,f,null);
  }
  for(const sex of ['M','F'])assert.deepEqual(Array.from(context.v21Options('LIN',sex,rule),x=>x.v).sort(),options[sex].sort());
  for(const m of options.M.slice(1))for(const f of options.F.slice(1))if(m.split('|')[0]!==f.split('|')[0])await run(rule,m,f,null);
  summary.push({species,mutation,positive:records.length-before,negative:negative-negBefore});
 }
 // Bad inheritance cannot silently become an autosomal recessive model.
 for(const mode of ['UNKNOWN','ID','SLR']){
  const bad={autosomalInheritance:mode};assert.equal(context.v21AutosomalSexLinked('aa;ZZ','aa;ZW',bad),null);
  assert.deepEqual(Array.from(context.v21Options('ASR','M',bad),x=>x.v),['?']);negative+=2;
 }
 const result={parsedScripts:parsed,positiveCases:records.length,negativeCases:negative,summary,records};
 fs.writeFileSync(process.argv[3]||'database/audits/20261208_lineages43_results.json',JSON.stringify(result,null,2)+'\n');
 console.log(JSON.stringify({...result,records:undefined}));
})().catch(error=>{console.error(error);process.exit(1)});
