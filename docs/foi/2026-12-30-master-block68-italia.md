# Blocco 68 · Ricerca per sinonimo e consultazione dei codici FOI 2026

OrniAlleva Sviluppo · 30 dicembre 2026 · Versione 34.18.116

[15 riferimenti e relative fonti](2026-12-30-block68-riscontri.csv) · [27 specie da verificare](2026-12-30-block68-da-verificare.csv) · [34 controlli SQL](2026-12-30-block68-controlli.json) · [Blocco 67](2026-12-30-master-block67-italia.md)

## Come consultare le categorie

In **Standard** cercare la specie senza selezionare una varietà. In **Soggetti → Scheda FOI** aprire le informazioni sulla griglia di gruppo. Per tutti i 297 psittaciformi con la sola griglia di gruppo è disponibile **Cerca un codice FOI 2026**. Scegliere il tipo di mostra e poi la voce riportata sul programma. Cambiando prospetto si azzera la scelta. La consultazione lascia invariati punteggi, griglia e storico.

| Prospetto per Altri psittaciformi | Pagine del PDF | Coppie stamm e singolo |
|---|---|---:|
| Campionati regionali e italiano | 24–25 | 100 |
| Mostre ornitologiche di tipo A | 12 | 20 |
| Mostre di tipo B | 2–3 | 38 |
| **Totale** | | **158** |

Le 158 coppie sono le righe consultabili nella sezione dei [prospetti FOI 2026](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html). Nel conteggio per specie entrano solo le associazioni documentate. Il simbolo # rinvia allo standard della specie per le mutazioni e le loro combinazioni riconosciute. L’ammissione va verificata sul programma della mostra.

## Cosa è cambiato per le 37 specie rimaste

Ho cercato i 37 binomi dei soggetti privi di rinvio nei tre elenchi del [selettore CTN OP](https://www.ctnop.it/categorie/). Per 23 specie manca una voce riconducibile con sufficiente certezza alla stessa specie. Per quattro rimane da confermare la grafia o il rango di *Amazona auropalliata*, *Psittacus erithacus*, *Psittacus timneh* e *Touit stictopterus*. Per tutte e 27 si può sfogliare il prospetto senza attribuire un codice.

Per le nove specie nella tabella, il registro ITIS serve esclusivamente a riconoscere le due denominazioni scientifiche. Ogni riga del [registro](2026-12-30-block68-riscontri.csv) riporta il nome nell’app, la ricerca CTN, la fonte per il nome, la pagina dell’elenco e la coppia nel prospetto italiano. Le lettere delle schede coincidono con le colonne della griglia in app. Le colonne dei concorsi 2025 nell’elenco delle gabbie restano escluse.

| Specie in app | Singolo ai Campionati | Stamm | Scheda |
|---|---|---|---|
| *Ara chloroptera* | J-416 | J-415 | G |
| *Aratinga auricapillus* | J-366 | J-365 | G |
| *Cacatua goffiniana*, *Eolophus roseicapilla* | J-416 | J-415 | H |
| *Lorius albidinucha*, *Lorius domicella* | J-412 | J-411 | G |
| *Touit batavicus*, *T. dilectissimus*, *T. purpuratus* | J-414 | J-413 | G |

Per *Ara chloroptera* sono consultabili anche J-71/J-72 per il tipo A e J-123/J-124 per il B. Per *Aratinga auricapillus* il tipo A riporta J-69/J-70. Per il tipo B ho verificato entrambe le alternative proposte dal selettore, J-103/J-104 per Aratinga e Brotogeris e J-125/J-126 per il gruppo generico. Quest’ultimo è denominato Altri psittacidi nel PDF. Le due possibilità restano distinte.

Si possono cercare anche **Conuro a testa dorata** e **Conuro a fronte dorata**. A pagina 4 dell’[elenco CTN in vigore dal 15 luglio 2026](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026) figurano rispettivamente *Aratinga auricapilla auricapilla* e *Aratinga auricapilla aurifrons*. Per ciascuna forma si leggono taglia 30, gabbia 2 e tre anni di esposizione. La consultazione copre così 764 righe delle 776 censite, relative a 381 specie su 383. Le altre 12 righe restano separate.

### Conuro di Patagonia

Un decimo riscontro è disponibile solo come confronto storico per *Cyanoliseus patagonus patagonus*. [Orfila, 1937, p. 369](https://elhornero.avesargentinas.org.ar/home/issue/download/6-3/24#page=6) elenca la denominazione *Cyanoliseus patagonicus*. Una [tabella italiana precedente, p. 6](https://www.ornitologicagrigentina.com/Anellini_ond_psit.pdf#page=6) usa *patagonicus patagonicus*. L’elenco CTN attuale riporta *patagonus patagonus* a pagina 8. Il confronto fra questi nomi è separato dai nove sinonimi. Aprendo il riquadro dedicato si può confrontare la risposta CTN attuale con J-413/J-414, scheda G. La corrispondenza richiede conferma e non si estende ad *andinus*, *bloxami* e *conlara*.

## Copertura e verifiche

Fra le 338 specie con griglia di gruppo, 301 avevano già riferimenti di gara. Le nove aggiunte portano il totale a **310** più il confronto storico del Conuro di Patagonia. Rimangono **27** specie senza rinvio. I 584 riferimenti precedenti diventano **599** contando 14 nuove coppie e un confronto storico. Una coppia conta una volta per specie e prospetto, con due alternative distinte per il conuro nel tipo B.

La [FOI prevede categorie collettive anche per specie prive di standard](https://www.foi.it/ondulati-ed-altri-psittaciformi). La copertura descrittiva rimane quella del [blocco 62](2026-12-30-master-block62-italia.md). Su 458 specie, 120 hanno almeno un riferimento, inclusi testi storici e parziali. Per 338 rimane aperta la verifica di uno standard individuale applicabile. Restano inoltre i [quattro confronti documentali](2026-12-28-master-block44-italia.md) e il controllo della colonna G o H di *Deroptyus accipitrinus* sul foglio ricevuto.

La [scrittura eseguita su Sviluppo](block68-sinonimi.sql) aggiunge solo la chiave `foi_italia_op_alias68` a dieci modelli. La rilettura coincide con i dati di prova. Il [controllo SQL](../../tests/foi/block68-sinonimi.sql) verifica l’impronta di tutte le 297 griglie prima dell’aggiunta e quella dei dieci documenti. I test 53, 58, 59, 66 e 67 escludono la nuova chiave dalla rispettiva impronta storica. Tutti i 33 risultati precedenti restano identici. La verifica dei PDF è ripetibile sugli originali. Per eventuali modifiche al selettore CTN occorre ripetere la ricerca interattiva.

Il collaudo ha coperto 316 scelte nei due percorsi, 120 alterazioni simulate dei nuovi dati e 140 ricerche per ciascuna larghezza di 390 e 1.280 pixel. I risultati delle 972 combinazioni e la matrice di 576 griglie con 3.406 campi coincidono con quelli precedenti. Verificati anche 910 collegamenti tramite identificativo. Durante il primo passaggio è emerso un errore di visualizzazione sulle schede C e D dell’Ondulato di colore. Dopo la correzione il controllo completo è passato.

Dalla radice del progetto, con i PDF originali e l’[esportazione anonima](../../tests/foi/export-italia.sql) nelle rispettive cartelle, si possono rieseguire le prove principali.

```sh
python3 tests/foi/prospetti-68.py workpdf data
python3 tests/foi/campionati-67.py archive workpdf data
node tests/foi/save-guard-qa.mjs
FOI_REPORT=ricerche.csv FOI_FORMS=griglie.csv node tests/foi/browser-italia.cjs data
cmp ricerche.csv docs/foi/2026-12-29-block60-ricerche.csv
git show 5941f0d1f215d8467f27688d50eee93448a32bd1:index.html > prima-del-68.html
node tests/foi/pwa-italia.cjs prima-del-68.html
```

Rinvio, annullamento, aggiornamento dalla 34.18.115 e riapertura offline sono stati provati in Chromium con sessione simulata. Resta il collaudo della PWA installata su iPhone con account autenticato. Clienti, genetica, valutazione AI e giudizi personali restano invariati.
