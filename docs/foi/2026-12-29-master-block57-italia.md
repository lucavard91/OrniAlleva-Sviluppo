# Blocco 57 · Riferimenti per 108 criteri EFI

Sviluppo, 29 dicembre 2026. Le ricerche del Diamante Mandarino Charcoal, del Fanello, del Canarino selvatico e della Tortora dal collare africana ora mostrano il fascicolo pertinente accanto a ciascun criterio. La [matrice](2026-12-29-block57-fonti.csv) riporta identificativi, file, edizione interna, impronta SHA-256, pagine e termini di riscontro per 108 criteri già presenti in 19 versioni. Le pagine sono quelle fisiche del PDF.

## Ratifica e pubblicazione

Per le 16 voci dell’[avviso dell’8 aprile 2026](https://www.foi.it/news-documenti-pubblicazioni/news/nuovi-standard-efi.html) sono stati confrontati il [parere dell’Ordine dei Giudici sulle delibere CTN EFI](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-del-11-novembre-2025.html), la [ratifica CDF dell’11 novembre 2025, punto 28/2025](https://www.foi.it/news-documenti-pubblicazioni/verbali/consiglio-direttivo-federale/verbale-cdf-11-novembre-2025.html) e il [riepilogo del 7 febbraio 2026](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-del-7-febbraio-2026.html). La numerazione dell’avviso coincide con quella del riepilogo. Verificati anche i richiami nominali nei 42 testi HTML del [registro dei verbali](2026-12-28-block44-verbali.csv), senza estendere la verifica agli allegati non disponibili o alle sedute assenti dal registro.

| Voci dell’avviso | Delibera CTN EFI | Oggetto |
|---|---|---|
| 1 e 2 | 16 e 17/2025 | Charcoal Bruno Dorso Chiaro e Bruno Mascherato |
| 3–6 | 18–21/2025 | Charcoal Grigio Diluito, Dorso Chiaro, Mascherato e Guancia Nera |
| 7 | 22/2025 | Serinus canaria, Canarino selvatico |
| 8 | 23/2025 | Fanello |
| 9–16 | 24/2025 | Tortora africana Onice, Feo, Albino, Agata, Diluito, Ino, Testa Bianca – Eumelanica e Picchiettato |

La ratifica riguarda gli standard federali. Il confronto non certifica ogni frase della sintesi in app, la corrispondenza di ogni combinazione genetica o l’ammissione a una categoria di gara. La classificazione delle fonti resta prudenziale. Il Charcoal Bruno e il Charcoal Grigio di base sono trattati separatamente dalle sei combinazioni più recenti. Il [verbale del 13 aprile 2024](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-del-13-aprile-2024.html) li tratta alla delibera 5/2024, con la modifica generale della forma alla 4/2024.

## Riscontri sui testi dei 12 fascicoli

- **56 riferimenti comuni**. Per le otto versioni Charcoal, forma e portamento rimandano a pagina 2 della modifica elaborata nel 2024. Per le otto tortore mutate, cinque voci per versione rimandano ai caratteri generali del fascicolo 2021. I rinvii restano distinti da colore e disegno della mutazione.
- **32 riferimenti di varietà**. Sono 24 voci di colore, dimorfismo e parti cornee nei fascicoli Charcoal e otto capitoli del fascicolo sulle tortore mutate. Per la Tortora Albino il testo a pagina 10 ammette una taglia leggermente inferiore. L’app lo segnala accanto alla misura generale, senza definire una nuova soglia numerica.
- **20 riferimenti di specie**. Sei voci per la Tortora classica, sette per il Fanello e sette per il Canarino selvatico. Evidenziate le indicazioni di non giudizio in caso di difetto irreversibile nel Fanello, pagina 7, e nella Tortora classica, pagina 8. Per Serinus canaria il riferimento a pagina 6 è circoscritto ai fenotipi mutati del selvatico e agli ibridi con questo parentale. Non si applica al canarino domestico.

## Scrittura e collaudo

[Script applicato](block57-fonti.sql) su OrniAlleva-Test-Ospiti e [controllo di rilettura](../../tests/foi/block57-fonti.sql). Aggiunta la chiave foi_italia_page57 a 108 criteri. I testi, gli stati e i punteggi precedenti sono preservati. Riletti e confrontati tutti i 108 oggetti. [Esiti dei 26 test SQL](2026-12-29-block57-controlli.json). Come nei blocchi precedenti, nel controllo 41 il valore falso sulla disponibilità prima dell’inserimento è atteso per le voci già presenti.

Il [test sui PDF](../../tests/foi/fonti-efi.py) verifica identificativi, origine nella stessa specie, impronte, intervalli di pagina e presenza dei termini indicati, compresi i passaggi su taglia e non giudizio. Il [test dell’interfaccia](../../tests/foi/browser-italia.cjs) verifica collegamenti e avvisi, l’assenza di riferimenti incoerenti e i percorsi dal soggetto simulato. Le 90 ricerche a 390 pixel e le 90 a 1280 pixel sono prove di rendering e interazione con Chromium. Non equivalgono al collaudo della PWA installata con un account autenticato.

## Stato complessivo da cui riprendere

- [Blocco 43](2026-12-28-master-block43-italia.md) ricontrollato su 47 modelli e 24 taxa. [Blocco 54](2026-12-29-master-block54-italia.md) su 140 griglie EFI, con l’Organetto trattato separatamente.
- [Blocco 55](2026-12-29-master-block55-italia.md) con 244 profili parziali OP e nove confronti sospesi. Confermare le edizioni descrittive anche quando esiste una classe di concorso.
- [Blocco 56](2026-12-29-master-block56-italia.md) con 576 griglie e 3.406 campi collaudati. Restano quattro confronti documentali aperti sulle scale. Per 119 specie esiste almeno un riferimento descrittivo nel catalogo, per altre 339 è disponibile la sola griglia. Serve ancora stabilire quali delle 339 richiedano un fascicolo individuale.
- Il lavoro riguarda esclusivamente Sviluppo. Nessun rilascio a Clienti e nessun intervento su genetica o valutazione automatica.
