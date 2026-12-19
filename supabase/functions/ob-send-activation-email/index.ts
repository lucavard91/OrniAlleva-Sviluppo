import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import nodemailer from "npm:nodemailer@10.6.7";

const PROJECTS = new Set(["https://pystaqeovjgbfmraaxnl.supabase.co","https://mddsmqwfufzebahemxcn.supabase.co"]);
function activationMessage(target,user){
 const isoDate=value=>{
  const raw=String(value||"").slice(0,10);
  if(!/^\d{4}-\d{2}-\d{2}$/.test(raw))return null;
  const parsed=new Date(raw+"T00:00:00Z");
  return Number.isFinite(parsed.getTime())&&parsed.toISOString().slice(0,10)===raw?parsed:null;
 };
 const date=value=>value.toISOString().slice(0,10).split("-").reverse().join("/");
 const lines=["Ciao,","la tua richiesta di registrazione a OrniAlleva è stata approvata dall’amministratore. Il tuo account è attivo."];
 if(target.prova_gratuita){
  const start=isoDate(target.prova_gratuita_inizio);
  const end=isoDate(target.prova_gratuita_fine||target.scadenza);
  if(!start||!end||end<start)throw new RangeError("Periodo di prova incompleto");
  const monthEnd=new Date(Date.UTC(start.getUTCFullYear(),start.getUTCMonth()+2,0));
  const nextMonth=new Date(Date.UTC(start.getUTCFullYear(),start.getUTCMonth()+1,Math.min(start.getUTCDate(),monthEnd.getUTCDate())));
  const days=Math.round((+end-+start)/86400000)+1;
  const duration=+nextMonth===+end?"1 mese":`${days} ${days===1?"giorno":"giorni"} di calendario`;
  lines.push(`Durata della prova gratuita: ${duration}.`,`Inizio della prova: ${date(start)}.`,`Scadenza della prova: ${date(end)}.`,"Non è richiesto alcun pagamento durante il periodo di prova.");
 }
 if(!user.email_confirmed_at)lines.push("Se non hai ancora confermato il tuo indirizzo email, utilizza il collegamento di verifica ricevuto nella prima email.");
 lines.push("Puoi aprire l’app e accedere con le credenziali scelte al momento della registrazione.","Buon allevamento!","Il team OrniAlleva");
 const escape=value=>String(value).replace(/[&<>"']/g,char=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[char]??char));
 const paragraphs=lines.map(line=>`<p style="margin:0 0 16px;line-height:1.6">${escape(line)}</p>`).join("");
 const html=`<!doctype html><html lang="it"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Account approvato e attivato</title></head><body style="margin:0;padding:0;background-color:#f2f7f2;color:#243c2e;font-family:Arial,Helvetica,sans-serif"><table role="presentation" width="100%" cellpadding="0" cellspacing="0"><tr><td align="center" style="padding:24px 12px"><table role="presentation" width="600" cellpadding="0" cellspacing="0" style="width:100%;max-width:600px;background-color:#ffffff;border:1px solid #dbe7dc;border-radius:16px;overflow:hidden"><tr><td style="padding:24px 28px;background-color:#23643d;color:#ffffff;font-size:26px;font-weight:bold">OrniAlleva</td></tr><tr><td style="padding:28px"><h1 style="margin:0 0 20px;font-size:23px;line-height:1.3;color:#23643d">Account approvato e attivato</h1>${paragraphs}</td></tr><tr><td style="padding:18px 28px;background-color:#eaf3e9;font-size:13px;line-height:1.5;color:#48624f">Messaggio automatico relativo al tuo account OrniAlleva.</td></tr></table></td></tr></table></body></html>`;
 return {subject:"OrniAlleva – Account approvato e attivato",text:lines.join("\n\n"),html};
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
    const {data:target,error:targetError}=await admin.from("profili_utenti").select("attivo,approvato_at,sospeso_at,ruolo,prova_gratuita,prova_gratuita_inizio,prova_gratuita_fine,scadenza").eq("user_id",id).maybeSingle();
    if(targetError||!target?.attivo||!target.approvato_at||target.sospeso_at||roles.has(target.ruolo))return reply({ok:false,error:"Account non attivo o protetto"},409);
    const {data:{user},error:userError}=await admin.auth.admin.getUserById(id);
    if(userError||!user?.email||user.is_anonymous)return reply({ok:false,error:"Indirizzo account non disponibile"},409);
    const recipientEmail=user.email;
    // A transactional notice, not a login link or a new verification token.
    let message;
    try{message=activationMessage(target,user);}catch(error){
      if(error instanceof RangeError)return reply({ok:false,error:"Completa le date della prova gratuita prima di inviare l’email."},409);
      throw error;
    }
    const provider=Deno.env.get("ORNIALLEVA_EMAIL_PROVIDER")||"resend";
    const gmailUser=Deno.env.get("GMAIL_USER")||"";
    const gmailPassword=Deno.env.get("GMAIL_APP_PASSWORD")||"";
    const mailKey=Deno.env.get("RESEND_API_KEY");
    const from=Deno.env.get("ORNIALLEVA_EMAIL_FROM");
    if(provider==="gmail"){
      if(!/^[^\s<>@]+@gmail\.com$/i.test(gmailUser)||!gmailPassword)return reply({ok:false,error:"Servizio email non configurato"},503);
    }else if(provider!=="resend"||!mailKey||!from)return reply({ok:false,error:"Servizio email non configurato"},503);

    // The database primary key makes the reservation atomic even across concurrent requests.
    const table=admin.from("ob_activation_email_deliveries");
    const approved_at=target.approvato_at;
    const attempt_id=crypto.randomUUID();
    const claim={user_id:id,approved_at,status:"sending",attempt_id,updated_at:new Date().toISOString()};
    const {data:inserted,error:claimError}=await table.upsert(claim,{onConflict:"user_id,approved_at",ignoreDuplicates:true}).select("attempt_id");
    if(claimError)return reply({ok:false,error:"Registro invii non disponibile"},503);
    let acquired=inserted?.some(row=>row.attempt_id===attempt_id);
    if(!acquired){
      const {data:existing,error:readError}=await admin.from("ob_activation_email_deliveries").select("status").eq("user_id",id).eq("approved_at",approved_at).single();
      if(readError||!existing)return reply({ok:false,error:"Registro invii non disponibile"},503);
      if(existing.status==="sent")return reply({ok:true,delivery:"already_sent"});
      if(existing.status==="failed"){
        const {data:retried,error:retryError}=await admin.from("ob_activation_email_deliveries").update({status:"sending",attempt_id,updated_at:new Date().toISOString()}).eq("user_id",id).eq("approved_at",approved_at).eq("status","failed").select("attempt_id");
        if(retryError)return reply({ok:false,error:"Registro invii non disponibile"},503);
        acquired=retried?.some(row=>row.attempt_id===attempt_id);
      }
      if(!acquired)return reply({ok:false,delivery:"blocked",error:"Invio in corso o esito da verificare. Controlla la posta prima di riprovare."});
    }
    const finish=async(status:string)=>{
      const {data,error}=await admin.from("ob_activation_email_deliveries").update({status,updated_at:new Date().toISOString()}).eq("user_id",id).eq("approved_at",approved_at).eq("attempt_id",attempt_id).eq("status","sending").select("status");
      return !error&&data?.length===1;
    };
    let outcome="uncertain";
    try{
      // Recheck current approval before contacting the provider.
      const {data:current,error:currentError}=await admin.from("profili_utenti").select("attivo,approvato_at,sospeso_at,ruolo").eq("user_id",id).maybeSingle();
      if(currentError||!current?.attivo||current.sospeso_at||roles.has(current.ruolo)||new Date(current.approvato_at).getTime()!==new Date(approved_at).getTime()){
        outcome="failed";
      }else if(provider==="gmail"){
        const transport=nodemailer.createTransport({
          host:"smtp.gmail.com",port:465,secure:true,auth:{user:gmailUser,pass:gmailPassword},
          connectionTimeout:15000,greetingTimeout:10000,socketTimeout:20000,disableFileAccess:true,disableUrlAccess:true,logger:false,debug:false,
        });
        try{
          const receipt=await transport.sendMail({from:{name:"OrniAlleva",address:gmailUser},to:recipientEmail,...message});
          outcome=receipt.accepted?.some(address=>String(address).toLowerCase()===recipientEmail.toLowerCase())?"sent":"failed";
        }catch(e){
          // An explicit SMTP rejection is safe to retry; ambiguous network failures are not.
          const code=Number(e?.responseCode);
          outcome=(code>=400&&code<600)||e?.code==="EAUTH"?"failed":"uncertain";
        }finally{transport.close();}
      }else{
        const send=await fetch("https://api.resend.com/emails",{method:"POST",headers:{"Authorization":"Bearer "+mailKey,"Content-Type":"application/json","Idempotency-Key":"ornialleva-activation/"+id+"/"+approved_at},body:JSON.stringify({from,to:[recipientEmail],...message}),signal:AbortSignal.timeout(15000)});
        const receipt=await send.json().catch(()=>null);
        outcome=send.ok&&receipt?.id?"sent":send.status>=400&&send.status<500&&send.status!==408&&send.status!==409?"failed":"uncertain";
      }
    }catch(_){outcome="uncertain";}
    const stored=await finish(outcome);
    if(outcome==="sent"&&stored)return reply({ok:true,delivery:"accepted_by_provider"});
    if(outcome==="failed"&&stored)return reply({ok:false,delivery:"failed",error:"Invio rifiutato. Controlla il servizio email e riprova."});
    return reply({ok:false,delivery:"blocked",error:"Esito non verificato. Controlla la posta: un nuovo invio è bloccato per evitare duplicati."});
  }catch(e){console.error("Activation mail error",e instanceof Error?e.name:"unknown");return reply({ok:false,error:"Invio non riuscito"},500);}
});
