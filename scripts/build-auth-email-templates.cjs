const fs = require('node:fs');
const path = require('node:path');

const link = (label) => `<p><a href="{{ .ConfirmationURL }}" style="color:#23643d;text-decoration:underline">${label}</a></p>`;
const notice = '<p>Se non hai richiesto questa operazione, puoi ignorare questa email.</p>';
const security = '<p>Se non riconosci questa modifica, apri OrniAlleva, reimposta la password e contatta l’amministratore.</p>';
const templates = [
  ['confirmation', 'confirm-signup.html', 'Richiesta di registrazione ricevuta',
    '<p>Ciao,</p><p>abbiamo ricevuto la tua richiesta di registrazione a OrniAlleva. Il tuo account è <strong>in attesa di approvazione</strong> da parte dell’amministratore.</p><p>Verifica il tuo indirizzo email utilizzando questo collegamento:</p>' + link('Conferma indirizzo email') + '<p>La verifica dell’indirizzo non attiva l’account e non sostituisce l’approvazione dell’amministratore.</p><p>Riceverai una seconda email quando l’account sarà approvato e attivato, con la durata e la scadenza dell’eventuale prova gratuita.</p>' + notice],
  ['recovery', 'reset-password.html', 'Reimposta la password',
    '<p>Abbiamo ricevuto una richiesta di reimpostazione della password per il tuo account OrniAlleva.</p><p>Usa il collegamento seguente per scegliere una nuova password:</p>' + link('Reimposta la password') + '<p>Il collegamento è personale, ha una validità limitata e può essere utilizzato una sola volta. Se è scaduto, richiedi una nuova email dalla funzione “Password dimenticata?” dell’app.</p>' + notice + '<p>La tua password rimarrà invariata finché non completerai la procedura.</p>'],
  ['invite', 'invite.html', 'Invito a OrniAlleva',
    '<p>Hai ricevuto un invito a creare il tuo account OrniAlleva.</p>' + link('Conferma l’invito') + '<p>Le condizioni di accesso al servizio sono gestite dall’amministratore.</p>' + notice],
  ['magic_link', 'magic-link.html', 'Il tuo collegamento di accesso',
    '<p>Hai richiesto un collegamento per accedere al tuo account OrniAlleva.</p>' + link('Accedi al tuo account') + '<p>Se nell’app ti viene richiesto un codice, utilizza:</p><p style="font-size:28px;font-weight:bold;letter-spacing:4px">{{ .Token }}</p><p>Il collegamento e il codice sono personali, hanno una validità limitata e possono essere utilizzati una sola volta.</p>' + notice],
  ['email_change', 'change-email.html', 'Conferma la modifica dell’indirizzo email',
    '<p>Hai richiesto di modificare l’indirizzo email del tuo account OrniAlleva in <strong>{{ .NewEmail }}</strong>.</p>' + link('Conferma la modifica dell’indirizzo') + '<p>Se ricevi una conferma anche sull’altra casella, completa entrambi i passaggi richiesti.</p>' + notice],
  ['reauthentication', 'reauthentication.html', 'Il tuo codice di verifica',
    '<p>Per confermare l’operazione richiesta nel tuo account OrniAlleva, inserisci questo codice nell’app:</p><p style="font-size:28px;font-weight:bold;letter-spacing:4px">{{ .Token }}</p><p>Il codice è personale, ha una validità limitata e non deve essere condiviso.</p>' + notice],
  ['password_changed_notification', 'password-changed.html', 'Password modificata',
    '<p>La password del tuo account OrniAlleva è stata modificata.</p>' + security],
  ['email_changed_notification', 'email-changed.html', 'Indirizzo email modificato',
    '<p>L’indirizzo email del tuo account OrniAlleva è stato modificato da <strong>{{ .OldEmail }}</strong> a <strong>{{ .Email }}</strong>.</p>' + security],
  ['phone_changed_notification', 'phone-changed.html', 'Numero di telefono modificato',
    '<p>Il numero di telefono del tuo account OrniAlleva è stato modificato da <strong>{{ .OldPhone }}</strong> a <strong>{{ .Phone }}</strong>.</p>' + security],
  ['identity_linked_notification', 'identity-linked.html', 'Metodo di accesso collegato',
    '<p>È stato collegato il metodo di accesso <strong>{{ .Provider }}</strong> al tuo account OrniAlleva.</p>' + security],
  ['identity_unlinked_notification', 'identity-unlinked.html', 'Metodo di accesso rimosso',
    '<p>È stato rimosso il metodo di accesso <strong>{{ .Provider }}</strong> dal tuo account OrniAlleva.</p>' + security],
  ['mfa_factor_enrolled_notification', 'mfa-added.html', 'Metodo di verifica aggiunto',
    '<p>È stato aggiunto un metodo di verifica al tuo account OrniAlleva.</p><p>Tipo: {{ .FactorType }}.</p>' + security],
  ['mfa_factor_unenrolled_notification', 'mfa-removed.html', 'Metodo di verifica rimosso',
    '<p>È stato rimosso un metodo di verifica dal tuo account OrniAlleva.</p><p>Tipo: {{ .FactorType }}.</p>' + security],
];

function layout(title, content) {
  return `<!doctype html>
<html lang="it">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>OrniAlleva – ${title}</title></head>
<body style="margin:0;padding:0;background-color:#f2f7f2;color:#243c2e;font-family:Arial,Helvetica,sans-serif">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0"><tr><td align="center" style="padding:24px 12px">
<table role="presentation" width="600" cellpadding="0" cellspacing="0" style="width:100%;max-width:600px;background-color:#ffffff;border:1px solid #dbe7dc;border-radius:16px;overflow:hidden">
<tr><td style="padding:24px 28px;background-color:#23643d;color:#ffffff;font-size:26px;font-weight:bold">OrniAlleva</td></tr>
<tr><td style="padding:28px;font-size:16px;line-height:1.6"><h1 style="margin:0 0 20px;font-size:23px;line-height:1.3;color:#23643d">${title}</h1>${content}<p>Il team OrniAlleva</p></td></tr>
<tr><td style="padding:18px 28px;background-color:#eaf3e9;font-size:13px;line-height:1.5;color:#48624f">Messaggio automatico relativo al tuo account OrniAlleva.</td></tr>
</table></td></tr></table>
</body></html>
`;
}

function build() {
  const directory = path.join(__dirname, '../docs/email');
  fs.mkdirSync(directory, { recursive: true });
  const manifest = {};
  for (const [key, file, subject, content] of templates) {
    fs.writeFileSync(path.join(directory, file), layout(subject, content));
    manifest[key] = { file, subject: `OrniAlleva – ${subject}` };
  }
  fs.writeFileSync(path.join(directory, 'templates.json'), JSON.stringify(manifest, null, 2) + '\n');
  console.log(`Generati ${templates.length} modelli email in italiano.`);
}

module.exports = { templates, layout, build };
if (require.main === module) build();
