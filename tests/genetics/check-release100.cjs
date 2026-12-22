// Run from the repository root with jsdom. Optional argv[2] is a sanitized
// snapshot of active catalog rows {s:species,m:mutation,a:authorization}.
// No network or database access.
const fs=require('node:fs'), assert=require('node:assert/strict');
const {JSDOM,VirtualConsole}=require('jsdom');
const html=fs.readFileSync('index.html','utf8');
const errors=[],vc=new VirtualConsole();
vc.on('jsdomError',e=>{if(!e.message.includes('Could not parse CSS stylesheet')) errors.push(e.message)});
const dom=new JSDOM(html,{url:'https://qa.invalid/',runScripts:'dangerously',pretendToBeVisual:true,virtualConsole:vc,beforeParse(w){
  w.alert=()=>{};w.confirm=()=>false;w.scrollTo=()=>{};w.matchMedia=()=>({matches:false,addEventListener(){},removeEventListener(){}});
  w.HTMLElement.prototype.scrollIntoView=()=>{};w.fetch=async()=>{throw Error('Network disabled for QA')};
}});

const choices=[
  ["Forpus conspicillatus","Ino",["Pezzato Dominante"]],
  ["Neophema elegans","Pallid",["Fallow"]],
  ["Forpus passerinus","Fallow",["Misty"]],
  ["Agapornis fischeri","Antracite",["Grigio","Slaty","Fattore Scuro"]],
  ["Neopsephotus bourkii","Dun Fallow",["Pale Fallow","Bronze Fallow"]],
  ["Parrocchetto Regina","Occhio Nero Giallo",["Chiaro a Occhi Scuri","Edged Dominante"]],
  ["Parrocchetto di Barraband","Isabel",["Cannella"]],
  ["Agapornis roseicollis","Blu",["Aqua","Turchese","Blu"]],
  ["Bolborhynchus lineola","Cannella",["Grigio Ala","Cannella"]],
  ["Neophema splendida","Fattore Scuro",["Viola","Fattore Scuro"]],
  ["Pyrrhura molinae","Fattore Scuro",["Viola","Fattore Scuro"]],
  ...["Blu 1","Blu 2"].flatMap(m=>[["Parrocchetto monaco",m,["Blu","Aqua","Turchese",...(m==="Blu 2"?[m]:[])]],["Kakariki fronte rossa",m,["Aqua","Turchese"]]])
];
const snapshot=process.argv[2]?JSON.parse(fs.readFileSync(process.argv[2],"utf8")):choices.flatMap(([s,m,targets])=>[{s,m,a:false},...targets.map(m=>({s,m,a:true}))]);
async function exercise(cases,snapshot){
 const el=id=>document.getElementById(id);
 const check=(ok,msg)=>{if(!ok)throw Error(msg)};
 const change=(e,val,event='change')=>{e.value=val;e.dispatchEvent(new Event(event,{bubbles:true}))};
 const settle=async test=>{for(let i=0;i<100&&!test();i++)await new Promise(r=>setTimeout(r,10));check(test(),'Timed out')};
 const click=async id=>{el(id).click();await settle(()=>!el(id).disabled)};
 accessoValido=()=>true;leggi=async()=>[];v21LoadCatalogChoices=async()=>false;v22LoadGenSubjects=async()=>true;V22_GEN_SUBJECTS=[];
 el('app').classList.remove('hidden');el('app').style.display='block';
 for(const id of ['loginScreen','registerScreen','recoverAccountScreen','resetScreen','phoneAuthScreen'])toggle(id,false);
 const perms=snapshot.filter(x=>x.a).map(x=>({specie:x.s,mutazione:x.m,previsione_autorizzata:true}));
 v21AuthorizedRules=async()=>perms;
 await apriPagina('genetica');v21OpenGeneticPanel('calcolo',true);
 v21CatalogTaxa=[...new Set(snapshot.map(x=>x.s))].map(s=>({id:s,common_name:s}));
 v21CatalogMutations=snapshot.map(x=>({taxon_id:x.s,name:x.m}));v21RefreshSpeciesChoices();
 const status=el('v34PairStatus'),mg=el('v21GenMaschio'),fg=el('v21GenFemmina'),advanced=el('v34PairAdvanced');
 const select=(key,term,display=term)=>{
   change(el(key+'Search'),term,'input');
   const btn=[...el(key+'Suggestions').querySelectorAll('button')].find(x=>x.textContent===display);
   check(btn,'No suggestion: '+key+' '+term+' ('+el(key+'Suggestions').textContent+')');btn.click();
 };
 let opened=0,revoked=0,stale=0,unselected=0;
 check(obV3415VersioneNuova("34.18.100","34.18.99")&&obV3415VersioneNuova("34.18.107","34.18.106"),"version");
 for(const [species,mutation,targets] of cases){
   const label=species+" "+mutation;
   if(targets.includes(mutation)){
     const restricted=v21FindRule(species,mutation);
     check(restricted?.transmissionOnly&&restricted.requiresExplicitGenotypes&&restricted.lineageCheck,label+' conditional rule');
   }else check(!v21FindRule(species,mutation)&&!perms.some(p=>p.specie===species&&p.mutazione===mutation),label+" mistaken alias");
   select('v21GenSpecie',species);
   const choose=()=>select('v34PairM',mutation,obReadableMutationName(mutation,species));
   choose();select('v34PairF','Ancestrale');
   advanced.open=false;await click('v34PairCalculate');
   const first=status.querySelector('button[data-variant]');
   check(first&&!advanced.open&&obPaginaVisibile()==='genetica',label+' '+status.textContent);
   select('v34PairM','Ancestrale');first.click();
   check(!advanced.open&&!status.querySelector("button"),label+" stale suggestion");stale++;
   choose();
   for(const name of targets){
     advanced.open=false;await click('v34PairCalculate');
     const buttons=[...status.querySelectorAll('button[data-variant]')];
     check(buttons.length===targets.length,label+" options "+status.textContent);
     buttons[targets.indexOf(name)].click();
     check(advanced.open&&v21GenRule()?.mutation===name&&mg.value==='?'&&fg.value==='?',label+" wrong fields for "+name);
     check(el("v34PairMPhenotype").value===mutation,label+' modified parent');
     await click('v21GenCalcola');
     check(obPaginaVisibile()==='genetica'&&!el('v34PairResult').querySelector('tr'),label+' missing input');unselected++;
     const mode=v21GenRule().inheritance;
     if(v21GenRule().lineageCheck){
       const confirmation=el('v21GenConfirmLineage');
       check(confirmation&&!confirmation.checked,label+' lineage is not preselected');
       confirmation.click();
     }
     const zLinked=['SLID','SLR','ZTX'].includes(mode);
     if(mode==='LIN'){change(mg,'pale|Aa');change(fg,'pale|AA');}
     else{change(mg,zLinked?'ZmZ':'Aa');change(fg,zLinked?'ZW':mode==='AR'?'AA':'aa');}
     await click('v21GenCalcola');
     const rows=[...el('v34PairResult').querySelectorAll('tbody tr')].map(tr=>tr.cells[4].textContent).sort().join(' ');
     check(obPaginaVisibile()==='geneticaRisultato'&&rows===(zLinked?'25% 25% 25% 25%':'50% 50%'),label+' '+name+' '+mode+' '+rows+' '+el('v21GenRisultato').textContent);opened++;
     el('v34PairBack').click();await settle(()=>obPaginaVisibile()==='genetica');
     v21AuthorizedRules=async()=>perms.filter(p=>p.specie!==species||p.mutazione!==name);
     await click('v21GenCalcola');
     check(obPaginaVisibile()==='genetica'&&!el('v34PairResult').querySelector('tr'),label+' revoked');revoked++;
     await click('v34PairCalculate');
     check(status.querySelectorAll('button[data-variant]').length===targets.length-1,label+' unauthorized alternative');
     v21AuthorizedRules=async()=>perms;
   }
 }
 check(!v34VariantGuide("Kakariki di Forbes","Blu 1"),'cross-species leakage');
 return {labels:cases.length,opened,revoked,stale,unselected};
}
(async()=>{
 await new Promise(resolve=>dom.window.addEventListener('load',resolve,{once:true}));
 const result=await dom.window.eval('('+exercise.toString()+')('+JSON.stringify(choices)+','+JSON.stringify(snapshot)+')');
 assert.deepEqual(errors,[]);
 console.log(JSON.stringify({...result,source:process.argv[2]?'database replay':'fixture'}));
})().catch(err=>{console.error(err);process.exitCode=1}).finally(()=>dom.window.close());
