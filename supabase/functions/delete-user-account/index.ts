import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.4";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const reply = (body: Record<string, unknown>, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
const roles = ["proprietario", "admin_principale", "admin"];
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ ok: false, error: "Metodo non consentito" }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL");
    const anon = Deno.env.get("SUPABASE_ANON_KEY");
    const secret = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!url || !anon || !secret) throw new Error("Configurazione server incompleta");
    const bearer = req.headers.get("Authorization");
    if (!bearer?.startsWith("Bearer ")) return reply({ ok: false, error: "Sessione mancante" }, 401);
    const auth = { persistSession: false, autoRefreshToken: false };
    const callerClient = createClient(url, anon, { auth, global: { headers: { Authorization: bearer } } });
    const { data: { user: caller }, error: callerError } = await callerClient.auth.getUser();
    if (callerError || !caller) return reply({ ok: false, error: "Sessione non valida" }, 401);
    const admin = createClient(url, secret, { auth });
    const { data: actor, error: actorError } = await admin.from("profili_utenti")
      .select("ruolo,attivo").eq("user_id", caller.id).maybeSingle();
    if (actorError) throw actorError;
    if (!actor?.attivo || !roles.includes(actor.ruolo))
      return reply({ ok: false, error: "Operazione non autorizzata" }, 403);
    const body = await req.json().catch(() => null);
    const id = typeof body?.user_id === "string" ? body.user_id.trim().toLowerCase() : "";
    if (!uuid.test(id)) return reply({ ok: false, error: "Identificativo utente non valido" }, 400);
    if (id === caller.id) return reply({ ok: false, error: "Non puoi eliminare il tuo account da Amministrazione" }, 403);
    const { data: target, error: targetError } = await admin.from("profili_utenti")
      .select("ruolo").eq("user_id", id).maybeSingle();
    if (targetError) throw targetError;
    if (!target) return reply({ ok: false, error: "Profilo non trovato" }, 404);
    if (target.ruolo === "proprietario" || (roles.includes(target.ruolo) && actor.ruolo !== "proprietario"))
      return reply({ ok: false, error: "Account amministrativo protetto" }, 403);
    if (target.ruolo !== "utente" && !roles.includes(target.ruolo))
      return reply({ ok: false, error: "Ruolo account non riconosciuto" }, 403);
    const { data: support, error: supportError } = await admin.from("ob_chat_support_config")
      .select("admin_user_id").eq("admin_user_id", id).limit(1);
    if (supportError) throw supportError;
    if (support?.length) return reply({ ok: false, error: "Riassegna prima il referente assistenza" }, 409);

    // Non fidarsi dei percorsi contenuti nei messaggi o nelle foto:
    // i bucket di OrniAlleva utilizzano la cartella UUID dell'utente.
    const { data: buckets, error: bucketError } = await admin.storage.listBuckets();
    if (bucketError) throw bucketError;
    const knownBuckets = new Set(["myagari-fot", "ob-ai-media", "ornibreed-guest-test", "ob-chat-publications", "ob-chat-attachments"]);
    const pending: { bucket: string; paths: string[] }[] = [];
    for (const bucket of buckets ?? []) {
      if (!knownBuckets.has(bucket.id)) continue;
      const folders = [id];
      const paths: string[] = [];
      while (folders.length) {
        const folder = folders.pop()!;
        for (let offset = 0;; offset += 100) {
          const { data: entries, error } = await admin.storage.from(bucket.id).list(folder, {
            limit: 100, offset, sortBy: { column: "name", order: "asc" }
          });
          if (error) throw error;
          for (const entry of entries ?? []) {
            if (!entry.name || entry.name === "." || entry.name === ".." || entry.name.includes("/"))
              throw new Error("Percorso Storage non valido");
            const path = folder + "/" + entry.name;
            if (entry.id) paths.push(path); else folders.push(path);
          }
          if (!entries || entries.length < 100) break;
        }
      }
      pending.push({ bucket: bucket.id, paths });
    }

    // I file devono essere rimossi con Storage API, prima di Auth.
    for (const { bucket, paths } of pending) {
      for (let i = 0; i < paths.length; i += 100) {
        const { error } = await admin.storage.from(bucket).remove(paths.slice(i, i + 100));
        if (error) throw error;
      }
    }
    // Un'unica cancellazione Auth: FK CASCADE per i dati operativi e chat;
    // SET NULL per lo storico pagamenti. Non cancellare prima il profilo.
    const { error: deleteError } = await admin.auth.admin.deleteUser(id, false);
    if (deleteError) throw deleteError;
    return reply({ ok: true, deleted_user_id: id, message: "Account eliminato definitivamente" });
  } catch (error) {
    console.error("delete-user-account:", error);
    return reply({ ok: false, error: "Cancellazione non completata. Consultare i registri server." }, 500);
  }
});