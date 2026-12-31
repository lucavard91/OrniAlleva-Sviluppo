# Standard FOI Italia · Blocchi 75–83

OrniAlleva Sviluppo 34.18.120 · 31 dicembre 2026

Le 458 specie del catalogo comprendono 120 specie con almeno un riferimento descrittivo, anche parziale o storico, e 338 per cui è disponibile la griglia di gruppo. Le nove verifiche programmate sono concluse. La documentazione individuale resta incompleta.

## Blocchi 75–81 · Ricerca per specie

In Standard FOI cerca ad esempio «Merlo». I pulsanti portano direttamente alla griglia desiderata. In Scheda FOI il riepilogo del gruppo riporta anche lo stato della descrizione. Una citazione, una misura e una categoria di gara da sole non bastano per ricostruire un soggetto ideale.

| Blocco | Specie | Griglie | Esito della ricerca nei documenti |
| --- | ---: | ---: | --- |
| 75 | 50 | 91 | 45 aperte e 5 citazioni indirette |
| 76 | 50 | 50 | 50 aperte |
| 77 | 50 | 50 | 45 aperte e 5 omissioni nell’edizione |
| 78 | 50 | 50 | 45 aperte, 3 omissioni e 2 differenze di rango |
| 79 | 50 | 50 | 49 aperte e una differenza di rango |
| 80 | 50 | 50 | 48 aperte e 2 omissioni |
| 81 | 38 | 38 | 34 aperte, 2 omissioni, una grafia da verificare e un rinvio alla sola forma echo |

[Registro delle 338 specie](2026-12-31-block75-81-specie.csv) in ordine di verifica, con identificativi e chiavi di ricerca. Per 41 specie EFI sono previste due griglie ciascuna, per 297 psittaciformi una ciascuna. Nessuna nuova descrizione individuale convalidata in questi blocchi.

Il confronto ha usato 1.680 chiavi distinte, con varianti italiane e scientifiche, nei testi di [83 pubblicazioni FOI](2026-12-31-block75-81-fonti.csv) e nei [138 PDF censiti](2026-12-31-block75-81-fascicoli.csv). Le occorrenze lessicali comprendono omonimi, menzioni di altre forme e rinvii amministrativi. Gli ID web rimandano al registro delle pubblicazioni. Le impronte web riguardano gli estratti numerati esaminati, quelle PDF i file originali.

Gli indici [EFI](https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini) e [OP](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026) hanno consentito di confrontare 115 fascicoli EFI di 318 pagine e 23 OP di 343 pagine. Le impronte di 137 documenti coincidono con i precedenti inventari. Si aggiunge una tavola del Padda. Ricerca testuale con due estrattori e controllo visivo delle otto pagine con poco testo. Possono sfuggire grafie diverse e contenuti grafici. L’esito riguarda le edizioni consultate.

## Blocco 82 · Quale scheda trascrivere

Nuovo confronto con i [moduli pubblicati dalla FOI](https://www.foi.it/schede-di-giudizio) e con i [verbali tecnici](2026-12-28-master-block44-italia.md). Su 576 griglie, 572 hanno un riscontro dei massimi. Restano quattro casi.

- **Bossù Belga**. Il PDF di agosto 2023 unisce piumaggio e coda a 10 punti. Il [verbale del 19 marzo 2024](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-e-ccttnn-del-19-marzo-2024-1083.html) associa coda e zampe a 5. Entrambe le scale totalizzano 100. Prima di creare la scheda occorre scegliere la voce che contiene la coda.
- **Malinois Waterslager**. Il modulo comprende Schokkel (3–9) e Woutes (3–6). I criteri 2023 a pagina 12 li descrivono come scomparsi dal repertorio. Si sceglie se il giudice ha attribuito punti a una voce, a entrambe o a nessuna.
- **Timbrado Classico e Floreado**. La [ratifica dello standard](https://www.foi.it/news-documenti-pubblicazioni/verbali/consiglio-direttivo-federale/verbale-cdf-3-e-4-febbraio-2023.html) non fornisce i 32 massimi. Fra le 45 schede reperite mancano i due originali. La copia del club è identificata nella trascrizione e resta separata dalle scale FOI confermate.

## Blocco 83 · Verifiche

- [37 controlli SQL in lettura](2026-12-31-block83-controlli.json) su Sviluppo, stessi risultati del blocco 74. [Riscontro del registro](../../tests/foi/riscontri-83.py) sull’esportazione del catalogo.
- [Test Chromium](../../tests/foi/browser-italia.cjs) su catalogo anonimo. Ricerca dei 338 nomi scientifici e apertura di 379 griglie. Altre 188 prove a ciascuna larghezza di 390 e 1.280 pixel. Confronto delle matrici di 972 ricerche e 576 griglie con la versione 34.18.119.
- Schede simulate su 458 specie, 40 razze, 910 collegamenti e 3.406 campi. Controlli sulle scelte mancanti e sulle copie riaperte. Sedici prove di protezione del salvataggio.
- Aggiornamento PWA locale dalla 34.18.119, rinvio, annullamento e riapertura offline. Nessun collaudo su iPhone fisico con account reale. Nessuna modifica a Clienti, alla genetica o ai giudizi registrati.
