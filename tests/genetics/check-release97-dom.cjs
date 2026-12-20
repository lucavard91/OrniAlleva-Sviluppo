// Full application DOM and real event handlers. No external resources or database writes.
// Run with jsdom available on NODE_PATH. This is DOM integration, not layout/browser QA.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {JSDOM,VirtualConsole}=require('jsdom');
const root=path.resolve(__dirname,'../..');
const errors=[],vc=new VirtualConsole();
vc.on('jsdomError',e=>{if(!e.message.includes('Could not parse CSS stylesheet'))errors.push(e.message);});
const dom=new JSDOM(fs.readFileSync(path.join(root,'index.html'),'utf8'),{url:'https://qa.invalid/',runScripts:'dangerously',pretendToBeVisual:true,virtualConsole:vc,beforeParse(w){w.alert=()=>{};w.confirm=()=>false;w.scrollTo=()=>{};w.matchMedia=()=>({matches:false,addEventListener(){},removeEventListener(){}});w.HTMLElement.prototype.scrollIntoView=function(){};w.fetch=async()=>{throw new Error('Network disabled for QA')};}});
async function applicationTest(){
 const checks=[];const check=(name,ok)=>{checks.push({name,ok:!!ok});if(!ok)throw new Error(name);};
 const el=id=>document.getElementById(id),change=e=>e.dispatchEvent(new Event('change',{bubbles:true}));
 const wait=async predicate=>{for(let i=0;i<80&&!predicate();i++)await new Promise(r=>setTimeout(r,10));if(!predicate())throw new Error('Action did not complete');};
 accessoValido=()=>true;leggi=async()=>[];v21LoadCatalogChoices=async()=>false;v22LoadGenSubjects=async()=>true;V22_GEN_SUBJECTS=[];
 el('app').classList.remove('hidden');el('app').style.display='block';
 for(const id of ['loginScreen','registerScreen','recoverAccountScreen','resetScreen','phoneAuthScreen'])toggle(id,false);
 const permissions=[{specie:'Agapornis fischeri',mutazione:'Faccia Arancio',previsione_autorizzata:true},{specie:'Parrocchetto petto rosso',mutazione:'Blu',previsione_autorizzata:true}];
 v21AuthorizedRules=async()=>permissions;
 await apriPagina('genetica');v21OpenGeneticPanel('calcolo',true);
 const expected={
 'AA|AA':{AA:100},'AA|Aa':{AA:50,Aa:50},'AA|aa':{Aa:100},
 'Aa|AA':{AA:50,Aa:50},'Aa|Aa':{AA:25,Aa:50,aa:25},'Aa|aa':{Aa:50,aa:50},
 'aa|AA':{Aa:100},'aa|Aa':{Aa:50,aa:50},'aa|aa':{aa:100}
 };
 let routes=0,negatives=0;
 for(const [species,mutation,model] of [['Agapornis fischeri','Faccia Arancio','AR'],['Parrocchetto petto rosso','Blu','AAL']]){
  const query=el('v21GenSpecieSearch');query.value=species;query.dispatchEvent(new Event('input',{bubbles:true}));
  const suggestion=[...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent===species);check('Species suggestion: '+species,!!suggestion);suggestion.click();
  const input=el('v21GenMutazioneSearch');input.value=mutation;input.dispatchEvent(new Event('input',{bubbles:true}));
  const choice=[...el('v21GenMutazioneSuggestions').querySelectorAll('button')].find(x=>x.textContent===mutation);check('Mutation suggestion: '+species+' '+mutation,!!choice);choice.click();
  check('Source limitation visible: '+mutation,el('v21GenRegolaInfo').textContent.includes(model==='AR'?'O-G343-21-74':'blue1'));
  const codes=model==='AR'?{AA:'AA',Aa:'Aa',aa:'aa'}:{AA:'WT/WT',Aa:'WT/blue1',aa:'blue1/blue1'};
  for(const [pair,outcome] of Object.entries(expected)){
   const [m,f]=pair.split('|');el('v21GenMaschio').value=codes[m];change(el('v21GenMaschio'));el('v21GenFemmina').value=codes[f];change(el('v21GenFemmina'));
   el('v21GenCalcola').click();await wait(()=>!el('v21GenCalcola').disabled);
   check('Actual result route '+species+' '+pair,obPaginaVisibile()==='geneticaRisultato');
   const rows=[...el('v34PairResult').querySelectorAll('tbody tr')].map(r=>[r.cells[2].textContent,r.cells[4].textContent]).sort();
   check('Rendered probabilities '+pair,JSON.stringify(rows)===JSON.stringify(Object.entries(outcome).map(([g,p])=>[codes[g],p+'%']).sort()));
   check('Result includes source and limits '+pair,el('v34PairResult').textContent.includes(model==='AR'?'O-G343-21-74':'blue1'));
   el('v34PairBack').click();await wait(()=>obPaginaVisibile()==='genetica');routes++;
  }
  el('v21GenMaschio').value='?';el('v21GenCalcola').click();await wait(()=>!el('v21GenCalcola').disabled);
  check('Unknown parent blocked in DOM '+mutation,obPaginaVisibile()==='genetica'&&el('v21GenRisultato').textContent.includes('stato genetico certo'));negatives++;
  el('v21GenMaschio').value=codes.Aa;el('v21GenFemmina').value=codes.Aa;
  v21AuthorizedRules=async()=>[];el('v21GenCalcola').click();await wait(()=>!el('v21GenCalcola').disabled);
  check('Denied permission blocks DOM route '+mutation,obPaginaVisibile()==='genetica'&&el('v21GenRisultato').textContent.includes('non ancora autorizzato'));negatives++;
  v21AuthorizedRules=async()=>permissions;
  if(model==='AAL')for(const sex of ['Maschio','Femmina'])check('Unconfirmed alleles absent '+sex,[...el('v21Gen'+sex).options].every(o=>!(/blue[23]/.test(o.value))));
 }
 // Registry-wide numerical/rendering regression, not evidence for biological validity.
 let rules=0,crosses=0,blocked=0;const target=document.createElement('div');
 for(const rule of V21_GENETIC_RULES){
  for(const m of v21Options(rule.inheritance,'M',rule))for(const f of v21Options(rule.inheritance,'F',rule)){
   const rows=v22RowsFor(rule,m.v,f.v);if(!rows){blocked++;continue;}
   if(Math.abs(rows.reduce((n,r)=>n+r.p,0)-1)>1e-9)throw new Error('Probability sum: '+rule.species+' '+rule.mutation);
   for(const compact of [false,true]){
    v21RenderCalc(rows,rule,target,[],compact);
    const trs=[...target.querySelectorAll('tbody tr')],names=[...target.querySelectorAll('.v248-result-row b')];
    if(trs.length!==rows.length||names.length!==rows.length||rows.some((r,i)=>trs[i].cells[2].textContent!==r.genotype||trs[i].cells[4].textContent!==v21Pct(r.p)||/undefined|NaN/.test(names[i].textContent)))throw new Error('Renderer mismatch '+rule.species+' '+rule.mutation);
   }
   crosses++;
  }
  rules++;
 }
 check('All rules exercised, including the original registry',rules===V21_GENETIC_RULES.length&&rules>=579);
 return {checks,routes,negatives,rules,crosses,blocked,scope:'Full app DOM with simulated permissions; no external resources, no database writes, no browser layout assertion'};
}
(async()=>{
 await new Promise(r=>dom.window.addEventListener('load',r,{once:true}));
 const result=await dom.window.eval('('+applicationTest.toString()+')()');
 assert.deepEqual(errors,[]);
 if(process.argv[2])fs.writeFileSync(process.argv[2],JSON.stringify({...result,startupErrors:errors},null,2)+'\n');
 console.log(JSON.stringify({...result,checks:result.checks.length,startupErrors:errors}));
})().catch(e=>{console.error(e);process.exitCode=1;}).finally(()=>dom.window.close());
