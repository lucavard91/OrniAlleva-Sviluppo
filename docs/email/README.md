# Email di registrazione e attivazione

- In Supabase Auth → Emails → Confirm signup, impostare oggetto: OrniAlleva – Richiesta di registrazione ricevuta e il contenuto di confirm-signup.html. Il collegamento verifica esclusivamente la proprietà della casella; non concede l'approvazione dell'account.
- Configurare il servizio SMTP autorizzato per Auth (se necessario) e verificare che la conferma email resti abilitata. Non modificare password reset o altri template.
- Impostare in Edge Function Secrets RESEND_API_KEY e ORNIALLEVA_EMAIL_FROM con mittente verificato. Non salvare credenziali nel repository.
- La seconda email viene richiesta dopo il primo salvataggio di approvazione effettivo nel pannello admin, e non genera un token o link. Il servizio rifiuta l'invio in assenza di configurazione. Una richiesta manuale di riprova è disponibile; il provider deduplica la stessa approvazione entro la sua finestra di idempotenza.
- Verificare prima su Sviluppo con una casella di prova controllata: registrazione, conferma indirizzo, approvazione con prova, seconda email (nessun link di accesso), assenza di secondo invio per semplici modifiche del profilo. Solo poi validare su Clienti.
