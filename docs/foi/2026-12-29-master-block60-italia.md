# Blocco 60 · Diamante modesto e ricerca di standard individuali EFI

Sviluppo, 29 dicembre 2026. **120 voci su 458** hanno almeno un riferimento italiano in consultazione, compresi quelli storici e le sole ratifiche. **338** hanno la griglia del gruppo senza un testo individuale nell’app. Sono 297 psittaciformi e 41 voci EFI. I 202 riferimenti candidati restano da convalidare per edizione e ambito.

## Il fascicolo individuato

La FOI elenca il [Diamante modesto](https://www.foi.it/estrildidi-ed-affini.html) e indicizza il fascicolo del [Diamante zebrato](https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini). La pagina 1 del PDF riporta espressamente entrambe le denominazioni e il binomio Aidemosyne modesta. A pagina 2 il documento è datato 2008 dalla CTN IEI. Il riferimento rimane storico. Le intestazioni di concorso del 2026 con nomenclature differenti sono segnalate nelle categorie del blocco 54.

| Ricerca | Contenuto disponibile |
|---|---|
| Diamante modesto, Diamante zebrato o Aidemosyne modesta | Otto criteri sintetici del tipo ancestrale con pagina per ciascun carattere. Per i difetti il riferimento è sempre a pagina 2. |
| Diamante modesto Agata | Tre caratteristiche specifiche, quattro comuni e accesso alle due griglie generali. Nessun trasferimento automatico del colore ancestrale. |
| Diamante modesto Bruno | Avviso sull’assenza di una descrizione specifica nel fascicolo. La menzione di un colore del piumaggio non prova la descrizione della mutazione. |

## Riscontri sulle [42 voci EFI](2026-12-29-block60-specie.csv)

[114 fascicoli con impronte e pagine](2026-12-29-block60-fascicoli.csv), per 317 pagine. La ricerca nelle copie del progetto usa nome comune, binomio e alias presenti nel catalogo, con le integrazioni registrate nel CSV. Esaminate anche le sei pagine con meno di dieci parole estraibili. Cinque sono tavole di disegni di altre specie e una è bianca. I termini trovati sono stati controllati nel contesto.

- Un fascicolo individuale per il Diamante modesto, alle pagine 1 e 2 del documento 94.
- Cinque citazioni indirette. Amadina fasciata (1/2), Verzellino (2/2), Becco di piombo (109/1), Tortora zebrata (110/2), Tordo bottaccio (113/4). I numeri indicano documento e pagina. Le descrizioni delle altre specie restano escluse.
- Altre 36 voci senza corrispondenze con i nomi cercati. La verifica resta aperta a grafie diverse, nuove edizioni e altri documenti federali.

Le 82 griglie relative alle 41 voci aperte mostrano la nota documentale una volta per specie. L’inventario non attesta che manchi uno standard FOI. Restano aperti anche i quattro confronti sui moduli di [Bossù Belga, Malinois e Timbrado Classico e Floreado](2026-12-28-master-block44-italia.md). Nessuna convalida attraverso documenti di club o federazioni estere.

## Verifica su Sviluppo

La [scrittura](block60-efi.sql) verifica in anticipo gli identificativi, l’assenza di sovrapposizioni e le impronte delle griglie, con annullamento integrale in caso di conteggi diversi da quelli attesi. La [rilettura](../../tests/foi/block60-efi.sql) confronta tutti i contenuti. La versione descrittiva è parziale e distinta dal modello di gruppo. Le otto righe non hanno punteggi e sono escluse dalla valutazione automatica.

[29 verifiche SQL](2026-12-29-block60-controlli.json). L’inventario 40 riflette l’unico documento nuovo. Il controllo 43 verifica le 47 note originali, isolando la sola versione aggiunta e verificata nel test 60. I controlli 49 e 54 confrontano le impronte precedenti al netto della nuova chiave, verificata a parte. Invariate tutte le 576 griglie e i 3.406 campi. Confronto delle scale superato da 572 griglie.

[972 combinazioni e 1.624 ricerche](2026-12-29-block60-ricerche.csv). Per ciascuna combinazione l’apertura e la griglia restano identiche alla [matrice del blocco 42](2026-12-28-block42-ricerche.csv). In Chromium superate 105 prove a 390 px e altrettante a 1280 px, 16 aperture simulate, 910 abbinamenti tramite identificativi e 16 prove di salvataggio simulato. Nessun accesso alle schede reali degli allevatori. Ripetizione con le copie dei PDF e i dati riletti su OrniAlleva-Test-Ospiti.

```sh
python3 tests/foi/ricerca-efi.py cartella_soli_pdf_efi data
python3 tests/foi/fonti-efi.py archive data
python3 tests/foi/ambito-op.py archive workpdf data
node tests/foi/save-guard-qa.mjs
FOI_REPORT=risultati.csv node tests/foi/browser-italia.cjs data
```

La prova su dispositivo installato con account autenticato rimane distinta. Nessun intervento su Clienti, genetica o valutazione AI.
