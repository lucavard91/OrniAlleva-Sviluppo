# Email registrazione e attivazione
Stato: preparazione, non pubblicato. Test SQL eseguito in Sviluppo con rollback.
## Prima email
Oggetto: OrniAlleva – Richiesta di registrazione ricevuta

Gentile [Nome],

abbiamo ricevuto la tua richiesta di registrazione a OrniAlleva.
Il tuo account è attualmente in attesa di approvazione da parte dell'amministratore.
Riceverai una seconda email non appena il tuo account sarà attivo.
Grazie per aver scelto OrniAlleva.

OrniAlleva – Smart Aviculture Management

## Seconda email
Oggetto: OrniAlleva – Account attivato con successo

Gentile [Nome],

la tua richiesta di registrazione è stata approvata.
Il tuo account OrniAlleva è ufficialmente attivo. Da questo momento puoi accedere all'applicazione utilizzando le credenziali scelte durante la registrazione.
Benvenuto in OrniAlleva e buon allevamento!

OrniAlleva – Smart Aviculture Management

## Vincoli di rilascio
Nessun pulsante o link nei due messaggi informativi. La coda registra i due eventi, non invia email. Serve un servizio transazionale configurato lato server, con retry/idempotenza e indirizzo mittente verificato. Non inviare l'email di attivazione finché l'account non può effettivamente accedere. Non disattivare automaticamente la verifica della proprietà dell'indirizzo email: definire prima una soluzione senza link (ad esempio codice in app nella prima email, se accettato dall'utente). Conservare il blocco amministrativo dell'accesso e i flussi di recupero password. Non pubblicare su Clienti prima del collaudo end-to-end. Non memorizzare credenziali nel repository.
