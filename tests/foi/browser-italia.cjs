// Run from the repository root with a local, anonymous catalogue export as argument.
// Uses the app markup and scripts. No live account, bird records or database writes.
const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const input=process.argv[2];
if(!input)throw Error('Indicare la cartella dei dati di prova in formato JSON.');
const html=fs.readFileSync('index.html','utf8');
const db={};
for(const table of ['taxa','breeds','mutations','exhibition_variants','taxon_forms','standard_versions','standard_criteria','sources','judging_sheet_templates','judging_sheet_fields']){
 const name='ob_'+table;
 db[name]=JSON.parse(fs.readFileSync(input+'/'+name+'.json','utf8'));
}
let browser;
(async()=>{
 let scripts=0;
 for(const match of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)){
  if(/\bsrc=|type=["'](?:module|application\/)/i.test(match[1]))continue;
  new vm.Script(match[2]);scripts++;
 }
 console.log('Script analizzati',scripts);
 browser=await chromium.launch({executablePath:process.env.CHROMIUM||chromium.executablePath(),headless:true});
 const page=await browser.newPage({viewport:{width:390,height:844},serviceWorkers:'block',locale:'it-IT'});
 page.setDefaultTimeout(4500);
 const errors=[];
 page.on('pageerror',e=>{errors.push(e.message);console.error('pageerror',e.stack?.slice(0,470))});
 page.on('console',e=>{if(e.type()==='warning'&&/^(Scheda di giudizio|Lettura standard|Standard documentali|Catalogo schede FOI)/i.test(e.text()))console.log(e.text().slice(0,200))});
 await page.route('**/*',r=>r.request().resourceType()==='document'&&r.request().url()==='http://127.0.0.1/foi-test'?r.fulfill({status:200,contentType:'text/html; charset=UTF-8',body:html}):r.abort());
 await page.addInitScript(()=>{window.__MYAGARI_INIT_STARTED=true});
 await page.goto('http://127.0.0.1/foi-test');
 const setup=await page.evaluate(async db=>{
  window.fixtures=db;
  for(const name of ['ob_phenotype_components','ob_app_genetic_catalog_v1','ob_canary_color_combinations','ob_canarino_catalogo_selettore_v2'])db[name]=[];
  sb={from(name){
   if(!db[name]&&name!=='schede_giudizio')throw Error('Tabella non autorizzata '+name);
   let rows=db[name]||[],columns='*';
   // La risposta contiene solo le colonne selezionate, anche nelle proiezioni JSON.
   const project=row=>{
    if(columns==='*')return row;
    const out={};
    for(const expr of columns.split(',')){
     const [alias,value]=expr.trim().split(':');
     const path=(value||alias).split('->');
     out[alias]=path.reduce((r,k)=>r?.[k],row)??null;
    }
    return out;
   };
   const q={select(cols='*'){columns=cols;return q},eq(k,v){rows=rows.filter(r=>r[k]===v);return q},
    is(k,v){rows=rows.filter(r=>r[k]===v);return q},
    in(k,values){rows=rows.filter(r=>values.includes(r[k]));return q},
    order(k){rows=[...rows].sort((a,b)=>a[k]===b[k]?0:a[k]<b[k]?-1:1);return q},
    range(start,end){rows=rows.slice(start,end+1);return q},
    then(resolve){resolve({data:rows.map(project),error:null})}};
   return q;
  }};
  // Show just the existing FOI screen and the app's native judge modal.
  const screen=$('standardFOI'),modal=$('v19JudgingModal');
  for(const node of [...document.body.children]){
   if(!node.contains(screen)&&!node.contains(modal)&&!['STYLE','SCRIPT','LINK'].includes(node.tagName))node.hidden=true;
  }
  for(let el=screen;el&&el!==document.body;el=el.parentElement){
   el.hidden=false;el.classList.remove('hidden');
   for(const sibling of el.parentElement.children)if(!sibling.contains(screen)&&!sibling.contains(modal)&&!['STYLE','SCRIPT','LINK'].includes(sibling.tagName))sibling.style.display='none';
  }
  if(!window.OB_CATALOG_HELPERS)attivaSuggerimentiSoggetti();
  await obLoadStandardLibrary();
  return [obStandardLibrary?.versions.length,obStandardLibrary?.breeds.size,obStandardLibrary?.mutations.size,obStandardLibrary?.taxa.size];
 },db);
 console.log('Catalogo',setup);
 async function lookup(name){
  await page.locator('#obStandardSpecies').fill(name);
  await page.locator('#standardFOI button[onclick="obSearchStandard()"]').click();
  await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(()=>resolve()))));
  return page.locator('#standardFOI').innerText();
 }
 // UI_CASES
 assert.deepEqual(setup,[202,40,689,458]);
 const checks84=await page.evaluate(async()=>{
  const c=obStandardLibrary,root=$('obStandardDetail'),errors=[];
  const search=async term=>{
   $('obStandardSpecies').value=term;obStandardInputChanged('Species');await obSearchStandard();
   await new Promise(resolve=>setTimeout(resolve,0));
   return [root.querySelector('h3')?.textContent,root.querySelectorAll('table').length];
  };
  let aliases=0;
  for(const b of c.breeds.values()){
   const [title,count]=await search('Canarino '+b.name);
   if(!title||count!==(b.name==='Timbrado Spagnolo'?0:1))errors.push(['base',b.name]);
   const names=new Set([b.name,...(b.aliases||[]),...obFOIBreedAliases(b)]);
   for(const name of names){
    const [actual,tables]=await search(name);
    if(title!==actual||tables!==count)errors.push(['razza',name,actual]);
    if(name!==b.name)aliases++;
   }
  }
  for(const [term,title,hasCodes] of [['Timbrado Classico','Classico',true],['Timbrado Spagnolo Floreado','Floreado',false],
   ['Canarino da canto Timbrado Español Floreado','Floreado',false],['Canarino Timbrado Classico','Classico',true]]){
   const [h,n]=await search(term);
   if(h!=='Timbrado Spagnolo · '+title||n||!root.textContent.includes('ratificato')||
     !!root.querySelector('[data-foi-canary]')!==hasCodes||(!hasCodes&&/Singolo C2|Stamm C1|Coppia C3/.test(root.textContent)))errors.push(['Timbrado',term]);
  }
  for(const [term,breed,variant] of [['boss','Bossu Belga',''],['timbrado flo','Timbrado Spagnolo','Floreado'],['fife','Fife Fancy','']]){
   $('obStandardSpecies').value=term;obStandardInputChanged('Species');obStandardSuggest('Species');
   const btn=$('obStandardSpeciesHints').querySelector('[data-foi-breed-hint]');
   btn?.click();
   if(!btn||$('obStandardSpecies').value!=='Canarino'||$('obStandardBreed').value!==breed||$('obStandardMutation').value!==variant)errors.push(['suggerimento',term]);
   await obSearchStandard();await new Promise(r=>setTimeout(r,0));
   if(!root.querySelector('h3'))errors.push(['apertura',term]);
  }
  $('obStandardSpecies').value='Canarino';obStandardInputChanged('Species');
  $('obStandardBreed').value='Timbrado Spagnolo';obStandardSuggest('Mutation',true);
  const variants=[...$('obStandardMutationHints').children];
  if(!['Classico','Floreado'].every(n=>variants.some(e=>e.textContent===n)))errors.push('menu Timbrado');
  variants.find(e=>e.textContent==='Floreado')?.click();await obSearchStandard();
  if(!root.querySelector('h3')?.textContent.endsWith('· Floreado')||root.querySelector('[data-foi-canary]'))errors.push('scelta Floreado');
  $('obStandardSpecies').value='Timbrado Spagnolo';obStandardInputChanged('Species');
  $('obStandardMutation').value='Classico';await obSearchStandard();
  if(!root.querySelector('h3')?.textContent.endsWith('· Classico')||!root.querySelector('[data-foi-canary]'))errors.push('ricerca separata');
  await search('Bossù');
  const box=root.querySelector('[data-foi-bossu84]');
  if(box?.querySelectorAll('details').length!==6||!box?.textContent.includes('minimo 17 cm')||root.textContent.includes('ZAMPE -'))errors.push('sintesi Bossù');
  const wrong=structuredClone(c.versions.find(v=>v.is_current&&v.title==='Standard FOI - Bossu Belga'));
  const original=fixtures.ob_standard_criteria.filter(x=>x.standard_version_id===wrong.id);
  if(!obFOIBossu84(wrong,original)||obFOIBossu84(wrong,original.slice(1)))errors.push('criteri Bossù');
  wrong.metadata.foi_italia_pdf_block34.sha256='incompatibile';
  if(obFOIBossu84(wrong,original))errors.push('fonte Bossù');
  const expected=['12–15,16–24,25–36','9–12,13–18,19–27','6–8,9–12,13–18','6–8,9–12,13–18','9–15,16–21,22–27','9–15,16–21,22–27',...Array(4).fill('6–8,9–12,13–18')];
  let tours=0;
  for(const term of ['Malinois Waterslager','Canarino da canto Malinois','Malinois bianco','Canarino bianco Malinois']){
   await search(term);
   if(term.includes('bianco')&&root.querySelector('[data-foi-canary]'))errors.push('categorie non confermate');
   const guide=root.querySelector('[data-foi-tours84]'),select=guide?.querySelector('select');
   if(select?.options.length!==10||root.querySelector('[data-foi-white84]')?.open!==term.includes('bianco')||
    !guide.textContent.includes('N.C.')||!root.textContent.includes('30%')){errors.push(['Malinois',term]);continue;}
   for(let i=0;i<10;i++){
    select.selectedIndex=i;select.dispatchEvent(new Event('change'));
    if([...guide.querySelectorAll('li')].map(li=>li.textContent.split(' ')[2]).join()!==expected[i])errors.push(['fasce',term,i]);
    tours++;
   }
  }
  const doc=structuredClone(c.versions.find(obFOIMalinois84));
  doc.metadata.foi_italia_pdf_block34.sha256='incompatibile';
  if(obFOIMalinois84(doc))errors.push('fonte Malinois');
  for(const term of ['Canarino bianco recessivo','Bossù inesistente','Malinois bianco altro','Cardellino','Canarino giallo intenso']){
   await search(term);
   if(root.querySelector('[data-foi-tours84],[data-foi-bossu84],[data-foi-white84]'))errors.push(['isolamento',term]);
  }
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {breeds:c.breeds.size,aliases,tours,errors};
 });
 console.log('Ricerca per razza e fasce di canto',JSON.stringify(checks84));
 assert.equal(checks84.breeds,40);assert.ok(checks84.aliases>=30);assert.equal(checks84.tours,40);assert.deepEqual(checks84.errors,[]);
 const qa92=await page.evaluate(async()=>{
  const errors=[],fail=(...s)=>{if(errors.length<16)errors.push(s)};
  const c=obStandardLibrary,stats={records:0,forms:0,aliases:0,poses:0,changed:0,nominal:0,unpaired:0,guards:0,opened:0},probes=[];
  const change=(node,value,event='change')=>{node.value=value;node.dispatchEvent(new Event(event,{bubbles:true}));};
  const settle=async()=>{for(let i=0;i<32;i++)await Promise.resolve()};
  const result=$('obStandardDetail'),root=$('obStandardResults');
  async function search(s){
   $('obStandardSpecies').value=s;obStandardInputChanged('Species');await obSearchStandard();await settle();
  }
  for(const [id,d] of Object.entries(obFOIPages92)){
   const version=c.versions.find(v=>v.id===id),t=c.taxa.get(d.id);
   if(!version||!t||!obFOIExtract87(version)){fail('riferimento',d.name);continue;}
   stats.records++;
   await search(d.name);
   if(!result.children.length&&root.querySelector('button'))await obOpenStandard(id);
   const area=result.querySelector('[data-foi-size92]');
   if(area?.dataset.foiSize92!==t.id||!area.textContent.includes(d.pose)||!area.textContent.includes(d.file))fail('dimensioni',d.name);
   const mismatch=!!(d.row&&d.length&&d.length!==d.row[3]);
   if(mismatch!==(area?.dataset.foiCompare92==='diversa'))fail('scarto',d.name);
   if(d.pose.includes('°'))stats.poses++;
   if(mismatch)stats.changed++;
   else if(!d.row||!d.length)stats.unpaired++;
   else stats.nominal++;
   const original=fixtures.ob_judging_sheet_templates.find(x=>x.is_current&&x.taxon_id===t.id&&v3092OfficialTemplate(x)&&x.metadata?.foi_italia_op_table53);
   const altered=structuredClone(original);
   altered.metadata.foi_italia_op_table53.sha256='altro';
   if(obFOICompare92(document.createDocumentFragment(),t,[altered],d)||
      obFOICompare92(document.createDocumentFragment(),{...t,id:'errato'},[original],d)||
      obFOIExtract87({...version,is_current:false}))fail('protezione',d.name);
   stats.guards+=3;
   for(const [name,pg,txt,aliases] of d.forms){
    await search(d.name+' '+name);
    const panel=result.querySelector('[data-foi-extract87]');
    if(panel?.dataset.foiExtract87!==name||!panel.textContent.includes(txt)||!panel.textContent.includes('pag. '+pg)||
        !panel.textContent.includes(d.file)||result.querySelectorAll('table').length!==1||result.querySelector('[data-foi-size92]'))fail('profilo',d.name,name);
    for(const alias of aliases){
     if(obFOIFind87(d,alias)?.selected?.[0]!==name)fail('alias',d.name,alias);stats.aliases++;
    }
    stats.forms++;
   }
  }
  const browse=$('obFOIBrowse96'),input=browse.querySelector('input'),[group,scope,taxon,items]=browse.querySelectorAll('select'),open=browse.querySelector('button');
  const filter=text=>change(input,text,'input');
  if(browse.hidden||taxon.options.length!==459||!open.disabled)fail('catalogo',taxon.options.length);
  for(const [key,n] of [['1',120],['2',338]]){
   change(scope,key);if(taxon.options.length!==n+1||!open.disabled)fail('filtro gruppo',key,taxon.options.length);
  }
  const counts=[];
  for(const opt of [...group.options].slice(1)){
   change(group,opt.value);counts.push(taxon.options.length-1);
  }
  if(counts.join()!=='0,0,41,297')fail('sezioni',counts);
  change(group,'0');change(scope,'0');
  filter('lutino');const lutino=taxon.options.length-1;
  if(lutino<5||!open.disabled||items.options.length!==1)fail('filtro lutino');
  for(const [term,title,marker] of [
   ['Gloster','Canarino','Gloster'],['Giallo intenso','Canarino','Giallo intenso'],['Lutino','Nymphicus hollandicus','Remiganti bianche'],
   ['Opalino verde','Neophema pulchella','60%'],['Parrocchetto monaco','Myiopsitta monachus','29 cm'],['Crociere','Loxia curvirostra','Riflessi arancioni']
  ]){
   browse.open=true;filter(term);
   const option=[...taxon.options].find(o=>o.value!==''&&o.textContent.toLowerCase().includes(title.toLowerCase()));
   if(!option){fail('nome nel filtro',term,title,[...taxon.options].slice(0,3).map(o=>o.text));continue;}
   change(taxon,option.value);
   const select=[...items.options].find(o=>o.value!==''&&o.textContent.toLowerCase().startsWith(term.toLowerCase()));
   if(select)change(items,select.value);
   open.click();await settle();
   if(browse.open||!(root.textContent+result.textContent).toLowerCase().includes(marker.toLowerCase()))fail('apertura dal filtro',term,root.textContent.slice(0,49),result.textContent.slice(0,64));
   stats.opened++;
  }
  filter('test senza corrispondenze');if(!open.disabled||!taxon.disabled||items.options.length!==1)fail('reset');filter('');
  await search('Psittacula krameri cannella blu');
  if(result.querySelector('table,[data-foi-extract87]')||!result.textContent.includes('solo la sottospecie manillensis'))fail('scelta forma');
  await search('Psittacula krameri manillensis');
  if(!result.querySelector('[data-foi-browse87]')||result.querySelectorAll('button').length<7)fail('alternative manillensis');
  for(const s of ['Parrocchetto dal collare turchese','Psittacula krameri opalino']){
   await search(s);if(!root.querySelector('[data-foi-draft92]')||result.querySelector('table'))fail('bozza',s,root.textContent.slice(0,128));
  }
  for(const s of ['Psittacula krameri borealis cannella blu','Parrocchetto monaco calita blu','Platycercus eximius diemenensis cannella','Neophema splendida mutazione non presente']){
   await search(s);if(result.querySelector('[data-foi-extract87],[data-foi-size92]'))fail('altra forma',s);
  }
  const prev=leggi;
  try{
   obStandardLibrary=null;
   for(const [species,mutation,form,expected] of [
    ['Myiopsitta monachus','Blu','','Blu'],['Psittacula krameri','Cannella blu','manillensis','Manillensis cannella blu'],
    ['Psittacula krameri','Cannella blu','borealis',null],['Platycercus eximius','Cannella','diemenensis',null],
    ['Neophema pulchella','Opalino verde','','Opalino verde'],['Neophema splendida','Albino','','Albino'],['Neopsephotus bourkii','','',null]
   ]){
    const fixture={id:'anon',specie:species,mutazione:mutation,forma:form};leggi=async name=>name==='soggetti'?[fixture]:[];
    await v19ApriSchedaGiudizio(fixture.id);
    const container=$('v19JudgingContent');
    const check=mode=>{
     const shown=container.querySelector('[data-foi-bird87] [data-foi-extract87]');
     if((shown?.dataset.foiExtract87||null)!==expected)fail('soggetto',mode,species,form,shown?.dataset.foiExtract87||'');
     if(!mutation&&!container.querySelector('[data-foi-size92]'))fail('confronto in scheda',mode,species);
    };
    check('storico');$('v19JudgeNew').click();check('nuovo');
    const points=$('v19JudgingRows')?.querySelector('input'),menu=container.querySelector('[data-foi-browse87] select');
    if(expected&&points&&menu){points.value='2';change(menu,'0');if(points.value!=='2')fail('punteggi');}
    v19ChiudiSchedaGiudizio();
   }
  }finally{obStandardLibrary=c;leggi=prev;}
  const cages={},dims={'1':[356,165,307],'2':[510,245,460],'3':[650,305,610]};
  const panel=document.createElement('div');
  for(const row of c.index69){
   panel.replaceChildren();
   obFOIRecord69(panel,row);
   const code=row[6],block=panel.querySelector('[data-foi-cage92]');
   const label=row[8]?'conflitto':code;
   cages[label]=(cages[label]||0)+1;
   if(row[8]||code==='G.P.'){if(block)fail('gabbia non deducibile',row[0]);continue;}
   if(block?.dataset.foiCage92!==code||dims[code].some(n=>!block.textContent.includes(n+' mm')))fail('gabbia',row[0]);
  }
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {stats,cages,lutino,errors};
 });
 console.log('Standard FOI 92–96',JSON.stringify(qa92));
 assert.deepEqual(qa92.errors,[]);

 assert.deepEqual(qa92.stats,{records:86,forms:87,aliases:70,poses:82,changed:20,nominal:63,unpaired:3,guards:258,opened:6});
 assert.deepEqual(qa92.cages,{'1':265,'2':269,'3':121,'G.P.':112,conflitto:9});
 const audit87=await page.evaluate(async()=>{
  const errors=[],library=obStandardLibrary,full=Object.entries(obFOIPages87);
  let rows=0,sections=0,dates=0,guards=0,aliases=0,forms=0,birds=0;
  const fail=(...s)=>{if(errors.length<10)errors.push(s)};
  const search=async term=>{
   $('obStandardSpecies').value=term;obStandardInputChanged('Species');await obSearchStandard();
   for(let j=0;j<20;j++)await Promise.resolve();
   return $('obStandardDetail');
  };
  for(const [id,d] of full){
   const version=library.versions.find(v=>v.id===id),t=library.taxa.get(d.id);
   if(obFOIExtract87(version)!==d){fail('identità',d.name);continue;}
   const copy=structuredClone(version);
   (copy.metadata.foi_italia_pdf_block35||copy.metadata.foi_italia_pdf_block34).sha256='errata';
   const foreign=new Map(library.sources);foreign.set(d.ref,{...foreign.get(d.ref),organization_id:'ALTRO'});
   for(const test of [obFOIExtract87(copy),obFOIExtract87({...version,is_current:false}),obFOIReference87(version,{...t,scientific_name:'altro'},library.sources),obFOIReference87(version,t,foreign)]){
    if(test)fail('fonte',d.name);guards++;
   }
   const root=await search(d.name);
   if(d.year){
    if(!root.textContent.includes('Elaborazione CTN IEI del '+d.year[0])||root.textContent.includes('Data della redazione da verificare'))fail('data',d.name);
    dates++;
   }
   if(d.info.length){
    const panel=root.querySelector('[data-foi-info87]');
    if(panel?.dataset.foiInfo87!==t.id||d.info.some(([label,text])=>!panel.textContent.includes(text)))fail('paragrafi',d.name);
    sections+=d.info.length;
   }
   if(!d.forms.length)continue;
   forms++;
   for(const [name,pg,text,other,warning] of d.forms){
    const r=await search(d.name+' '+name),out=r.querySelector('[data-foi-extract87]');
    if(out?.dataset.foiExtract87!==name||!out.textContent.includes(text)||!out.textContent.includes('pag. '+pg)||
       !out.textContent.includes(d.file)||!!out.querySelector('a[href*="bozze"]')!==(warning==='fulvo')||
       r.querySelectorAll('table').length!==((t.group_code==='EFI'||d.name==='Melopsittacus undulatus')?2:1))fail('voce',d.name,name,r.textContent.slice(0,53));
    if(d.name==='Melopsittacus undulatus'&&/^(Ciuffo |Hagoromo)/.test(name)!==r.textContent.includes('arricciato e ciuffato'))fail('scheda',name);
    for(const alias of other){
     if(obFOIFind87(d,alias)?.selected?.[0]!==name)fail('alias',d.name,alias);aliases++;
    }
    rows++;
   }
   const wrong=await search(d.name+' mutazione non censita');
   if(wrong.querySelector('[data-foi-extract87],[data-foi-info87]'))fail('abbinamento non trovato',d.name);
  }
  for(const q of ['Calopsitta pezzato','Ondulato di colore opalino','Calopsitta perlato']){
   const root=await search(q),menu=root.querySelector('[data-foi-browse87] select');
   if(root.querySelector('table,[data-foi-extract87]')||!menu||menu.value||menu.options.length<3)fail('scelta',q);
  }
  const panel=await search('Ondulato di colore'),widget=panel.querySelector('[data-foi-browse87]');
  const filter=widget.querySelector('input'),menu=widget.querySelector('select');
  filter.value='Arcobaleno';filter.dispatchEvent(new Event('input'));
  if(menu.options.length!==6||menu.value)fail('filtro arcobaleno');
  menu.selectedIndex=1;menu.dispatchEvent(new Event('change'));
  widget.querySelector('button').click();
  for(let j=0;j<35;j++)await Promise.resolve();
  if(!panel.querySelector('[data-foi-extract87]')?.textContent.includes('penalizzato'))fail('apertura dal filtro');
  const previous=leggi;
  try{
   obStandardLibrary=null;
   for(const [species,mutation,expected] of [['Nymphicus hollandicus','Lutino','Lutino'],['Padda','Feo','Feo'],['Diamante bavetta','Ino','Ino'],['Ondulato di colore','Opalino verde','Opalino verde']]){
    const fixture={id:'anon',specie:species,razza:species.startsWith("Ondulato")?"Ondulato di colore":"",mutazione:mutation};
    leggi=async name=>name==='soggetti'?[fixture]:[];
    await v19ApriSchedaGiudizio(fixture.id);
    const guide=$('v19JudgingContent').querySelector('[data-foi-bird87]');
    if(guide?.querySelector('[data-foi-extract87]')?.dataset.foiExtract87!==expected)fail('scheda senza catalogo',species,v19JudgeAuto?.template?.title);
    if(guide){
     const before=JSON.stringify(v19JudgeAuto),picker=guide.querySelector('select');
     picker.selectedIndex=1;picker.dispatchEvent(new Event('change',{bubbles:true}));
     if(JSON.stringify(v19JudgeAuto)!==before)fail('consultazione',species);
    }
    const pick=$('v19EFIGrid');
    if(pick&&!pick.value)pick.selectedIndex=1;
    $('v19JudgeNew').click();
    const sheet=$('v19JudgingContent').querySelector('[data-foi-bird87]');
    if(sheet?.querySelector('[data-foi-extract87]')?.dataset.foiExtract87!==expected)fail('nuova scheda',species);
    else{
     const input=$('v19JudgingRows').querySelector('input'),choice=sheet.querySelector('select');
     input.value='3';choice.selectedIndex=2;choice.dispatchEvent(new Event('change'));
     if(input.value!=='3'||!sheet.querySelector('select').value)fail('punti modificati',species);
    }
    v19ChiudiSchedaGiudizio();birds++;
   }
   const fixture={id:'anon',specie:'Ondulato',mutazione:'Opalino verde'};
   leggi=async name=>name==='soggetti'?[fixture]:[];
   await v19ApriSchedaGiudizio(fixture.id);
   if($('v19JudgingContent').querySelector('[data-foi-bird87]')||$('v19EFIGrid')?.value!==''||v19JudgeAuto.gridChoices?.length!==6)fail('ondulato senza razza');
   const variant=v19JudgeAuto.gridChoices.find(r=>v3092Meta(r.template).grid_code==='C');
   $('v19EFIGrid').value=variant.template.id;$('v19JudgeNew').click();
   if($('v19JudgingContent').querySelector('[data-foi-bird87] [data-foi-extract87]')?.dataset.foiExtract87!=='Opalino verde')fail('scelta esplicita C');
   v19ChiudiSchedaGiudizio();
  }finally{obStandardLibrary=library;leggi=previous;}
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {docs:full.length,forms,sections,rows,aliases,dates,guards,birds,errors};
 });
 console.log('Fascicoli FOI 87–91',JSON.stringify(audit87));
 assert.deepEqual(audit87.errors,[]);
 assert.deepEqual([audit87.docs,audit87.forms,audit87.sections,audit87.rows,audit87.dates,audit87.guards,audit87.birds],[30,11,107,395,8,120,4]);
 const checks83=await page.evaluate(async()=>{
  const c=obStandardLibrary,errors=[];
  let species=0,grids=0,criteria=0,forms=0,multiple=0,varying=0;
  for(const t of c.taxa.values()){
   if(c.versions.some(v=>v.taxon_id===t.id))continue;
   species++;
   $('obStandardSpecies').value=t.scientific_name;obStandardInputChanged('Species');await obSearchStandard();
   await new Promise(resolve=>setTimeout(resolve,0));
   const root=$('obStandardResults'),box=root.querySelector('[data-foi-group75]');
   const efi=t.group_code==='EFI',guide=root.querySelector('[data-foi-read85]');
   const pick=guide?.querySelector('[data-foi-criterion85]'),list=guide?.querySelector('[data-foi-forms86] select');
   const sources=fixtures.ob_judging_sheet_templates.filter(j=>j.taxon_id===t.id&&j.official_sheet&&j.is_current);
   const fields=sources.flatMap(j=>obFOIScaleProof(j).scale);
   if(guide?.dataset.foiRead85!==t.id||!pick||pick.options.length!==fields.length||!!list===efi){
    errors.push([t.scientific_name,'guida']);continue;
   }
   for(const opt of pick.options){
    pick.value=opt.value;pick.dispatchEvent(new Event('change'));
    const out=pick.parentElement.nextElementSibling;
    if(!fields.some(([n,m])=>opt.text.endsWith(n+' ('+m+')')&&out.textContent.startsWith(n+' · massimo '+m+' punti'))||
     !out.querySelector('p')?.textContent)errors.push([t.scientific_name,opt.value]);
    criteria++;
   }
   const altered=structuredClone(sources[0]);
   obFOIScaleProof(altered).scale[0][1]++;
   if(obFOIGrid85(t,altered)||obFOIGrid85({...t,id:'errato'},sources[0]))errors.push([t.scientific_name,'massimo o specie errati']);
   if(list){
    const m=sources[0].metadata,alt=m.foi_italia_op_alias68;
    const rows=m.foi_italia_op_table53.rows.length?m.foi_italia_op_table53.rows:alt.forms.map(([n,,size,years])=>[n,'',alt.page,size,years]);
    if(list.value||list.options.length!==rows.length+1)errors.push([t.scientific_name,'selezione iniziale']);
    if(rows.length>1)multiple++;
    if(new Set(rows.map(r=>r[3])).size>1)varying++;
    const out=list.parentElement.nextElementSibling;
    rows.forEach(([n,,p,size,years],i)=>{
     list.value=String(i);list.dispatchEvent(new Event('change'));
     if(!out.textContent.startsWith(n)||!out.textContent.includes('Taglia in elenco '+size+' · Anni di esposizione '+years+' · pag. '+p))errors.push([t.scientific_name,'forma',i]);
     const cage=m.foi_italia_op_table53.rows.length?m.foi_italia_op_show66.cages[i][2]:alt.forms[i][4];
     const ctn=m.foi_italia_op_show67?.ctn||m.foi_italia_op_show66?.ctn;
     const conflict=!!ctn&&ctn.cage!==cage.replaceAll('.','');
     if(!out.textContent.includes('Gabbia in elenco · '+cage)||out.textContent.includes('Prima di scegliere la gabbia')!==conflict)errors.push([n,'gabbia',i]);
     forms++;
    });
    list.value='';list.dispatchEvent(new Event('change'));
    if(out.textContent)errors.push([t.scientific_name,'azzeramento']);
    const copy=structuredClone(sources[0]);
    copy.metadata.foi_italia_op_table53.sha256='errata';
    if(obFOIForms86(t,copy).length)errors.push([t.scientific_name,'documento errato']);
    if(t.scientific_name==='Amazona albifrons'){
     const fragment=document.createDocumentFragment();
     obFOIFormPicker86(fragment,t,sources[0],'Amazona albifrons nana');
     if(fragment.querySelector('select')?.value!=='1'||!fragment.querySelector('div').textContent.includes('Taglia in elenco 24'))errors.push([t.scientific_name,'forma diretta']);
     const bad=structuredClone(sources[0]);bad.metadata.foi_italia_op_table53.rows[0][3]='0';
     if(obFOIForms86(t,bad).length)errors.push([t.scientific_name,'taglia invalida']);
    }
   }
   const buttons=box?.querySelectorAll('button')||[];
   if(box?.dataset.foiGroup75!==t.id||buttons.length!==(t.group_code==='EFI'?2:1)){
    errors.push([t.scientific_name,root.textContent.slice(0,64)]);continue;
   }
   buttons.forEach((b,i)=>{
    const s=root.querySelector('[data-grid75="'+i+'"]');
    if(!s){errors.push([t.scientific_name,i]);return;}
    s.open=false;b.click();
    if(!s.open||document.activeElement!==s||!s.querySelector('table'))errors.push([t.scientific_name,i,'apertura']);
    grids++;
   });
  }
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {species,grids,criteria,forms,multiple,varying,errors};
 });
 console.log('Griglie dai nomi scientifici',checks83.species,checks83.grids,checks83.errors.length,checks83.errors.slice(0,6));
 console.log('Voci, forme, specie con più forme e taglie diverse',checks83.criteria,checks83.forms,checks83.multiple,checks83.varying);
 assert.deepEqual(checks83,{species:338,grids:379,criteria:2172,forms:608,multiple:132,varying:24,errors:[]});
 const report74=await page.evaluate(async()=>{
  const c=obStandardLibrary,errors=[],forms=[],docs=c.historical72;
  const guide=$('obFOIHelp73').querySelector('[data-foi-guide73]');
  if(guide?.querySelectorAll('details').length!==6||guide.querySelectorAll('a').length!==7||
    !guide.textContent.includes('corregge e giudica')||!guide.textContent.includes('deve astenersi')||
    guide.querySelector('input,button,table')||[...guide.querySelectorAll('a')].some(a=>a.hostname!=='www.foi.it'||a.rel!=='noopener noreferrer'))errors.push('guida');
  const search=async(query,variant='')=>{
   $('obStandardSpecies').value=query;obStandardInputChanged('Species');$('obStandardMutation').value=variant;
   await obSearchStandard();
   await new Promise(resolve=>setTimeout(resolve,6));
   return $('obStandardResults');
  };
  const names=new Set();
  for(const t of c.taxa.values())if(t.active)for(const name of obStandardNames('Species',t))names.add(obStandardWordKey(name));
  const known=new Set(names),variants=new Map();
  for(const t of fixtures.ob_judging_sheet_templates){
   if(!t.is_current)continue;
   for(const [name,update,page,it] of t.metadata?.foi_italia_op_lookup59?.rows||[]){
    const full=it.replace(/^Insep\.\s*/i,'Inseparabile ').replace(/^Papp\.\s+/i,'Pappagallo ').replace(/^Parr\.\s+/i,'Parrocchetto ');
    for(const n of [name,update,it,full])known.add(obStandardWordKey(n));
    for(const n of obFOINamesIT72(it))variants.set(obStandardWordKey(n),[t.taxon_id,n,it,name,page]);
   }
  }
  for(const [key,[id,n,it,name,page]] of variants){
   if(known.has(key))continue;
   const hit=c.opNames.get(key);
   $('obStandardSpecies').value=n;obStandardInputChanged('Species');
   const res=obStandardResolveCombined(n,'',''),taxa=obStandardTaxa();
   if(hit?.size!==1||!hit.has(id)||res.mutation||res.breed||taxa.length!==1||taxa[0].id!==id)errors.push(['nome',n]);
   forms.push([n,it,name,page,c.taxa.get(id).scientific_name]);
  }
  for(const {name,key,ref} of docs){
   const t=fixtures.ob_judging_sheet_templates.find(x=>x.is_current&&x.taxon_id===ref.id);
   $('obStandardSpecies').value=name;obStandardSuggest('Species');
   const option=[...$('obStandardSpeciesHints').children].find(x=>x.textContent===name+' · Archivio FOI');
   if(!option)errors.push(['suggerimento',name]);else option.click();
   const r=await search(name);
   if(names.has(key)||c.opNames.has(key)||r.querySelector('[data-foi-archive72]')?.dataset.foiArchive72!==ref.id||
     r.querySelector('a')?.title!==ref.document||!r.textContent.includes('pag. '+ref.page)||!r.textContent.includes(ref.species)||r.querySelector('table')||
     $('obStandardMutation').value||$('obStandardBreed').value||$('obStandardDetail').textContent)errors.push(['archivio',name]);
   r.querySelector('button')?.click();await new Promise(resolve=>setTimeout(resolve,8));
   if($('obStandardSpecies').value!==ref.species||r.querySelector('[data-foi-archive72]')||r.querySelectorAll('table').length!==1)errors.push(['catalogo',name]);
   for(const [term,variant] of [[name+' Blu',''],[name,'Blu']]){
    const node=await search(term,variant);
    if(!node.textContent.includes('Rimuovi')||node.querySelector('table,a')||$('obStandardDetail').textContent)errors.push(['variante',term]);
   }
   for(const k of ['sha256','standard_confirmed','note','page']){
    const bad=structuredClone(t);
    if(k==='note'&&ref.state==='SOLO_ECHO')bad.metadata.foi_italia_scope_block43.details.push('non verificato');
    else bad.metadata.foi_italia_op_scope58[k]='non verificato';
    if(await obFOIHistoricalEvidence72(ref,[bad]))errors.push(['metadati',name,k]);
   }
   if(await obFOIHistoricalEvidence72(ref,[t,t]))errors.push(['doppio',name]);
  }
  for(const [species,match] of [['Cyanoramphus cookii','banda oculare più chiara'],['Cyanoramphus saissetti','petto e ventre più giallastri'],['Psittacula eques','50 cm']]){
   const t=fixtures.ob_judging_sheet_templates.find(x=>x.is_current&&x.metadata?.foi_italia_op_scope58?.scientific===species);
   for(const [term,variant,ok] of [[species,'',true],[species,'Blu',false],[species+' Blu','',false]]){
    const r=await search(term,variant);
    if(r.textContent.includes(match)!==ok||r.querySelectorAll('table').length!==1)errors.push(['ambito',term,variant]);
   }
   const el=document.createElement('div'),anchor=document.createElement('div');el.append(anchor);
   v19GroupReference64(anchor,{template:t,taxon:c.taxa.get(t.taxon_id),variant:'Blu'});
   if(el.textContent.includes(match))errors.push(['soggetto',species]);
  }
  for(const [breed_id,rule] of Object.entries(obFOIRules74)){
   await search('Canarino '+rule.name);
   const nodes=$('standardFOI').querySelectorAll('[data-foi-breed74]');
   if(nodes.length!==1||nodes[0].dataset.foiBreed74!==rule.name||nodes[0].querySelectorAll('a').length!==rule.refs.length||
      [...nodes[0].querySelectorAll('a')].some(a=>a.hostname!=='www.foi.it'))errors.push(['razza',rule.name]);
   const t=structuredClone(fixtures.ob_judging_sheet_templates.find(x=>x.is_current&&x.breed_id===breed_id));
   const el=document.createElement('div');obFOIScaleProof(t).sha256='errore';obFOIBreed74(el,t,true);
   if(el.children.length)errors.push(['griglia',rule.name]);
  }
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {forms,errors,names:docs.length,subjects:new Set(docs.map(x=>x.ref.id)).size};
 });
 console.log('Nomi estesi, varianti di ricerca, specie, problemi',report74.forms.length,report74.names,report74.subjects,report74.errors.slice(0,8));
 if(process.env.FOI_NAMES72)fs.writeFileSync(process.env.FOI_NAMES72,JSON.stringify(report74.forms));
 assert.deepEqual(report74.errors,[]);
 assert.deepEqual([report74.names,report74.subjects,report74.forms.length,new Set(report74.forms.map(r=>r[4])).size],[7,5,105,60]);
 const checks69=await page.evaluate(async()=>{
  const c=obStandardLibrary,src=c.sources.get(obFOIIndexId69),list=c.index69,root=$('obFOIIndex69'),data=await obFOILoadNames();
  const [group,form]=root.querySelectorAll('select'),seen=new Set(),bad=[];
  const change=(node,v)=>{node.value=v;node.dispatchEvent(new Event('change'));};
  const stats={genera:0,entries:0,separate:0,warnings:0,empty:0,invalid:0,search:0};
  if(root.hidden||root.open||!form?.disabled||group?.value||group?.options.length!==84)throw Error('Elenco non inizializzato');
  root.open=true;
  for(const opt of [...group.options].slice(2)){
   change(group,opt.value);stats.genera++;
   if(!form.options[1]||form.value||root.querySelector('[data-foi-entry69]'))bad.push(['selezione',opt.value]);
   for(const item of [...form.options].slice(1)){
    change(form,item.value);
    const row=list[Number(item.value)], [name,updated,p,it,size,years,cage,id,diff]=row;
    const pane=root.querySelector('[data-foi-entry69]'),label=pane?.textContent||'';
    if(seen.has(item.value)||name.split(' ')[0].toLowerCase()!==opt.value||
       root.querySelectorAll('[data-foi-entry69]').length!==1||pane?.dataset.foiEntry69!==name||
       ![name,updated,it,'pag. '+p+'.','Taglia in elenco '+size+' · Gabbia '+cage+' · Anni di esposizione '+years].every(v=>label.includes(v))||
       (!id)!==label.includes('Nessuna attribuzione automatica')||!!diff!==label.includes('Il selettore CTN indica')||
       (diff&&!label.includes('la gabbia '+diff+' per la specie'))||pane?.querySelector('a')?.href!==obFOIIndexURL69||
       pane?.querySelector('input,button,table')||!item.text.includes(name)||!item.text.includes(updated))bad.push(['voce',name]);
    seen.add(item.value);stats.entries++;
    if(!id)stats.separate++;
    if(diff)stats.warnings++;
    if(!it)stats.empty++;
   }
  }
  change(group,'*');if(form.options.length!==777||form.value)bad.push(['elenco intero']);
  change(form,'0');change(group,'');
  if(!form.disabled||form.value||root.querySelector('[data-foi-entry69]'))bad.push(['azzeramento']);
  const trial=async(source,items)=>{
   if((await obFOIList69(source,c.taxa,items)).length)bad.push(['dati alterati',stats.invalid]);
   stats.invalid++;
  };
  await trial(null,data);
  for(const edit of [x=>x.rows.pop(),x=>x.rows[2][4]='31',x=>x.rows[0][3]='test',x=>x.scoring=true,x=>x.valid_from='2025']){
   const doc=structuredClone(src);edit(doc.index69);await trial(doc,data);
  }
  for(const edit of [d=>d.lookup.rows[0][3]='Altro',d=>d.measures.rows[0][3]='1000',d=>d.cages[0][2]='9']){
   const items=structuredClone(data);edit(items.find(d=>d.lookup));await trial(src,items);
  }
  if((await obFOIList69(src,c.taxa,[...data].reverse())).length!==776)bad.push(['ordine']);
  const search=async name=>{$('obStandardSpecies').value=name;obStandardInputChanged('Species');await obSearchStandard();};
  for(const [name,updated,,it,,,,id] of list){
   if(id)continue;
   for(const term of [name,updated,...(name.startsWith('Platycercus e.')?[]:[it])].filter(Boolean)){
    await search(term);stats.search++;
    const result=$('obStandardResults');
    if(result.querySelector('[data-foi-entry69]')?.dataset.foiEntry69!==name||result.querySelector('table')||
       $('obStandardDetail').children.length)bad.push(['ricerca',term]);
   }
  }
  await search('Ara nobilis');
  if($('obStandardResults').querySelectorAll('[data-foi-entry69]').length!==3)bad.push(['tre forme']);
  $('obStandardMutation').value='non documentata';await obSearchStandard();
  if($('obStandardResults').querySelector('[data-foi-entry69],table')||!$('obStandardResults').textContent.includes('Cancella razza'))bad.push(['varietà']);
  $('obStandardSpecies').value='illiger';obStandardInputChanged('Species');obStandardSuggest('Species');
  const option=[...$('obStandardSpeciesHints').querySelectorAll('button')].find(el=>el.textContent.includes('Elenco CTN'));
  option?.click();await obSearchStandard();
  if($('obStandardResults').querySelector('[data-foi-entry69]')?.dataset.foiEntry69!=='Ara Maracana')bad.push(['suggerimento']);
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {stats,bad:bad.slice(0,8)};
 });
 console.log('Elenco CTN',JSON.stringify(checks69));
 assert.deepEqual(checks69,{stats:{genera:82,entries:776,separate:12,warnings:9,empty:7,invalid:9,search:28},bad:[]});
 const changes70=await page.evaluate(async()=>{
  const lib=obStandardLibrary,src=lib.sources.get(obFOISource70),list=lib.ctn70;
  const stats={names:0,pairs:0,forms:0,distinct:0,unlinked:0,invalid:0,direct:0,excluded:0};
  const problems=[];
  const fail=(...info)=>problems.push(info);
  if(list?.length!==20)throw Error('Fonte CTN 2026');
  const check=(root,d)=>{
   const card=root.querySelector('[data-foi-ctn70]');
   const expected=d.pairs.filter(p=>d.level!=='SPECIE'||p[0]!=='C');
   if(card?.dataset.foiCtn70!==d.level||card.querySelectorAll('[data-foi-pair70]').length!==expected.length||
      !card.querySelector('a[href="https://www.ctnop.it/categorie/"]')||card.querySelector('input,button,table')||
      !card.textContent.includes(d.pairs[0][2])||!card.textContent.toUpperCase().includes('SCHEDA '+d.sheet))return fail('scheda',d.species,d.pairs[0][2]);
   for(const [b,n,name,cage] of expected){
    const p=card.querySelector('[data-foi-pair70="'+b+n+'"]');
    const page=b==='C'?(n<=351?24:25):b==='O'?12:n<=101?2:3;
    if(!p?.textContent.includes('Singolo J-'+(n+1)+' · Stamm J-'+n+' · pag. '+page)||
       !card.textContent.includes(name)||!card.textContent.includes('gabbia '+cage))fail('codici',name,n);
   }
   if(d.ancestral&&!card.textContent.includes('solo riscontro per l’ancestrale'))fail('ancestrale',d.pairs[0]);
   if(d.pairs[0][2]==='B. z. macgillivrayi'&&(!card.open||!card.querySelector('[data-foi-cage70="2/3"]')))fail('gabbia');
  };
  const change=(x,v)=>{x.value=v;x.dispatchEvent(new Event('change'));};
  const picker=$('obFOIIndex69'),[group,form,menu]=picker.querySelectorAll('select');
  if(menu?.options.length!==6||menu.value)throw Error('Menu CTN');
  const search=async(query)=>{
   $('obStandardSpecies').value=query;obStandardInputChanged('Species');await obSearchStandard();
   for(let i=0;i<32;i++)await Promise.resolve();
   return $('obStandardResults');
  };
  for(const d of list){
   stats.names++;stats.pairs+=d.pairs.length;
   if(d.level==='SOLO_CTN'){
    stats.unlinked++;
    if(d.id||d.forms.length||d.species)fail('identità',d.pairs[0]);
    const q=d.pairs[0][2];change(menu,q);check(picker,d);
    const root=await search(q);check(root,d);
    if(root.querySelector('table')||$('obStandardDetail').children.length)fail('falsa griglia',q);
    $('obStandardMutation').value='non verificata';await obSearchStandard();
    if(root.querySelector('[data-foi-pair70]'))fail('mutazione',q);
    $('obStandardMutation').value='';
    change(group,'*');if(menu.value||picker.querySelector('[data-foi-ctn70]'))fail('reset',q);
   }
   if(!d.id)continue;
   const taxon=lib.taxa.get(d.id),t=fixtures.ob_judging_sheet_templates.find(t=>t.is_current&&t.taxon_id===d.id&&t.status==='VERIFIED');
   const root=document.createElement('div');
   if(d.level==='FORMA')stats.forms++;
   if(!obFOIMatch70(taxon,t))fail('riscontro',d.species);
   for(const alter of [copy=>copy.source_id='estero',copy=>copy.metadata.foi_italia_op_lookup59.rows[0][0]='altro',
     copy=>copy.metadata.foi_italia_op_show66.cages.pop(),copy=>copy.metadata.foi_italia_op_scope58.category_confirmed=true]){
    const copy=structuredClone(t);alter(copy);
    if(obFOIMatch70(taxon,copy))fail('alterazione',d.species);
    stats.invalid++;
   }
   const first=d.forms[0][0];
   $('obStandardSpecies').value=first;obFOIOPGroup(root,taxon,[t],'');check(root,d);
   root.replaceChildren();obFOIOPGroup(root,taxon,[t],'varietà sconosciuta');
   if(root.querySelector('[data-foi-ctn70]'))fail('varietà',d.species);
   if(d.level==='FORMA'){
    for(const [name,,,it] of t.metadata.foi_italia_op_lookup59.rows){
     if(name===first)continue;
     for(const query of [name,it]){
      if(obFOIMatch70(taxon,t,query))fail('altra sottospecie',query);
      stats.excluded++;
     }
    }
    const match=await search(d.pairs[0][2]);check(match,d);
    if(obStandardTaxa().length!==1||obStandardTaxa()[0].id!==d.id)fail('sinonimo',first);
   }
  }
  for(const [i,row] of lib.index69.entries()){
   const d=list.find(r=>r.forms.some(x=>x[0]===row[0]));
   if(!d)continue;
   if(!row[7])stats.distinct++;
   change(group,'*');change(form,String(i));
   const node=picker.querySelector('[data-foi-entry69]');
   const panel=node?.querySelector('[data-foi-ctn70]');
   if(!panel||panel.dataset.foiCtn70!==d.level||(!row[7]&&node.querySelector('table')))fail('elenco',row[0]);
   if(!row[7])check(node,d);
  }
  change(group,'');
  for(const alter of [x=>x.status='PARTIAL',x=>x.organization_id='COM',x=>x.url='http://invalid',x=>x.ctn70.season=2025,
    x=>x.ctn70.scoring=true,x=>x.ctn70.admission_confirmed=true,x=>x.ctn70.standard_confirmed=true,x=>x.ctn70.entries.pop(),
    x=>x.ctn70.entries[3].id='altro',x=>x.ctn70.entries[2].pairs[1][1]=71+2,x=>x.ctn70.entries[4].forms.pop(),
    x=>x.ctn70.entries[15].pairs[0][3]='2',x=>x.ctn70.entries[6].sheet='G',x=>x.ctn70.entries[0].level='FORMA']){
   const copy=structuredClone(src);alter(copy);if((await obFOIRead70(copy)).length)fail('fonte',stats.invalid);stats.invalid++;
  }
  try{
   obStandardLibrary=null;
   for(const d of list.filter(r=>r.id)){
    obFOISubject70=null;
    const route=await v3092AutoResolve({id:'simulata',taxon_id:d.id,specie:d.species});
    const p=document.createElement('div'),anchor=obFOIAdd63(p,'p','');
    v19GroupReference64(anchor,route);check(p,d);stats.direct++;
    if(d.level==='FORMA'){
     for(const forma of [d.forms[0][0].split(' ').at(-1),'altra forma']){
      const test=await v3092AutoResolve({id:'simulata',taxon_id:d.id,specie:d.species,forma});
      const panel=document.createElement('div'),target=obFOIAdd63(panel,'p','');
      v19GroupReference64(target,test);
      if(!panel.querySelector('[data-foi-subject-group]')||!!panel.querySelector('[data-foi-ctn70]')!==(forma!=='altra forma'))fail('forma del soggetto',d.species,forma);
      stats.direct++;
     }
    }
   }
  }finally{obStandardLibrary=lib;obFOISubject70=null;}
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {stats,problems:problems.slice(0,12)};
 });
 console.log('CTN OP 70–71',JSON.stringify(changes70));
 assert.deepEqual(changes70,{stats:{names:20,pairs:61,forms:3,distinct:12,unlinked:5,invalid:34,direct:11,excluded:18},problems:[]});
 const show66=await page.evaluate(()=>{
  const ids=new Set(),errors=[],different=new Set(),count={sheets:0,cages:0,G:0,H:0,conflicts:0,championships:0};
  const check=(t,x)=>{const d=document.createElement('div'),a=document.createElement('div');d.append(a);
   v19GroupReference64(a,{template:t,taxon:x});return d.querySelector('[data-foi-ctn]');};
  for(const t of fixtures.ob_judging_sheet_templates){
   const m=t.metadata||{},base=m.foi_italia_op_lookup59,d=m.foi_italia_op_show66,c=m.foi_italia_op_show67?.ctn||d?.ctn;
   const x=obStandardLibrary.taxa.get(t.taxon_id);
   if(!base){if(d||obFOIShow66Meta(x,t))errors.push(['fuori ambito',t.id]);continue;}
   if(!obFOIShow66Meta(x,t)||d.cages.length!==base.rows.length){errors.push(['dati',t.id]);continue;}
   count.sheets++;
   const panel=check(t,x);
   if(!!c!==!!panel)errors.push(['storico',x.scientific_name]);
   if(ids.has(x.id))continue;ids.add(x.id);
   const root=document.createElement('div');obFOITaxonMeasures(root,x,[t]);
   const rows=[...root.querySelectorAll('[data-foi-cage]')];
   if(rows.length!==d.cages.length||rows.some((r,i)=>r.dataset.foiCage!==d.cages[i][2]||
     r.closest('p').dataset.foiFormName!==d.cages[i][0]))errors.push(['gabbia',x.scientific_name]);
   count.cages+=rows.length;
   const dirty=structuredClone(t);dirty.metadata.foi_italia_op_show66.cages[0][0]='altra forma';
   if(obFOIShow66Meta(x,dirty)||obFOIShow66Meta({...x,id:'altro'},t))errors.push(['identificazione',t.id]);
   if(!c)continue;
   count[c.sheet]++;count.championships++;
   const [,p,team,single,caption]=c.pair;
   const valid=box=>box?.dataset.foiCtn===x.id&&box.textContent.includes('Singolo '+single+' · Stamm '+team+' · pag. '+p)&&
     box.textContent.includes(caption)&&box.textContent.includes('Scheda '+c.sheet)&&box.querySelector('a[href="https://www.ctnop.it/categorie/"]');
   const std=document.createElement('div');obFOIOPGroup(std,x,[t],'');
   if(!valid(panel)||!valid(std.querySelector('[data-foi-ctn]'))||team==='J-411'&&!caption.startsWith('Lori,')||team==='J-317')errors.push(['ricerca',t.id]);
   std.replaceChildren();obFOIOPGroup(std,x,[t],'variante non documentata');
   if(std.querySelector('[data-foi-ctn]'))errors.push(['variante',t.id]);
   for(const k of ['season','sheet','pair','source']){
    const alt=structuredClone(t);(alt.metadata.foi_italia_op_show67||alt.metadata.foi_italia_op_show66).ctn[k]=k==='season'?2025:k==='pair'?['C',25,'J-411','J-412','Grandi pappagalli']:'errato';
    if(check(alt,x))errors.push(['fonte',k,x.scientific_name]);
   }
   if(m.foi_italia_op_show67){
    if(x.scientific_name==='Aratinga nenday'){
     const copied=structuredClone(t);copied.metadata.foi_italia_op_table53.rows[0][1]='';
     if(check(copied,x))errors.push(['nomenclatura',t.id]);
    }
    if(c.names.length>1&&(!c.names.every(n=>panel.textContent.includes(n.split(' ').at(-1)))||panel.textContent.includes('festiva')))errors.push(['forme',t.id]);
    if(c.check_sheet!==panel.textContent.includes('Il catalogo contiene la G.'))errors.push(['scelta',t.id]);
    for(const k of ['names','cage','years','check_sheet']){
     const alt=structuredClone(t);alt.metadata.foi_italia_op_show67.ctn[k]=k==='names'?['Altro']:null;
     if(check(alt,x))errors.push(['CTN 67',k,t.id]);
    }
    const alt=structuredClone(t);alt.metadata.foi_italia_op_show66.ctn=c;
    if(check(alt,x))errors.push(['duplicato',t.id]);
   }
   for(const row of rows)if(row.dataset.foiCageCheck){count.conflicts++;different.add(x.scientific_name);}
  }
  return {...count,taxa:ids.size,different:[...different].sort(),errors:errors.slice(0,5)};
 });
 console.log('CTN OP e gabbie',JSON.stringify(show66));
 assert.deepEqual(show66,{sheets:385,cages:762,G:106,H:16,conflicts:9,championships:122,taxa:380,
  different:['Amazona autumnalis','Amazona festiva','Geoffroyus heteroclitus','Prioniturus platurus'],errors:[]});
 const group64=await page.evaluate(()=>{
  const seen=new Set(),errors=[];
  let grids=0,withRefs=0,references=0;
  const check=(taxon,template)=>{
   const p=document.createElement('div'),a=document.createElement('div');p.append(a);
   v19GroupReference64(a,{taxon,template});
   return p.querySelector('[data-foi-subject-group]');
  };
  for(const t of fixtures.ob_judging_sheet_templates){
   const x=obStandardLibrary.taxa.get(t.taxon_id);
   if(!x)continue;
   const box=check(x,t),m=t.metadata||{},scope=m.foi_italia_op_scope58||m.foi_italia_efi_scope60;
   if(!scope){if(box)errors.push(['fuori ambito',x.scientific_name]);continue;}
   const refs=(m.foi_italia_efi_group54||scope).refs||[];
   if(box?.dataset.foiSubjectGroup!==x.id||box.open||!box.textContent.includes(x.scientific_name)||
     box.querySelectorAll('[data-foi-competition] p').length!==refs.length||
     refs.some(r=>!box.textContent.includes('Singolo '+r[3]+' · Stamm '+r[2]+' · pag. '+r[1])||!box.textContent.includes(r[4])))errors.push(['griglia',x.scientific_name]);
   if(check({...x,id:'altro'},t)||check(x,{...t,source_id:'non-foi'})||check({...x,active:false},t))errors.push(['filtro',x.scientific_name]);
   if(refs.length){
    const bad=structuredClone(t),info=bad.metadata.foi_italia_efi_group54||bad.metadata.foi_italia_op_scope58;
    info.refs[0][3]=info.refs[0][2];
    if(check(x,bad))errors.push(['coppia',x.scientific_name]);
   }
   grids++;
   if(!seen.has(x.id)){seen.add(x.id);references+=refs.length;if(refs.length)withRefs++;}
  }
  return {taxa:seen.size,grids,withRefs,references,errors:errors.slice(0,8)};
 });
 console.log('Griglie di gruppo nella scheda',JSON.stringify(group64));
 assert.deepEqual(group64,{taxa:338,grids:379,withRefs:178,references:451,errors:[]});
 const organetto67=await page.evaluate(()=>{
  let tests=0,refs=new Set(),errors=[];
  const library=obStandardLibrary;
  try{
   obStandardLibrary=null; // Apertura diretta della scheda del soggetto.
   for(const t of fixtures.ob_judging_sheet_templates.filter(t=>t.metadata?.foi_italia_organetto_block49)){
    const proof=t.metadata.foi_italia_organetto_block49,taxon=library.taxa.get(t.taxon_id);
    const run=template=>{
     const root=document.createElement('div'),anchor=obFOIAdd63(root,'div','');
     v19GroupReference64(anchor,{taxon,template});return root;
    };
    const root=run(t),menu=root.querySelector('select[data-foi-organetto]');
    const broken=structuredClone(t);broken.metadata.foi_italia_organetto_block49.forms.pop();
    if(run(broken).querySelector('[data-foi-subject-group] select, [data-foi-organetto]')||!menu||menu.value||menu.options.length!==13||root.querySelector('[data-foi-competition]'))throw Error('Offerta Organetto');
    for(const item of [...proof.forms,...proof.variants.filter(v=>v.name!=='Ancestrale')]){
     const v=library.variants.get(item.variant_id||proof.variants.find(v=>v.name==='Ancestrale').variant_id);
     const d=v.metadata.foi_italia_categories51,match=d.forms?.find(f=>f.id===item.form_id);
     const pairs=d.refs.filter(r=>!match||r[0]==='O'||r[2]===match.team);
     menu.value=item.form_id||item.variant_id;menu.dispatchEvent(new Event('change'));
     const rows=[...root.querySelectorAll('[data-foi-competition] p')];
     if(rows.length!==2||pairs.length!==2||!menu.selectedOptions[0]?.text.includes(item.name)||
        !pairs.every(([book,p,a,b],i)=>rows[i]?.textContent.includes('Singolo '+b+' · Stamm '+a+' · pag. '+p)))errors.push(item.name);
     for(const r of pairs)refs.add(r.slice(0,4).join());
     tests++;
    }
    menu.value='';menu.dispatchEvent(new Event('change'));
    if(root.querySelector('[data-foi-competition]'))errors.push('reset');
   }
  }finally{obStandardLibrary=library;}
  return {tests,distinct:refs.size,errors};
 });
 console.log('Organetto',JSON.stringify(organetto67));
 assert.deepEqual(organetto67,{tests:24,distinct:11,errors:[]});
 const paper65=await page.evaluate(async()=>{
  const read=leggi,from=sb.from,session=utenteCorrente,errors=[];
  let fixture,rows=[],inserts=0,updates=0,blocked=0,checked=0;
  try{
   leggi=async name=>name==='soggetti'?[fixture]:[];
   utenteCorrente=async()=>({id:'simulated'});
   sb.from=function(name){
    if(name!=='schede_giudizio')return from.call(this,name);
    const filters={},q={
     eq(k,v){filters[k]=v;return q},select(){return q},order(){return q},
     get data(){return structuredClone(rows.filter(r=>Object.entries(filters).every(([k,v])=>r[k]===v)))},
     insert(p){q.new=p;return q},update(p){q.patch=p;return q},
     single(){
      if(q.new){inserts++;rows=[{...structuredClone(q.new),id:'copy'}];}
      else{
       if(q.data.length!==1||Object.keys(filters).length!==3||Object.keys(q.patch).some(k=>/template|official_sheet|tipo|fonte/.test(k)))throw Error('Modifica non circoscritta');
       updates++;Object.assign(rows[0],structuredClone(q.patch));
      }
      return {data:structuredClone(rows[0])};
     }
    };return q;
   };
   for(const [breed,option,count] of [
    ['Deroptyus accipitrinus','base',6],['Deroptyus accipitrinus','crest',7],
    ['Bossù Belga','base',6],['Bossù Belga','bossu',6],
    ['Malinois Waterslager','base',16],['Malinois Waterslager','schokkel',17],
    ['Malinois Waterslager','woutes',17],['Malinois Waterslager','both',18],
    ['Timbrado Spagnolo','Classico',16],['Timbrado Spagnolo','Floreado',16]
   ]){
    const fail=msg=>errors.push([breed,option,msg]);
    const club=breed.startsWith('Timbrado'),bossu=breed.startsWith('Boss'),manual=option!=='base';
    const der=breed==='Deroptyus accipitrinus';
    rows=[];fixture=der?{id:'anonymous',specie:breed}:{id:'anonymous',specie:'Canarino',razza:breed};
    await v19ApriSchedaGiudizio(fixture.id);
    const before=JSON.stringify(v19JudgeAuto);
    if(der){
     const sel=$('v19PaperChoice');
     if(!sel||sel.value||sel.options.length!==3)throw Error('Scelta G/H');
     $('v19JudgeNew').click();
     if(v19JudgeMode!=='history'||$('v19JudgingRows')||!$('v19JudgeStatus').textContent.includes('G o H'))fail('nessuna scelta');
     const bad=structuredClone(v19JudgeAuto);
     obFOIScaleProof(bad.template).sha256='incompatibile';
     if(v19PaperRoute(bad,'crest')||v19PaperRoute(v19JudgeAuto,'altra'))fail('filtro H');
     sel.value=option;
    }else if(club){
     const sel=$('v19EFIGrid');
     sel.value=v19JudgeAuto.gridChoices.find(r=>r.template.metadata.grid_code===option).template.id;
     if(!sel.value||$('v19PaperChoice')||!$('v19JudgingContent').textContent.includes('Copia del club'))fail('scelta canto');
    }else{
     const sel=$('v19PaperChoice');
     if(!sel||sel.value||sel.options.length!==(bossu?3:5))throw Error('Selettore '+breed);
     $('v19JudgeNew').click();
     if(v19JudgeMode!=='history'||$('v19JudgingRows')||!$('v19JudgeStatus').textContent.includes('Indica'))fail('scelta richiesta');
     const bad=structuredClone(v19JudgeAuto);
     obFOIScaleProof(bad.template).sha256='incompatibile';
     if(v19PaperSource(bad.template)||v19PaperRoute(bad,bossu?'bossu':'both')||v19PaperRoute(bad,'base')||v19PaperRoute(bad))fail('impronta');
     sel.value=option;
    }
    $('v19JudgeNew').click();
    const get=()=>Array.from($('v19JudgingRows').querySelectorAll('input[data-score]'));
    const inputs=get(),copy=v19JudgingRoute.paper,criteria=v19JudgingCriteria;
    if(der&&$('v19JudgingContent').querySelector('[data-foi-criterion85]')?.options.length!==count)fail('guida G/H');
    if(manual!==!!copy||inputs.length!==count||before!==JSON.stringify(v19JudgeAuto))fail('scelta');
    const guide=$('v19JudgingContent').querySelector('[data-foi-tours84]');
    if(breed.startsWith('Malinois')){
     if(guide?.querySelector('select')?.options.length!==10)throw Error('Guida mancante '+option);
     const notice=guide.nextElementSibling;
     inputs[0].value='11';inputs[0].dispatchEvent(new Event('input',{bubbles:true}));
     if(notice.hidden||!notice.textContent.includes('Klokkende')||inputs[0].value!=='11')fail('soglia');
     inputs[0].value='12';inputs[0].dispatchEvent(new Event('input',{bubbles:true}));
     if(!notice.hidden)fail('soglia minima');
     inputs[count-6].value='4';inputs[count-1].value='1';inputs[count-1].dispatchEvent(new Event('input',{bubbles:true}));
     if(notice.hidden||!notice.textContent.includes('demeriti')||inputs[count-6].value!=='4'||$('v19JudgeOfficialTotal').value)fail('impressione');
     inputs[count-1].value='';inputs[count-1].dispatchEvent(new Event('input',{bubbles:true}));
     if(!notice.hidden)fail('azzeramento');
    }else if(guide)fail('guida fuori contesto');
    if(club&&(!copy.title.endsWith(option)||!$('v19JudgingContent').textContent.includes('Max copia')))fail('provenienza');
    if(option==='bossu'&&(criteria[3].criterio!=='Piumaggio e coda'||criteria[5].criterio!=='Zampe'||criteria.some(c=>c.id)))fail('coda');
    for(const input of inputs)input.value=input.max;
    if(der&&manual){
     if($('v19JudgingContent').querySelectorAll('[data-foi-crest] li').length!==7)fail('confronto H');
     if(criteria.map(c=>c.massimo).join()!=='35,20,15,10,5,10,5'||criteria[4].criterio!=='Ciuffo'||criteria.some(c=>c.id))fail('colonna H');
     inputs[4].value='6';await v19SalvaSchedaGiudizio();
     if(rows.length||!$('v19JudgeStatus').textContent)fail('limite ciuffo');else blocked++;
     inputs[4].value='5';
    }
    if(!bossu&&!der)$('v19JudgeOfficialTotal').value=club?'91':'120';
    const extra=inputs.filter(x=>+x.min===3);
    if(!bossu&&!club&&!der){
     const names=extra.map(x=>criteria[x.dataset.i].criterio);
     const want=option==='base'?[]:option==='both'?['SCHOKKEL','WOUTES']:[option.toUpperCase()];
     if(names.join()!==want.join()||criteria[10+want.length].criterio!=='IMPRESSIONE')fail('ordine');
    }
    for(const x of extra){
     if(+x.max!==(criteria[x.dataset.i].criterio==='SCHOKKEL'?9:6)||criteria[x.dataset.i].id)fail('limiti');
     for(const invalid of ['2',String(+x.max+1)]){
      x.value=invalid;await v19SalvaSchedaGiudizio();
      if(rows.length||!$('v19JudgeStatus').textContent)fail('limite ignorato');else blocked++;
     }
     x.value='3';
    }
    const values=inputs.map(x=>x.value).join();
    await v19SalvaSchedaGiudizio();
    const row=rows[0],snap=row?.template_snapshot;
    if(!row||v19JudgeMode!=='history')throw Error('Salvataggio simulato '+breed+' '+$('v19JudgeStatus').textContent);
    if(row.totale!==(bossu||der?100:club?91:120)||snap.criteria.length!==count||row.punteggi.length!==count||
       row.official_sheet!==!manual||snap.official_sheet!==!manual||!!snap.paper!==manual||
       manual&&(row.tipo!=='trascrizione_cartacea'||row.resolution_mode!=='MANUAL'||row.template_id||row.standard_version_id||
         !snap.paper.base_template_id||snap.paper.edition_confirmed!==false)||
       !manual&&(!row.template_id||row.tipo!=='ufficiale_trascritto'))fail('contenuto');
    const original=JSON.stringify(snap);
    v19CaricaSchedaSalvata(row.id);
    if($('v19JudgingContent').querySelector('[data-foi-tours84]')||get().some(x=>!x.readOnly)||get().map(x=>x.value).join()!==values||get().filter(x=>+x.min===3).length!==extra.length||
     (manual&&!$('v19JudgingContent').textContent.includes(copy.note))||$('v19PaperChoice')||$('v19JudgingContent').querySelector('[data-foi-subject-group]'))fail('riapertura');
    $('v19JudgeBack').click();v19CaricaSchedaSalvata(row.id,true);
    const test=get().find(x=>+x.min===3);
    if(test){
     test.value='2';const old=updates;await v19SalvaSchedaGiudizio();
     if(updates!==old)fail('minimo storico');else blocked++;
     test.value='3';
    }
    $('v19JudgeNotes').value='Verifica simulata';
    await v19SalvaSchedaGiudizio();
    if(row.note!=='Verifica simulata'||JSON.stringify(row.template_snapshot)!==original||
       (manual&&!club&&$('v19PaperChoice')?.value!=='')||JSON.stringify(v19JudgeAuto)!==before)fail('modifica');
    v19ChiudiSchedaGiudizio();checked++;
   }
  }finally{leggi=read;sb.from=from;utenteCorrente=session;v19ChiudiSchedaGiudizio();}
  return {checked,inserts,updates,blocked,errors};
 });
 console.log('Trascrizioni simulate',JSON.stringify(paper65));
 assert.deepEqual(paper65,{checked:10,inserts:10,updates:10,blocked:12,errors:[]});
 const checks68=await page.evaluate(()=>{
  const stats={taxa:0,synonyms:0,history:0,refs:0,open:0,choices:0,keys:0,invalid:0},errors=[];
  const render=(x,t,term='')=>{
   const a=document.createElement('div'),b=document.createElement('div'),anchor=document.createElement('span');
   b.append(anchor);v19GroupReference64(anchor,{taxon:x,template:t});
   obFOIOPGroup(a,x,[t],term);return [a,b];
  };
  const key='foi_italia_op_alias68',select=(el,value)=>{el.value=value;el.dispatchEvent(new Event('change'));};
  const before=$('obStandardSpecies').value;$('obStandardSpecies').value='';
  for(const t of fixtures.ob_judging_sheet_templates){
   const m=t.metadata||{},d=m[key],scope=m.foi_italia_op_scope58;
   if(!scope)continue;
   const x=obStandardLibrary.taxa.get(t.taxon_id),roots=render(x,t);
   stats.taxa++;
   if(d){
    if(d.tsn)stats.synonyms++;else stats.history++;
    stats.refs+=d.refs.length;
    for(const name of [d.selector,...d.forms.flatMap(f=>f.slice(0,2))]){
     const hits=obStandardLibrary.opNames.get(obStandardWordKey(name));stats.keys++;
     if(hits?.size!==1||hits.get(x.id)?.alias68!==d.scope)errors.push(['indice',name]);
    }
    for(const k of ['selector','page','tsn','sheet','scope','forms','refs','season','source','taxon_id','admission_confirmed','standard_confirmed']){
     const copy=structuredClone(t);copy.metadata[key][k]=null;
     if(render(x,copy).some(r=>r.querySelector('[data-foi-alias68]')))errors.push(['alterato',x.scientific_name,k]);
     stats.invalid++;
    }
    if(render(x,t,'varietà sconosciuta')[0].querySelector('[data-foi-alias68],[data-foi-manual68]'))errors.push(['varietà',x.scientific_name]);
    if(!d.tsn){
     for(const [n,,,it] of m.foi_italia_op_lookup59.rows.slice(1))for(const v of [n,it]){
      $('obStandardSpecies').value=v;
      if(render(x,t)[0].querySelector('[data-foi-alias68]'))errors.push(['altra sottospecie',v]);
     }
     $('obStandardSpecies').value='';
    }
    if(d.forms.length){
     const a=document.createElement('div');obFOITaxonMeasures(a,x,[t]);
     if(a.querySelectorAll('[data-foi-cage="2"]').length!==2||a.textContent.includes('non attribuiti')||
       d.forms.some(f=>!a.textContent.includes(f[0]+' · '+f[1])))errors.push(['misure',x.id]);
     const broken=structuredClone(t);broken.metadata[key].forms[0][2]='0';a.replaceChildren();obFOITaxonMeasures(a,x,[broken]);
     if(a.querySelector('[data-foi-form-name]')||!a.textContent.includes('non attribuiti'))errors.push(['misure alterate',x.id]);
    }
   }else if(!scope.refs.length&&!m.foi_italia_op_show66?.ctn&&!m.foi_italia_op_show67?.ctn){
    stats.open++;
    if(roots.some(r=>r.querySelector('[data-foi-pair68],[data-foi-alias68],[data-foi-competition],[data-foi-ctn]')))errors.push(['aperta',x.id]);
   }
   for(const root of roots){
    const card=root.querySelector('[data-foi-alias68]');
    if(!!d!==!!card||d&&(card.dataset.foiAlias68!==x.id||!card.textContent.includes(d.selector)||
       card.querySelectorAll('[data-foi-pair68]').length!==d.refs.length||d.refs.some(([b,p,team,single])=>
        !card.querySelector('[data-foi-pair68="'+b+team.slice(2)+'"]')?.textContent.includes('Singolo '+single+' · Stamm '+team+' · pag. '+p))||
       !d.tsn&&(!card.matches('details:not([open])')||!card.textContent.includes('solo Cyanoliseus patagonus patagonus'))))errors.push(['riferimenti',x.id]);
    const manual=root.querySelector('[data-foi-manual68]'),[book,cat]=manual?.querySelectorAll('select')||[];
    if(!cat||book.value||cat.value||!cat.disabled||book.options.length!==4||manual.querySelector('[data-foi-pair68]')){
     errors.push(['inizio',x.id]);continue;
    }
    if(x.scientific_name!=='Aratinga auricapillus')continue;
    for(const [b,first,count] of [['C',217,100],['O',35,20],['B',53,38]]){
     select(book,b);
     if(cat.disabled||cat.value||cat.options.length!==count+1||manual.querySelector('[data-foi-pair68]'))errors.push(['prospetto',b]);
     for(let i=0;i<count;i++){
      const n=first+2*i,p=b==='C'?(n<=351?24:25):b==='O'?12:n<=101?2:3;
      select(cat,String(n));stats.choices++;
      const line=manual.querySelector('[data-foi-pair68]');
      if(!line||line.dataset.foiPair68!==b+n||!line.textContent.includes('Singolo J-'+(n+1)+' · Stamm J-'+n+' · pag. '+p)||
        manual.querySelectorAll('[data-foi-pair68]').length!==1||cat.selectedOptions[0].textContent.includes('#')!==manual.textContent.includes('simbolo #'))errors.push(['codice',b,n]);
     }
    }
    select(book,'');
    if(cat.value||!cat.disabled||manual.querySelector('[data-foi-pair68]'))errors.push(['cancellazione',x.id]);
   }
  }
  $('obStandardSpecies').value=before;
  return {stats,errors:errors.slice(0,8)};
 });
 console.log('Ricerche CTN e consultazione manuale',JSON.stringify(checks68));
 assert.deepEqual(checks68,{stats:{taxa:297,synonyms:9,history:1,refs:15,open:27,choices:316,keys:14,invalid:120},errors:[]});
 const namesOP=await page.evaluate(async()=>{
  const keys=new Map(),ids=new Set(),errors=[];
  let labels=0,total=0;
  for(const sheet of fixtures.ob_judging_sheet_templates){
   const d=sheet.metadata?.foi_italia_op_lookup59;
   if(!d||ids.has(sheet.taxon_id))continue;
   ids.add(sheet.taxon_id);
   const taxon=obStandardLibrary.taxa.get(sheet.taxon_id),m=sheet.metadata.foi_italia_op_table53;
   if(!obFOICheckNames(taxon,d,m)||obFOICheckNames(taxon,{...d,sha256:'bad'},m)||obFOICheckNames({...taxon,id:'bad'},d,m)||
      obFOICheckNames(taxon,{...d,rows:[['wrong','',2,'test']]},m))errors.push(['identità',taxon.id]);
   const rows=[{taxon_id:taxon.id,lookup:d,measures:m},{taxon_id:taxon.id,lookup:{...d,scientific:'errato'},measures:m}];
   if(obFOIIndexNames(obStandardLibrary.taxa,rows).size)errors.push(['incoerenza',taxon.id]);
   const box=document.createElement('div');
   obFOITaxonMeasures(box,taxon,[sheet]);
   const shown=[...box.querySelectorAll('[data-foi-form-name]')];
   for(const [i,[original,updated,p,it]] of d.rows.entries()){
    total++;
    if(it){
     labels++;
     if(!shown[i]?.textContent.includes(it))errors.push([original,it]);
     const k=obStandardWordKey(it);
     if(!keys.has(k))keys.set(k,new Set());
     keys.get(k).add(taxon.id);
    }
    for(const n of [original,it,/^[A-Z]\S+\s+\S/.test(updated)?updated:''].filter(Boolean)){
     const matches=obStandardLibrary.opNames.get(obStandardWordKey(n));
     if(!matches?.get(taxon.id)?.rows.some(r=>r[0]===original&&r[2]===p&&r[1]===updated))errors.push(['indice',n]);
    }
   }
  }
  for(const [key,expected] of keys){
   $('obStandardSpecies').value=key;
   obStandardInputChanged('Species');
   const found=obStandardTaxa();
   if(found.length!==expected.size||found.some(t=>!expected.has(t.id)))errors.push(['denominazione',key,found.map(x=>x.scientific_name)]);
   if(expected.size>1){
    await obSearchStandard();
    const root=$('obStandardResults');
    if(root.querySelectorAll('button').length!==expected.size||root.querySelector('table')||$('obStandardDetail').children.length)errors.push(['ambigua',key]);
    root.querySelector('button')?.click();
    for(let i=0;i<24;i++)await Promise.resolve();
    if(obStandardTaxa().length!==1||!expected.has(obStandardTaxa()[0].id)||!root.querySelector('table'))errors.push(['scelta',key]);
   }
  }
  $('obStandardSpecies').value='conuro dipinto capp';
  obStandardInputChanged('Species');obStandardSuggest('Species');
  const hint=$('obStandardSpeciesHints').querySelector('button');
  if(!hint?.textContent.includes('Pyrrhura roseifrons'))errors.push(['suggerimento',hint?.textContent]);
  hint?.click();await obSearchStandard();
  if(obStandardTaxa()[0]?.scientific_name!=='Pyrrhura roseifrons'||$('obStandardMutation').value)errors.push(['selezione']);
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {taxa:ids.size,rows:total,labels,distinct:keys.size,ambiguous:[...keys.values()].filter(s=>s.size>1).length,errors:errors.slice(0,8)};
 });
 console.log('Nomi in elenco OP',JSON.stringify(namesOP));
 assert.deepEqual(namesOP,{taxa:380,rows:762,labels:755,distinct:749,ambiguous:2,errors:[]});
 const extra63=await page.evaluate(async()=>{
  const errors=[],c=obStandardLibrary,extra=obFOIExtraOP63();
  const search=async term=>{$('obStandardSpecies').value=term;obStandardInputChanged('Species');await obSearchStandard();};
  let names=0,histories=0;
  for(const {doc} of extra){
   for(const name of [doc.scientific,...doc.names]){
    await search(name);names++;
    const card=$('obStandardResults').querySelector('[data-foi-archive]');
    if(card?.dataset.foiArchive!==doc.scientific||card.querySelectorAll('h4').length!==doc.characters.length||
       card.querySelector('a')?.hostname!=='www.foi.it'||$('standardFOI').querySelector('table')||$('obStandardDetail').children.length)errors.push(name);
   }
   $('obStandardMutation').value='bruno';await obSearchStandard();
   if($('obStandardResults').querySelector('h4')||!$('obStandardResults').textContent.includes('solo tipo selvatico'))errors.push('mutazione estranea');
   const old=doc.sha256;
   try{doc.sha256='bad';if(obFOIExtraOP63().length!==1)errors.push('identità PDF');}finally{doc.sha256=old;}
   $('obStandardSpecies').value=doc.scientific.split(' ').pop();obStandardInputChanged('Species');obStandardSuggest('Species');
   const opt=$('obStandardSpeciesHints').querySelector('button');
   if(!opt?.textContent.includes(doc.scientific))errors.push('suggerimento '+doc.scientific);
   opt?.click();if($('obStandardSpecies').value!==doc.scientific)errors.push('selezione');
  }
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  for(const t of c.taxa.values()){
   const sheets=fixtures.ob_judging_sheet_templates.filter(j=>j.taxon_id===t.id&&j.official_sheet&&j.is_current);
   const mount=document.createElement('div'),scratch=document.createElement('div');
   obFOIColourHistory63(mount,t,sheets,'');
   const el=mount.querySelector('[data-foi-colour-history]');
   if(!el)continue;
   histories++;
   if(el.dataset.foiColourHistory!==t.id||el.querySelector('table')||
    el.querySelectorAll('a').length!==(t.scientific_name==='Loxia curvirostra'?3:t.scientific_name==='Acanthis flammea'?4:2)||
    [...el.querySelectorAll('a')].some(a=>a.hostname!=='www.foi.it'))errors.push(t.scientific_name);
   obFOIColourHistory63(scratch,t,sheets,'bianco');obFOIColourHistory63(scratch,t,[sheets[0],sheets[0]],'');
   obFOIColourHistory63(scratch,{...t,id:'errato'},sheets,'');
   const odg=c.sources.get('src:foi:odg:2019-02-02');
   if(t.scientific_name==='Loxia curvirostra'){
    try{c.sources.delete(odg.id);obFOIColourHistory63(scratch,t,sheets,'');}finally{c.sources.set(odg.id,odg);}
   }
   if(scratch.children.length)errors.push('fuori ambito');
  }
  return {docs:extra.length,names,histories,errors};
 });
 console.log('Verbali e sottospecie FOI',JSON.stringify(extra63));
 assert.deepEqual(extra63,{docs:2,names:9,histories:8,errors:[]});
 const researchEFI=await page.evaluate(async()=>{
  const errors=[],c=obStandardLibrary,doc=c.versions.find(v=>v.metadata?.foi_italia_pdf_block60);
  let taxa=0,mentions=0;
  $('obStandardMutation').value='';$('obStandardBreed').value='';
  for(const t of c.taxa.values()){
   if(t.group_code!=='EFI'||c.versions.some(v=>v.taxon_id===t.id))continue;
   const sheets=fixtures.ob_judging_sheet_templates.filter(j=>j.taxon_id===t.id&&j.official_sheet&&j.is_current);
   const mount=document.createElement('div'),test=document.createElement('div');
   await obRenderStandardJudging(null,mount,obStandardRequest,{taxon_id:t.id,title:t.common_name});
   const box=mount.querySelector('[data-foi-efi-scope]'),d=sheets[0]?.metadata?.foi_italia_efi_scope60;
   if(!d||!box||box.dataset.foiEfiScope!==t.id||!box.textContent.includes(t.scientific_name)||box.querySelector('a')?.hostname!=='www.foi.it'||
      mount.querySelectorAll('table').length!==2)errors.push(['griglie EFI',t.common_name]);
   if(d?.state==='CITAZIONE_INDIRETTA'){
    if(!box?.textContent.includes(d.note)||!box?.textContent.includes(d.document+' · pag. '+d.page))errors.push(['citazione',t.common_name]);
    mentions++;
   }
   obFOIEFIResearch(test,{...t,id:'errato'},sheets);
   obFOIEFIResearch(test,t,[sheets[0],sheets[0]]);
   obFOIEFIResearch(test,t,[sheets[0],{...sheets[1],metadata:{}}]);
   if(test.children.length)errors.push(['incongruente',t.common_name]);
   taxa++;
  }
  const input=async name=>{
   $('obStandardSpecies').value=name;obStandardInputChanged('Species');await obSearchStandard();
   for(let i=0;i<36;i++)await Promise.resolve();
   return $('obStandardDetail');
  };
  if(!doc||!obFOIEFIHistoricalSource(doc))errors.push(['fonte']);
  const rows=fixtures.ob_standard_criteria.filter(r=>r.standard_version_id===doc.id);
  for(const r of rows){
   if(!obFOIEFIPage(doc,r)||obFOIEFIPage({...doc,id:'errato'},r)||obFOIEFIPage(doc,{...r,id:'errato'}))errors.push(['fonte',r.criterion_name]);
  }
  for(const term of ['Diamante modesto','Diamante zebrato','Neochmia modesta','Aidemosyne modesta Ancestrale']){
   const box=await input(term),notes=box.querySelectorAll('[data-foi-efi-page]');
   if(notes.length!==8||rows.some(r=>!box.textContent.includes(r.ideal)||!box.textContent.includes(r.defects)||
      !box.querySelector('[data-foi-efi-page="'+r.id+'"]')?.textContent.includes('pag. '+r.metadata.source_page))||
      box.textContent.includes('sfumatura rosata')||!box.textContent.includes('2008')||box.querySelectorAll('table').length!==2)errors.push([term,'base']);
   const defects=[...box.querySelectorAll('div.card')].find(el=>el.querySelector('h4')?.textContent.includes('Difetti riportati'));
   if(defects?.querySelectorAll('small').length!==8||[...defects.querySelectorAll('small')].some(s=>!s.textContent.endsWith('pag. 2')))errors.push([term,'difetti']);
  }
  const agata=await input('Diamante Zebrato Agata');
  if(!agata.textContent.includes('sfumatura rosata')||agata.textContent.includes('La mandibola superiore è nera'))errors.push(['agata']);
  const bruno=await input('Aidemosyne modesta Bruno');
  if(!bruno.textContent.includes('Manca qui')||bruno.querySelector('h5')||bruno.textContent.includes('sfumatura rosata'))errors.push(['bruno']);
  const other=await input('Diamante modesto Agata Bruno');
  if(other.querySelector('h5')||other.textContent.includes('sfumatura rosata'))errors.push(['combinazione']);
  $('obStandardSpecies').value='';obStandardInputChanged('Species');
  return {taxa,mentions,criteria:rows.length,errors};
 });
 console.log('Ricerca EFI',JSON.stringify(researchEFI));
 assert.deepEqual(researchEFI,{taxa:41,mentions:5,criteria:8,errors:[]});
 const proofEFI=await page.evaluate(async()=>{
  const rows=window.fixtures.ob_standard_criteria.filter(c=>c.metadata?.foi_italia_page57);
  const versions=new Set(rows.map(c=>c.standard_version_id)),items=new Set(),files=new Set();
  const errors=[];let count=0,common=0,limits=0,exceptions=0;
  for(const id of versions){
   const v=obStandardLibrary.versions.find(x=>x.id===id);
   $('obStandardSpecies').value=obStandardLibrary.taxa.get(v.taxon_id).common_name;
   $('obStandardMutation').value='';$('obStandardBreed').value='';
   await obOpenStandard(id);
   const root=$('obStandardDetail'),box=root.querySelector('[data-foi-efi-sources]');
   for(const c of rows.filter(x=>x.standard_version_id===id)){
    const d=c.metadata.foi_italia_page57;
    const cell=root.querySelector('[data-foi-efi-page="'+c.id+'"]');
    if(!cell||cell.title!==d.document||!cell.textContent.includes(d.edition+' · pag. '+d.pages)||
       !box?.textContent.includes(d.document)||obFOIEFIPage(v,{...c,id:'other'})||
       obFOIEFIPage(v,{...c,metadata:{...c.metadata,foi_italia_page57:{...d,sha256:'wrong'}}}))errors.push([v.title,c.criterion_name]);
    if(d.publication_item){
     items.add(d.publication_item);
     const links=[...box.querySelectorAll('a')],decision=[16,17,18,19,20,21,22,23,24,24,24,24,24,24,24,24][d.publication_item-1];
     if(links.length!==4||links.some(a=>a.hostname!=='www.foi.it')||
        !links[1].textContent.includes('EFI '+decision+'/2025')||!links[2].href.endsWith('verbale-cdf-11-novembre-2025.html')||
        !links[3].textContent.endsWith('voce '+d.publication_item))errors.push(['delibera',v.title]);
     if(box?.querySelector('a')?.textContent!=='Avviso FOI dell’8 aprile 2026 · voce '+d.publication_item)errors.push(['avviso',v.title]);
    }
    if(d.scope==='COMMON')common++;
    if(cell)count++;
    files.add(d.sha256);
   }
   const exception=root.querySelector('[data-foi-efi-exception]');
   const limit=root.querySelector('[data-foi-efi-limit]');
   if(exception){exceptions++;if(!v.title.includes('Albino')||!exception.textContent.includes('leggermente inferiore'))errors.push(v.title);}
   if(limit){limits++;if(!/Fanello|Serinus canaria|Classico/.test(v.title))errors.push(v.title);}
  }
  return {versions:versions.size,files:files.size,count,common,items:items.size,limits,exceptions,errors:errors.slice(0,6)};
 });
 console.log('Fascicoli EFI',JSON.stringify(proofEFI));
 assert.deepEqual(proofEFI,{versions:19,files:12,count:108,common:56,items:16,limits:3,exceptions:1,errors:[]});
 const matrix=await page.evaluate(async()=>{
  const c=obStandardLibrary, db=window.fixtures, errors=[], counts={}, required=new Set();
  const tally=(section,kind)=>{const row=counts[section]||={};row[kind]=(row[kind]||0)+1};
  const templates=db.ob_judging_sheet_templates.filter(t=>t.official_sheet&&t.is_current);
  const fields=db.ob_judging_sheet_fields;
  let negatives=0,fieldCount=0;
  for(const t of templates){
   const ff=fields.filter(f=>f.template_id===t.id);
   const criteria=obFOICheckedCriteria(t,ff);
   const proof=obFOIScaleProof(t);
   if(!criteria.length||criteria.length!==ff.length)errors.push(['scale',t.title]);
   fieldCount+=criteria.length;
   tally('scale',proof?.state||'TO_REVIEW');
   if(proof?.state==='FOI_PRINTED_SCALE_CHECKED'){
    const shifted=ff.map((f,i)=>({...f,official_max:Number(f.official_max)+(i===0?1:i===1?-1:0)}));
    if(obFOICheckedCriteria(t,shifted).length)errors.push(['shifted',t.title]);else negatives++;
   }
  }
  const colour=c.versions.find(x=>x.source_id==='src:foi:canarini-colore:2024'&&x.metadata.foi_italia_colour_block36);
  const profiles=colour.metadata.foi_italia_colour_block36.profiles;
  const tCanary=c.taxa.get(colour.taxon_id);
  const audit=[],mistakes=[];
  const test=async(type,t,breed,mutation,expectedCode,breedId,sourceId)=>{
   const subject={specie:t.common_name||t.scientific_name,taxon_id:t.id,razza:breed,mutazione:mutation};
   const scope={species:obStandardNorm(subject.specie),taxa:new Set([t.id]),breed:obStandardNorm(breed),mutation:obStandardNorm(mutation)};
   const found=obStandardSearchRows(scope);
   tally(type+'Search',found.mode);
   if(found.rows.some(x=>x.taxon_id!==t.id||!obItalianStandardAllowed(x,c.sources)))errors.push(['search scope',type,subject.specie,breed,mutation]);
   if(type==='breeds'&&!found.rows.length)errors.push(['missing description',breed]);
   if(type==='profiles'&&(found.mode!=='PROFILE'||found.rows.length!==1))errors.push(['profile',mutation]);
   const r=await v3092AutoResolve(subject);
   tally(type,r.reason||(r.explicitChoice?'CHOICE':'AUTO'));
   const wrongTaxon=r.taxon?.id!==t.id&&!(t.group_code==='CANARINI'&&r.taxon?.group_code==='CANTO'&&breedId);
   if(wrongTaxon||!r.template||!r.criteria?.length||r.template.taxon_id!==r.taxon?.id||
    (breedId&&r.taxon?.group_code!=='CANTO'&&breedId!==r.template.breed_id)||
    (expectedCode&&(r.explicitChoice||r.template?.metadata?.grid_code!==expectedCode))){
    errors.push([type,subject.specie,breed,mutation,r.reason||r.template?.title,expectedCode]);return;
   }
   if(['variants','mutations','breeds','profiles'].includes(type)){
    const phrases=[...new Set([subject.specie,t.scientific_name||subject.specie])];
    const match=async speciesName=>{
     const query=[speciesName,breed,mutation].filter(Boolean).join(' ');
     $('obStandardSpecies').value=query;
     obStandardInputChanged('Species');
     await obSearchStandard();
     for(let i=0;i<16;i++)await Promise.resolve();
     const target=obStandardTaxa(),sn=$('obStandardSpecies').value;
     const parsed=obStandardSearchRows({species:obStandardNorm(sn),taxa:new Set(target.map(t=>t.id)),breed:obStandardNorm($('obStandardBreed').value),mutation:obStandardNorm($('obStandardMutation').value)});
     const correct=target.length===1&&target[0].id===t.id&&found.mode===parsed.mode&&
      found.rows.map(v=>v.id).sort().join()===parsed.rows.map(v=>v.id).sort().join()&&
      obStandardWordKey(mutation)===obStandardWordKey($('obStandardMutation').value);
     if(!correct)mistakes.push([type,query,found.mode,parsed.mode,sn,$('obStandardMutation').value]);
     return {query,correct};
    };
    const common=await match(phrases[0]);
    const scientific=phrases.length===2?await match(phrases[1]):common;
    const query=common.query,correct=common.correct&&scientific.correct;
    if(sourceId&&type==='variants'&&found.mode==='EXACT'&&(found.rows.length!==1||found.rows[0].exhibition_variant_id!==sourceId))errors.push(['wrong variant',query]);
    const label={variants:'Varietà espositiva',mutations:'Mutazione',breeds:'Razza',profiles:'Profilo colore'}[type];
    if(type==='variants'&&found.mode.startsWith('EFI_')&&(obFOIEFINotice(found.rows[0],mutation)||obFOIEFISelected(found.rows[0],mutation))?.variant_id!==sourceId)errors.push(['wrong EFI variant',query]);
    const mode={EXTRACT87:'Voce o gruppo del fascicolo',OP_LIST:'Elenco mostre OP 2026',EFI_NOTICE:'Solo avviso EFI',EFI_HISTORY:'Estratto storico EFI',EFI_PARTIAL:'Riscontro parziale EFI',EFI_EXTRACT:'Estratto EFI da convalidare',GENERAL:'Riferimento per razza',PROFILE:'Profilo colore',EXACT:'Varietà corrispondente',RELATED:'Testo correlato',FALLBACK:'Riferimento generale',NONE:'Nessun testo',FORM:'Sottospecie'}[found.mode]||found.mode;
    const selected=r.explicitChoice?(r.gridChoices||[]).map(g=>g.template.metadata.grid_code).join(' / '):r.template.metadata.grid_code||r.template.title;
    audit.push([label,sourceId||breedId||'',t.id,subject.specie,query,scientific.query,mode,found.rows.length,r.explicitChoice?'Scelta richiesta':'Proposta',selected,correct?'Sì':'No']);
   }

   for(const x of (r.gridChoices||r.efiChoices||[r])){
    if(!x.criteria.length||!x.template.is_current||!v3092OfficialTemplate(x.template)||x.template.taxon_id!==r.taxon.id)errors.push(['choice',type,subject.specie,breed,mutation]);
    required.add(x.template.id);
   }
  };
  for(const t of c.taxa.values()){
   await test('taxa',t,t.id===colour.taxon_id?'Canarino di colore':'','');
   if(t.group_code==='EFI'){
    await test('efi',t,'','Ancestrale','EFI_STANDARD');
    await test('efi',t,'','Bianco','EFI_WHITE');
   }
  }
  for(const b of c.breeds.values())await test('breeds',c.taxa.get(b.taxon_id),b.name,'',null,b.id);
  for(const [type,collection] of [['mutations',c.mutations],['variants',c.variants]]){
   for(const v of collection.values()){
    const t=c.taxa.get(v.taxon_id);
    const b=c.breeds.get(v.breed_id);
    await test(type,t,b?.name||(t.id===colour.taxon_id?'Canarino di colore':''),v.name,null,b?.id,v.id);
   }
  }
  for(const p of profiles){
   await test('profiles',tCanary,'Canarino di colore',p.name,p.grid);
   for(const a of p.aliases)if(obFOIColourProfile(colour,a)?.name!==p.name)errors.push(['alias',a]);
  }
  const coldDoc=obStandardLibrary;
  try{
   obStandardLibrary=null;
   const cold=await v3092AutoResolve({specie:'Canarino',razza:'Canarino di colore',mutazione:'Rubino intenso ad ali bianche'});
   if(cold.explicitChoice||cold.template?.metadata.grid_code!=='COLORE_LIPOCROMICI')errors.push(['cold',cold.reason]);
  }finally{obStandardLibrary=coldDoc;}
  return {counts,errors,audit,mistakes,templates:templates.length,fieldCount,negatives,unreached:templates.filter(t=>!required.has(t.id)).map(t=>t.title)};
 });
 console.log('Matrice',JSON.stringify(matrix.counts),matrix.templates,matrix.fieldCount,matrix.negatives);
 console.log('Anomalie',matrix.errors.length,JSON.stringify(matrix.errors.slice(0,12)),matrix.unreached.length,JSON.stringify(matrix.unreached.slice(0,6)));
 console.log('Nomi completi',matrix.audit.length,matrix.audit.reduce((n,row)=>n+(row[4]===row[5]?1:2),0),matrix.mistakes.length,JSON.stringify(matrix.mistakes.slice(0,5)));
 assert.equal(matrix.audit.length,972);
 assert.deepEqual(matrix.mistakes,[]);
 if(process.env.FOI_REPORT){
  const headings=['Serie','ID catalogo','ID taxon','Nome in app','Ricerca con nome comune','Ricerca con nome scientifico','Risultato descrittivo','Documenti trovati','Apertura scheda','Griglia o alternative','Ricerca coerente'];
  const quote=value=>{const s=String(value);if(/^\s*[=+\-@]/.test(s))throw Error('Valore CSV non testuale');return '"'+s.replace(/"/g,'""')+'"';};
  fs.writeFileSync(process.env.FOI_REPORT,[headings,...matrix.audit].map(row=>row.map(quote).join(',')).join('\n')+'\n');
 }
 assert.deepEqual(matrix.errors,[]);
 assert.deepEqual(matrix.unreached,[]);
 const actualDOM=await page.evaluate(async()=>{
  const c=obStandardLibrary, errors=[], tables={};
  let docs=0,profiles=0,grids=0,onlyDecision=0,totalGap=0,indexNotes=0,groupLinks=0;
  const scopeOP={taxa:0,groups:0,pairs:0,notes:0};
  const checkTable=(root,name)=>{
   const tt=[...root.querySelectorAll('table')];
   if(!tt.length||/undefined|NaN|\[object Object\]/.test(root.textContent))errors.push([name,'render']);
   for(const t of tt){
    if(!t.querySelector('tbody tr'))errors.push([name,'empty']);
    const foot=t.querySelector('tfoot td');
    if(foot&&foot.textContent!=='100')errors.push([name,'total']);
   }
   return tt;
  };
  for(const v of c.versions){
   $('obStandardSpecies').value=c.taxa.get(v.taxon_id)?.common_name||'';
   $('obStandardMutation').value='';
   $('obStandardBreed').value='';
   await obOpenStandard(v.id);
   const root=$('obStandardDetail');
   docs++;
   if(v.source_id==='src:foi:timbrado:club-published-standard'){
    if(root.querySelector('table')||!root.textContent.includes('ratificato'))errors.push([v.title,'Timbrado']);
    onlyDecision++;
   }else{
    const tt=checkTable(root,v.title);
    tables[tt.length]=(tables[tt.length]||0)+1;
   }
   for(const p of v.metadata?.foi_italia_colour_block36?.profiles||[]){
    $('obStandardMutation').value=p.name;
    await obOpenStandard(v.id);
    const tt=checkTable(root,p.name);
    const text=root.querySelector('h3')?.textContent;
    if(!text?.endsWith(p.name)||tt.length!==1||root.querySelectorAll('small').length<p.keys.length)errors.push([p.name,'criteria']);
    profiles++;
   }
  }
  for(const t of c.taxa.values()){
   if(c.versions.some(v=>v.taxon_id===t.id))continue;
   const box=document.createElement('div');
   await obRenderStandardJudging(null,box,obStandardRequest,{taxon_id:t.id,title:t.common_name});
   const tt=checkTable(box,t.scientific_name||t.common_name);
   if(tt.length!==(t.group_code==='EFI'?2:1))errors.push([t.common_name,'group']);
   if(box.textContent.includes('non presenta uno standard individuale'))totalGap++;
   const evidence=fixtures.ob_judging_sheet_templates.find(g=>g.taxon_id===t.id&&g.is_current&&g.official_sheet)?.metadata?.foi_italia_scope_block43;
   const opBox=box.querySelector('[data-foi-op-scope]');
   if(t.group_code==='PSITTACIFORMI'){
    const sheets=fixtures.ob_judging_sheet_templates.filter(g=>g.taxon_id===t.id&&g.is_current&&g.official_sheet);
    const d=sheets[0].metadata?.foi_italia_op_scope58;
    if(!d||!opBox||opBox.dataset.foiOpScope!==t.id||d.scientific!==t.scientific_name||
       (d.note&&!opBox.textContent.includes(d.note))||(d.document&&!opBox.textContent.includes(d.document+' · ed. '+d.edition+' · pag. '+d.page))||
       (d.state==='RANGO_DIVERSO'&&opBox.open)||[...opBox.querySelectorAll('a')].some(a=>a.hostname!=='www.foi.it')){
     errors.push([t.common_name,'scope OP']);continue;
    }
    const lines=[...opBox.querySelectorAll('[data-foi-competition] p')];
    if(lines.length!==d.refs.length||d.refs.some(([,p,team,single,name],i)=>!lines[i].textContent.includes(name)||
        !lines[i].textContent.includes('Singolo '+single+' · Stamm '+team+' · pag. '+p)))errors.push([t.common_name,'category OP']);
    const isolated=document.createElement('div');
    obFOIOPGroup(isolated,{...t,id:'wrong'},sheets,'');
    obFOIOPGroup(isolated,t,[...sheets,...sheets],'');
    if(isolated.childElementCount)errors.push([t.common_name,'scope mix']);
    obFOIOPGroup(isolated,t,sheets,'mutazione non identificata');
    if(isolated.querySelector('[data-foi-competition]'))errors.push([t.common_name,'mutation']);
    scopeOP.taxa++;scopeOP.pairs+=lines.length;if(lines.length)scopeOP.groups++;if(d.document)scopeOP.notes++;
   }else if(opBox)errors.push([t.common_name,'OP leak']);
   const notes=box.querySelectorAll('[data-foi-scope]');
   if(evidence){
    if(notes.length!==1||!notes[0].textContent.includes(evidence.note)||
     [...notes[0].querySelectorAll('a')].some(a=>a.hostname!=='www.foi.it')||
     notes[0].querySelectorAll('a').length!==(evidence.scope==='HISTORICAL_MINUTES_ONLY'?4:1))errors.push([t.common_name,'source']);
    if(evidence.details&&(!notes[0]?.querySelector('details:not([open])')||evidence.details.some(s=>!notes[0]?.textContent.includes(s))))errors.push([t.common_name,'scope']);
    indexNotes++;
   }else if(notes.length)errors.push([t.common_name,'leak']);
   if(box.querySelector('a[href*="/generi-specie-razze-riconosciute/ondulati-ed-altri-psittaciformi"]')&&!evidence)groupLinks++;
   grids++;
  }
  return {docs,onlyDecision,profiles,grids,tables,totalGap,indexNotes,groupLinks,scopeOP,errors};
 });
 console.log('Controlli della pagina',JSON.stringify(actualDOM).slice(0,570));
 assert.deepEqual(actualDOM.errors,[]);
 console.log('Ambito OP',JSON.stringify(actualDOM.scopeOP));
 assert.deepEqual(actualDOM.scopeOP,{taxa:297,groups:138,pairs:350,notes:17});
 assert.deepEqual([actualDOM.indexNotes,actualDOM.groupLinks],[23,286]);
 assert.deepEqual([actualDOM.docs,actualDOM.onlyDecision,actualDOM.profiles,actualDOM.grids,actualDOM.totalGap],[202,2,78,338,12]);
 const forms=await page.evaluate(async()=>{
  let n=0,items=0,choices=0;const bad=[];
  const input=async name=>{
   $('obStandardSpecies').value=name;
   obStandardInputChanged('Species');
   await obSearchStandard();
   for(let i=0;i<20;i++)await Promise.resolve();
   return $('obStandardDetail');
  };
  for(const v of obStandardLibrary.versions){
   const forms=v.metadata?.foi_italia_forms_block39?.profiles||[];
   for(const p of forms){
    const name=p.taxon+' '+p.name, box=await input(name);
    const ok=box.querySelector('h3')?.textContent===name&&box.querySelectorAll('table').length===1&&box.querySelectorAll('h5').length===p.items.length;
    if(!ok||p.items.some(i=>!box.textContent.includes(i.text)))bad.push([name,box.querySelector('h3')?.textContent]);
    n++;items+=p.items.length;
    if(p.aliases.includes(p.subspecies)&&forms.filter(x=>x.subspecies===p.subspecies).length===1){
     const alias=await input(p.taxon+' '+p.subspecies);
     if(alias.querySelector('h3')?.textContent!==name)bad.push(['alias',name]);
    }
   }
   for(const sub of new Set(forms.map(p=>p.subspecies))){
    const group=forms.filter(p=>p.subspecies===sub);
    if(group.length<2)continue;
    const list=await input(group[0].taxon+' '+sub);
    if(list.querySelector('table')||list.querySelectorAll('button').length!==group.length)bad.push(['selection',sub]);
    list.querySelector('button')?.click();
    for(let i=0;i<20;i++)await Promise.resolve();
    if(!list.querySelector('table'))bad.push(['click',sub]);
    choices++;
   }
  }
  return {n,items,choices,bad};
 });
 console.log('Sottospecie',JSON.stringify(forms).slice(0,640));
 assert.deepEqual(forms,{n:27,items:140,choices:2,bad:[]});
 const agapornis=await page.evaluate(async()=>{
  const c=obStandardLibrary,failures=[];
  const docs=c.versions.filter(v=>v.metadata?.foi_italia_pdf_block41);
  let checked=0;
  for(const doc of docs){
   const taxon=c.taxa.get(doc.taxon_id),variant=c.variants.get(doc.exhibition_variant_id);
   const query=taxon.scientific_name+' '+variant.name;
   if(taxon.id!==variant.taxon_id)failures.push([query,'taxon']);
   $('obStandardSpecies').value=query;
   obStandardInputChanged('Species');
   await obSearchStandard();
   for(let i=0;i<30;i++)await Promise.resolve();
   const root=$('obStandardDetail'),ref=doc.metadata.foi_italia_pdf_block41;
   const criteria=fixtures.ob_standard_criteria.filter(x=>x.standard_version_id===doc.id);
   if(root.querySelector('h3')?.textContent!==doc.title||root.querySelectorAll('table').length!==1||
    criteria.length!==5||criteria.some(x=>!root.textContent.includes(x.ideal))||
    !root.textContent.includes(ref.document)||!root.textContent.includes('pag. '+ref.pages)){
    failures.push([query,root.querySelector('h3')?.textContent]);continue;
   }
   checked+=criteria.length;
  }
  return {docs:docs.length,checked,failures};
 });
 console.log('Agapornis',JSON.stringify(agapornis).slice(0,500));
 assert.deepEqual(agapornis,{docs:26,checked:130,failures:[]});
 assert.deepEqual([matrix.templates,matrix.fieldCount,matrix.negatives],[576,3406,572]);
 for(const [type,count] of Object.entries({taxa:458,breeds:40,mutations:689,variants:165,profiles:78,efi:142})){
  assert.equal(Object.values(matrix.counts[type]).reduce((a,b)=>a+b),count);
 }
 const efi=await page.evaluate(async()=>{
  const errors=[],blocks={},c=obStandardLibrary;
  for(const v of c.versions){
   const b=v.metadata?.foi_italia_efi_profiles;
   if(!b)continue;
   const taxon=c.taxa.get(v.taxon_id),stat=blocks[b.block]??={docs:0,profiles:0,items:0,partial:0};
   stat.docs++;stat.items+=b.common.length;
   $('obStandardSpecies').value=taxon.common_name;
   $('obStandardBreed').value='';$('obStandardMutation').value='';
   await obOpenStandard(v.id);
   const detail=$('obStandardDetail');
   if(detail.querySelectorAll('details button').length!==b.profiles.length+(b.notices?.length||0))errors.push(['choices',taxon.common_name]);
   if(obFOIEFISelected(v,'Colore del tutto ignoto')||obFOIEFIProfiles({...v,id:'invalid'}).length||
      obFOIEFIProfiles({...v,taxon_id:'invalid'}).length)errors.push(['scope',taxon.common_name]);
   for(const notice of b.notices||[]){
    $('obStandardMutation').value=notice.name;
    await obOpenStandard(v.id);
    const mode=obStandardSearchRows({taxa:new Set([v.taxon_id]),species:taxon.common_name,mutation:notice.name,breed:''}).mode;
    if(obFOIEFISelected(v,notice.name)||mode!=='EFI_NOTICE'||!detail.textContent.includes(notice.text)||
       detail.querySelector('h5')||detail.querySelectorAll('table').length!==2||
       (notice.url&&detail.querySelector('a')?.href!==notice.url))errors.push(['notice',notice.name]);
    stat.notices=(stat.notices||0)+1;
   }
   const fallback=structuredClone(v);
   for(const notice of fallback.metadata.foi_italia_efi_profiles.notices||[]){
    notice.variant_id='invalid';notice.mutation_id='invalid';
   }
   if(obFOIEFINotices(fallback).length)errors.push(['stale notice',taxon.common_name]);
   const malformed=structuredClone(v);
   malformed.metadata.foi_italia_efi_profiles.documents[b.base].sha256='stale';
   if(obFOIEFIProfiles(malformed).length)errors.push(['document',taxon.common_name]);
   for(const p of b.profiles){
    const found=obFOIEFISelected(v,p.name);
    if(found!==p||obFOIEFISelected(v,p.name+' incerto')||(taxon.common_name==='Cardellino'&&p.name==='Agata'&&found?.name!=='Agata'))errors.push(['match',p.name]);
    for(const a of p.aliases||[])if(obFOIEFISelected(v,a)!==p)errors.push(['alias',a]);
    $('obStandardMutation').value=p.name;
    await obOpenStandard(v.id);
    const all=[...p.items,...b.common],txt=detail.textContent;
    const sheets=[...detail.querySelectorAll('table')];
    const expected=obStandardWordKey(p.name)==='albino'?4:5;
    if(detail.querySelector('h3')?.textContent!==taxon.common_name+' · '+p.name||sheets.length!==2||
       sheets[0]?.querySelectorAll('tbody tr').length!==expected||sheets.some(t=>t.querySelector('tfoot td')?.textContent!=='100')||
       detail.querySelectorAll('h5').length!==all.length||detail.querySelectorAll('small').length!==all.length||
       all.some(i=>!txt.includes(i.text)||!txt.includes(b.documents[i.source].pdf)||!txt.includes('pag. '+i.page))||
       (p.reference&&detail.querySelector('a')?.href!==p.reference)||(p.limit&&!txt.includes(p.limit))||(b.dating==='historical'&&!txt.includes('Riferimento storico FOI')))errors.push(['detail',taxon.common_name,p.name]);
    stat.profiles++;stat.items+=p.items.length;if(p.limit)stat.partial++;
   }
  }
  return {blocks,errors};
 });
 console.log('Estratti EFI',JSON.stringify(efi).slice(0,440));
 assert.deepEqual(efi,{blocks:{45:{docs:2,profiles:37,items:205,partial:2},46:{docs:3,profiles:25,items:103,partial:0,notices:2},47:{docs:4,profiles:21,items:117,partial:0,notices:3},48:{docs:4,profiles:10,items:103,partial:0,notices:5},60:{docs:1,profiles:1,items:7,partial:0,notices:1}},errors:[]});
 const groupsEFI=await page.evaluate(async()=>{
  const stats={species:0,refs:0,age:0,organetto:0},errors=[];
  $('obStandardMutation').value='';$('obStandardBreed').value='';
  for(const t of obStandardLibrary.taxa.values()){
   if(t.group_code!=='EFI'||!t.active)continue;
   const sheets=fixtures.ob_judging_sheet_templates.filter(j=>j.taxon_id===t.id&&j.is_current&&
    j.organization_id==='FOI'&&j.official_sheet&&j.status==='VERIFIED'&&j.source_id==='src:foi:efi:scheda-2026-09-07');
   if(sheets.length!==2||new Set(sheets.map(j=>j.metadata?.grid_code)).size!==2)errors.push('griglie '+t.scientific_name);
   const meta=sheets[0]?.metadata?.foi_italia_efi_group54;
   const root=document.createElement('div');
   await obRenderStandardJudging(null,root,obStandardRequest,{taxon_id:t.id,title:t.common_name});
   const box=root.querySelector('[data-foi-efi-species]');
   if(t.scientific_name==='Acanthis flammea'){
    if(!root.querySelector('[data-foi-efi-competition]')?.textContent.includes('Singolo GH42'))errors.push('organetto');
    stats.organetto++;
    continue;
   }
   const lines=[...root.querySelectorAll('[data-foi-competition] p')];
   if(!meta||root.querySelectorAll('[data-foi-efi-species]').length!==1||box.dataset.foiEfiSpecies!==t.id||
      lines.length!==meta.refs.length||box.textContent.includes('fino a tre anni')!==meta.age_exception||
      meta.refs.some(([k,p,st,one,scope],i)=>!lines[i].textContent.includes('Singolo '+one+' · Stamm '+st+' · pag. '+p)||
       !lines[i].textContent.includes(scope)))errors.push(t.scientific_name);
   if(box?.textContent.includes('fino a tre anni'))stats.age++;
   stats.species++;stats.refs+=lines.length;
   const negative=document.createElement('div');
   obFOIEFISpecies(negative,t,sheets,'nome incerto');
   obFOIEFISpecies(negative,t,[sheets[0],{metadata:{}}],'');
   if(negative.children.length)errors.push('negativo '+t.common_name);
  }
  return {stats,errors:errors.slice(0,6)};
 });
 console.log('Categorie di specie EFI',JSON.stringify(groupsEFI));
 assert.deepEqual(groupsEFI,{stats:{species:70,refs:217,age:8,organetto:1},errors:[]});
 const sizeOP=await page.evaluate(async()=>{
  const stats={taxa:0,forms:0,unmatched:0,newNames:0},errors=[];
  const scratch=document.createElement('div');
  for(const t of obStandardLibrary.taxa.values()){
   if(t.group_code!=='PSITTACIFORMI'||!t.active)continue;
   const sheets=fixtures.ob_judging_sheet_templates.filter(j=>j.taxon_id===t.id&&j.metadata?.foi_italia_op_table53);
   let meta=sheets[0]?.metadata.foi_italia_op_table53;
   if(t.scientific_name==='Aratinga auricapillus'&&sheets[0].metadata.foi_italia_op_alias68){
    meta={...meta,note:'',rows:[['Aratinga auricapilla auricapilla','',4,'30',3],['Aratinga auricapilla aurifrons','',4,'30',3]]};
   }
   const root=document.createElement('div');
   await obRenderStandardJudging(null,root,obStandardRequest,{taxon_id:t.id,title:t.common_name});
   const box=root.querySelector('[data-foi-size]'),lines=[...root.querySelectorAll('[data-foi-form-name]')];
   if(!meta||root.querySelectorAll('[data-foi-size]').length!==1||box.dataset.foiSize!==t.id||
      box.querySelector('a')?.hostname!=='www.foi.it'||lines.length!==meta.rows.length||
      (meta.note&&!box.textContent.includes(meta.note))||meta.rows.some(([name,updated,p,size,years],i)=>
       lines[i].dataset.foiFormName!==name||!lines[i].textContent.includes(updated)||
       !lines[i].textContent.includes('Taglia in elenco '+size+' · Anni di esposizione '+years+' · pag. '+p)))errors.push(t.scientific_name);
   if(!lines.length){
    stats.unmatched++;
    if(!box?.textContent.includes('Misura e anni non attribuiti'))errors.push('missing '+t.scientific_name);
   }
   stats.taxa++;stats.forms+=lines.length;stats.newNames+=lines.filter(l=>l.textContent.includes('Nuova nomenclatura')).length;
   obFOITaxonMeasures(scratch,{...t,id:'incorrect'},sheets);
   obFOITaxonMeasures(scratch,t,[...sheets,{metadata:{}}]);
  }
  if(scratch.children.length)errors.push('invalid or inconsistent');
  return {stats,errors:errors.slice(0,5)};
 });
 console.log('Taglie OP',JSON.stringify(sizeOP));
 assert.deepEqual(sizeOP,{stats:{taxa:383,forms:764,unmatched:2,newNames:108},errors:[]});
 const seasonCanary=await page.evaluate(async()=>{
  const c=obStandardLibrary,errors=[],stats={breeds:0,profiles:0,selections:0,codes:0,couples:0,missing:0};
  for(const doc of c.versions.filter(v=>v.metadata?.foi_italia_canary52)){
   const d=doc.metadata.foi_italia_canary52;
   const scratch=document.createElement('div');
   obFOICanaryCompetition(scratch,{...doc,id:'wrong'});
   if(scratch.children.length)errors.push(['cross',doc.id]);
   for(const x of d.entries){
    $('obStandardSpecies').value='Canarino';obStandardInputChanged('Species');
    if(doc.breed_id){stats.breeds++;$('obStandardBreed').value=x.name;}
    else{stats.profiles++;$('obStandardMutation').value=x.name;}
    await obOpenStandard(doc.id);
    const panel=$('obStandardDetail').querySelector('[data-foi-canary]'),select=panel?.querySelector('select');
    if(!select||panel.dataset.foiCanary!==x.name||select.options.length!==(doc.breed_id?2:5)){
     errors.push(['panel',x.name]);continue;
    }
    for(const option of select.options){
     select.value=option.value;select.dispatchEvent(new Event('change'));
     stats.selections++;
     const expected=x.refs.filter(r=>r[0]===option.value);
     const lines=[...panel.querySelectorAll('[data-foi-competition] p')];
     stats.codes+=lines.length;
     if(!expected.length){
      stats.missing++;
      if(x.name!=='Albino dominante'||!panel.textContent.includes('Non risulta una voce distinta'))errors.push(['missing',x.name]);
     }
     if(x.couple){
      stats.couples++;
      if(!panel.textContent.includes('Coppia '+x.couple))errors.push(['couple',x.name]);
     }
     if(expected.length!==lines.length||expected.some(([book,p,team,single,label],idx)=>{
      const text=lines[idx].textContent;
      return !text.includes(single+' · Stamm '+team+' · pag. '+p)||!text.includes(label)||
       (team==='E319'&&!text.includes('da verificare'));
     }))errors.push(['wrong',x.name,option.value]);
     if(x.name==='Giallo intenso'&&option.value==='3'&&(!panel.textContent.includes('Singolo D6 ')||!panel.textContent.includes('Singolo D8 ')))errors.push(['yellow']);
     if(x.name==='Bianco recessivo'&&option.value==='C'&&!panel.textContent.includes('Singolo D60 '))errors.push(['white']);
     if(x.name==='Rasmi Persian'&&option.value==='C'&&(panel.textContent.includes('Singolo E320 ')||!panel.textContent.includes('stampa E330 ')))errors.push(['rasmi']);
    }
   }
  }
  return {stats,errors:errors.slice(0,5)};
 });
 console.log('Categorie canarini',JSON.stringify(seasonCanary).slice(0,510));
 assert.deepEqual(seasonCanary,{stats:{breeds:40,profiles:78,selections:470,codes:843,couples:6,missing:2},errors:[]});
 const seasonOP=await page.evaluate(async()=>{
  const c=obStandardLibrary,fail=[],stats={taxa:0,mutations:0,variants:0,queries:0,pairs:0,excluded:0,described:0,traits:0,faults:0,held:0};
  for(const doc of c.versions.filter(v=>v.metadata?.foi_italia_op_block50)){
   const t=c.taxa.get(doc.taxon_id);
   stats.taxa++;
   if(obFOIOPEntries({...doc,taxon_id:'wrong'}).length||obFOIOPEntry(doc,'xxx blu')||obFOIOPEntry(doc,'albino xyz'))fail.push(t.common_name);
   const info=doc.metadata.foi_italia_op_descriptions55;
   if(info){
    const first=info.profiles[0], key=obFOIOPEntry(doc,first.name);
    for(const patch of [{taxon_id:'other'},{version_id:'other'},{issuer:'other'},{scientific:'other'},{sha256:'wrong'},
      {full_validation:true},{edition:'wrong'},{document:'wrong'},{profiles:[first,first]},{profiles:[{...first,items:[]}]},
      {profiles:[{...first,end:0}]},{pending:[first.name]}]){
     const bad={...doc,metadata:{...doc.metadata,foi_italia_op_descriptions55:{...info,...patch}}};
     if(obFOIOPDescription(bad,key))fail.push(['incoerenza non rilevata',first.name,Object.keys(patch)]);
    }
    if(obFOIOPDescription(doc,{...key,state:'NON_GIUDICATA'}))fail.push(['esclusione',first.name]);
   }
   for(const x of doc.metadata.foi_italia_op_block50.entries){
    const query=t.scientific_name+' '+x.name;
    $('obStandardSpecies').value=query;obStandardInputChanged('Species');await obSearchStandard();
    for(let i=0;i<36;i++)await Promise.resolve();
    const d=$('obStandardDetail'),op=d.querySelector('[data-foi-op]');
    const expected=x.refs||[],codes=op?.querySelectorAll('[data-foi-competition] p')||[];
    const excluded=x.state==='NON_GIUDICATA';
    if(op?.dataset.foiOpName!==x.name||op?.dataset.foiOp!==x.state||!op?.textContent.includes('pag. '+x.pages)||
       codes.length!==expected.length||expected.some((r,i)=>!codes[i].textContent.includes('Singolo '+r[3]+' · Stamm '+r[2]+' · pag. '+r[1]))||
       d.querySelectorAll('table').length!==(excluded?0:1)||(!x.variant_id&&d.querySelector('h3')?.textContent!==t.common_name+' · '+x.name))
     fail.push([query,op?.dataset.foiOpName,codes.length,d.querySelectorAll('table').length,d.querySelector('h3')?.textContent]);
    const card=d.querySelector('[data-foi-op-description]'),pending=d.querySelector('[data-foi-op-pending]');
    const profile=info?.profiles.find(p=>p.name===x.name);
    if(profile){
     const tags=[...(card?.querySelectorAll('[data-foi-op-trait]')||[])];
     if(!card||card.dataset.foiOpDescription!==x.name||pending||x.variant_id||x.state!=='VOCE'||
        tags.length!==profile.items.length||tags.some((r,i)=>r.textContent!==profile.items[i].join(' · '))||
        card.querySelector('[data-foi-op-fault]')?.textContent!==profile.fault||!card.textContent.includes(profile.title)||
        !card.textContent.includes(info.edition+' · pag. '+profile.page+(profile.end!==profile.page?'–'+profile.end:''))||
        !card.textContent.includes('da confermare')||card.querySelector('table'))fail.push(['profilo',query]);
     stats.described++;stats.traits+=tags.length;if(profile.fault)stats.faults++;
    }else if(card)fail.push(['profilo improprio',query]);
    if(info?.pending.includes(x.name)){
     if(pending?.dataset.foiOpPending!==x.name||x.state!=='VOCE')fail.push(['sospeso',query]);
     stats.held++;
    }else if(pending)fail.push(['avviso improprio',query]);
    stats.queries++;stats.pairs+=codes.length;
    if(x.mutation_id)stats.mutations++;
    if(x.variant_id)stats.variants++;
    if(excluded)stats.excluded++;
   }
  }
  for(const [name,q,state,code] of [
   ['Agapornis roseicollis','Albino','VOCE','J-102'],['Agapornis fischeri','Albino','NON_GIUDICATA'],
   ['Agapornis fischeri','Ino','SERIE'],['Agapornis fischeri','Blu 2','PARZIALE'],
   ['Forpus coelestis','Blu','VOCE','J-334'],['Forpus passerinus','Blu','NON_RISCONTRATA'],
   ['Agapornis roseicollis','Isabella','NON_RICONOSCIUTA','J-106'],['Agapornis roseicollis','Faccia arancio avorio F.B.','NON_GIUDICATA'],
   ['Agapornis taranta','verde misty D.F.','VOCE','J-212'],['Agapornis fischeri','Viola verde','NON_GIUDICATA']
  ]){
   const v=c.versions.find(x=>c.taxa.get(x.taxon_id)?.scientific_name===name&&x.metadata?.foi_italia_op_block50),x=obFOIOPEntry(v,q);
   if(x?.state!==state||(code&&!x.refs?.some(r=>r[3]===code)))fail.push([name,q,state,code]);
  }
  return {stats,fail:fail.slice(0,5)};
 });
 console.log('Elenco OP',JSON.stringify(seasonOP).slice(0,630));
 assert.deepEqual(seasonOP,{stats:{taxa:12,mutations:156,variants:26,queries:501,pairs:772,excluded:71,described:244,traits:1364,faults:93,held:9},fail:[]});
 const coverage=await page.evaluate(async()=>{
  const results=[],bad=[],c=obStandardLibrary;
  let efi=0,pairs=0,forms=0,checkOnly=0;
  const route=async q=>{
   $('obStandardSpecies').value=q;obStandardInputChanged('Species');
   await obSearchStandard();
   for(let i=0;i<32;i++)await Promise.resolve();
  };
  for(const v of c.variants.values()){
   const t=c.taxa.get(v.taxon_id);
   const breed=t.group_code==='CANARINI'?'Canarino di colore':'';
   const q=[t.common_name,breed,v.name].filter(Boolean).join(' ');
   await route(q);
   const docs=$('obStandardDetail'),grid=$('obStandardResults');
   const found=obStandardSearchRows({taxa:new Set([v.taxon_id]),species:t.common_name,breed:obStandardNorm(breed),mutation:obStandardNorm(v.name)});
   const doc=found.rows[0];
   const header=docs.querySelector('h3')?.textContent;
   const proof=grid.querySelector('[data-foi-historical-id]');
   const shown=[...docs.querySelectorAll('table'),...grid.querySelectorAll('table')];
   let ok=shown.length===(t.group_code==='EFI'?2:1)&&shown.every(table=>table.querySelector('tfoot td')?.textContent==='100');
   if(found.mode==='NONE')ok=ok&&!doc&&!header&&proof?.dataset.foiHistoricalId===v.id&&proof?.querySelector('a')?.hostname==='www.foi.it';
   else if(found.mode==='EXACT')ok=ok&&doc.exhibition_variant_id===v.id&&header===doc.title;
   else if(found.mode==='PROFILE')ok=ok&&header?.endsWith(obFOIColourProfile(doc,v.name)?.name);
   else if(found.mode.startsWith('EFI_'))ok=ok&&header===t.common_name+' · '+v.name;
   else ok=false;
   const panels=$('standardFOI').querySelectorAll('[data-foi-efi-competition]');
   if(t.group_code==='EFI'){
    efi++;
    const panel=panels[0],entry=v.metadata?.foi_italia_categories51;
    const refs=entry?.refs||[],lines=panel?.querySelectorAll('[data-foi-competition] p')||[];
    pairs+=lines.length;
    ok=ok&&panels.length===1&&panel?.dataset.foiEfiCompetition===v.id&&refs.length===lines.length&&
      refs.every(([k,p,st,single,label],idx)=>lines[idx].textContent.includes('Singolo '+single+' · Stamm '+st+' · pag. '+p)&&
       lines[idx].textContent.includes(label)&&lines[idx].textContent.startsWith(k==='C'?'Campionati':'Mostre ornitologiche'))&&
      panel.querySelector('a')?.hostname==='www.foi.it';
    if(entry?.state==='DA_VERIFICARE'){
     checkOnly++;ok=ok&&panel?.textContent.includes('Abbinamento da verificare');
    }
   }else if(panels.length)ok=false;
   if(!ok)bad.push([q,found.mode,header,shown.length]);
   results.push([v.id,t.id,q,found.mode,proof?'Verbale storico e categorie FOI 2026':header||'',shown.length,ok?'Sì':'No']);
  }
  const fixture=fixtures.ob_judging_sheet_templates.find(x=>x.metadata?.foi_italia_organetto_block49);
  const proof=fixture.metadata.foi_italia_organetto_block49;
  const taxon=c.taxa.get(proof.taxon_id);
  let checks=0;
  for(const x of [...proof.variants,...proof.forms]){
   for(const name of [x.name,...(x.aliases||[])]){
    await route(taxon.scientific_name+' '+name);
    const panel=$('obStandardResults').querySelector('[data-foi-historical-id]');
    if(panel?.dataset.foiHistoricalId!==(x.variant_id||x.form_id)||!panel?.textContent.includes(x.note)||
       panel.querySelectorAll('a').length!==x.refs.length||$('obStandardDetail').textContent)bad.push(['verbale',name]);
    if(x.form_id){
     const rows=[...$('obStandardResults').querySelectorAll('[data-foi-competition] p')].map(p=>p.textContent);
     const single=['Cabaret','Flammea'].includes(x.name)?'GH40':'GH42';
     if(rows.length!==2||!rows[0].includes('Singolo '+single+' ')||!rows[1].includes('Singolo GH16 '))bad.push(['sottospecie',name,rows]);
     if(x.name===name)forms++;
    }
    checks++;
   }
  }
  await route(taxon.common_name+' Pastello');
  const box=$('obStandardResults');
  if(box.querySelector('[data-foi-historical-id]')||!box.textContent.includes('due basi'))bad.push(['ambiguous']);
  const button=[...box.querySelectorAll('button')].find(x=>x.textContent==='Pastello Bruno');
  button?.click();
  for(let i=0;i<30;i++)await Promise.resolve();
  if(!button||!box.querySelector('[data-foi-historical-id]')?.textContent.includes('Pastello Bruno'))bad.push(['button']);
  await route(taxon.common_name+' Bruno incerto');
  if(box.querySelector('[data-foi-historical-id]'))bad.push(['extra term']);
  const rows=fixtures.ob_judging_sheet_templates.filter(x=>x.metadata?.foi_italia_organetto_block49);
  const partial=structuredClone(rows);partial[0].metadata.foi_italia_organetto_block49.category_confirmed=true;
  const scratch=document.createElement('div');obFOIHistoricalNames(taxon,partial,'Bruno',scratch);
  if(scratch.textContent)bad.push(['inconsistent']);
  const isolated=document.createElement('div'),target=[...c.variants.values()].find(x=>x.taxon_id===taxon.id);
  obFOIEFICompetition(isolated,'wrong',target.id);
  obFOIEFICompetition(isolated,taxon.id,target.id,{form_id:'wrong',name:'Cabaret'});
  if(isolated.children.length)bad.push(['scope']);
  return {results,checks,bad,efi,pairs,forms,checkOnly};
 });
 console.log('Varietà a schermo',coverage.results.length,coverage.checks,JSON.stringify(coverage.bad).slice(0,420));
 assert.equal(coverage.results.length,165);
 assert.equal(new Set(coverage.results.map(x=>x[0])).size,165);
 assert.equal(coverage.checks,15);
 assert.deepEqual(coverage.bad,[]);
 console.log('Categorie EFI',coverage.efi,coverage.pairs,coverage.forms,coverage.checkOnly);
 assert.deepEqual([coverage.efi,coverage.pairs,coverage.forms,coverage.checkOnly],[121,389,5,17]);
 if(process.env.FOI_VARIANTS){
  const quote=x=>'"'+String(x).replace(/"/g,'""')+'"';
  const labels=['ID varietà','ID taxon','Ricerca','Modalità','Dettaglio','Griglie','Controllo pagina'];
  fs.writeFileSync(process.env.FOI_VARIANTS,[labels,...coverage.results].map(row=>row.map(quote).join(',')).join('\n')+'\n');
 }
 const uiCases=[
 ['Cyanoramphus novaezelandiae cookii',0,/banda oculare più chiara/],
 ['Cyanoramphus novaezelandiae saissetti',0,/Variante di ricerca/],
 ['Cyanoramphus novaezelandiae cooki Blu',0,/Rimuovi la razza/],
 ['Cyanoramphus cookii Blu',1,/non descrive la varietà/],
 ['Forpus xanthopterygius spengeli',0,/manca il testo/],
 ['Pyrrhura snethlegeae',0,/Grafia da confermare/],
 ['Psittacula echo',0,/50 cm/],
 ['Psittacula eques Blu',1,/sottospecie/],
 ['Kakariki fronte rossa di Nuova Caledonia',1,/Cyanoramphus saissetti/],
 ['Canarino London Fancy Bruno',0,/La mutazione Bruno non è ammessa/],
 ['Canarino Lizard',1,/supercalotta/],
 ['Canarino Salentino',1,/posizione passa da 25 a 20/],
 ['Amazona ochrocephala parvipes',1,/Solo Amazona auropalliata parvipes/],
 ['Amazona ochrocephala tresmariae',1,/Solo Amazona oratrix tresmariae/],
 ['Amazona oratrix tresmariae',1,/Singolo J-124 · Stamm J-123/],
 ['Amazona ochrocephala belizensis',1,/L’elenco distingue/],
 ['Amazona oratrix belizensis',1,/Amazzone testa gialla del Belize/],
 ['Amazona auropalliata caribae',1,/Amazone a nuca gialla caraibica/],
 ['Tanygnathus megalorynchos',1,/sette forme/],
 ['Tanygnathus magalorynchos',1,/Confronto storico · Tanygnathus magalorynchos/],
 ['Tanygnathus everetti',1,/quattro forme/],
 ['Touit stictopterus',1,/grafia diversa/],
 ['Psittacus timneh',1,/una sottospecie e l’elenco una specie/],
 ['Prosopeia splendens',1,/grafia diversa/],
 ['Psittacus eritacus',0,/Solo nel selettore/],
 ['Psittacus eritacus timneh',0,/Nessuna scheda associata/],
 ['Prosopeia speldens',0,/Singolo J-84 · Stamm J-83/],
 ['Amazona auropaliata',0,/Singolo J-416 · Stamm J-415/],
 ['Touit stictiptera',0,/Singolo J-126 · Stamm J-125/],
 ['Aratinga Jandaya',0,/Nel tipo B compaiono due alternative/],
 ['BARNARDIUS Z. MACGILLIVRAYI',0,/Campionati e mostre B · gabbia 3/],
 ['Rosella di Adelaide',1,/Confronto fra nomi diversi/],
 ['Rosella gialla',1,/Confronto fra nomi diversi/],
 ['Pappagallo notturno',0,/Singolo J-320 · Stamm J-319/],
 ['Pappagallo cenerino',1,/Psittacus erithacus/],
 ['Crociere comune',2,/giallo-verde naturale/],
 ['Loxia curvirostra',2,/senza colorazione artificiale/],
 ['Carpodaco del Pallas',2,/i carpodachi/],
 ['Ciuffolotto delle pinete',2,/fattore rosso/],
 ['Trombettiere del Lichtenstein',2,/i trombettieri/],
 ['Rosella guance blu',0,/blu violaceo/],
 ['Rosella guance blu pallida',1,/giallo oro/],
 ['Parrocchetto di Cloncurry',0,/fascia rossa/],
 ['Diamante modesto',2,/10–11 cm/],
 ['Diamante zebrato Agata',2,/sfumatura rosata/],
 ['Aidemosyne modesta Bruno',2,/descrizione specifica della mutazione Bruno/],
 ['Verzellino',2,/confronto di struttura/],
 ['Gola tagliata',2,/stesso genere/],
 ['Tordo bottaccio',2,/nidificazione/],
 ['Becco di piombo',2,/documento sul Passero/],
 ['Tortora zebrata',2,/scheda della Tortora diamantina/],
 ['Merlo',2,/115 fascicoli EFI/],
 ['Conuro di Hispaniola',0,/Scegli il nome scientifico/],
 ['Pappagallo dei fichi petto giallo',0,/Scegli il nome scientifico/],
 ['Conuro dipinto cappuccio rosso',1,/Pyrrhura roseifrons parvifrons/],
 ['Pyrilia pulchra',1,/Papp. faccia rossa/],
 ['Insep. di Fischer Blu',1,/Agapornis fischeri/],
 ['Parrocchetto coda lunga di Natuna',1,/Psittacula longicauda defontainei/],
 ['Tortora dal collare africana Albino',2,/leggermente inferiore/],
 ['Diamante Mandarino Charcoal Grigio Diluito',2,/8 aprile 2026 · voce 3/],
 ['Fanello',2,/difetto irreversibile/],
 ['Serinus canaria',2,/26 aprile 2020/],
 ['Agapornis personatus Lutino',1,/Maschera troppo estesa/],
 ['Agapornis nigrigenis Diluito blu',1,/Diluizione irregolare o remiganti bianche/],
 ['Agapornis nigrigenis Pastello cobalto-viola',1,/Descrizione da verificare/],
 ['Agapornis roseicollis Pezzato cobalto-viola',1,/pag. 35–36/],
 ['Agapornis roseicollis Albino',1,/iride rossa e pupilla carminio/],
 ['Agapornis taranta Verde scuro',1,/Femmina · fronte e sottoala/],
 ['Forpus coelestis Blu',1,/turchese brillante senza velature grigie/],
 ['Forpus passerinus Verde oliva',1,/Femmina · fronte/],
 ['Agapornis lilianae Blu',1,/bianco dalla fronte fin oltre gli occhi/],
 ['Agapornis fischeri Opalino-Euwing blu',1,/triangolo grigio perla brillante/],
 ['Canarino giallo intenso ad ali bianche',1,/Singolo D4 /],
 ['Canarino Gloster Fancy',1,/Singolo E22 /],
 ['Canarino Razza Spagnola',1,/Singolo E194 /],
 ['Canarino Fife Fancy',1,/Singolo E140 /],
 ['Canarino Rasmi Persian',1,/stampa E330 /],
 ['Canarino rosso mosaico',1,/Singolo D40 /],
 ['Canarino bianco recessivo',1,/Singolo D60 /],
 ['Rhodospiza obsoleta',2,/fino a tre anni/],
 ['Coturnix japonica',2,/Singolo P2 /],
 ['Turdus merula',2,/Singolo GH248 /],
 ['Geopelia striata',2,/Singolo O10 /],
 ['Carduelis citrinella',2,/Singolo GH138 /],
 ['Amazona agilis',1,/Taglia in elenco 25 · Anni di esposizione 7/],
 ['Aratinga nenday',1,/Nel selettore cerca Nandayus nenday/],
 ['Nandayus nenday',1,/Singolo J-414 · Stamm J-413 · pag. 25/],
 ['Ara ararauna',1,/Singolo J-416 · Stamm J-415 · pag. 25/],
 ['Amazona farinosa',1,/Solo per le sottospecie verificate/],
 ['Lorius garrulus',1,/Singolo J-412 · Stamm J-411 · pag. 25/],
 ['Coracopsis vasa',1,/Singolo J-414 · Stamm J-413 · pag. 25/],
 ['Prosopeia personata',1,/Singolo J-320 · Stamm J-319 · pag. 24/],
 ['Geoffroyus heteroclitus',1,/Gabbia da verificare per la sottospecie/],
 ['Deroptyus accipitrinus',1,/Il selettore CTN indica la H/],
 ['Cacatua haematuropygia',1,/Singolo J-416 · Stamm J-415 · pag. 25/],
 ['Eunymphichus cornutus',1,/Singolo J-320 · Stamm J-319 · pag. 24/],
 ['Amazona autumnalis',1,/Gabbia da verificare per la sottospecie/],
 ['Amazona festiva',1,/Verifica la sottospecie con l’organizzatore/],
 ['Pyrrhura calliptera',1,/Taglia in elenco 22 · Anni di esposizione 3/],
 ['Agapornis fischeri Blu',1,/Taglia in elenco 15 · Anni di esposizione 3/],
 ['Amazone a becco giallo',0,/Taglia in elenco 28 · Gabbia 3 · Anni di esposizione 7/],
 ['Orthopsittaca manilatus',0,/Ara ventre rosso/],
 ['Ara di Illiger',0,/Primolius maracana/],
 ['Ara nobilis',0,/Ara nobile meridionale/],
 ['Diopsittaca n. longipennis',0,/Ara nobile maggiore/],
 ['Conuro a testa gialla',0,/Aratinga Jandaya/],
 ['Parrocchetto di Cloncurry',0,/Taglia in elenco 33 · Gabbia 2/],
 ['Pappagallo notturno',0,/Taglia in elenco 23 · Gabbia 1/],
 ['Platycercus e. subadelaidae',0,/Taglia in elenco 36 · Gabbia 3/],
 ['Rosella guance blu',0,/Taglia in elenco 30 · Gabbia 2/],
 ['Platycercus e. flaveolus',0,/Taglia in elenco 33 · Gabbia 2/],
 ['Rosella di Adelaide',1,/Confronta la diversa denominazione/],
 ['Rosella gialla',1,/Confronta la diversa denominazione/],
 ['Aratinga auricapillus',1,/Taglia in elenco 30 · Anni di esposizione 3/],
 ['Ara chloropterus',1,/Singolo J-416 · Stamm J-415/],
 ['Aratinga auricapilla',1,/Singolo J-366 · Stamm J-365/],
 ['Aratinga auricapilla auricapilla',1,/Per il tipo B il selettore propone due alternative/],
 ['Conuro a testa dorata',1,/Per il tipo B il selettore propone due alternative/],
 ['Aratinga auricapilla aurifrons',1,/Per il tipo B il selettore propone due alternative/],
 ['Conuro a fronte dorata',1,/Per il tipo B il selettore propone due alternative/],
 ['Cacatua goffini',1,/Singolo J-416 · Stamm J-415/],
 ['Eolophus roseicapillus',1,/Singolo J-416 · Stamm J-415/],
 ['Lorius albidinuchus',1,/Singolo J-412 · Stamm J-411/],
 ['Lorius domicellus',1,/Singolo J-412 · Stamm J-411/],
 ['Touit batavica',1,/Singolo J-414 · Stamm J-413/],
 ['Touit dilectissima',1,/Singolo J-414 · Stamm J-413/],
 ['Touit purpurata',1,/Singolo J-414 · Stamm J-413/],
 ['Cyanoliseus patagonicus',1,/solo Cyanoliseus patagonus patagonus/],
 ['Agapornis fischeri Albino',0,/non viene giudicata/],
 ['Agapornis roseicollis Albino',1,/Singolo J-102/],
 ['Agapornis personatus Blu',1,/Singolo J-144/],
 ['Forpus coelestis Blu',1,/Singolo J-334/],
 ['Agapornis fischeri Blu 1',1,/riscontro parziale/],
 ['Agapornis fischeri Verde scuro',1,/Singolo J-110/],
 ['Organetto Perlato',2,/Singolo GH52/],
 ['Organetto Rostrata',2,/Singolo GH42/],
 ['Cardellino Mascherato',2,/Singolo GH84/],
 ['Cardellino Testa Bianca',2,/Singolo GH98/],
 ['Diamante di Gould Testa nera',2,/Singolo FH128/],
 ['Verdone Ambra',2,/Abbinamento da verificare/],
 ['Tortora diamantina Classico',2,/Singolo O6/],
 ['Organetto Scuro',2,/base nero-bruna/],
 ['Organetto Pastello',2,/due basi/],
 ['Acanthis flammea cabaret',2,/dopo il primo anno/],
 ['Organetto Hornemanni',2,/nemmeno da adulti/],
 ['Diamante Codalunga Phaeo',2,/ruggine intenso/],
 ['Diamante Codalunga Ino',2,/bianco latte/],
 ['Diamante Codalunga altre varietà',2,/nuove mutazioni ancora da standardizzare/],
 ['Amadina testa rossa Ancestrale',2,/Rosso rubino brinato/],
 ['Amadina testa rossa Albino',2,/mutazioni ancora in studio/],
 ['Diamante di Bichenow ancestrale',2,/nero nella sottospecie annulosa/],
 ['Diamante di Bichenow bruno',2,/Tonalità nero bruna/],
 ['Tortora diamantina Classico',2,/0,5–2 mm/],
 ['Verdone diluito singolo fattore',2,/controllare le disposizioni aggiornate/],
 ['Verdone diluito DF',2,/fondo.*regolari e ordinate/],
 ['Verdone Ambra',2,/preparazione dello standard/],
 ['Verdone Agata',2,/freddo su testa e dorso/],
 ['Ciuffolotto Bruno Pastello',2,/Nocciola caldo/],
 ['Carpodaco messicano Opale',2,/Fondo grigio ghiaccio/],
 ['Lucherino testa nera diluito',2,/Femmina · doppio fattore/],
 ['Cardellino Mascherato',2,/non aveva ottenuto la ratifica/],
 ['Cardellino Agata',2,/Dorso grigio omogeneo/],
 ['Cardellino Albino',2,/calotta priva di disegno/],
 ['Cardinalino del Venezuela Agata',2,/Pastello.*CTN EFI/s],
 ['Lucherino europeo pastello bruno',2,/maschio la calotta è beige/],
 ['Lucherino europeo altre varietà',2,/raggruppare nuove mutazioni/],
 ['Diamante di Gould blu pastello S.F.',2,/blu vira verso il grigio/],
 ['Diamante di Gould blu testa chiara',2,/Corrispondenza parziale/],
 ['Passero del Giappone ino grigio',2,/percezione meno intensa/],
 ['Passero del Giappone perla bruno',2,/Perlato bruno/],
 ['Canarino giallo intenso',1,/Categoria intenso/],
 ['Canarino di colore bianco recessivo',1,/Lipocromici bianchi/],
 ['Canarino Gloster',1,/Gloster Fancy/],
 ['Canarino Bossù Belga',1,/Il modulo FOI del 2023 abbina la coda/],
 ['Parrocchetto monaco blu',1,/Dorso e nuca di colore blu/],
 ['Myiopsitta monachus calita',1,/Lunghezza 27 cm/],
 ['Rosella comune cannella',1,/disegno bruno orlato di giallo/],
 ['Rosella cremisi Cannella blu',1,/grigio bruno con guance blu/],
 ['Neophema pulchella opalino verde',1,/60% del dorso/],
 ['Neophema splendida opalino verde',1,/70% del dorso/],
 ['Psittacula cyanocephala Lutino',1,/testa della femmina è rosa/],
 ['Parrocchetto dal collare manillensis pallido blu',1,/Testa bianca velata di blu/],
 ['Psittacula krameri cannella blu',0,/solo la sottospecie manillensis/],
 ['Psittacula krameri turchese',0,/bozza FOI del 2026/],
 ['Nymphicus hollandicus',1,/35 cm nel fascicolo, 32 in elenco/],
 ['Neopsephotus bourkii',1,/23 cm nel fascicolo, 19 in elenco/],
 ['Pyrrhura devillei',1,/24 cm nel fascicolo, 26 in elenco/],
 ['Northiella narethae',1,/riguarda un’altra specie/],
 ['Calopsitta Lutino',1,/Remiganti bianche e occhi rossi/],
 ['Cocorita comune verde scuro',2,/Fondo verde alloro scuro/],
 ['Pappagallino ondulato Pezzato dominante viola',2,/Fondo viola carico con riflessi purpurei/],
 ['Conuro guance verdi Cannella verde',1,/grigio caffellatte/],
 ['Conuro dalle guance verdi Cannella verde',1,/grigio caffellatte/],
 ['Parrocchetto barrato Ala grigia verde',1,/doppio fattore/],
 ['Parrocchetto lineola Ala grigia verde',1,/doppio fattore/],
 ['Calopsitta Faccia bianca ino',1,/Il bottone auricolare arancio è assente/],
 ['Calopsitta pezzato',0,/Seleziona quella del tuo soggetto/],
 ['Ondulato di colore opalino verde',2,/La V dorsale/],
 ['Ondulato di colore Hagoromo',2,/fioriture alari/],
 ['Ondulato di colore Fulvo verde',2,/una bozza per il Fulvo/],
 ['Ondulato di colore Arcobaleno cobalto-viola',2,/velatura gialla/],
 ['Padda Feo',2,/Calotta ruggine scuro/],
 ['Diamante bavetta Topazio',2,/corpo beige rossiccio/],
 ['Diamante codarossa Giallo',2,/Il giallo sostituisce/],
 ['Parrocchetto di Bourke rosa',1,/punteggiatur|macchiettature/],
 ['Kakariki fronte rossa Pezzato',1,/copertura inferiore al 20%/],
 ['Pyrrhura molinae Cannella verde',1,/grigio caffellatte/],
 ['Bolborhynchus lineola Ala grigia verde',1,/doppio fattore/],
 ['Crociere',2,/Riflessi arancioni/],
 ['Organetto',2,/il colore del petto resta insufficiente/],
 ['Golatagliata',2,/Amadina fasciata/],
 ['Cordonblu',2,/Uraeginthus bengalus/],
 ['Lucherino pettonero',2,/Spinus notatus/],
 ["Cantore d'Africa",2,/Crithagra leucopygia/],
 ['Amazona albifrons nana',1,/La taglia varia tra le forme/],
 ['Psittacula intermedia',1,/documentazione insufficiente/],
 ['Psittacula echo ancestrale',0,/fascia giallo-verde/],
 ['Bossù Belga',1,/minimo 17 cm/],
 ['Fife',1,/Fife Fancy/],
 ['Gloster',1,/Gloster Fancy/],
 ['Timbrado Spagnolo Classico',0,/Singolo C2/],
 ['Timbrado Floreado',0,/Timbrado Spagnolo · Floreado/],
 ['Malinois bianco',1,/sperimentazione/],
 ['Canarino da canto Malinois',1,/fasce di punteggio dei 10 tour/],
 ['Diamante mascherato',2,/Diamante mascherato · classico/],
 ['Forpus xanthops',1,/tipo selvatico/],
 ['Pyrrhura calliptera',1,/non presenta uno standard individuale/],
 ['Cardellino',2,/Piumaggio\s*15/],
 ['Canarino Razza Spagnola',1,/Razza Spagnola/],
 ['Canarino Harzer Roller',1,/90 punti di merito/],
 ['Canarino Timbrado Spagnolo',0,/ratificato dalla FOI/],
 ['Canarino Malinois Waterslager',1,/Schokkel e Woutes/],
 ['Canarino Salentino',1,/Salentino/],
 ['Canarino colore sconosciuto',0,/Nessuno standard specifico/],
 ['Organetto perlato',2,/Verbali storici FOI/],
 ['Psittacula eques',1,/50 cm/],
 ['Quaglia del Giappone',2,/Verifica con la mostra/],
 ['Specie non censita',0,/Nessuna descrizione FOI/]
 ];
 for(const width of [390,1280]){
  await page.setViewportSize({width,height:844});
  for(const [name,num,expected] of uiCases){
   await lookup(name);
   await page.evaluate(()=>{for(const d of $('standardFOI').querySelectorAll('details'))d.open=true;});
   const info=await page.evaluate(()=>{
    const root=$('standardFOI'),tables=[...root.querySelectorAll('table')];
    return {content:root.innerText,tableCount:tables.length,overflow:root.scrollWidth-root.clientWidth,points:tables.map(t=>[...t.querySelectorAll('tbody tr')].map(r=>Number(r.lastElementChild.textContent)))};
   });
   if(['Pappagallo cenerino','Amazona auropalliata caribae','Amazona oratrix belizensis'].includes(name))assert.doesNotMatch(info.content,/Singolo J-416/);
   if(name==='Deroptyus accipitrinus')assert.match(info.content,/Singolo J-124 · Stamm J-123/);
   assert.equal(info.tableCount,num,name);
   assert.ok(expected.test(info.content),name+' · '+expected);
   assert.ok(!/undefined|NaN|\[object Object\]|NBVV|KBOF/.test(info.content),name+' · testo non atteso');
   assert.ok(info.overflow<2,name+' · eccedenza '+info.overflow);
   if(name==='Amadina testa rossa Albino'){
    assert.doesNotMatch(info.content,/Rosso rubino brinato/);
    assert.deepEqual(info.points.map(p=>p.length),[4,5]);
   }
   if(name==='Diamante Codalunga Ino')assert.deepEqual(info.points.map(p=>p.length),[5,4]);
   if(name.endsWith('Bossù Belga')){
    assert.match(info.content,/Piumaggio e coda · 10 punti/);
    assert.match(info.content,/Zampe · 5 punti/);
    assert.match(info.content,/ZAMPE\/CODA/);
    assert.deepEqual(info.points,[[40,25,15,10,5,5]]);
   }
   if(name.endsWith('Malinois Waterslager')){
    assert.match(info.content,/SCHOKKEL · da 3 a 9 punti/);
    assert.match(info.content,/WOUTES · da 3 a 6 punti/);
    assert.equal(info.points[0].length,16);
   }
   if(name.endsWith('Timbrado Spagnolo'))assert.doesNotMatch(info.content,/SCHOKKEL|Castañuelas|Giros continuos/);
   if(name==='Canarino giallo intenso'){
    assert.deepEqual(info.points,[[30,25,15,15,10,5]]);
    assert.doesNotMatch(info.content,/Categoria brinato|Categoria mosaico|Bianco recessivo/i);
    if(process.env.SCREEN&&width===390)await page.screenshot({path:process.env.SCREEN});
   }
   if(name.endsWith('bianco recessivo')){
    assert.deepEqual(info.points,[[30,20,30,15,5]]);
    assert.doesNotMatch(info.content,/Categoria intenso|Categoria brinato|Categoria mosaico/i);
   }
   if(name==='Cardellino')assert.deepEqual(info.points.map(x=>x.join('/')).sort(),['25/25/25/15/10','25/50/15/10']);
   if(name==='Canarino colore sconosciuto')assert.doesNotMatch(info.content,/Gloster|Salentino|Harzer/);
  }
  console.log('Ricerche su schermo',width,uiCases.length);
 }
 await page.setViewportSize({width:390,height:844});
 const routeChecks=await page.evaluate(async()=>{
  const anomalies=[];
  const cases=[
   ['Canarino','Canarino di colore','Giallo intenso','COLORE_LIPOCROMICI'],
   ['Canarino','','Bianco recessivo','COLORE_BIANCO_RECESSIVO'],
   ['Canarino','Gloster','',/Gloster/i],
   ['Canarino','Bossù Belga','',/Boss[uù]/i,/abbina la coda/],
   ['Quaglia del Giappone','','Ancestrale','EFI_STANDARD',/Verifica con la mostra/],
   ['Cardellino','','Bianco','EFI_WHITE'],
   ['Cardellino','','Ancestrale','EFI_STANDARD'],
   ['Cardellino','','',2],
   ['Cardellino','','Da identificare',2],
   ['Ondulato di colore','','',6],
   ['Ondulato di colore','Ondulato di colore','Ino','D'],
   ['Canarino','Timbrado Spagnolo','',2,/Manca il confronto/],
   ['Canarino','Canarino di colore','Bianco',5],
   ['Canarino','Malinois Waterslager','','Malinois',/Schokkel e Woutes/],
   ['Canarino','Harzer Roller','','Harzer',/90 punti di merito/],
   ['Pyrrhura calliptera','','',/Psittac/i,/non presenta uno standard individuale/]
  ];
  const original=leggi;
  try{
   for(const [specie,razza,mutazione,expected,note] of cases){
    const fixture={id:'test-only',specie,razza,mutazione};
    leggi=async name=>name==='soggetti'?[fixture]:[];
    await v19ApriSchedaGiudizio(fixture.id);
    const auto=v19JudgeAuto,sel=$('v19EFIGrid'),modal=$('v19JudgingModal');
    let ok=modal.classList.contains('open')&&(!note||note.test(modal.textContent));
    if(typeof expected==='number'){
     ok=ok&&auto?.explicitChoice&&sel?.options.length===expected+1&&!sel.value;
     $('v19JudgeNew').click();
     ok=ok&&v19JudgeMode==='history'&&!v19JudgingCriteria.length;
     if(sel)sel.selectedIndex=sel.options.length-1;
    }else{
     ok=ok&&!auto?.explicitChoice&&(typeof expected==='string'?auto?.template?.metadata?.grid_code===expected:expected.test(auto?.template?.title));
    }
    const chosen=sel?.value||auto?.template?.id;
    if($('v19PaperChoice'))$('v19PaperChoice').value='base';
    $('v19JudgeNew').click();
    const fields=modal.querySelectorAll('input[data-score]').length;
    if(!ok||!chosen||v19JudgingRoute?.template?.id!==chosen||!fields||fields!==v19JudgingCriteria.length||(note&&!note.test(modal.textContent))){
     anomalies.push([specie,razza,mutazione,String(expected),auto?.reason,auto?.template?.title,auto?.template?.metadata.grid_code,sel?.options?.length,fields]);
    }
    v19ChiudiSchedaGiudizio();
   }
   const mismatch=await v3092AutoResolve({specie:'Cardellino',taxon_id:'089be9e7-9f81-4f94-a550-b7843c0d78e3',mutazione:'Bianco'});
   if(mismatch.template)anomalies.push(['ID incompatibile']);
  }finally{leggi=original;}
  return {anomalies,cases:cases.length};
 });
 console.log('Aperture della scheda',routeChecks.cases,JSON.stringify(routeChecks.anomalies));
 assert.deepEqual(routeChecks.anomalies,[]);
 const completeForms=await page.evaluate(async()=>{
  const c=obStandardLibrary,db=window.fixtures,oldRead=leggi,oldFrom=sb.from;
  const fields=new Map(),seen=new Map(),errors=[],groups={};
  const templates=db.ob_judging_sheet_templates.filter(t=>t.is_current&&t.official_sheet&&t.status==='VERIFIED'&&t.organization_id==='FOI');
  for(const f of db.ob_judging_sheet_fields){
   if(!fields.has(f.template_id))fields.set(f.template_id,[]);
   fields.get(f.template_id).push(f);
  }
  for(const ff of fields.values())ff.sort((a,b)=>a.sort_order-b.sort_order);
  let countIds=0,auto=0,choice=0,cases=0,descriptions=0,history=0,explicit=0,sourceAbsent=0;
  const fail=(...args)=>{if(errors.length<6)errors.push(args)};
  let fixture;
  const open=async(t,razza='',mutazione='',extra={})=>{
   fixture={id:'catalogue-only',taxon_id:t.id,specie:t.common_name||t.scientific_name,razza,mutazione,...extra};
   await v19ApriSchedaGiudizio(fixture.id);
   if(!$('v19JudgingModal').classList.contains('open')||v19JudgingSubject!==fixture||!v19JudgeAuto?.template||v19JudgeMode!=='history')fail('apertura',fixture.specie,razza,mutazione);
  };
  const assertGuide=template=>{
   const el=$('v19JudgingContent'),details=el.querySelectorAll('[data-foi-guide73]'),breed=el.querySelectorAll('[data-foi-breed74]');
   const rule=obFOIRules74[template.breed_id];
   if(details.length!==1||details[0].querySelectorAll('details').length!==6||details[0].querySelector('input,button,table')||
      breed.length!==(rule?1:0)||breed[0]?.dataset.foiBreed74!==rule?.name)fail('guida',template.title,v19JudgeMode);
  };
  const render=(t,template)=>{
   const picker=$('v19EFIGrid');
   if(picker)picker.value=template.id;
   if($('v19PaperChoice'))$('v19PaperChoice').value='base';
   $('v19JudgeNew').click();
   const inputs=[...$('v19JudgingModal').querySelectorAll('#v19JudgingRows input[data-score]')];
   assertGuide(template);
   const orig=fields.get(template.id)||[];
   if(v19JudgeMode!=='new'||v19JudgingRoute?.template?.id!==template.id||!orig.length||inputs.length!==orig.length||
      !templates.some(f=>f.id===template.id)||template.taxon_id!==t.id||
      inputs.some((input,i)=>{
       const row=orig[i],cells=input.closest('tr').cells;
       return input.readOnly||input.value!==''||+input.dataset.i!==i||+input.min!==0||+input.max!==+row.official_max||
        cells[1].textContent!==String(+row.official_max)||!cells[0].textContent.startsWith(row.criterion_name.trim())||
        v19JudgingCriteria[i]?.id!==row.id;
      }))fail('campi',t.common_name,template.title,orig.length,inputs.length);
   if(!seen.has(template.id))seen.set(template.id,[template.id,t.id,t.scientific_name||t.common_name,template.title,template.metadata.grid_code||'',orig.length,orig.map(x=>+x.official_max).join(' / '),obFOIScaleProof(template)?.state||'']);
  };
  try{
   leggi=async name=>name==='soggetti'?[fixture]:[];
   const canary=c.versions.find(x=>x.metadata?.foi_italia_colour_block36).taxon_id;
   for(const t of c.taxa.values()){
    await open(t,t.id===canary?'Canarino di colore':'');
    assertGuide(v19JudgeAuto.template);
    const r=v19JudgeAuto,selector=$('v19EFIGrid');
    const checkGroup=(x,step)=>{
     const m=x.metadata||{},expected=!!(m.foi_italia_op_scope58||m.foi_italia_efi_scope60);
     const panel=$('v19JudgingContent').querySelector('[data-foi-subject-group]');
     const guide=$('v19JudgingContent').querySelector('[data-foi-read85]');
     if(!!guide!==expected||guide&&guide.dataset.foiRead85!==t.id)fail('guida di gruppo',step,t.scientific_name);
     if(guide){
      const size=guide.querySelector('[data-foi-forms86] select'),item=guide.querySelector('[data-foi-criterion85]');
      if(!!size!==!!m.foi_italia_op_scope58||!item||step==='nuova'&&item.options.length!==obFOIScaleProof(x).scale.length)fail('voci di gruppo',step,t.scientific_name);
      const old=JSON.stringify(v19JudgeAuto);
      const scores=()=>[...$('v19JudgingContent').querySelectorAll('input[data-score]')].map(e=>e.value).join('|'),values=scores();
      for(const select of [size,item].filter(Boolean)){
       select.selectedIndex=select.options.length-1;select.dispatchEvent(new Event('change',{bubbles:true}));
      }
      if(old!==JSON.stringify(v19JudgeAuto)||scores()!==values)fail('guida modifica scheda',step,t.scientific_name);
     }
     if(!!panel?.querySelector('[data-foi-ctn]')!==!!(m.foi_italia_op_show67?.ctn||m.foi_italia_op_show66?.ctn))fail('CTN OP',step,t.scientific_name);
     if(!!panel?.querySelector('[data-foi-manual68]')!==!!m.foi_italia_op_scope58||
        !!panel?.querySelector('[data-foi-alias68]')!==!!m.foi_italia_op_alias68)fail('prospetti OP',step,t.scientific_name);
     if(!!panel!==expected||(panel&&panel.dataset.foiSubjectGroup!==t.id))fail('griglia di gruppo',step,t.scientific_name);
    };
    checkGroup(r.template,'storico');
    const expected=templates.filter(x=>x.taxon_id===t.id);
    const targets=(r.gridChoices||r.efiChoices||[r]).map(x=>x.template);
    if(r.explicitChoice){
     choice++;
     if(!selector||selector.value||selector.options.length!==targets.length+1)fail('scelta',t.common_name);
     $('v19JudgeNew').click();
     if(v19JudgeMode!=='history'||$('v19JudgingRows'))fail('scelta obbligatoria',t.common_name);
    }else auto++;
    if(t.id!==canary&&(targets.length!==expected.length||targets.some(j=>!expected.some(u=>u.id===j.id))))fail('modelli',t.common_name,targets.length,expected.length);
    for(const target of targets){
     render(t,target);checkGroup(target,'nuova');
     $('v19JudgeBack').click();
    }
    v19ChiudiSchedaGiudizio();
   }
   for(const b of c.breeds.values()){
    const t=c.taxa.get(b.taxon_id);
    await open(t,b.name);assertGuide(v19JudgeAuto.template);
    const r=v19JudgeAuto;
    for(const x of r.gridChoices||[r]){
     if(r.taxon.group_code!=='CANTO'&&x.template.breed_id!==b.id)fail('razza',b.name);
     render(r.taxon,x.template);
     $('v19JudgeBack').click();
    }
    v19ChiudiSchedaGiudizio();
   }
   const linkGroups=[
    ['breed_id',Array.from(c.breeds.values()),'razza'],
    ['mutation_id',Array.from(c.mutations.values()),'mutazione'],
    ['exhibition_variant_id',Array.from(c.variants.values()),'varieta_espositiva'],
    ['form_id',db.ob_taxon_forms.filter(x=>x.active),'forma']
   ];
   for(const [key,rows,name] of linkGroups){
    for(const x of rows){
     const t=c.taxa.get(x.taxon_id);
     const breed=key!=='breed_id'&&t.id===canary?c.breeds.get(x.breed_id)?.name||'Canarino di colore':'';
     const plain={taxon_id:t.id,specie:t.common_name||t.scientific_name,razza:breed};
     const onlyId={...plain,[key]:x.id};
     const text={...plain,[name]:x.name};
     const a=await v3092AutoResolve(onlyId),b=await v3092AutoResolve(text);
     const fingerprint=r=>JSON.stringify([r?.template?.id,r?.explicitChoice,(r?.gridChoices||r?.efiChoices||[]).map(x=>x.template.id)]);
     if(!a?.template||fingerprint(a)!==fingerprint(b)||onlyId[name]!==plain[name])fail('associazione',key,x.name,a?.reason,b?.reason);
     countIds++;
    }
   }
   for(const [key,rows,name] of linkGroups){
    const x=rows[0],wrongTaxon=[...c.taxa.values()].find(t=>t.id!==x.taxon_id);
    const bad=await v3092AutoResolve({taxon_id:wrongTaxon.id,specie:wrongTaxon.common_name||wrongTaxon.scientific_name,[key]:x.id});
    if(bad?.template||bad?.reason!=='AMBIGUOUS')fail('ID di un altro taxon',key);
    const other=rows.find(z=>z.taxon_id===x.taxon_id&&z.id!==x.id&&z.name!==x.name);
    if(other){
     const badText=await v3092AutoResolve({taxon_id:x.taxon_id,[key]:x.id,[name]:other.name});
     if(badText?.template||badText?.reason!=='AMBIGUOUS')fail('testo contraddittorio',key,x.name,other.name);
    }
   }
   if(countIds!==910)fail('conteggio legami',countIds);
   const colourVariant=[...c.variants.values()].find(x=>x.taxon_id===canary&&x.name==='Bianco recessivo');
   const white=await v3092AutoResolve({taxon_id:canary,varieta_espositiva:'Bianco recessivo'});
   if(white?.template?.metadata?.grid_code!=='COLORE_BIANCO_RECESSIVO')fail('varietà bianco recessivo',colourVariant?.name);

   // Nessuna visita preliminare alla biblioteca degli standard.
   obStandardLibrary=null;
   for(const doc of c.versions.filter(v=>v.metadata?.foi_italia_op_block50)){
    const t=c.taxa.get(doc.taxon_id),info=doc.metadata.foi_italia_op_descriptions55;
    for(const x of doc.metadata.foi_italia_op_block50.entries){
     await open(t,'',x.name);
     const excluded=x.state==='NON_GIUDICATA',expected=info?.profiles.find(p=>p.name===x.name);
     const check=stage=>{
      const section=$('v19JudgingContent').querySelector('[data-foi-subject-op]');
      if(section?.dataset.foiSubjectOp!==x.state||!section.textContent.includes(x.name)||
         !section.textContent.includes('pag. '+x.pages)||section.querySelectorAll('[data-foi-competition] p').length!==(x.refs||[]).length||
         section.querySelector('[data-foi-op-description]')?.dataset.foiOpDescription!==expected?.name||
         !!section.querySelector('[data-foi-op-pending]')!==!!info?.pending.includes(x.name)||
         (excluded&&(!section.textContent.includes('non viene giudicata')||section.querySelector('[data-foi-competition]'))))
       fail(stage,t.scientific_name,x.name,x.state,section?.dataset.foiSubjectOp);
     };
     check('storico');
     if(excluded!==$('v19JudgeNew').textContent.includes('Trascrivi'))fail('azione',x.name);
     render(t,v19JudgeAuto.template);check('trascrizione');
     if(excluded!==$('v19JudgingContent').querySelector('h2').textContent.includes('Trascrizione'))fail('titolo',x.name);
     if(excluded)explicit++;
     if(expected)descriptions++;
     groups[x.state]=(groups[x.state]||0)+1;cases++;
     v19ChiudiSchedaGiudizio();
    }
   }
   const bird=[...c.taxa.values()].find(t=>t.scientific_name==='Agapornis fischeri');
   await open(bird,'','',{varieta:'Albino'});
   if(v19JudgeAuto.opSeason?.entry?.state!=='NON_GIUDICATA')fail('varietà alternativa');
   const old={id:'stored-56',mostra:'Prova',template_snapshot:{criteria:[{id:'original',criterion:'Campo storico',official_max:100}]},punteggi:[{field_id:'original',criterio:'Campo storico',punteggio:91,punteggio_max:100}]};
   v19JudgingHistory=[old];
   for(const editing of [false,true]){
    v19CaricaSchedaSalvata(old.id,editing);
    const input=$('v19JudgingRows')?.querySelector('[data-score]');
    if(!input||input.readOnly===editing||input.value!=='91'||input.max!=='100'||$('v19JudgingContent').querySelector('[data-foi-subject-op]'))fail('storico alterato',editing);
    history++;
   }
   v19ChiudiSchedaGiudizio();
   sb.from=name=>{if(name==='ob_standard_versions')throw Error('fonte indisponibile');return oldFrom(name);};
   await open(bird,'','Albino');
   const el=$('v19JudgingContent').querySelector('[data-foi-subject-op]');
   if(el?.dataset.foiSubjectOp!=='UNRESOLVED'||el.querySelector('[data-foi-op]'))fail('fonte indisponibile');
   else sourceAbsent++;
   v19ChiudiSchedaGiudizio();
  }finally{obStandardLibrary=c;leggi=oldRead;sb.from=oldFrom;}
  const grid=[...seen.values()].sort((a,b)=>a[0].localeCompare(b[0]));
  return {grid,errors,stats:{countIds,auto,choice,templates:seen.size,fields:grid.reduce((a,x)=>a+x[5],0),cases,descriptions,explicit,history,sourceAbsent},groups};
 });
 console.log('Schede da soggetti simulati',JSON.stringify({stats:completeForms.stats,errors:completeForms.errors,groups:completeForms.groups}).slice(0,950));
 assert.deepEqual(completeForms.errors,[]);
 assert.deepEqual(completeForms.stats,{countIds:910,auto:384,choice:74,templates:576,fields:3406,cases:501,descriptions:244,explicit:71,history:2,sourceAbsent:1});
 if(process.env.FOI_FORMS){
  const quote=x=>{const s=String(x);if(/^\s*[=+\-@]/.test(s))throw Error('Valore CSV non testuale');return '"'+s.replace(/"/g,'""')+'"';};
  const labels=['ID modello','ID taxon','Specie','Griglia','Codice','Campi verificati','Massimi a schermo','Confronto documentale'];
  fs.writeFileSync(process.env.FOI_FORMS,[labels,...completeForms.grid].map(row=>row.map(quote).join(',')).join('\n')+'\n');
 }
 const navCheck=await page.evaluate(async()=>{
  const read=leggi;
  try{
   const t=[...obStandardLibrary.taxa.values()].find(v=>v.scientific_name==='Agapornis fischeri');
   leggi=async table=>table==='soggetti'?[{id:'nav',specie:t.common_name,mutazione:'Albino',taxon_id:t.id}]:[];
   $('obStandardSpecies').value='Agapornis fischeri Blu';obStandardInputChanged('Species');
   await obSearchStandard();
   await v19ApriSchedaGiudizio('nav');
   const script=document.createElement('script');
   script.textContent=$('v254-home-fix-js').textContent;
   document.head.append(script);script.remove();
   return [!!document.querySelector('#obStandardDetail [data-foi-op-description]'),
    !!document.querySelector('#v19JudgingModal [data-foi-subject-op]'),
    document.querySelectorAll('#v19JudgingModal .v254-home-fixed,#obStandardDetail .v254-home-fixed').length,
    !!document.querySelector('#standardFOI > .v254-home-fixed')];
  }finally{v19ChiudiSchedaGiudizio();leggi=read;}
 });
 assert.deepEqual(navCheck,[true,true,0,true]);
 assert.deepEqual(errors,[]);
 console.log('OK');
})().catch(e=>{console.error(e);process.exitCode=1}).finally(()=>browser?.close());
