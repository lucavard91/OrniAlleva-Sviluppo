# Reset allevamento — Sviluppo 34.18.40

La funzione originale e la schermata Impostazioni sono state sostituite direttamente. Nessun CSS o override aggiuntivo.

- **Solo stagioni:** elimina tutte le stagioni, coppie, covate e relativi eventi/promemoria; conserva tutti i soggetti, compresi i pulli registrati, foto, genealogie, gabbie e dati non riproduttivi. Scollega dalle gabbie le coppie eliminate.
- **Completo:** elimina tutti i dati dell’allevamento selezionato, inclusi contabilità, contatti e checklist. Conserva allevamento, account, profilo, abbonamento e altri allevamenti. La pulizia dei file fotografici avviene dopo il commit; eventuali errori sono segnalati senza nascondere il risultato del reset dati.
- Conferma descrittiva e parola distinta: RESET STAGIONI oppure RESET. Blocco delle richieste duplicate e cambio di account/allevamento durante la conferma.
- RPC con SECURITY INVOKER, ricerca schema vuota, ownership obbligatoria e RLS mantenute. EXECUTE negato ad anon. Nessun ampliamento dei privilegi sulle tabelle. Stati genetici dei soggetti eliminati tramite FK CASCADE esistenti.
- Prova locale Ospite aggiornata nella sua implementazione originale.

## Verifica

`tests/reset-allevamento.sql`: PASS con ruolo authenticated, dati sintetici e rollback finale. Soggetti e pulli confrontati integralmente, foto e genealogie conservate, reset completo, isolamento dell’altro allevamento, modalità errata, accesso di un altro utente bloccato. Errore simulato dopo le prime cancellazioni: nessuna cancellazione parziale. Nessun allevamento reale resettato; zero fixture residue.

`tests/reset-allevamento.cjs`: PASS su annullamento, parola errata, cambio allevamento, errore RPC, doppia richiesta, conservazione dati locali, 1001 fotografie, reset Ospite e rollback in caso di memoria piena. Tutti i 37 script inline compilano. Regressione catalogo genetico e Ospite PASS. Database e catalogo: 519 associazioni abilitate identiche.

Verifica browser dell’8 dicembre: accesso Ospite, schermata delle due modalità, conferma del reset stagioni e annullamento senza cancellazioni riusciti. Nessun test manuale iPhone dichiarato.

Controllo sicurezza: la nuova funzione non introduce segnalazioni; avvisi già presenti su altre funzioni, accesso ospite e protezione password non modificati da questo intervento.

GitHub e Supabase Clienti non modificati. La genetica resta a 519 abilitate, 166 residue su 685 attive. Ricevuta della pubblicazione separata.
