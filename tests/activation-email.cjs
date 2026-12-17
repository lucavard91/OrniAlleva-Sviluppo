const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
for(const path of ['index.html','admin.html','confirm.html']){const s=fs.readFileSync(path,'utf8');for(const m of s.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi))if(m[1].trim())new vm.Script(m[1]);}
const admin=fs.readFileSync('admin.html','utf8'),confirm=fs.readFileSync('confirm.html','utf8'),index=fs.readFileSync('index.html','utf8'),sw=fs.readFileSync('service-worker.js','utf8'),edge=fs.readFileSync('supabase/functions/ob-send-activation-email/index.ts','utf8');
const config=s=>s.match(/const SUPABASE_URL=["']([^"']+)["']/)[1];
assert.equal(config(confirm),config(index));
assert.equal(config(admin),config(index));
assert(admin.includes("primaAttivazione?await obInviaEmailAttivazione(id):null"));
assert(admin.includes("a==='activation_mail'"));
assert(admin.includes('Account attivato, ma invio email non riuscito'));
assert(confirm.includes('if(!session?.user?.id)throw'));
assert(confirm.includes('user?.email_confirmed_at'));
assert(confirm.includes('profile?.attivo&&profile.approvato_at&&!profile.sospeso_at'));
assert(sw.includes('url.pathname.endsWith("/confirm.html")'));
assert(edge.includes('shouldCreateUser:false'));
assert(edge.includes('admin.auth.admin.getUserById(id)'));
assert(edge.includes('roles.has(actor.ruolo)'));
console.log('PASS activation email integration syntax and safety wiring');