# Blocco 42 · Prove di ricerca per nome completo

[Risultati delle 972 combinazioni](2026-12-28-block42-ricerche.csv) sul catalogo di Sviluppo dopo il [blocco 41](2026-12-28-master-block41-italia.md). Ogni caso ha una colonna per il nome comune memorizzato e una per il nome scientifico. Per 320 casi il testo delle due ricerche è identico ed è stato eseguito una sola volta. Le 1.624 ricerche eseguite hanno restituito la specie, i riferimenti e il tipo di risultato della selezione per campi. Nessun risultato incoerente. L'identità dei risultati non certifica la validità dello standard.

| Prova | Casi | Griglia proposta | Scelta necessaria |
|---|---:|---:|---:|
| Razze | 40 | 39 | 1 |
| Associazioni di mutazione | 689 | 629 | 60 |
| Varietà espositive | 165 | 165 | 0 |
| Profili di colore | 78 | 78 | 0 |
| Totale | 972 | 911 | 61 |

I profili di colore e i nomi delle varietà possono sovrapporsi. I conteggi misurano casi di collaudo. Le mutazioni sono state solo lette. La selezione della griglia può identificare un modulo comune a più forme.

| Risultato descrittivo | Mutazioni | Varietà |
|---|---:|---:|
| Varietà corrispondente | 8 | 42 |
| Profilo colore | 2 | 18 |
| Testo correlato | 95 | 41 |
| Riferimento generale | 522 | 56 |
| Nessun testo corrispondente | 62 | 8 |

Per le 42 corrispondenze esatte fra varietà e documento è stata verificata anche la chiave della varietà. Prima delle integrazioni del blocco 41 erano 16. Le otto varietà senza testo corrispondente sono tutte dell'Organetto. Gli elenchi storici delle categorie non descrivono il fenotipo delle otto forme. L'eventuale nota storica separata dalla descrizione non cambia questo conteggio.

Eseguire il [test Chromium](../../tests/foi/browser-italia.cjs) con le [istruzioni del blocco 38](2026-12-28-master-block38-italia.md). La variabile facoltativa FOI_REPORT indica il percorso di scrittura del CSV del catalogo, esclusi i dati degli utenti. Il controllo dei nomi usa la funzione di ricerca della pagina. Le prove con clic, rendering e schede di soggetti sintetici restano separate. Nessun test con account reale o salvataggio in produzione.

Rieseguite le 11 interrogazioni di controllo dei blocchi 31–41. Nessuna differenza inattesa rispetto ai risultati registrati. [Inventario di specie, sottospecie e razze](2026-12-28-master-block40-italia.md).
