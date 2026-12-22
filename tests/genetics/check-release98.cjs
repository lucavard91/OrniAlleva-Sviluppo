// Run from the repository root with jsdom available. No writes or external calls.
// Releases 98, 99, 101, 102, 103, 104, 105, 106 and 107. Independent probability fixtures and real DOM controls. Pass a JSON array from
// ob_global_genetic_safety_v1 as argv[2] to replay server permissions after release.
const fs=require('node:fs'), assert=require('node:assert/strict');
const {JSDOM,VirtualConsole}=require('jsdom');
const html=fs.readFileSync('index.html','utf8');
const errors=[],vc=new VirtualConsole();
vc.on('jsdomError',e=>{if(!e.message.includes('Could not parse CSS stylesheet')) errors.push(e.message)});
const dom=new JSDOM(html,{url:'https://qa.invalid/',runScripts:'dangerously',pretendToBeVisual:true,virtualConsole:vc,beforeParse(w){
  w.alert=()=>{};w.confirm=()=>false;w.scrollTo=()=>{};w.matchMedia=()=>({matches:false,addEventListener(){},removeEventListener(){}});
  w.HTMLElement.prototype.scrollIntoView=()=>{};w.fetch=async()=>{throw Error('Network disabled for QA')};
}});
const targets=[
 ["Rosella cremisi","Turchese","AR",false],
 ["Rosella occidentale","Fallow Bronzo","AR",false],
 ["Forpus conspicillatus","Pezzato Dominante","AD",false],
 ["Forpus passerinus","Misty","ID",false],
 ["Pyrrhura molinae","Fattore Scuro","ATX",true],
 ["Neophema splendida","Fattore Scuro","ATX",true],
 ["Agapornis pullarius","Misty","MTX",false],
 ["Amazzone ali arancioni","Lutino (NSL Ino)","ATX",true],
 ["Diamante di Coloria","Avorio","ZTX",false],
 ["Diamante Quadricolore","Avorio","ZTX",false],
 ["Parrocchetto monaco","Blu 2","ATX",true],
 ["Agapornis roseicollis","Blu","ATX",true],
 ["Amadina fasciata","Grigio","ATX",true],
 ["Amazzone nuca gialla","Cinnamon-like","MTX",false],
 ["Amazzone nuca gialla","Lutino (NSL Ino)","ATX",true],
 ["Bolborhynchus lineola","Cannella","ZTX",false],
 ["Fanello","Agata","MTX",false],
 ["Neophema elegans","Viola","ATX",true],
 ["Neophema petrophila","Cannella","ZTX",false],
 ["Neophema petrophila","Fallow","ATX",true],
 ["Rosella cremisi","Opalino","ZTX",false],
 ["Kakariki fronte rossa","Ino Autosomico","ATX",true],
 ["Neophema elegans","Blu","ATX",true],
 ["Agapornis pullarius","Aqua","AR",true],
 ["Agapornis pullarius","Fattore Scuro","ID",true],
 ["Agapornis pullarius","Bronze Fallow","AR",true],
 ["Agapornis pullarius","Diluito","AR",true],
 ["Agapornis pullarius","Pale Fallow","AR",true],
 ["Forpus coelestis","Viola","ID",true],
 ["Rosella occidentale","Diluito","AR",false],
 ["Agapornis taranta","Becco Arancione","AR",false],
 ["Ciuffolotto","Satinet","ZTX",false],
 ["Forpus conspicillatus","Fattore Scuro","ID",true],
 ["Forpus xanthopterygius","Ino","ZTX",false],
 ["Agapornis lilianae","Pale","AD",true],
 ["Parrocchetto Regina","Pezzato","AR",true],
 ["Parrocchetto Regina","Chiaro a Occhi Scuri","AR",true],
 ["Pappagallo della mulga","Grigio Dominante","AD",true],
 ["Psittacula eupatria","Opalino","ZTX",false],
 ["Parrocchetto Regina","Turchese","AR",false],
 ["Agapornis roseicollis","Quartz","AR",false],
 ["Agapornis roseicollis","Snowy","AD",false],
 ["Agapornis fischeri","Grigio","AD",false],
 ["Agapornis personatus","Cannella","SLR",false],
 ["Agapornis lilianae","Ciuffato","ID",true],
 ["Agapornis personatus","Ciuffato","ID",true],
 ["Psittacula eupatria","Fattore Scuro","ID",true],
 ["Psittacula eupatria","Pezzato Dominante","AD",true],
 ["Psittacula eupatria","Pezzato Recessivo","AR",true],

 ['Cardellino','Pezzato','ID'],['Organetto','Perlato','AR'],['Pappagallo cenerino','Cinnamon','SLR'],
 ['Caique testa nera','Parblue','AR'],['Lori arcobaleno','Parblue','AR'],['Neopsephotus bourkii','Faded','AR'],
 ['Forpus passerinus','Fattore Scuro','ID'],['Agapornis roseicollis','Violet Tipo 2','ID'],['Diamante di Gould','Fallow','AR'],
 ['Amazzone fronte blu','Parblue Acquamarina','AAL'],['Parrocchetto petto rosso','Aqua','AAL'],['Diamante di Coloria','Lutino','ZTX']
];
const replay=process.argv[2]?JSON.parse(fs.readFileSync(process.argv[2],'utf8')):targets.map(([specie,mutazione])=>({specie,mutazione,previsione_autorizzata:true}));
// Optional argv[3] holds approved, active rows {s:species,m:mutation,a:authorized,e:excluded}.
const snapshot=process.argv[3]?JSON.parse(fs.readFileSync(process.argv[3],'utf8')):null;
async function exercise(targets,permissions,snapshot){
 const el=id=>document.getElementById(id);
 const change=(e,val,event='change')=>{e.value=val;e.dispatchEvent(new Event(event,{bubbles:true}))};
 const check=(ok,msg)=>{if(!ok)throw Error(msg)};
 const settle=async test=>{for(let i=0;i<100&&!test();i++)await new Promise(r=>setTimeout(r,10));check(test(),'Timed out')};
 const click=async id=>{el(id).click();await settle(()=>!el(id).disabled)};
 accessoValido=()=>true;leggi=async()=>[];v21LoadCatalogChoices=async()=>false;v22LoadGenSubjects=async()=>true;V22_GEN_SUBJECTS=[];
 el('app').classList.remove('hidden');el('app').style.display='block';
 for(const id of ['loginScreen','registerScreen','recoverAccountScreen','resetScreen','phoneAuthScreen'])toggle(id,false);
 v21AuthorizedRules=async()=>permissions;
 await apriPagina('genetica');v21OpenGeneticPanel('calcolo',true);
 const autosomal=[
   [[100,0,0],[50,50,0],[0,100,0]],[[50,50,0],[25,50,25],[0,50,50]],[[0,100,0],[0,50,50],[0,0,100]]
 ];
 const sexLinked=[
   [[50,0,0,50,0],[0,50,0,50,0]],[[25,25,0,25,25],[0,25,25,25,25]],[[0,50,0,0,50],[0,0,50,0,50]]
 ];
 const result=el('v34PairResult'),mg=el('v21GenMaschio'),fg=el('v21GenFemmina'),advanced=el('v34PairAdvanced');
 const select=(key,term,display=term)=>{
   change(el(key+'Search'),term,'input');
   const btn=[...el(key+'Suggestions').querySelectorAll('button')].find(x=>x.textContent===display);
   check(btn,'No suggestion: '+key+' '+term+' ('+el(key+'Suggestions').textContent+')');btn.click();
 };
 const summary=[];
 for(const [species,mutation,model,dosage] of targets){
   const tag=species+' '+mutation,rule=v21FindRule(species,mutation);
   check(rule?.inheritance===model&&rule.requiresExplicitGenotypes,tag+' rule');
   check(v21RuleAuthorized(rule,permissions),tag+' denied in snapshot');
   for(const sex of ['M','F'])check(v22KnownGenotype({specie:species,mutazione:mutation,portatore_di:mutation},rule,sex)==='?',tag+' unsafe inference');
   const display=obReadableMutationName(mutation,species);
   advanced.open=false;select('v21GenSpecie',species);
   select('v34PairM',mutation,display);select('v34PairF','Ancestrale');
   await click('v34PairCalculate');
   if(v34VariantGuide(species,mutation)){
     const choice=[...el('v34PairStatus').querySelectorAll('button')].find(b=>b.dataset.variant===mutation);
     check(choice&&!advanced.open,tag+' variant confirmation');choice.click();
   }
   check(advanced.open&&v21GenRule()===rule&&mg.value==='?'&&fg.value==='?',tag+' preselection '+el('v34PairStatus').textContent);
   check(el('v21GenRegolaInfo').textContent.includes(rule.note),tag+' scope missing');
   const confirmation=el('v21GenConfirmLineage');
   if(rule.lineageCheck){
     check(confirmation&&!confirmation.checked&&el('v21GenRegolaInfo').textContent.includes(rule.lineageCheck),tag+' explicit lineage');
   }else check(!confirmation,tag+' unexpected lineage requirement');
   const linked=model==='ZTX'||model==='SLR',aal=model==='AAL',mixed=model==='MTX';
   const blueVariants=species==='Amazzone fronte blu'?['blue3','blue4']:['blue2'];
   const male=mixed?['AA','Aa','aa','ZZ','ZmZ','ZmZm']:linked?['ZZ','ZmZ','ZmZm']:aal?['WT/WT',...blueVariants.flatMap(a=>['WT/'+a,a+'/'+a])]:['AA','Aa','aa'];
   const female=mixed?['AA','Aa','aa','ZW','ZmW']:linked?['ZW','ZmW']:male;
   for(const [field,expected] of [[mg,male],[fg,female]]){
     const opts=[...field.options].map(o=>o.value).sort();
     if(mixed)check([...field.options].every(o=>o.value==='?'||o.text.startsWith(o.value.startsWith('Z')?'Cromosoma Z':'Autosoma')),tag+' chromosome label');
     check(JSON.stringify(opts)===JSON.stringify(['?',...expected].sort()),tag+' unexpected genotype '+opts);
   }
   let routes=0,blocked=0;
   async function run(m,f,expected){
     const z=linked||(mixed&&m.startsWith('Z'));
     change(mg,m);change(fg,f);await click('v21GenCalcola');
     const msg=el('v21GenRisultato').textContent;
     if(!expected){check(obPaginaVisibile()==='genetica'&&msg&&result.querySelectorAll('tbody tr').length===0,tag+' must reject '+m+' x '+f+' '+msg);blocked++;return;}
     check(obPaginaVisibile()==='geneticaRisultato',tag+' route '+m+' x '+f+' '+msg);
     const trs=[...result.querySelectorAll('tbody tr')];
     const actual=trs.map(tr=>tr.cells[2].textContent+'='+tr.cells[4].textContent).sort().join(' ');
     check(expected===actual,tag+' probabilities '+m+' x '+f+': '+actual+' expected '+expected);
     const simple=result.querySelector('.v248-simple-result').textContent;
     check(result.textContent.includes(rule.note)&&result.textContent.includes(rule.source)&&!/(NaN|undefined)/.test(simple),tag+' missing fields');
     for(const tr of trs){
       const [sex,phenotype,g,carrier]=[...tr.cells].map(x=>x.textContent);
       if(z)check(sex===(g.endsWith('W')?'Femmina':'Maschio'),tag+' sex');
       if(dosage||(mixed&&!z)){
         const count=g==='Aa'?1:Number((['AR','ATX','MTX'].includes(model)?g==='aa':g==='AA'))*2;
         check(phenotype.startsWith(['Nessuna copia','Una copia','Due copie'][count])&&carrier==='—',tag+' dosage and no carrier');
         check(!/PORTATOR|MUTAT[OA]/.test(simple)&&simple.includes(phenotype.toUpperCase()),tag+' dosage only');
         check(v21Autosomal(m,f,mixed?"ATX":model,{...rule,doseLabels:null})===null,tag+' fail closed');
       }else if(model==='AD'){
         check(phenotype===(g==='aa'?'Non mutato':'Mutato')&&carrier==='—',tag+' dominant');
         if(g!=='aa')check(simple.includes(g==='Aa'?'ETEROZIGOTE':'OMOZIGOTE'),tag+' dominant zygosity');
       }else if(model==='AR'||model==='SLR'){
         check((carrier==='Portatore')===(g==='Aa'||g==='Zm/Z'),tag+' carrier '+g);
         check(/^Mutat/.test(phenotype)===['aa','ZmW','Zm/Zm'].includes(g),tag+' affected '+g);
       }
       if(!dosage&&model==='ID')check(phenotype===({aa:'Non mutato',Aa:'Singolo fattore',AA:'Doppio fattore'})[g]&&carrier==='—',tag+' dosage');
       if(species==='Cardellino'&&g==='Aa')check(simple.includes('GOLA BIANCA'),tag+' single factor label');
       if(model==='ZTX'||(mixed&&z))check(simple.includes(rule.scopeLabel.toUpperCase())&&(!/LUTINO/.test(simple)||/LUTINO/.test(rule.scopeLabel.toUpperCase())),tag+' wrong Z label');
       if(model==='ZTX'||(mixed&&z))check(carrier==='—'&&!/PORTATOR|MUTAT[OA]/.test(simple)&&phenotype.startsWith(['Nessuna','Una','Due'][(g.match(/Zm/g)||[]).length]),tag+' unwarranted phenotype');
       if(aal)check(carrier===(g.startsWith('WT/blue')?g.split('/')[1]:'No')&&!/ACQUAMARINA|AQUA/.test(simple),tag+' allele');
     }
     el('v34PairBack').click();await settle(()=>obPaginaVisibile()==='genetica');routes++;
   }
   if(rule.lineageCheck){
     await run(male[0],female[0],null);
     check(el('v21GenRisultato').textContent.includes('Conferma la linea'),tag+' lineage not checked');
     confirmation.click();
     v21AuthorizedRules=async()=>{confirmation.click();return permissions};
     await run(male[0],female[0],null);
     check(el('v21GenRisultato').textContent.includes('Selezione modificata'),tag+' stale confirmation');
     v21AuthorizedRules=async()=>permissions;
     confirmation.click();
   }
   for(const m of male)for(const f of female){
     const z=linked||(mixed&&m.startsWith('Z'));
     if(mixed&&m.startsWith('Z')!==f.startsWith('Z')){
       check(v22RowsFor(rule,m,f)===null,tag+' mixed chromosomes');
       await run(m,f,null);
       check(el('v21GenRisultato').textContent.includes('cromosomi diversi'),tag+' mixed warning');
       continue;
     }
     const vars=new Set([m,f].flatMap(g=>g.match(/blue\d/g)||[]));
     if(vars.size>1){await run(m,f,null);continue;}
     const a=[...vars][0]||blueVariants[0];
     const codes=z?['Z/Z','Zm/Z','Zm/Zm','ZW','ZmW']:aal?['WT/WT','WT/'+a,a+'/'+a]:['AA','Aa','aa'];
     const weights=z?sexLinked[['ZZ','ZmZ','ZmZm'].indexOf(m)][['ZW','ZmW'].indexOf(f)]:autosomal[codes.indexOf(m)][codes.indexOf(f)];
     const expected=codes.flatMap((g,i)=>weights[i]?[g+'='+weights[i]+'%']:[]).sort().join(' ');
     await run(m,f,expected);
   }
   await run('?',female[0],null);await run(male[0],'?',null);
   check(!v22RowsFor(rule,'invalid',female[0])&&!v22RowsFor(rule,male[0],'invalid'),tag+' invalid codes');
   v21AuthorizedRules=async()=>permissions.filter(p=>p.specie!==species||p.mutazione!==mutation);
   await run(male[0],female[0],null);
   v21AuthorizedRules=async()=>permissions;
   summary.push({species,mutation,routes,blocked});
 }
 let counters;
 if(snapshot){
   const catalog=snapshot.map((x,i)=>({mutation_id:String(i+1),specie:x.s,mutazione:x.m,previsione_autorizzata:x.a}));
   const classified=catalog.filter((x,i)=>snapshot[i].e).map(x=>({id:x.mutation_id,metadata:{genetic_management_v1:{state:'NON_CALCOLABILE',calculation_enabled:false,source:'test'}}}));
   const original=sb;
   try{
     sb={from(name){
       const rows=name==='ob_mutations'?classified:catalog;
       return {select(){return this},neq(){return this},not(){return this},contains(){return this},order(){return this},range(a,b){return {data:rows.slice(a,b+1)}}};
     }};
     await v239RenderManagement();
     const body=el('v239ManagementSummary').textContent;
     const fields=['637 / 689','Di cui 42','678 / 689','documentate: 41','da risolvere: 11'];
     const pending=[...el('v239ManagementSummary').querySelectorAll(':scope > details p')];
     check(pending.length===11&&pending.every(p=>p.querySelector('a[href^="https://"]')&&p.textContent.length>65),'Missing review or source');
     for(const x of snapshot.filter(x=>!x.a&&!x.e)){
       check(pending.some(p=>p.querySelector('b').textContent===x.s+' — '+x.m),x.s+' '+x.m+' not listed');
       check(!v21FindRule(x.s,x.m),x.s+' '+x.m+' leaked into rules');
     }
     check(fields.every(f=>body.includes(f)),'Coverage mismatch '+body.slice(0,250));
     counters=fields;
   }finally{sb=original}
 }
 return {summary,routes:summary.reduce((n,x)=>n+x.routes,0),blocked:summary.reduce((n,x)=>n+x.blocked,0),counters};
}
(async()=>{
 await new Promise(resolve=>dom.window.addEventListener('load',resolve,{once:true}));
 const result=await dom.window.eval('('+exercise.toString()+')('+JSON.stringify(targets)+','+JSON.stringify(replay)+','+JSON.stringify(snapshot)+')');
 assert.deepEqual(errors,[]);
 console.log(JSON.stringify({...result,permissionSource:process.argv[2]?'database replay':'fixture'}));
})().catch(err=>{console.error(err);process.exitCode=1}).finally(()=>dom.window.close());
