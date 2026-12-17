import { createClient } from "npm:@supabase/supabase-js@2.49.4";

const PROJECTS = new Set(["https://pystaqeovjgbfmraaxnl.supabase.co","https://mddsmqwfufzebahemxcn.supabase.co"]);
function activationMessage(target,user){
 const date=value=>{const m=String(value||"").match(/^(\d{4})-(\d{2})-(\d{2})/);return m?`${m[3]}/${m[2]}/${m[1]}`:"";};
 const trialEnd=date(target.prova_gratuita_fine||target.scadenza);
 const lines=["Ciao,","la tua richiesta di registrazione a OrniAlleva è stata approvata dall’amministratore. Il tuo account è attivo."];
 if(target.prova_gratuita){lines.push(trialEnd?`La tua prova gratuita è attiva fino al ${trialEnd}.`:"La tua prova gratuita è attiva.");lines.push("Non è richiesto alcun pagamento durante il periodo di prova.");}
 if(!user.email_confirmed_at)lines.push("Se non hai ancora confermato il tuo indirizzo email, utilizza il collegamento di verifica ricevuto nella prima email.");
 lines.push("Puoi aprire l’app e accedere con le credenziali scelte al momento della registrazione.","Buon allevamento!","Il team OrniAlleva");
 return {subject:"OrniAlleva – Account approvato e attivato",text:lines.join("\n\n")};
}
const cors = {"Access-Control-Allow-Origin":"https://lucavard91.github.io","Access-Control-Allow-Headers":"authorization, apikey, x-client-info, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Cache-Control":"no-store"};
const reply = (body: Record<string,unknown>,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json"}});
const roles=new Set(["admin","admin_principale","proprietario"]);
Deno.serve(async (req)=>{
  if(req.method==="OPTIONS")return new Response(null,{status:204,headers:cors});
  if(req.method!=="POST")return reply({ok:false,error:"Metodo non consentito"},405);
  try {
    const url=Deno.env.get("SUPABASE_URL")||"";
    const anon=Deno.env.get("SUPABASE_ANON_KEY")||"";
    const key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")||"";
    if(!PROJECTS.has(url)||!anon||!key)return reply({ok:false,error:"Configurazione email incompleta"},503);
    const token=req.headers.get("Authorization")?.match(/^Bearer (.+)$/i)?.[1];
    if(!token)return reply({ok:false,error:"Accesso richiesto"},401);
    const options={auth:{persistSession:false,autoRefreshToken:false,detectSessionInUrl:false}};
    const publicClient=createClient(url,anon,options);
    const admin=createClient(url,key,options);
    const {data:{user:caller},error:authError}=await publicClient.auth.getUser(token);
    if(authError||!caller||caller.is_anonymous)return reply({ok:false,error:"Accesso richiesto"},401);
    const {data:actor,error:actorError}=await admin.from("profili_utenti").select("attivo,approvato_at,sospeso_at,ruolo").eq("user_id",caller.id).maybeSingle();
    if(actorError||!actor?.attivo||(!actor.approvato_at&&actor.ruolo!=="proprietario")||actor.sospeso_at||!roles.has(actor.ruolo))return reply({ok:false,error:"Operazione riservata agli amministratori"},403);
    const body=await req.json().catch(()=>null);
    const id=typeof body?.user_id==="string"?body.user_id:"";
    if(!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id))return reply({ok:false,error:"Account non valido"},400);
    const {data:target,error:targetError}=await admin.from("profili_utenti").select("attivo,approvato_at,sospeso_at,ruolo,prova_gratuita,prova_gratuita_fine,scadenza").eq("user_id",id).maybeSingle();
    if(targetError||!target?.attivo||!target.approvato_at||target.sospeso_at||roles.has(target.ruolo))return reply({ok:false,error:"Account non attivo o protetto"},409);
    const {data:{user},error:userError}=await admin.auth.admin.getUserById(id);
    if(userError||!user?.email||user.is_anonymous)return reply({ok:false,error:"Indirizzo account non disponibile"},409);
    // A transactional notice, not a login link or a new verification token.
    const mailKey=Deno.env.get("RESEND_API_KEY");
    const from=Deno.env.get("ORNIALLEVA_EMAIL_FROM");
    if(!mailKey||!from)return reply({ok:false,error:"Servizio email non configurato"},503);
    const message=activationMessage(target,user);
    const send=await fetch("https://api.resend.com/emails",{method:"POST",headers:{"Authorization":"Bearer "+mailKey,"Content-Type":"application/json","Idempotency-Key":"ornialleva-activation/"+id+"/"+target.approvato_at},body:JSON.stringify({from,to:[user.email],...message}),signal:AbortSignal.timeout(15000)});
    const receipt=await send.json().catch(()=>null);
    if(!send.ok||!receipt?.id){console.warn("Activation notice rejected",send.status);return reply({ok:false,error:"Invio non riuscito. Controlla il servizio email e riprova."},502);}
    return reply({ok:true,delivery:"accepted_by_provider"});
  }catch(e){console.error("Activation mail error",e instanceof Error?e.name:"unknown");return reply({ok:false,error:"Invio non riuscito"},500);}
});
