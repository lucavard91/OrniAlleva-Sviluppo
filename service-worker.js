const OB_CACHE = "ornialleva-development-update-gate-v341817";
const OB_RECOVERY_MIN = "34.18.62";
function obVersionAtLeast(actual, minimum) {
  if (!/^\d+\.\d+\.\d+$/.test(actual || "") || !/^\d+\.\d+\.\d+$/.test(minimum || "")) return false;
  const a = actual.split(".").map(Number), b = minimum.split(".").map(Number);
  for (let i=0; i<3; i++) { if (a[i] !== b[i]) return a[i] > b[i]; }
  return true;
}
function obHtmlVersion(html) { return html.match(/name="ornibreed-version"\s+content="V?(\d+\.\d+\.\d+)"/)?.[1]; }
const OB_STATIC = ["./", "./vendor/supabase.js", "./vendor/html2pdf.bundle.min.js", "./vendor/html2canvas.min.js", "./guest-local.js?v=20261207-reset40", "./guest-catalog.js?v=20261207-reset40", "./OrniAlleva_Banner_Interno.png?v=20261101", "./manifest.webmanifest", "./icon-192.png", "./icon-512.png", "./apple-touch-icon.png", "./favicon-32.png", "./favicon-16.png", "./ob_asset_051_3aefa10cbb.jpg", "./ornibreed_home_banner_v2.png"];
self.addEventListener("install", event => {
  // One-time recovery for installations blocked before they can approve an update.
  event.waitUntil((async () => {
    const cache = await caches.open(OB_CACHE);
    if (!(await cache.match("./"))) {
      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), 15000);
      try {
        const fresh = await fetch("./?ob_recovery="+OB_RECOVERY_MIN, {cache:"no-store", signal:controller.signal});
        if (!fresh.ok) throw new Error("Recovery HTTP " + fresh.status);
        const html = await fresh.clone().text();
        if (!obVersionAtLeast(obHtmlVersion(html), OB_RECOVERY_MIN)) throw new Error("Recovery release not ready");
        await cache.addAll(OB_STATIC.slice(1).map(url => new Request(url, {cache:"reload"})));
        await cache.put("./", fresh);
      } finally {
        clearTimeout(timeout);
      }
    }
    await self.skipWaiting();
  })());
});
self.addEventListener("message", event => {
  if (event.data?.type === "SKIP_WAITING") event.waitUntil(self.skipWaiting());
});
self.addEventListener("activate", event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(k => k.startsWith("ornialleva-development-") && k !== OB_CACHE).map(k => caches.delete(k)));
    await self.clients.claim();
  })());
});
self.addEventListener("fetch", event => {
  const req = event.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  if (url.hostname.includes("supabase.co")) return;
  if (url.origin !== self.location.origin && !["cdn.jsdelivr.net","cdnjs.cloudflare.com"].includes(url.hostname)) return;
  if (req.mode === "navigate") {
    // Admin is a separate HTML page: never replace it with the cached Home.
    if (url.pathname.endsWith("/admin.html") || url.pathname.endsWith("/confirm.html") || url.pathname.endsWith("/recovery.html")) {
      event.respondWith(fetch(req, {cache:"no-store"}));
      return;
    }
    event.respondWith((async () => {
      const target = url.searchParams.get("ob_release");
      const approved = /^\d+\.\d+\.\d+$/.test(target || "") && /^\d{10,}$/.test(url.searchParams.get("ob_refresh") || "");
      const cache = await caches.open(OB_CACHE);
      if (approved) {
        try {
          const controller = new AbortController();
          const timeout = setTimeout(() => controller.abort(), 15000);
          let fresh, html;
          try {
            fresh = await fetch(req, {cache:"no-store", signal:controller.signal});
            if (!fresh.ok) throw new Error("HTTP " + fresh.status);
            html = await fresh.clone().text();
          } finally { clearTimeout(timeout); }
          if (!obVersionAtLeast(obHtmlVersion(html), target)) throw new Error("Requested release not available");
          await cache.put("./", fresh.clone());
          return fresh;
        } catch (e) {
          return new Response('<!doctype html><html lang="it"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Aggiornamento non completato</title><body><h1>Aggiornamento non completato</h1><p>La nuova versione non è ancora disponibile oppure manca la connessione. Nessun dato è stato cancellato.</p><button onclick="location.reload()">Riprova</button><p><a href="./">Torna alla versione installata</a></p></body></html>',{status:503,headers:{'Content-Type':'text/html; charset=utf-8','Cache-Control':'no-store'}});
        }
      }
      return (await cache.match("./")) || fetch(req);
    })());
    return;
  }
  event.respondWith((async () => {
    const cached = await caches.match(req);
    if (cached) return cached;
    try {
      const fresh = await fetch(req);
      if (fresh && (fresh.ok || fresh.type === "opaque")) {
        const cache = await caches.open(OB_CACHE);
        cache.put(req, fresh.clone()).catch(() => {});
      }
      return fresh;
    } catch (_) { return Response.error(); }
  })());
});
