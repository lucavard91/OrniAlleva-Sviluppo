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
  console, permissions: [], databaseError: null,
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

const permissions=JSON.parse(fs.readFileSync(process.argv[3]||'database/audits/20261203_runtime_permissions.json'));
const found=permissions.map(row=>{const r=context.v21FindRule(row.specie,row.mutazione);assert(r,JSON.stringify(row));return {...row,model:r.inheritance};});
if(process.argv[4])fs.writeFileSync(process.argv[4],JSON.stringify(found.filter(r=>!['ZAL','ZBA','AAL','ASR','LIN'].includes(r.model))));
assert.equal(context.v21FindRule('Psittacula eupatria','Ino'),context.v21FindRule('Psittacula eupatria','Ino Sesso-Legato'));
assert.equal(context.v21FindRule('Psittacula eupatria','SL Ino'),context.v21FindRule('Psittacula eupatria','Ino Sesso-Legato'));
for(const id of ['v238CoverageBox','v238CoverageSummary','v232RegistryTable','v232RegistrySummary','v232RegistrySearch','v232RegistryInheritance'])elements[id]={value:'',innerHTML:'',textContent:''};
vm.runInContext(slice('function v2310EngineSupport','document.addEventListener("DOMContentLoaded",()=>{'),context);
context.v232StatusLabel=x=>x;
(async()=>{
 const resolved=new Set([...JSON.parse(fs.readFileSync("database/audits/20261209_lineages44_new.json")).map(x=>x.mutation_id),...JSON.parse(fs.readFileSync("database/audits/20261208_lineages43_new.json")).map(x=>x.mutation_id),...JSON.parse(fs.readFileSync("database/audits/20261208_lineages42_new.json")).map(x=>x.mutation_id),...JSON.parse(fs.readFileSync("database/audits/20261208_lineages_new.json")).map(x=>x.mutation_id),...JSON.parse(fs.readFileSync("database/audits/20261207_batch400_new.json")).map(x=>x.mutation_id),...JSON.parse(fs.readFileSync("database/audits/20261207_batch350_new.json")).map(x=>x.mutation_id),...JSON.parse(fs.readFileSync("database/audits/20261207_batch350_duplicates.json")).map(x=>x.oldId),...JSON.parse(fs.readFileSync('database/audits/20261206_batch300_new.json')).map(x=>x.mutation_id),...JSON.parse(fs.readFileSync('database/audits/20261206_batch300_duplicates.json')).map(x=>x.oldId)]);
 const blocked=[...JSON.parse(fs.readFileSync('database/audits/20261205_batch_next30_blocked.json')),...JSON.parse(fs.readFileSync('database/audits/20261206_batch100_blocked.json')),...JSON.parse(fs.readFileSync('database/audits/20261206_batch200_blocked.json')),...JSON.parse(fs.readFileSync('database/audits/20261206_batch300_blocked.json'))].filter(x=>!resolved.has(x.mutation_id));
 for(const row of blocked){
  assert(!permissions.some(p=>p.specie===row.specie&&p.mutazione===row.mutazione),'Blocked association leaked into permissions: '+JSON.stringify(row));
  const rule=context.v21FindRule(row.specie,row.mutazione);
  if(rule)assert(!context.v21RuleAuthorized(rule,permissions),'Blocked association resolves to authorized rule: '+JSON.stringify(row));
 }
 for(const permitted of [permissions,[],permissions.filter(x=>x.specie==='Psittacula krameri'&&['Viola','Ino','Pallid'].includes(x.mutazione))]){
  context.permissions=permitted;
  await context.v238RenderCoverage();await context.v232RenderRegistry();
  const count=context.rules.filter(r=>context.v21RuleAuthorized(r,permitted)).length;
  assert(elements.v238CoverageSummary.innerHTML.includes('<b>'+count+'</b> regole abilitate'));
  assert(elements.v232RegistrySummary.innerHTML.includes('<b>'+count+'</b> abilitate'));
  assert.equal([...elements.v238CoverageBox.innerHTML.matchAll(/<tr>(.*?)<\/tr>/g)].some(r=>r[1].includes('Psittacula krameri')&&r[1].includes('Misty')), permitted.some(r=>r.specie==='Psittacula krameri'&&r.mutazione==='Misty'));
  assert.equal([...elements.v232RegistryTable.innerHTML.matchAll(/<tr>(.*?)<\/tr>/g)].some(r=>r[1].includes('Psittacula krameri')&&r[1].includes('Misty')), permitted.some(r=>r.specie==='Psittacula krameri'&&r.mutazione==='Misty'));
 }
 context.databaseError=new Error('offline');
 await context.v238RenderCoverage();await context.v232RenderRegistry();
 for(const id of ['v238CoverageBox','v232RegistryTable'])assert.equal(elements[id].innerHTML,'');
 for(const id of ['v238CoverageSummary','v232RegistrySummary'])assert(elements[id].textContent.includes('non disponibile'));
 console.log(JSON.stringify({mappedAssociations:found.length,catalogPermissionStates:4,canonicalAliases:2,blockedAssociations:blocked.length}));
})().catch(e=>{console.error(e);process.exitCode=1;});
