# Email automatiche OrniAlleva

Configurazione in preparazione e collaudo su Sviluppo. Non dichiarare completato il sistema prima delle prove reali di registrazione, approvazione e recupero password. Clienti rimane invariato fino all'esito positivo.

## Flusso

1. `signUp` invia il modello `confirmation`: richiesta ricevuta e in attesa dell'amministratore. Il solo collegamento presente verifica la casella; non approva l'account. La conferma email deve restare attiva.
2. Il primo salvataggio dell'approvazione nel pannello amministratore richiama `ob-send-activation-email`. Il destinatario proviene da Supabase Auth, non dal corpo della richiesta. L'email ha versioni HTML verde e testo, con inizio, durata e scadenza della prova ricavati dai dati salvati. Non contiene collegamenti o pulsanti di accesso. Una data mancante o invalida impedisce l'invio di informazioni inesatte senza modificare l'account.
3. Il recupero password mantiene esattamente `{{ .ConfirmationURL }}` e gli attuali redirect dell'app.

La prova mensile viene descritta come `1 mese`, inclusi fine mese e anni bisestili. Per periodi diversi, i giorni di calendario comprendono sia la data iniziale sia quella finale. L'accettazione del messaggio dal fornitore non prova la consegna nella casella. Le email vanno verificate anche nella cartella spam.

## Modelli Auth

Sono presenti 13 modelli italiani. `templates.json` associa il tipo Supabase al file e all'oggetto. Per rigenerarli:

```sh
node scripts/build-auth-email-templates.cjs
```

L'API ufficiale di gestione può configurarli senza usare l'editor HTML dell'iPhone. Il token va fornito tramite un ambiente sicuro, mai in chat o nel repository. Lo script legge e verifica identità e stato del progetto, mostra le modifiche, salva un backup privato dei soli modelli, aggiorna solo oggetti e contenuti e rilegge il risultato. Non modifica SMTP, redirect, abilitazione notifiche o account.

```sh
node scripts/configure-auth-emails.mjs --project development
node scripts/configure-auth-emails.mjs --project development --apply
```

La prima esecuzione mostra soltanto l'anteprima. L'applicazione su Clienti richiede un collaudo reale documentato e l'opzione esplicita `--development-tested` oltre a `--project production --apply`.

## Invio gratuito tramite una Gmail dedicata

L'utente ha richiesto costo zero e non possiede un dominio. Creare una casella Gmail dedicata, mantenendone password, recupero e verifica in due passaggi sotto il controllo del titolare. Nessun acquisto di dominio e nessun piano a pagamento.

Configurazione Supabase Auth SMTP da collaudare in Sviluppo:

- Host `smtp.gmail.com`, porta `465` (TLS).
- Nome mittente `OrniAlleva`.
- Indirizzo mittente e username SMTP: la nuova casella Gmail verificata.
- Password SMTP: password per app Google, creata dopo la verifica in due passaggi e inserita direttamente nei campi riservati. Non usare la password principale e non copiarla in chat.

Secrets della funzione di approvazione:

- `ORNIALLEVA_EMAIL_PROVIDER=gmail`
- `GMAIL_USER`: lo stesso indirizzo Gmail verificato.
- `GMAIL_APP_PASSWORD`: la password per app, solo nei secrets Supabase.

La funzione usa SMTP TLS su porta 465, certificati verificati, timeout, nessun log dei messaggi o delle credenziali. Non accetta host, mittente o destinatario arbitrari dalla richiesta. La creazione della casella non cambia l'indirizzo di accesso degli amministratori esistenti.

Gmail applica limiti di invio e controlli antispam. Il piano gratuito non garantisce consegna o disponibilità illimitate: collaudare prima l'invio da Supabase alla casella del titolare e a un secondo indirizzo autorizzato. Se Google non permette la password per app o blocca l'invio dall'ambiente, non sostituire SMTP su Clienti.

Il provider predefinito resta `resend` finché non viene selezionato esplicitamente `gmail`. Il percorso Resend richiede `RESEND_API_KEY` e `ORNIALLEVA_EMAIL_FROM` e usa la chiave di idempotenza dell'approvazione. Il dominio di prova `resend.dev` non consente l'invio a tutti gli utenti. Nessuna credenziale è incorporata nel codice. Non eliminare le credenziali Resend mentre si collauda Gmail.

SMTP non dispone dell'idempotenza API di Resend: una riprova manuale dopo un esito incerto può produrre un duplicato. Non effettuare riprove automatiche alla cieca.

## Verifiche

```sh
node tests/email-notifications.cjs
node tests/activation-email.cjs
node --check scripts/configure-auth-emails.mjs
```

I test verificano i modelli, i collegamenti, le date, i permessi, il destinatario effettivo e gli esiti dei due canali con trasporto simulato. Non inviano email e non modificano utenti. La compilazione Deno e i test del trasporto reale sono verifiche distinte.

## Collaudo reale prima di Clienti

- Verificare SMTP, mittente, conferma email e redirect sul progetto `pystaqeovjgbfmraaxnl`.
- Registrare un nuovo account di prova controllato: prima email italiana, attesa approvazione, verifica indirizzo e accesso ancora bloccato.
- Approvare con prova gratuita: seconda email HTML e testo, inizio/durata/scadenza esatte e nessun link di accesso.
- Modificare un normale dato del profilo: nessuna seconda email automatica.
- Recuperare e cambiare la password del solo account di prova. Controllare ricezione, redirect e accesso con la nuova password.
- Verificare rifiuto per anonimi e non amministratori; controllare gli eventuali errori del provider senza esporre segreti.
- Solo dopo documentare l'esito e portare gli stessi cambiamenti su `mddsmqwfufzebahemxcn`, mantenendo le sue credenziali e i suoi redirect.

Fonti: [modelli Supabase](https://supabase.com/docs/guides/auth/auth-email-templates), [SMTP Google con Supabase](https://supabase.com/kb/troubleshooting/using-google-smtp-with-supabase-custom-smtp-ZZzU4Y), [password per app Google](https://support.google.com/mail/answer/185833?hl=it), [limiti Gmail](https://support.google.com/mail/answer/22839?hl=it), [limiti delle funzioni](https://supabase.com/docs/guides/functions/limits).
