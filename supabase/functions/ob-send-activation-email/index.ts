import { createClient } from "npm:@supabase/supabase-js@2.49.4";

const URLS: Record<string,string> = {
  "https://pystaqeovjgbfmraaxnl.supabase.co": "https://lucavard91.github.io/OrniAlleva-Sviluppo/confirm.html",
  "https://mddsmqwfufzebahemxcn.supabase.co": "https://lucavard91.github.io/OrniAlleva/confirm.html"
};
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
    if(!URLS[url]||!anon||!key)return reply({ok:false,error:"Configurazione email incompleta"},503);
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
    const {data:target,error:targetError}=await admin.from("profili_utenti").select("attivo,approvato_at,sospeso_at,ruolo").eq("user_id",id).maybeSingle();
    if(targetError||!target?.attivo||!target.approvato_at||target.sospeso_at||roles.has(target.ruolo))return reply({ok:false,error:"Account non attivo o protetto"},409);
    const {data:{user},error:userError}=await admin.auth.admin.getUserById(id);
    if(userError||!user?.email||user.is_anonymous)return reply({ok:false,error:"Indirizzo account non disponibile"},409);
    // Use the native Auth mailer; an unconfirmed user gets a fresh verification link.
    // Never mark an address verified or create a new account here.
    const {error}=await publicClient.auth.signInWithOtp({email:user.email,options:{shouldCreateUser:false,emailRedirectTo:URLS[url]}});
    if(error){console.warn("Activation mail rejected by Auth",error.status,error.code);return reply({ok:false,error:"Invio non riuscito. Controlla il servizio email e riprova."},502);}
    return reply({ok:true,delivery:"accepted_by_auth"});
  }catch(e){console.error("Activation mail error",e instanceof Error?e.name:"unknown");return reply({ok:false,error:"Invio non riuscito"},500);}
});
