const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync('index.html','utf8');
let scripts=0;for(const m of html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)){if(m[1].trim()){new vm.Script(m[1]);scripts++;}}
const reset=html.slice(html.indexOf('let obResetInCorso='),html.indexOf('function chiudiSchedaConConferma'));
function harness(){
 const memory=new Map(),calls=[],alerts=[],errors=[];
 const c={console,allevamentoAttivo:{id:'farm',nome:'Test'},sessionUser:{id:'user'},soggettiCache:[1],obPairSubjectsCache:[1],obPairSelected:{},obPairLastCheckKey:'x',notifichePersonali:[],FOTO_BUCKET:'photos',
 localStorage:{getItem:k=>memory.get(k)||null,setItem:(k,v)=>memory.set(k,v),removeItem:k=>memory.delete(k)},
 aggiornaUINotifichePersonali(){},obConferma:async()=>true,obRichiediTesto:async()=>'RESET STAGIONI',obAvviso:x=>alerts.push(x),errore:e=>errors.push(e.message),apriPagina:async p=>calls.push(['page',p]),
 sb:{rpc:async(name,p)=>{calls.push(['rpc',p]);return {data:{allevamento_id:p.p_allevamento_id,modalita:p.p_modalita,soggetti_conservati:2,calendario_eliminato:['cal1'],notifiche_calendario_eliminate:['calendario|date|event|']},error:null};},storage:{from(){calls.push(['storage']);return {list:async()=>({data:[],error:null})};}}}};
 vm.createContext(c);vm.runInContext(reset,c);return {c,memory,calls,alerts,errors};
}
(async()=>{
 let t=harness();
 t.memory.set('myagari_notifiche_user_farm',JSON.stringify([{tipo:'riproduzione',chiave:'riproduzione|r|x'},{tipo:'salute',chiave:'health'},{tipo:'calendario',chiave:'calendario|date|event|0'}]));
 t.memory.set('myagari_calendario_orari_user_farm',JSON.stringify({cal1:'10:00',cal2:'12:00'}));
 t.memory.set('ornibreed_soggetti_gabbie_history_farm','keep');t.memory.set('myagari_notifiche_user_other','untouched');
 await t.c.resetAllevamento('stagioni');assert.equal(t.errors.length,0);assert.equal(t.calls.filter(x=>x[0]==='rpc').length,1);assert(!t.calls.some(x=>x[0]==='storage'));
 assert.equal(t.memory.get('ornibreed_soggetti_gabbie_history_farm'),'keep');assert.equal(t.memory.get('myagari_notifiche_user_other'),'untouched');assert.equal(JSON.parse(t.memory.get('myagari_notifiche_user_farm')).length,1);assert.deepEqual(JSON.parse(t.memory.get('myagari_calendario_orari_user_farm')),{cal2:'12:00'});
 for(const cancel of ['first','word']){t=harness();if(cancel==='first')t.c.obConferma=async()=>false;else t.c.obRichiediTesto=async()=>null;await t.c.resetAllevamento('stagioni');assert.equal(t.calls.length,0);}
 t=harness();t.c.obRichiediTesto=async()=>{t.c.allevamentoAttivo={id:'other'};return 'RESET STAGIONI';};await t.c.resetAllevamento('stagioni');assert.equal(t.calls.length,0);assert.equal(t.errors.length,1);
 t=harness();t.c.sb.rpc=async()=>({error:{message:'failure'}});t.memory.set('myagari_riproduzione_meta_user_farm','keep');await t.c.resetAllevamento('stagioni');assert.equal(t.memory.get('myagari_riproduzione_meta_user_farm'),'keep');assert.equal(t.errors.length,1);
 t=harness();let release;t.c.obConferma=()=>new Promise(r=>release=r);const first=t.c.resetAllevamento('stagioni');await t.c.resetAllevamento('completo');release(false);await first;assert.equal(t.calls.length,0);
 t=harness();t.c.obRichiediTesto=async()=>'RESET';let pages=0,removed=0;t.c.sb.storage.from=()=>({list:async()=>({data:pages++===0?Array.from({length:1000},(_,i)=>({name:i+'.jpg'})):pages===2?[{name:'last.jpg'}]:[]}),remove:async paths=>{removed+=paths.length;assert(paths.every(p=>p.startsWith('user/farm/')));return {data:paths};}});await t.c.resetAllevamento('completo');assert.equal(removed,1001);assert.equal(t.errors.length,0);
 // Local guest implementation must preserve the same subject records and other farm.
 const memory=new Map();let rejectSave=false;const c={window:{},crypto:require('node:crypto').webcrypto,localStorage:{getItem:k=>memory.get(k)||null,setItem:(k,v)=>{if(rejectSave)throw Error('quota');memory.set(k,v);},removeItem:k=>memory.delete(k)}};
 vm.createContext(c);vm.runInContext(fs.readFileSync('guest-local.js','utf8'),c);const {client,session}=c.window.obGuestLocal.enter();
 const uid=session.user.id;
 for(const row of [{id:'farm',user_id:uid},{id:'other',user_id:uid}])await client.from('allevamenti').insert(row);
 for(const row of [{id:'p',nome:'Parent'},{id:'ch',padre_id:'p',nome:'Chick',foto_url:'keep'}])await client.from('soggetti').insert({...row,allevamento_id:'farm'});
 await client.from('soggetti').insert({id:'outside',allevamento_id:'other'});
 for(const table of ['coppie','riproduzione','stagioni_riproduttive','genealogia','soggetti_foto','salute','contabilita'])await client.from(table).insert({allevamento_id:'farm',id:table});
 const rpc=mode=>client.rpc('ob_reset_allevamento',{p_allevamento_id:'farm',p_modalita:mode});
 const before=JSON.stringify((await client.from('soggetti').select()).data);
 rejectSave=true;assert((await rpc('stagioni')).error);rejectSave=false;assert.equal((await client.from('riproduzione').select()).data.length,1);
 assert.equal((await rpc('stagioni')).error,null);assert.equal(JSON.stringify((await client.from('soggetti').select()).data),before);
 for(const table of ['genealogia','soggetti_foto','salute','contabilita'])assert.equal((await client.from(table).select()).data.length,1);
 assert.equal((await rpc('completo')).error,null);assert.equal((await client.from('soggetti').select()).data[0].id,'outside');assert.equal((await client.from('allevamenti').select()).data.length,2);
 assert((await client.rpc('ob_reset_allevamento',{p_allevamento_id:'missing',p_modalita:'completo'})).error);
 console.log('PASS reset: '+scripts+' inline scripts; season preservation, cancellations, farm switch, RPC failure, duplicate request, 1001 photos, guest reset and failed-save rollback');
})().catch(e=>{console.error(e);process.exitCode=1;});
