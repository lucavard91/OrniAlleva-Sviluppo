// Deploy only after configuring the verified sender and server-only secrets.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
Deno.serve(async (req) => {
 const response=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{"Content-Type":"application/json"}});
 if(req.method!=="POST")return response({error:"method"},405);
 const secret=Deno.env.get("OB_MAIL_WORKER_SECRET");
 if(!secret||req.headers.get("x-ob-mail-secret")!==secret)return response({error:"unauthorized"},401);
 const key=Deno.env.get("RESEND_API_KEY"),from=Deno.env.get("OB_MAIL_FROM");
 const url=Deno.env.get("SUPABASE_URL"),role=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
 if(!key||!from||!url||!role)return response({error:"mail_not_configured"},503);
 const sb=createClient(url,role,{auth:{persistSession:false,autoRefreshToken:false}});
 const {data,error}=await sb.rpc("ob_account_mail_claim",{p_limit:10});
 if(error)return response({error:"claim_failed"},500);
 let sent=0,failed=0;
 for(const row of data||[]){
  const greeting=row.nome?.trim()?"Gentile "+row.nome.trim()+",":"Gentile allevatore,";
  const activation=row.event_type==="account_activated";
  const subject=activation?"OrniAlleva – Account attivato con successo":"OrniAlleva – Richiesta di registrazione ricevuta";
  const body=activation?"La tua richiesta di registrazione è stata approvata.\nIl tuo account OrniAlleva è ufficialmente attivo. Da questo momento puoi accedere all'applicazione utilizzando le credenziali scelte durante la registrazione.\nBenvenuto in OrniAlleva e buon allevamento!":"Abbiamo ricevuto la tua richiesta di registrazione a OrniAlleva.\nIl tuo account è attualmente in attesa di approvazione da parte dell'amministratore.\nRiceverai una seconda email non appena il tuo account sarà attivo.\nGrazie per aver scelto OrniAlleva.";
  let accepted=false;
  try{
   const result=await fetch("https://api.resend.com/emails",{method:"POST",headers:{"Authorization":"Bearer "+key,"Content-Type":"application/json","Idempotency-Key":"ornialleva/"+row.user_id+"/"+row.event_type},body:JSON.stringify({from,to:[row.email],subject,text:greeting+"\n\n"+body+"\n\nOrniAlleva – Smart Aviculture Management"}),signal:AbortSignal.timeout(10000)});
   accepted=result.ok;
  }catch(_){}
  const finish=await sb.rpc("ob_account_mail_finish",{p_user_id:row.user_id,p_event_type:row.event_type,p_lease_id:row.lease_id,p_sent:accepted});
  if(accepted&&!finish.error&&finish.data===true)sent++;else failed++;
 }
 return response({sent,failed},failed?207:200);
});