# Blocco 58 · Psittaciformi con la sola griglia di gruppo

Sviluppo, 29 dicembre 2026. [Registro di 297 voci](2026-12-29-block58-psittaciformi.csv) · [23 fascicoli e impronte](2026-12-29-block58-fascicoli.csv) · [26 righe di concorso](2026-12-29-block58-prospetti.csv) · [27 controlli SQL](2026-12-29-block58-controlli.json).

## Quando è disponibile un testo individuale

La [FOI](https://www.foi.it/ondulati-ed-altri-psittaciformi) distingue le specie trattate in gruppo e quelle senza standard. Il controllo dei 297 taxa OP ancora privi di testo in app ha coperto 343 pagine di 23 fascicoli descrittivi FOI conservati per il progetto. Le due bozze sono escluse. Il numero dell'anno nel nome del PDF non determina la data di redazione né la vigenza. Per i fascicoli esaminati resta da verificare l'eventuale sostituzione con un'altra edizione sull'[indice OP 2026](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026).

| Riscontro | Taxa | Interpretazione |
|---|---:|---|
| Omissione esplicita nell'edizione | 12 | Dieci Pyrrhura del blocco 35 ricontrollati più Bolborhynchus orbygnesius, p. 7 del 01/05/2024, e Psittacula intermedia, p. 13 del 01/09/2019. Per intermedia la nota usa il rango di sottospecie. |
| Rango diverso | 3 | Forpus spengeli, p. 8 del 01/09/2014, riguarda xanthopterygius spengeli. Per Cyanoramphus cookii e saissetti, pp. 1 e 3 del 01/07/2015, i caratteri delle forme storiche restano separati e chiusi all'apertura. |
| Grafia discordante | 1 | Pyrrhura snethlageae a p. 3, snethlegeae con lucida a p. 18. La nota di omissione resta sospesa. |
| Solo echo | 1 | Psittacula eques. Rimane il limite del [blocco 43](2026-12-28-master-block43-italia.md) e la riserva sulla taglia. |
| Ricerca aperta | 280 | Nessun testo individuale identificato in questo corpus. Possibili altre grafie o edizioni. |

Sono stati cercati 330 binomi, inclusi quelli estesi della nomenclatura CTN, e gli epiteti separati. Le coppie file/pagina nel registro identificano corrispondenze lessicali. Un epiteto isolato può essere comune a più generi. La ricerca testuale sui [42 verbali CDF e OdG](2026-12-28-block44-verbali.csv) non ha trovato i 297 binomi dell'app nei testi HTML disponibili. Il [resoconto del 19 marzo 2024](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-e-ccttnn-del-19-marzo-2024-1083.html) cita i lavori su Forpus, la bozza Bolborhynchus e le fotografie di krameri. Restano fuori dalla ricerca gli allegati e le sedute assenti dal registro.

## Come leggere i codici

I [prospetti FOI 2026](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html) forniscono 350 rinvii a righe di gruppo per 138 voci. Per 72 il genere è esplicito, compresa la grafia Bolborhyncus. Per 66 il nome italiano riportato nell'elenco CTN contiene il gruppo. Le colonne di gara con intestazione 2025 dell'elenco anelli sono escluse. Per esempio J-411 e J-412 nei campionati 2026 riguardano i lori e gruppi affini. Le 159 voci rimanenti non ricevono un codice, incluse quelle che richiederebbero di dedurre l'appartenenza ai grandi pappagalli dalla taglia o dalla gabbia.

C indica i campionati, O le mostre ornitologiche e B il tipo B. I rinvii sono consultabili nella ricerca della specie, senza razza o mutazione inserita. L'iscrizione e la descrizione individuale richiedono verifiche separate. Nessun punto o criterio è stato ricostruito.

## Verifica

La [scrittura](block58-ambito-op.sql) aggiunge una sola chiave ai metadati di 297 modelli su OrniAlleva-Test-Ospiti, subordinata ad ambito, impronte, campi e massimi stampati. Tutti i contenuti sono stati riletti e confrontati. Il controllo del blocco 53 esclude solo la nuova chiave aggiuntiva nel calcolo dell'impronta precedente. Il [test 58](../../tests/foi/block58-ambito-op.sql) controlla separatamente sia l'impronta del blocco 57 sia quella delle nuove evidenze.

Dalla radice, con l'esportazione anonima e gli originali FOI, eseguire i controlli seguenti.

```sh
python3 tests/foi/ambito-op.py archive work50/originals data
python3 tests/foi/categorie-2026.py work50/originals data
node tests/foi/save-guard-qa.mjs
node tests/foi/browser-italia.cjs data
```

Superati i 16 controlli di salvataggio e le prove Chromium a 390 e 1280 pixel. Confrontati 2.571 rinvii alle tabelle di gara, 1.082 distinti per prospetto e pagina. Resta aperta la stampa E319/E330 per Rasmi Persian. I 576 modelli con 3.406 campi e le 972 righe della matrice di ricerca sono invariati. Prove con soggetti simulati. Il totale resta 119 voci con almeno un riferimento e 339 con sola griglia, di cui 42 EFI. Nessun intervento su Clienti, genetica o valutazione automatica.
