const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const { templates, layout } = require('../scripts/build-auth-email-templates.cjs');
const edge = fs.readFileSync('supabase/functions/ob-send-activation-email/index.ts', 'utf8');
const admin = fs.readFileSync('admin.html', 'utf8');
const index = fs.readFileSync('index.html', 'utf8');
const manifest = JSON.parse(fs.readFileSync('docs/email/templates.json', 'utf8'));
for (const file of ['index.html', 'admin.html', 'confirm.html', 'recovery.html']) {
  for (const match of fs.readFileSync(file, 'utf8').matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)) {
    if (match[1].trim()) new vm.Script(match[1]);
  }
}
assert.equal(templates.length, 13);
for (const [key, file, subject, content] of templates) {
  const html = fs.readFileSync('docs/email/' + file, 'utf8');
  assert.equal(html, layout(subject, content), `${key}: template aggiornato`);
  assert.equal(manifest[key].subject, `OrniAlleva – ${subject}`);
  assert(html.includes('lang="it"') && html.includes('#23643d'));
  assert(!/<script|<form|<iframe|<img|https?:/i.test(html), `${key}: nessuna dipendenza esterna`);
  assert.deepEqual([...html.matchAll(/href="([^"]+)"/g)].map(x => x[1]), ['confirmation', 'recovery', 'invite', 'magic_link', 'email_change'].includes(key) ? ['{{ .ConfirmationURL }}'] : []);
}
const first = fs.readFileSync('docs/email/confirm-signup.html', 'utf8');
assert(first.includes('in attesa di approvazione'));
assert(!/Accedi|role="button"/i.test(first));
assert(!index.includes('riceverai un nuovo collegamento via email'));
assert(admin.includes('primaAttivazione?await obInviaEmailAttivazione(id):null'));
assert(!edge.includes('signInWithOtp'));
const confirmPage=fs.readFileSync('confirm.html','utf8');
assert(confirmPage.includes('verifyOtp({token_hash:token,type:"email"})'));
assert(confirmPage.includes('sb.auth.resend({type:"signup"'));
assert(confirmPage.includes('persistSession:false'));
assert(confirmPage.includes('history.replaceState(null,"",location.pathname)'));
const recoveryPage=fs.readFileSync('recovery.html','utf8');
assert(recoveryPage.includes('verifyOtp({email,token:code,type:"recovery"})'));
assert(recoveryPage.includes('pattern="[0-9]{6,10}"'));
assert(recoveryPage.includes('persistSession:false'));
const contentContext = vm.createContext({});
vm.runInContext(edge.slice(edge.indexOf('function activationMessage('), edge.indexOf('const cors')), contentContext);
const message = contentContext.activationMessage;
const trial = { prova_gratuita: true, prova_gratuita_inizio: '2026-12-17', prova_gratuita_fine: '2027-01-17' };
const result = message(trial, { email_confirmed_at: '2026-12-17T10:00:00Z' });
assert(result.text.includes('1 mese') && result.text.includes('17/12/2026') && result.text.includes('17/01/2027'));
assert(!/<a\b|href=|https?:|Accedi a OrniAlleva/i.test(result.html + result.text));
assert(result.html.includes('background-color:#23643d'));
for (const [start, end] of [['2027-01-31', '2027-02-28'], ['2028-01-31', '2028-02-29'], ['2026-12-31', '2027-01-31']]) {
  assert(message({ ...trial, prova_gratuita_inizio: start, prova_gratuita_fine: end }, {}).text.includes('1 mese'));
}
assert(message({ ...trial, prova_gratuita_fine: '2026-12-17' }, {}).text.includes('1 giorno di calendario'));
assert(message({ ...trial, prova_gratuita_fine: '2026-12-18' }, {}).text.includes('2 giorni di calendario'));
assert(message({ ...trial, prova_gratuita_fine: null, scadenza: '2027-01-17' }, {}).text.includes('17/01/2027'));
assert(message(trial, {}).text.includes('prima email'));
assert(!message({ prova_gratuita: false }, { email_confirmed_at: true }).text.includes('prova gratuita'));
for (const invalid of [{ ...trial, prova_gratuita_inizio: null }, { ...trial, prova_gratuita_fine: '2026-02-30' }, { ...trial, prova_gratuita_fine: '2026-12-16' }]) {
  assert.throws(() => message(invalid, {}), { name: 'RangeError' });
}
const targetId = '11111111-1111-4111-8111-111111111111';
function handlerHarness(overrides = {}) {
  let handler;
  const sent = [], queried = [], smtpOptions = [];
  let closed = 0;
  let delivery = overrides.delivery ? { ...overrides.delivery } : null;
  let deliveryAttempts = 0;
  const env = {
    SUPABASE_URL: 'https://pystaqeovjgbfmraaxnl.supabase.co',
    SUPABASE_ANON_KEY: 'test-public', SUPABASE_SERVICE_ROLE_KEY: 'test-private',
    RESEND_API_KEY: 'test-resend', ORNIALLEVA_EMAIL_FROM: 'OrniAlleva <test@example.com>',
    ...(overrides.env || {}),
  };
  const actor = { attivo: true, approvato_at: '2026-12-01T10:00:00Z', ruolo: 'admin', ...(overrides.actor || {}) };
  const target = { ...trial, attivo: true, approvato_at: '2026-12-17T10:00:00Z', ruolo: 'utente', ...(overrides.target || {}) };
  const recipient = { email: 'recipient@example.com', email_confirmed_at: '2026-12-17T09:00:00Z', ...(overrides.recipient || {}) };
  const adminClient = {
    from(table) {
      if (table === 'ob_activation_email_deliveries') {
        return {
          upsert(row, options) {
            assert.equal(options.ignoreDuplicates, true);
            assert.equal(options.onConflict, 'user_id,approved_at');
            assert.equal(row.user_id, targetId);
            assert.equal(row.approved_at, target.approvato_at);
            return { async select() {
              if (overrides.claimError) return { data: null, error: true };
              if (delivery) return { data: [], error: null };
              delivery = { ...row };
              deliveryAttempts++;
              return { data: [{ attempt_id: row.attempt_id }], error: null };
            } };
          },
          select() {
            return { eq() { return { eq() { return { async single() { return { data: delivery, error: null }; } }; } }; } };
          },
          update(row) {
            const filters = {};
            const chain = { eq(key, value) { filters[key] = value; return chain; }, async select() {
              if (!delivery || Object.entries(filters).some(([k,v]) => delivery[k] !== v)) return { data: [], error: null };
              if (overrides.finishError && row.status !== 'sending') return { data: null, error: true };
              if (row.status === 'sending') deliveryAttempts++;
              Object.assign(delivery, row);
              return { data: [{ ...delivery }], error: null };
            } };
            return chain;
          },
        };
      }
      assert.equal(table, 'profili_utenti');
      return { select(fields) { return { eq(column, id) {
        assert.equal(column, 'user_id'); queried.push({ id, fields });
        return { async maybeSingle() { return { data: id === 'caller' ? actor : target, error: overrides.dbError || null }; } };
      } }; } };
    },
    auth: { admin: { async getUserById(id) { assert.equal(id, targetId); return { data: { user: recipient }, error: null }; } } },
  };
  const sandbox = vm.createContext({
    Response, Request, AbortSignal, crypto: require('node:crypto').webcrypto,
    console: { warn() {}, error() {} },
    Deno: { env: { get: key => env[key] }, serve: fn => { handler = fn; } },
    createClient: (_url, key) => key === 'test-public' ? { auth: { getUser: async () => ({ data: { user: { id: 'caller', is_anonymous: false, ...(overrides.caller || {}) } }, error: overrides.authError || null }) } } : adminClient,
    fetch: async (url, options) => {
      assert.equal(url, 'https://api.resend.com/emails'); sent.push(JSON.parse(options.body));
      assert(options.headers['Idempotency-Key'].endsWith(target.approvato_at));
      if (overrides.networkError) throw new Error('test failure');
      return new Response(JSON.stringify(overrides.receipt || { id: 'receipt-1' }), { status: overrides.sendStatus || 200 });
    },
    nodemailer: { createTransport(options) {
      smtpOptions.push(options);
      return { async sendMail(payload) { sent.push(payload); if (overrides.networkError) throw new Error('test failure'); return { accepted: overrides.smtpRejected ? [] : [recipient.email] }; }, close() { closed++; } };
    } },
  });
  vm.runInContext(edge.replace(/^import .*;\n/gm, '').replace('body: Record<string,unknown>', 'body').replace('status:string','status'), sandbox);
  return { sent, queried, smtpOptions, get delivery() { return delivery; }, get deliveryAttempts() { return deliveryAttempts; }, get closed() { return closed; }, call: async (method = 'POST', body = { user_id: targetId }, token = 'test-session') => {
    const headers = { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) };
    const response = await handler(new Request('https://example.com/function', { method, headers, ...(['GET', 'OPTIONS'].includes(method) ? {} : { body: JSON.stringify(body) }) }));
    return { status: response.status, data: response.status === 204 ? null : await response.json() };
  } };
}
(async () => {
  let harness = handlerHarness();
  assert.equal((await harness.call('OPTIONS')).status, 204);
  assert.equal((await harness.call('GET')).status, 405);
  assert.equal((await harness.call('POST', {}, '')).status, 401);
  assert.equal(harness.sent.length, 0);
  const cases = [
    [{ caller: { is_anonymous: true } }, 401], [{ authError: true }, 401],
    [{ actor: { ruolo: 'utente' } }, 403], [{ actor: { sospeso_at: '2026-12-17' } }, 403],
    [{ actor: { attivo: false } }, 403], [{ dbError: true }, 403],
    [{ target: { approvato_at: null } }, 409], [{ target: { ruolo: 'admin' } }, 409],
    [{ target: { attivo: false } }, 409], [{ target: { sospeso_at: '2026-12-17' } }, 409],
    [{ target: { prova_gratuita_inizio: null } }, 409], [{ recipient: { is_anonymous: true } }, 409],
    [{ env: { RESEND_API_KEY: '' } }, 503], [{ env: { ORNIALLEVA_EMAIL_PROVIDER: 'unknown' } }, 503],
  ];
  for (const [settings, status] of cases) {
    harness = handlerHarness(settings);
    assert.equal((await harness.call()).status, status, JSON.stringify(settings));
    assert.equal(harness.sent.length, 0);
  }
  harness = handlerHarness();
  assert.equal((await harness.call('POST', { user_id: 'invalid' })).status, 400);
  assert.equal((await harness.call('POST', { user_id: targetId, email: 'injected@example.com' })).status, 200);
  assert.deepEqual(harness.sent[0].to, ['recipient@example.com']);
  assert(harness.sent[0].text.includes('1 mese'));
  assert(harness.queried.some(query => query.id === targetId && query.fields.includes('prova_gratuita_inizio')));
  for (const settings of [{ sendStatus: 429 }, { receipt: {} }, { networkError: true }]) {
    assert.equal((await handlerHarness(settings).call()).data.ok, false);
  }
  const gmail = { ORNIALLEVA_EMAIL_PROVIDER: 'gmail', GMAIL_USER: 'ornialleva-test@gmail.com', GMAIL_APP_PASSWORD: 'test-only-password' };
  harness = handlerHarness({ env: gmail });
  assert.equal((await harness.call()).status, 200);
  assert.equal(harness.sent[0].from.name, 'OrniAlleva');
  assert.equal(harness.sent[0].from.address, gmail.GMAIL_USER);
  assert.equal(harness.sent[0].to, 'recipient@example.com');
  assert.equal(harness.smtpOptions[0].host, 'smtp.gmail.com');
  assert.equal(harness.smtpOptions[0].port, 465);
  assert.equal(harness.smtpOptions[0].secure, true);
  assert.equal(harness.smtpOptions[0].debug, false);
  assert.equal(harness.closed, 1);
  for (const settings of [{ env: { ...gmail, GMAIL_APP_PASSWORD: '' } }, { env: { ...gmail, GMAIL_USER: 'bad@example.com' } }, { env: gmail, smtpRejected: true }, { env: gmail, networkError: true }]) {
    harness = handlerHarness(settings);
    assert.equal((await harness.call()).data.ok, false);
    if (harness.sent.length) assert.equal(harness.closed, 1);
  }
  harness = handlerHarness({ env: gmail });
  assert.equal((await harness.call()).data.delivery, 'accepted_by_provider');
  assert.equal((await harness.call()).data.delivery, 'already_sent');
  assert.equal(harness.sent.length, 1);
  assert.equal(harness.delivery.status, 'sent');
  harness = handlerHarness({ env: gmail });
  const parallel = await Promise.all([harness.call(), harness.call()]);
  assert.equal(harness.sent.length, 1);
  assert.equal(harness.deliveryAttempts, 1);
  assert(parallel.some(r => r.data.delivery === 'accepted_by_provider'));
  assert(parallel.some(r => ['blocked', 'already_sent'].includes(r.data.delivery)));
  harness = handlerHarness({ env: gmail, networkError: true });
  assert.equal((await harness.call()).data.delivery, 'blocked');
  assert.equal(harness.delivery.status, 'uncertain');
  assert.equal((await harness.call()).data.delivery, 'blocked');
  assert.equal(harness.sent.length, 1);
  harness = handlerHarness({ env: gmail, smtpRejected: true });
  assert.equal((await harness.call()).data.delivery, 'failed');
  assert.equal((await harness.call()).data.delivery, 'failed');
  assert.equal(harness.deliveryAttempts, 2);
  harness = handlerHarness({ env: gmail, finishError: true });
  assert.equal((await harness.call()).data.delivery, 'blocked');
  assert.equal((await harness.call()).data.delivery, 'blocked');
  assert.equal(harness.sent.length, 1);
  harness = handlerHarness({ env: gmail, claimError: true });
  assert.equal((await harness.call()).status, 503);
  assert.equal(harness.sent.length, 0);
  console.log('PASS: 13 modelli; recupero e verifica; durata e date; autorizzazioni; destinatario; Resend e Gmail simulati; errori e chiusura SMTP; duplicati, concorrenza, retry e invio incerto.');
})().catch(error => { console.error(error); process.exitCode = 1; });
