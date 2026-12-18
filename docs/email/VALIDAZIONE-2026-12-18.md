# Verifica email OrniAlleva — 18 dicembre 2026

Stato: preparazione tecnica completata su Sviluppo; configurazione e consegna reale ancora da collaudare. Nessun acquisto o abbonamento a pagamento. Clienti non modificato.

| Controllo | Esito |
| --- | --- |
| Identità progetto Sviluppo `pystaqeovjgbfmraaxnl` e Clienti `mddsmqwfufzebahemxcn` | Confermati tramite i due collegamenti Supabase |
| Accesso GitHub ai due repository | Confermato |
| Conferma email attiva su Sviluppo | Confermata da Auth settings (`mailer_autoconfirm=false`) |
| 13 modelli italiani con grafica verde | Generati e verificati nel repository; applicazione ad Auth ancora da eseguire |
| Recupero password | Segnaposto `{{ .ConfirmationURL }}` preservato; nessuna modifica alla logica o ai redirect |
| Email di approvazione | HTML e testo; inizio, durata e scadenza della prova; nessun collegamento di accesso |
| Test locali contenuti, calendario, autorizzazione, destinatario ed errori | Superati |
| Compilazione TypeScript Deno 2.9.9 | Superata con dipendenze installate da versioni fissate |
| Composizione MIME reale Nodemailer | Superata: parti testo e HTML UTF-8; nessun invio di rete |
| Funzione Sviluppo `ob-send-activation-email` | Versione 7 pubblicata, ACTIVE, verifica JWT mantenuta |
| Avvio remoto / preflight | OPTIONS 204 |
| Rifiuto richiesta senza autenticazione | POST 401 |
| Creazione Gmail dedicata e password per app | Da completare con il titolare; indirizzo proposto non ancora verificato disponibile |
| Configurazione SMTP Gmail e secrets | Non effettuata; provider Resend preesistente conservato |
| Ricezione prima email, approvazione e seconda email | Non collaudate in una casella reale |
| Recupero password completo su account di prova | Da ripetere dopo la configurazione Gmail |
| Passaggio a Clienti | Bloccato fino al collaudo reale positivo in Sviluppo |

I test del provider sono simulazioni, non ricevute di consegna. Il preflight dimostra l'avvio della funzione; il rifiuto 401 dimostra che non viene accettata una richiesta anonima. Non sono stati creati, eliminati o modificati account degli allevatori.

La modifica al testo dopo la registrazione è stata unita al commit `d8c5fa76ab3368f140dbd854118a1e8f207e67e1` di Sviluppo, preservando la versione V34.18.89 e le modifiche genetiche già presenti.
