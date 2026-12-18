import fs from 'node:fs/promises';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

// Only Auth template content and subjects are written. SMTP, redirects, users,
// confirmation requirements and notification enablement flags are preserved.
const projects = {
  development: { ref: 'pystaqeovjgbfmraaxnl', name: 'OrniAlleva-Test-Ospiti' },
  production: { ref: 'mddsmqwfufzebahemxcn', name: 'OrniAlleva' },
};
const args = process.argv.slice(2);
const environment = args[args.indexOf('--project') + 1];
if (!args.includes('--project') || !projects[environment] || args.some((arg) => !['--project', environment, '--apply', '--development-tested'].includes(arg))) {
  console.error('Uso: node scripts/configure-auth-emails.mjs --project development|production [--apply] [--development-tested]');
  process.exit(1);
}
if (environment === 'production' && args.includes('--apply') && !args.includes('--development-tested')) {
  console.error('Clienti richiede prima il collaudo reale completo in Sviluppo. Dopo averlo documentato, usare --development-tested.');
  process.exit(1);
}
const token = process.env.SUPABASE_ACCESS_TOKEN;
if (!token) {
  console.error('Manca SUPABASE_ACCESS_TOKEN nell’ambiente sicuro. Non inserirlo in chat o nel repository.');
  process.exit(1);
}
const project = projects[environment];
const directory = fileURLToPath(new URL('../docs/email/', import.meta.url));
const manifest = JSON.parse(await fs.readFile(path.join(directory, 'templates.json'), 'utf8'));
const wanted = {};
for (const [key, item] of Object.entries(manifest)) {
  if (!/^[a-z_]+$/.test(key) || path.basename(item.file) !== item.file) throw new Error('Manifest non valido');
  wanted[`mailer_subjects_${key}`] = item.subject;
  wanted[`mailer_templates_${key}_content`] = await fs.readFile(path.join(directory, item.file), 'utf8');
}

async function request(endpoint, method = 'GET', body) {
  const response = await fetch(`https://api.supabase.com/v1/projects/${project.ref}${endpoint}`, {
    method,
    redirect: 'error',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    ...(body ? { body: JSON.stringify(body) } : {}),
    signal: AbortSignal.timeout(30000),
  });
  // Provider error bodies can contain configuration values; never log them.
  if (!response.ok) throw new Error(`API Supabase: HTTP ${response.status}`);
  return response.status === 204 ? null : response.json();
}

try {
  const metadata = await request('');
  if ((metadata.id || metadata.ref) !== project.ref || metadata.name !== project.name || metadata.status !== 'ACTIVE_HEALTHY') {
    throw new Error('Identità o stato del progetto inatteso. Nessuna modifica applicata.');
  }
  const before = await request('/config/auth');
  if (before.mailer_autoconfirm !== false) throw new Error('La prima email richiede la conferma email attiva. Verificare la configurazione prima di procedere.');
  for (const key of Object.keys(wanted)) {
    if (!(key in before)) throw new Error(`Campo non disponibile: ${key}. Nessuna modifica applicata.`);
  }
  const changes = Object.fromEntries(Object.entries(wanted).filter(([key, value]) => before[key] !== value));
  console.log(JSON.stringify({ project: project.name, environment, fieldsToUpdate: Object.keys(changes), mode: args.includes('--apply') ? 'apply' : 'preview' }, null, 2));
  if (args.includes('--apply') && Object.keys(changes).length) {
    const backupDirectory = await fs.mkdtemp(path.join(os.tmpdir(), 'ornialleva-auth-emails-'));
    const backup = path.join(backupDirectory, 'templates-before.json');
    await fs.writeFile(backup, JSON.stringify(Object.fromEntries(Object.keys(changes).map((key) => [key, before[key]])), null, 2), { mode: 0o600 });
    console.log(`Backup dei soli modelli: ${backup}`);
    await request('/config/auth', 'PATCH', changes);
    const after = await request('/config/auth');
    const mismatched = Object.keys(wanted).filter((key) => after[key] !== wanted[key]);
    const protectedKeys = ['site_url', 'uri_allow_list', 'mailer_autoconfirm', 'disable_signup', 'smtp_host', 'smtp_port', 'smtp_user', 'smtp_admin_email', 'smtp_sender_name', ...Object.keys(before).filter((key) => key.startsWith('mailer_notifications_'))];
    const changedSettings = protectedKeys.filter((key) => JSON.stringify(before[key]) !== JSON.stringify(after[key]));
    if (mismatched.length || changedSettings.length) throw new Error(`Verifica incompleta. Modelli: ${mismatched.join(', ')}; impostazioni: ${changedSettings.join(', ')}. Non procedere su Clienti.`);
    console.log('Modelli salvati e riletti. Impostazioni SMTP, accessi e collegamenti preservati. Collaudo reale di consegna ancora necessario.');
  }
} catch (error) {
  console.error(error instanceof Error ? error.message : 'Operazione non completata.');
  process.exitCode = 1;
}
