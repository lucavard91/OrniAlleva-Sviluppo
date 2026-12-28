# Blocco 38 · Ricerca FOI e scheda del soggetto

Solo OrniAlleva-Sviluppo. Intervento sul codice originale in [index.html](../../index.html), limitato alla consultazione FOI e all'apertura delle schede di giudizio. Invariati database genetico, valutazione AI, Clienti, versione PWA e service worker. I documenti restano in verifica.

## Comportamento

La ricerca riconosce nomi composti come “Canarino giallo intenso”, le 78 combinazioni documentate per il colore e i sinonimi censiti. Per un profilo si aprono solo i caratteri collegati e la specifica griglia del 2026. Una ricerca di colore senza risultati non suggerisce tutte le razze. Restano separati gli estratti storici e le voci in dubbio.

Per una voce senza testo disponibile l'app segnala il limite e mostra la scala del gruppo quando disponibile. Per le dieci Pyrrhura con lacuna espressa nel volume appare anche la spiegazione. Per il Timbrado la ricerca riporta la ratifica FOI, escludendo descrizioni e punteggi della copia del club. I due modelli preesistenti sono conservati per trascrizione manuale con avvertenza e scelta esplicita. Per Harzer la guida introduttiva senza riscontro sulla scheda rimane separata. Il [registro del canto](2026-12-28-master-block37-italia.md) dettaglia i casi particolari.

All'apertura di una nuova scheda si verifica la compatibilità della scala con il confronto registrato nel database. Le differenze documentate per Bossù Belga e Malinois sono visibili. In caso di ambiguità non si seleziona la prima griglia automaticamente. Se specie e identificatore sono incompatibili, si richiede una scelta. Le registrazioni precedenti mantengono la loro copia originale.

## Collaudo locale del 28 dicembre

Chromium senza accesso alla rete, Playwright 1.62.1, lingua italiana. L'HTML e i 37 script integrati sono quelli dell'app. Risposte alle interrogazioni simulate con una proiezione del catalogo di OrniAlleva-Test-Ospiti. Soggetti sintetici, nessuna scrittura di giudizi o lettura di soggetti personali. Non costituisce una prova con accesso autenticato, su un iPhone reale o con aggiornamento della cache PWA. Il solo ruolo authenticated senza identità non ha accesso al catalogo.

| Prove di abbinamento | Casi | Un solo percorso proposto | Scelta esplicita |
|---|---:|---:|---:|
| Voci del catalogo, per il canarino domestico si indica il gruppo colore | 458 | 384 | 74 |
| Razze attive | 40 | 39 | 1 |
| Associazioni di mutazione attive | 689 | 629 | 60 |
| Varietà espositive | 165 | 165 | 0 |
| Profili di lettura del colore | 78 | 78 | 0 |
| EFI ordinari e bianchi | 142 | 142 | 0 |

- Tutti i 576 modelli raggiunti, 3.406 campi nelle griglie correnti marcate ufficiali. Zero anomalie nella matrice. Per 572 scale si è alterata la distribuzione a totale invariato in memoria. Tutti i casi alterati sono stati respinti.
- Apertura dei 175 riferimenti in esame, inclusi i due avvisi Timbrado, delle 339 voci prive di riferimenti specifici e dei 78 profili di colore. Controlli sulle tabelle e sui testi, compresi i 10 avvisi per le Pyrrhura.
- 15 ricerche a larghezza 390 e 1280 pixel, 30 esiti corretti senza eccedenze laterali. 15 aperture del modulo da soggetti sintetici con verifica delle scelte, dei campi e degli avvisi. Controllo aggiuntivo di un identificatore incompatibile.
- 16 prove preesistenti di protezione del salvataggio superate. Nessuna attestazione di ammissibilità delle combinazioni alle mostre. Le prove di selezione possono condurre a una griglia comune anche in assenza di uno standard specifico.

Per riprodurre i test, eseguire le proiezioni di [export-italia.sql](../../tests/foi/export-italia.sql) su Sviluppo e salvare ogni risultato come array JSON con il nome della tabella nella stessa cartella locale. Dalla radice eseguire `node tests/foi/browser-italia.cjs <cartella>` con Playwright e Chromium installati, impostando eventualmente `CHROMIUM` al percorso del browser, poi `node tests/foi/save-guard-qa.mjs`. Non pubblicare gli export. I conteggi sono quelli della data del test. [Codice del collaudo](../../tests/foi/browser-italia.cjs).
