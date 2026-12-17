// Run inside the real app document with external requests blocked.
// Database boundaries use fixtures; navigation, input handlers and rendering are real.
module.exports = async function testCalculatorResults() {
  const checks = [];
  const check = (name, ok) => { checks.push({name, ok:!!ok}); if(!ok)throw new Error(name); };
  const el = id => document.getElementById(id);
  const change = e => e.dispatchEvent(new Event('change',{bubbles:true}));
  const type = (id,value) => {el(id).value=value;el(id).dispatchEvent(new Event('input',{bubbles:true}));};
  const wait = async predicate => {for(let i=0;i<80&&!predicate();i++)await new Promise(r=>setTimeout(r,10));check('Async action completed',predicate());};
  accessoValido=()=>true;
  leggi=async()=>[];
  v21LoadCatalogChoices=async()=>false;
  v22LoadGenSubjects=async()=>true;
  V22_GEN_SUBJECTS=[];
  el('app').classList.remove('hidden');el('app').style.display='block';
  for(const id of ['loginScreen','registerScreen','recoverAccountScreen','resetScreen','phoneAuthScreen'])toggle(id,false);
  const permissions=window.__qaPermissions;
  check('Permission fixture loaded',Array.isArray(permissions)&&permissions.length>500);
  v21AuthorizedRules=async()=>permissions;
  await apriPagina('genetica');v21OpenGeneticPanel('calcolo',true);
  const calc=async()=>{el('v34PairCalculate').click();await wait(()=>!el('v34PairCalculate').disabled);};
  const back=async()=>{el('v34PairBack').click();await wait(()=>obPaginaVisibile()==='genetica');};
  const labels=()=>[...el('v34PairResult').querySelectorAll('.v248-result-row b')].map(x=>x.textContent);
  const phenotype=(sex,name)=>{type('v34Pair'+sex+'Search',name);const b=[...el('v34Pair'+sex+'Suggestions').querySelectorAll('button')].find(x=>x.textContent.toLowerCase()===name.toLowerCase());check('Phenotype suggestion '+sex+' '+name,!!b);b.click();};
  const trait=(sex,name,state)=>{el('v34Pair'+sex+'Mode').value=state;change(el('v34Pair'+sex+'Mode'));el('v34Pair'+sex+'Trait').value=name;el('v34Pair'+sex+'Add').click();};
  const reset=sex=>{el('v34Pair'+sex+'Mode').value='unknown';change(el('v34Pair'+sex+'Mode'));};
  await calc();check('Missing parents stay on form with explanation',obPaginaVisibile()==='genetica'&&el('v34PairStatus').textContent.includes('Scegli'));
  type('v21GenSpecieSearch','cana');
  const speciesButton=[...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent==='Canarino');
  check('Species search offers canary',!!speciesButton);
  check('Species uses the subject selector style',speciesButton.classList.contains('ob-inline-suggestion')&&el('v21GenSpecieSearch').parentElement.classList.contains('ob-catalog-field')&&el('v21GenSpecie').hidden);
  const originalOptions=el('v21GenSpecie').options.length;
  const optionNode=el('v21GenSpecie').options[1];
  type('v21GenSpecieSearch','canar');
  check('Typing does not rebuild species options',el('v21GenSpecie').options.length===originalOptions&&el('v21GenSpecie').options[1]===optionNode);
  [...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent==='Canarino').click();
  check('Selected species appears immediately and suggestions close',el('v21GenSpecieSearch').value==='Canarino'&&el('v21GenSpecie').value==='Canarino domestico'&&el('v21GenSpecieSuggestions').hidden);
  check('Parent choices available synchronously',!el('v34PairMSearch').disabled&&!el('v34PairFSearch').disabled);
  type('v21GenSpecieSearch','cardell');
  check('Editing species clears prior selection',!el('v21GenSpecie').value&&el('v34PairMSearch').disabled);
  const card=[...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent==='Cardellino');
  check('Second species offered',!!card);card.click();
  check('Second species selected',el('v21GenSpecieSearch').value==='Cardellino');
  type('v21GenSpecieSearch','cana');
  [...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent==='Canarino').click();
  phenotype('M','Bianco recessivo');phenotype('F','Giallo intenso');
  check('Carrier certainty defaults to unknown',['M','F'].every(s=>el('v34Pair'+s+'Mode').value==='unknown'));
  await calc();
  check('Separate result page opens and hides form',obPaginaVisibile()==='geneticaRisultato'&&el('genetica').classList.contains('hidden'));
  check('Result heading receives focus',document.activeElement.id==='v34PairResultTitle');
  check('Pair summary has both parents',el('v34PairSummary').textContent==='♂ Bianco recessivo × ♀ Giallo intenso');
  check('Unknown parent yields two clearly conditional scenarios',el('v34PairResult').textContent.includes('Se il giallo non è portatore')&&el('v34PairResult').textContent.includes('Se il giallo è portatore'));
  check('Unknown scenarios contain 100%, 50%, 50%',labels().length===3&&labels().filter(x=>x.startsWith('100%')).length===1&&labels().filter(x=>x.startsWith('50%')).length===2);
  check('Plain-language yellow carrier outcome',labels().includes('100% — Gialli portatori di bianco recessivo'));
  check('Technical details start collapsed',[...el('v34PairResult').querySelectorAll('details')].every(x=>!x.open));
  check('Uncalculated intensity is disclosed',el('v34PairResult').textContent.includes('Caratteri non calcolati: Giallo intenso.'));
  await back();
  check('Back returns to calculator with parents preserved',!el('v21GenPanel_calcolo').classList.contains('hidden')&&el('v34PairMPhenotype').value==='Bianco recessivo'&&el('v34PairFPhenotype').value==='Giallo intenso');
  trait('F','Bianco recessivo','carrier');await calc();
  check('Known carrier yields only half white, half yellow carriers',labels().length===2&&labels().includes('50% — Bianchi recessivi')&&labels().includes('50% — Gialli portatori di bianco recessivo'));
  check('Known carrier has no conditional alternatives',!el('v34PairResult').textContent.includes('Se il giallo'));
  await back();trait('F','Bianco recessivo','absent');await calc();
  check('Known non-carrier yields all yellow carriers',JSON.stringify(labels())===JSON.stringify(['100% — Gialli portatori di bianco recessivo']));
  await back();
  check('Back preserves per-mutation evidence',v34PairData.F.traits.some(x=>x.name==='Bianco recessivo'&&x.state==='absent'));
  reset('F');phenotype('M','Giallo intenso');phenotype('F','Bianco recessivo');trait('M','Bianco recessivo','absent');await calc();
  check('Reciprocal white/yellow cross gives same outcome',JSON.stringify(labels())===JSON.stringify(['100% — Gialli portatori di bianco recessivo']));
  await back();reset('M');phenotype('M','Bianco recessivo');await calc();
  check('Two white parents yield all recessive white',labels().length===1&&labels()[0].startsWith('100%')&&labels()[0].toLowerCase().includes('bianco recessivo'));
  await back();phenotype('F','Giallo intenso');trait('F','Bianco recessivo','absent');
  const unknownOther=v34PairGenotype(v34PairSnapshot('F','Canarino domestico'),{mutation:'Opale',inheritance:'AR'},'F');
  check('Evidence does not leak across mutations',unknownOther.value==='?');
  trait('F','Avorio','carrier');
  check('Female cannot carry hidden sex-linked recessive',!!v34PairGenotype(v34PairSnapshot('F','Canarino domestico'),{mutation:'Avorio',inheritance:'SLR'},'F').error);
  reset('F');
  v21AuthorizedRules=async()=>[];await calc();
  check('Unauthorized predictions stay blocked',obPaginaVisibile()==='genetica'&&!labels().length&&el('v34PairStatus').textContent.includes('Non è ancora possibile'));
  v21AuthorizedRules=async()=>{throw new Error('offline fixture');};await calc();
  check('Network failure has retry explanation and enabled button',el('v34PairStatus').textContent.includes('connessione')&&!el('v34PairCalculate').disabled);
  let resolvePermissions;
  v21AuthorizedRules=()=>new Promise(resolve=>{resolvePermissions=resolve;});
  const pending=v34PairCalculate();phenotype('F','Giallo brinato');resolvePermissions(permissions);await pending;
  check('Changing inputs during lookup discards stale result',obPaginaVisibile()==='genetica'&&!v34PairData.resultReady&&!labels().length);
  const navigating=v34PairCalculate();v21OpenGeneticPanel('menu');resolvePermissions(permissions);await navigating;
  check('Leaving calculator during lookup does not reopen result',obPaginaVisibile()==='genetica'&&!el('v21GenMenu').classList.contains('hidden')&&!v34PairData.resultReady);
  v21AuthorizedRules=async()=>permissions;v21OpenGeneticPanel('calcolo',true);
  phenotype('F','Giallo intenso');
  V22_GEN_SUBJECTS=[{id:'fixture-m',specie:'Canarino',sesso:'Maschio',mutazione:'Bianco recessivo'},{id:'fixture-f',specie:'Canarino',sesso:'Femmina',mutazione:'Giallo intenso',portatore_di:'Bianco recessivo',portatore_origine:'DA_VERIFICARE'}];
  for(const [id,value] of [['v22GenMaschioSoggetto','fixture-m'],['v22GenFemminaSoggetto','fixture-f']]){el(id).replaceChildren(new Option('',''),new Option(value,value));el(id).value=value;change(el(id));}
  await calc();
  check('Unverified registered carrier remains conditional',labels().length===3&&el('v34PairResult').textContent.includes('Se il giallo'));
  await back();check('Registered pair preserved on return',el('v22GenMaschioSoggetto').value==='fixture-m'&&el('v22GenFemminaSoggetto').value==='fixture-f');
  for(const id of ['v22GenMaschioSoggetto','v22GenFemminaSoggetto']){el(id).value='';change(el(id));}
  V22_GEN_SUBJECTS=[];
  type('v21GenMutazioneSearch','bianco recessivo');
  [...el('v21GenMutazioneSuggestions').querySelectorAll('button')].find(x=>x.textContent.toLowerCase()==='bianco recessivo').click();
  el('v21GenMaschio').value='aa';change(el('v21GenMaschio'));el('v21GenFemmina').value='AA';change(el('v21GenFemmina'));
  el('v21GenCalcola').click();await wait(()=>!el('v21GenCalcola').disabled);
  check('Advanced calculator also opens internal page',obPaginaVisibile()==='geneticaRisultato'&&el('v34PairResult').querySelector('tbody tr')?.cells[2].textContent==='Aa');
  await back();
  v21CatalogCanaryNames=["Agata Rosso Mosaico","Agata Rosso Mosaico Tipo 1","Agata Rosso Mosaico Tipo 2","Nero Rosso Mosaico"];
  v34PairSync();
  const phenIndex=v34PairSearchIndex('Canarino domestico'),phenNode=el('v34PairMPhenotype').options[1];
  for(const q of ['a','ag','aga','agat','agata','agata r','agata ro','agata rosso']){type('v34PairMSearch',q);check('Typing reuses normalized index and stable options '+q,v34PairSearchIndex('Canarino domestico')===phenIndex&&el('v34PairMPhenotype').options[1]===phenNode);}
  phenotype('M','Agata Rosso Mosaico');phenotype('F','Agata Rosso Mosaico');
  check('Full phenotype uses white subject-style suggestions',el('v34PairMPhenotype').hidden&&el('v34PairMSearch').parentElement.classList.contains('ob-catalog-field'));
  reset('M');reset('F');el('v34PairMMode').value='carrier';change(el('v34PairMMode'));
  type('v34PairMTraitSearch','satin');const satin=[...el('v34PairMTraitSuggestions').querySelectorAll('button')].find(x=>v22Norm(x.textContent)==='satine');
  check('White Satiné carrier suggestion',satin?.classList.contains('ob-inline-suggestion'));satin.click();
  check('Selecting Satiné adds it automatically without button',v34PairData.M.traits.some(x=>v22Norm(x.name)==='satine'&&x.state==='carrier')&&el('v34PairMTraitSearch').value==='Satiné'&&el('v34PairMTrait').value==='Satiné');
  type('v34PairMTraitSearch','op');await calc();check('Unconfirmed typed carrier cannot silently be ignored',obPaginaVisibile()==='genetica'&&el('v34PairStatus').textContent.includes('Seleziona il portatore'));type('v34PairMTraitSearch','satin');[...el('v34PairMTraitSuggestions').querySelectorAll('button')].find(x=>v22Norm(x.textContent)==='satine').click();
  await calc();
  check('Agata Satiné uses allele result, not independent factors',obPaginaVisibile()==='geneticaRisultato'&&el('v34PairResult').textContent.includes('50% — Con mutazione Satiné')&&!el('v34PairResult').textContent.includes('allele')&&el('v34PairResult').textContent.includes('Rosso, mosaico e altri fattori non sono calcolati'));
  await back();check('Full phenotype retained',el('v34PairMPhenotype').value==='Agata Rosso Mosaico'&&el('v34PairFPhenotype').value==='Agata Rosso Mosaico'&&el('v34PairMTraitSearch').value==='Satiné');
  [...el('v34PairMList').querySelectorAll('button')].find(b=>b.textContent.includes('Aggiungi')).click();type('v34PairMTraitSearch','opale');[...el('v34PairMTraitSuggestions').querySelectorAll('button')].find(b=>b.textContent==='Opale').click();check('Multiple carriers remain in white fields',v34PairData.M.traits.length===2&&el('v34PairMTraitSearch').value==='Opale'&&el('v34PairMList').querySelector('input').value==='Satiné');reset('M');
  check('Mosaic categories readable without bare numbers',obReadableMutationName('Agata Rosso Mosaico Tipo 1','Canarino domestico').includes('categoria femminile')&&obReadableMutationName('Agata Rosso Mosaico Tipo 2','Canarino domestico').includes('categoria maschile'));
  check('Blue variants do not invent a color distinction',obReadableMutationName('Blu 1','Agapornis fischeri').includes('aspetto identico')&&obReadableMutationName('Blu 2','Agapornis fischeri').includes('aspetto identico'));
  check('Yellowface has visible explanation',obReadableMutationName('Faccia Gialla Tipo 1','Ondulato di colore').includes('giallo limone'));
  type('v21GenSpecieSearch','Agapornis fischeri');
  [...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent==='Agapornis fischeri').click();
  type('v34PairMSearch','blu');const unknown=[...el('v34PairMSuggestions').querySelectorAll('button')].find(x=>x.textContent===v34BlueUnknown);
  check('Unknown blue option available without guessing',!!unknown);unknown.click();phenotype('F','Ancestrale');
  await calc();check('Unknown blue yields conditional family outcomes',obPaginaVisibile()==='geneticaRisultato'&&labels().includes('100% — Ancestrali portatori di Blu')&&labels().includes('50% — Ancestrali portatori di Blu')&&labels().includes('50% — Blu o Parblue, secondo la variante')&&el('v34PairResult').textContent.includes('variante genetica precisa non è conosciuta'));
  await back();
  trait('F','Blu 1','carrier');await calc();check('Known blue carrier yields only one family scenario',obPaginaVisibile()==='geneticaRisultato'&&labels().length===2&&labels().every(x=>x.startsWith('50%')));
  await back();reset('F');
  v21AuthorizedRules=async()=>[];await calc();check('Unknown blue cannot bypass authorization',obPaginaVisibile()==='genetica'&&!labels().length);v21AuthorizedRules=async()=>permissions;
  phenotype('F',v34BlueUnknown);await calc();check('Unverified blue x blue stays blocked',obPaginaVisibile()==='genetica'&&!labels().length);
  type('v21GenSpecieSearch','cardell');[...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent==='Cardellino').click();
  phenotype('M','Bruno');phenotype('F','Ancestrale');await calc();
  check('Bruno male x ancestral female resolves sex-linked genotype automatically',obPaginaVisibile()==='geneticaRisultato'&&labels().length===2&&labels().every(x=>x.startsWith('50%'))&&labels().some(x=>/maschi.*portatori di bruno/i.test(x))&&labels().some(x=>/femmine.*bruno/i.test(x)));
  await back();phenotype('M','Ancestrale');phenotype('F','Bruno');await calc();
  check('Unknown ancestral male carrier yields conditional sex-linked scenarios',obPaginaVisibile()==='geneticaRisultato'&&el('v34PairResult').textContent.includes('Se il maschio non è portatore di Bruno')&&el('v34PairResult').textContent.includes('Se il maschio è portatore di Bruno'));
  await back();
  for(const rule of V21_GENETIC_RULES.filter(r=>r.inheritance==='SLR')){
    const p={subject:{mutazione:'Ancestrale'},traits:[]};
    check('Ancestral female has no hidden Z allele '+rule.species+' '+rule.mutation,v34PairGenotype(p,rule,'F').value==='ZW');
    check('Ancestral male remains unknown '+rule.species+' '+rule.mutation,v34PairGenotype(p,rule,'M').value==='?');
  }
  type('v21GenSpecieSearch','cana');[...el('v21GenSpecieSuggestions').querySelectorAll('button')].find(x=>x.textContent==='Canarino').click();
  for(const species of ['Kakariki di Forbes','Kakariki fronte rossa','Parrocchetto monaco','Cyanoramphus forbesi','Myiopsitta monachus'])for(const name of ['Blu 1','Blu 2'])check('Numbered blue explained '+species+' '+name,obReadableMutationName(name,species).includes('tonalità non identificata dal numero'));
  check('Amazona code explained',obReadableMutationName('Perlato (SL Ino2)','Amazona autumnalis').includes('recessiva legata al sesso'));
  check('Embedded mosaic category retains other text',obReadableMutationName('Agata Rosso Mosaico Tipo 1','Canarino').includes('categoria femminile'));
  check('FOI matches readable mosaic to its original category',obMutationDisplayMatches('Agata Rosso Mosaico — categoria femminile','Agata Rosso Mosaico Tipo 1','Canarino')&&!obMutationDisplayMatches('Agata Rosso Mosaico — categoria femminile','Agata Rosso Mosaico Tipo 2','Canarino'));
  check('FOI matches readable blue without merging distinct alleles',obMutationDisplayMatches(obReadableMutationName('Blu 1','Agapornis fischeri'),'Blu 1','Agapornis fischeri')&&!obMutationDisplayMatches(obReadableMutationName('Blu 1','Agapornis fischeri'),'Blu 2','Agapornis fischeri'));
  // All existing models still render correctly in compact and detailed modes.
  let rules=0,crosses=0,blocked=0;
  const target=document.createElement('div');
  for(const rule of V21_GENETIC_RULES){
    for(const m of v21Options(rule.inheritance,'M',rule))for(const f of v21Options(rule.inheritance,'F',rule)){
      const rows=v22RowsFor(rule,m.v,f.v);if(!rows){blocked++;continue;}
      if(Math.abs(rows.reduce((n,r)=>n+r.p,0)-1)>1e-9)throw new Error('Probability sum');
      for(const compact of [false,true]){
        v21RenderCalc(rows,rule,target,[],compact);
        const trs=[...target.querySelectorAll('tbody tr')],names=[...target.querySelectorAll('.v248-result-row b')];
        if(trs.length!==rows.length||names.length!==rows.length||rows.some((r,i)=>trs[i].cells[2].textContent!==r.genotype||trs[i].cells[4].textContent!==v21Pct(r.p)||/undefined|NaN/.test(names[i].textContent)))throw new Error('Renderer mismatch '+rule.mutation);
      }
      crosses++;
    }
    rules++;
  }
  check('All registry rules and both renderers verified',rules===559&&crosses===5350&&blocked===4330);
  v34PairInvalidate();await apriPagina('geneticaRisultato');
  check('Missing transient result returns to genetics menu',obPaginaVisibile()==='genetica'&&!el('v21GenMenu').classList.contains('hidden'));
  v21OpenGeneticPanel('calcolo',true);phenotype('M','Bianco recessivo');phenotype('F','Giallo intenso');trait('F','Bianco recessivo','absent');await calc();
  return {checks,rules,crosses,blocked};
};
