// Run from the repository root. Supply the previous development index.html.
// Isolated loopback, real service worker and files. Only the session and release row are fixtures.
const http=require('node:http'), fs=require('node:fs'), assert=require('node:assert/strict');
const {chromium}=require('playwright');
const root='/OrniAlleva-Sviluppo/';
const old=fs.readFileSync(process.argv[2],'utf8'), fresh=fs.readFileSync('index.html','utf8');
const release=html=>JSON.parse(html.match(/^const OB_CURRENT_RELEASE=(.*);$/m)[1]);
const target=release(fresh), previous=release(old);
const worker=fs.readFileSync('service-worker.js','utf8');
const urls=JSON.parse(worker.match(/const OB_STATIC = (.*);/)[1]);
const manifest=JSON.parse(fs.readFileSync('manifest.webmanifest','utf8'));
const assets=new Map(['service-worker.js',...urls.slice(1).map(u=>u.split('?')[0].slice(2))].map(p=>[root+p,fs.readFileSync(p)]));
const mime={js:'text/javascript',webmanifest:'application/manifest+json',png:'image/png',jpg:'image/jpeg'};
let active=old,browser;
const approved=[];
const server=http.createServer((req,res)=>{
 const u=new URL(req.url,'http://127.0.0.1');
 res.setHeader('Cache-Control','no-store');
 if(u.pathname===root){
  if(u.searchParams.has('ob_release'))approved.push(u.searchParams.get('ob_release'));
  res.setHeader('Content-Security-Policy',"default-src 'self' blob: data: 'unsafe-inline' 'unsafe-eval'; connect-src 'self'");
  res.setHeader('Content-Type','text/html; charset=utf-8');
  return res.end(active);
 }
 if(!assets.has(u.pathname)){res.writeHead(404);return res.end();}
 res.setHeader('Content-Type',mime[u.pathname.split('.').pop()]);
 res.end(assets.get(u.pathname));
});
(async()=>{
 assert.equal(manifest.display,'standalone');assert.equal(manifest.start_url,'./');
 assert.equal(manifest.scope,'./');assert.notEqual(previous.version,target.version);
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
 const base='http://127.0.0.1:'+server.address().port+root;
 browser=await chromium.launch({executablePath:process.env.CHROMIUM||chromium.executablePath(),headless:true});
 const ctx=await browser.newContext({serviceWorkers:'allow',locale:'it-IT',viewport:{width:390,height:844}});
 const p=await ctx.newPage(),errors=[];
 p.setDefaultTimeout(10000);
 p.on('pageerror',e=>errors.push(e.message));
 p.on('console',s=>{if(/^(Service worker|Controllo versione non disponibile)/.test(s.text()))console.warn(s.text())});
 await p.addInitScript(()=>{window.__MYAGARI_INIT_STARTED=true});
 const check=async v=>{
  assert.deepEqual(await p.evaluate(()=>[OB_RELEASE_CHANNEL,OB_APP_VERSION,OB_CURRENT_RELEASE.version,document.querySelector('[name="ornibreed-version"]').content]),['development',v,v,'V'+v]);
 };
 await p.goto(base);await check(previous.version);
 await p.waitForFunction(()=>!!navigator.serviceWorker.controller);
 const cached=await p.evaluate(async a=>Promise.all(a.map(async url=>(await caches.match(new URL(url,location.href)))?.ok)),urls);
 assert.deepEqual(cached,urls.map(()=>true));
 active=fresh;
 await p.reload();await check(previous.version);
 console.log('Cache iniziale',cached.length,'risorse. Versione mantenuta al ricaricamento',previous.version);
 const bind=async()=>p.evaluate(async release=>{
  sessionUser={id:'prova-locale-foi'};
  sb={from(name){
   if(name!=='ob_app_releases')throw Error('Richiesta inattesa '+name);
   const filters={};
   const q={select(){return q},eq(k,v){filters[k]=v;return q},maybeSingle(){
    if(filters.channel!=='development'||filters.active!==true)throw Error('Canale inatteso');
    return {data:{...release,active:true,update_url:'./'},error:null};
   }};
   return q;
  }};
  // Set the same visible surfaces as a session after the introductory screen.
  $('loginScreen').classList.add('hidden');
  $('v255BrandIntro')?.remove();
  $('app').classList.remove('hidden');
  obV3415CollegaPulsanti();
  await obV3415ControllaRelease();
 },target);
 await bind();
 assert.equal(await p.locator('#obReleaseTitle').textContent(),target.title);
 assert.deepEqual(await p.locator('#obReleaseNotes li').allTextContents(),target.notes);
 await p.locator('#obReleaseLater').click();
 await p.evaluate(()=>obV3415ControllaRelease());
 assert.ok(await p.locator('#obReleaseNotice').isHidden());
 assert.equal(await p.locator('#obSettingsReleaseStatus').getAttribute('data-state'),'available');
 await check(previous.version);
 await p.evaluate(async()=>{
  const dialog=document.createElement('div');dialog.setAttribute('role','dialog');
  dialog.setAttribute('aria-modal','true');dialog.textContent='Prova';document.body.append(dialog);
  await obV3415AggiornaOra('impostazioni');dialog.remove();
 });
 assert.match(await p.locator('#obSettingsReleaseStatus').textContent(),/salva e chiudi/i);
 assert.equal(await p.evaluate(()=>obV3415SchedaAperta()),false);
 let dialogs=0;
 p.once('dialog',async d=>{dialogs++;await d.dismiss()});
 await p.locator('#obSettingsReleaseInstall').dispatchEvent('click');
 assert.equal(dialogs,1);await check(previous.version);assert.deepEqual(approved,[]);
 console.log('Rinvio, scheda aperta e annullamento senza installazione');
 p.once('dialog',async d=>{dialogs++;await d.accept()});
 await Promise.all([p.waitForURL(u=>u.searchParams.get('ob_release')===target.version),p.locator('#obSettingsReleaseInstall').dispatchEvent('click')]);
 assert.equal(dialogs,2);assert.deepEqual(approved,[target.version]);await check(target.version);
 await bind();
 await p.evaluate(()=>obV34181MostraSuccessoPostAggiornamento());
 assert.ok(await p.locator('#obReleaseSuccessModal').isVisible());
 assert.ok((await p.locator('#obReleaseSuccessSubtitle').textContent()).includes('V'+target.version));
 assert.equal(p.url(),base);
 assert.equal(await p.locator('#obSettingsReleaseStatus').getAttribute('data-state'),'current');
 assert.ok(await p.locator('#obReleaseNotice').isHidden());
 await p.locator('#obReleaseSuccessContinue').click();
 assert.ok(await p.locator('#obReleaseSuccessModal').isHidden());
 console.log('Aggiorna ora e conferma della versione',target.version);
 const missing=target.version.replace(/\d+$/,s=>String(Number(s)+1));
 const r=await p.goto(base+'?ob_release='+missing+'&ob_refresh='+Date.now());
 assert.equal(r.status(),503);assert.match(await p.title(),/non completato/);
 await ctx.setOffline(true);
 await p.locator('a[href="./"]').click();
 await p.waitForURL(base);await check(target.version);
 await p.reload();await check(target.version);
 assert.ok(await p.evaluate(async()=>!!navigator.serviceWorker.controller));
 assert.deepEqual(errors,[]);
 console.log('Release assente respinta, ritorno e riapertura offline nella versione verificata');
})().catch(err=>{console.error(err);process.exitCode=1}).finally(async()=>{if(browser)await browser.close();server.close()});
