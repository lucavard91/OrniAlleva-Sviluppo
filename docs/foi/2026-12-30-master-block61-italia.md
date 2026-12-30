# Blocco 61 · Aggiornamento manuale della PWA di Sviluppo

30 dicembre 2026. Versione 34.18.112. Il codice della ricerca e i dati verificati sono descritti nei registri dei blocchi [58](2026-12-29-master-block58-italia.md), [59](2026-12-29-master-block59-italia.md) e [60](2026-12-29-master-block60-italia.md). La versione compare nei metadati della pagina, nel codice e nelle note di aggiornamento. Il canale è development. Service worker, manifest, icone, impostazioni di accesso e dati degli allevatori sono invariati.

## Prova dell’aggiornamento

Il [test](../../tests/foi/pwa-italia.cjs) serve su indirizzo locale la pagina della versione precedente e, in un secondo momento, la nuova pagina. Chromium carica il service worker del progetto, il manifest e le risorse originali. La sessione e la riga della release sono simulate. Il test esclude l’avvio della connessione a Supabase e limita le richieste alla macchina locale.

| Passaggio | Risultato osservato |
|---|---|
| Prima apertura e successiva ricarica | Tutte le 15 risorse previste sono in cache. Il ricaricamento ordinario continua a mostrare la 34.18.111. |
| Più tardi | L’avviso rimane chiuso al controllo seguente. L’aggiornamento resta disponibile nelle impostazioni. |
| Finestra di modifica aperta o conferma annullata | Nessuna richiesta di installazione al server. |
| Aggiorna ora con conferma | Una richiesta per la 34.18.112, messaggio di riuscita, versione aggiornata nelle impostazioni e pulizia dei parametri di aggiornamento. |
| Versione richiesta superiore a quella servita | Errore controllato 503. Il collegamento di ritorno e la riapertura senza rete caricano ancora la 34.18.112. |

La prova offline riguarda la pagina dell’app. L’accesso e le letture del catalogo su una PWA installata con un account reale richiedono un collaudo separato.

## Riproduzione

Dalla radice del progetto con Playwright e Chromium. La cartella data contiene solo l’[esportazione del catalogo](../../tests/foi/export-italia.sql).

```sh
git show 9371460a84c16c5bafe3f589a138e995eddfe347:index.html > prima-del-61.html
node tests/foi/pwa-italia.cjs prima-del-61.html
FOI_REPORT=risultati.csv node tests/foi/browser-italia.cjs data
cmp risultati.csv docs/foi/2026-12-29-block60-ricerche.csv
```

Sulla 34.18.112 superate 105 prove a 390 px, 105 a 1280 px e 910 collegamenti tramite identificativo. Stessa matrice di 972 combinazioni e 1.624 ricerche. Il confronto con il CSV del blocco 60 è identico. Restano aperte le quattro verifiche sui moduli federali.
