# Blocco 67 · Campionati FOI 2026 e scheda del soggetto

OrniAlleva Sviluppo · 30 dicembre 2026 · Versione 34.18.115

[Registro delle ricerche](2026-12-30-block67-campionati.csv) · [37 specie da verificare](2026-12-30-block67-da-verificare.csv) · [33 controlli SQL](2026-12-30-block67-controlli.json) · [Blocco precedente](2026-12-30-master-block66-italia.md)

## Risultato per chi alleva

Tra le 338 specie per cui è disponibile la sola griglia di gruppo, **301** hanno ora almeno un riferimento di gara consultabile da **Soggetti → Scheda FOI**. Erano 215. Le 86 aggiunte comprendono 85 psittaciformi e l’Organetto. Restano 37 psittaciformi senza un collegamento sicuro.

I riferimenti disponibili in questa sezione passano da 488 a **584**. Ogni coppia stamm e singolo è contata una volta per specie e prospetto. Ai 451 riferimenti dei blocchi 54 e 58 e ai 37 del blocco 66 si aggiungono 85 coppie CTN e 11 coppie dell’Organetto già presenti nella pagina Standard. Scegliere una categoria serve alla consultazione. L’ammissione dipende anche dal programma della mostra e dalla varietà.

La [FOI distingue le categorie collettive dagli standard delle singole specie](https://www.foi.it/ondulati-ed-altri-psittaciformi). Il bilancio documentale resta quello del [blocco 62](2026-12-30-master-block62-italia.md). Su 458 specie, 120 hanno almeno un riferimento descrittivo, anche storico o parziale. Per le altre 338 resta da accertare l’esistenza di uno standard individuale applicabile.

## Psittaciformi

In **Standard** cercare il nome della specie. Nella **Scheda FOI** aprire la voce delle categorie di gruppo. La scheda riporta separatamente i codici per i singoli e per gli stamm dei Campionati regionali e italiano 2026.

| Categoria nel prospetto | Specie aggiunte | Singolo | Stamm | Pagina |
|---|---:|---|---|---:|
| Altri parrocchetti australiani | 35 | J-320 | J-319 | 24 |
| Lori, loricoli, lorichetti e tricoglossi | 9 | J-412 | J-411 | 25 |
| Altri psittacidi | 23 | J-414 | J-413 | 25 |
| Grandi pappagalli | 18 | J-416 | J-415 | 25 |

Per le 122 specie di partenza ho confrontato 96 risultati distinti del [selettore CTN OP](https://www.ctnop.it/categorie/). Ho usato Psittaciformi, Campionati regionali e ricerca per descrizione. Il risultato doveva specificare Campionato regionale e italiano e includere ancestrale e mutati. Ho confrontato i codici con il [prospetto dei Campionati 2026](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html). Per gabbie, anni e nomi ho usato l’[elenco CTN in vigore dal 15 luglio 2026](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026). Le colonne dei codici intestate 2025 restano escluse.

- 80 risposte riportano esattamente il binomio dell’app.
- 14 risposte riguardano le sole sottospecie presenti anche in elenco per *Amazona barbadensis*, *farinosa*, *leucocephala* e *mercenaria*. La quindicesima, *Amazona farinosa festiva*, resta esclusa perché assente dalle righe di *farinosa* in elenco. L’app elenca le sole forme confermate.
- Una risposta usa *Nandayus nenday*. La riga di pagina 12 riporta anche il nuovo binomio *Aratinga nenday*. Entrambi i nomi conducono allo stesso risultato. L’abbinamento richiede la presenza della coppia di nomi nella riga verificata.

Sono quindi utilizzabili 95 risposte su 96. Le 37 specie rimaste senza abbinamento sono conteggiate a parte. L’elenco delle verifiche aperte indica 14 possibili confronti fra nomi. Nessuna di queste somiglianze ha prodotto un codice automatico.

## Casi che richiedono una scelta

**Deroptyus accipitrinus** è l’unica delle 85 specie per cui la lettera restituita dal selettore differisce dalla griglia già in app. Il selettore indica H, il catalogo G. Il [modulo FOI Psittacidi 2022](https://www.foi.it/schede-di-giudizio) presenta entrambe le colonne. Prima di compilare, confrontare il foglio ricevuto con le due possibilità. La scelta è obbligatoria.

| Colonna | Piumaggio | Ciuffo | Modalità |
|---|---:|---:|---|
| G | 15 | Assente | Griglia già disponibile |
| H | 10 | 5 | Trascrizione della colonna H con copia delle voci |

La scelta H conserva le sette voci nella trascrizione. Il modello G e i giudizi passati restano invariati. La differenza di attribuzione alla specie rimane segnalata. Per le altre 84 specie il selettore e il catalogo concordano sulla G.

**Gabbie**. Per *Geoffroyus heteroclitus* il selettore indica 1, mentre entrambe le sottospecie in elenco hanno 2. Per *Prioniturus platurus* il selettore indica 3 e le tre sottospecie hanno 2. Le cinque nuove righe discordanti sono segnalate accanto alle quattro del blocco 66. Verificare con l’organizzatore prima dell’ingabbio.

**Organetto**. In entrambe le griglie EFI la scelta iniziale è vuota. Per l’ancestrale si sceglie fra Cabaret, Flammea, Rostrata, Exilipes e Hornemanni. Per le mutazioni sono disponibili sette voci, comprese le due basi distinte del Pastello e la condizione per lo Scuro. L’app mostra insieme il riferimento dei Campionati a pagina 16 e quello delle mostre ornitologiche a pagina 9. La scelta non cambia i valori della griglia e funziona anche aprendo la scheda prima della pagina Standard. Restano separati i verbali storici.

## Verifiche e limiti

La [scrittura eseguita su Sviluppo](block67-campionati.sql) comprende un primo gruppo di 84 registrazioni e la successiva verifica della nomenclatura del conuro. La sola chiave aggiunta è `foi_italia_op_show67`. Il [controllo SQL](../../tests/foi/block67-campionati.sql) confronta le impronte delle 385 griglie precedenti e dei nuovi riferimenti. Le verifiche 53, 58, 59 e 66 escludono dalla rispettiva impronta storica soltanto la nuova chiave aggiuntiva. I 32 risultati precedenti sono invariati. La rilettura dei dati di Sviluppo coincide con le 85 registrazioni provate.

Il [controllo documentale](../../tests/foi/campionati-67.py) confronta registro, PDF e dati esportati. Le risposte interattive CTN sono una rilevazione della stagione 2026 e richiedono una nuova consultazione in caso di aggiornamento del sito. Il [collaudo dell’app](../../tests/foi/browser-italia.cjs) ha verificato 126 ricerche a 390 pixel e altrettante a 1.280 pixel, 910 collegamenti identificativi, 576 griglie e 3.406 campi. Le 972 combinazioni di ricerca e la matrice delle griglie coincidono con quelle precedenti. Verificate anche 24 scelte dell’Organetto e 10 cicli simulati di salvataggio, riapertura e modifica, con 12 tentativi non validi bloccati sui punteggi.

Dalla radice del progetto con gli originali e l’[esportazione anonima](../../tests/foi/export-italia.sql) nelle rispettive cartelle.

```sh
python3 tests/foi/campionati-op.py workpdf data
python3 tests/foi/campionati-67.py archive workpdf data
python3 tests/foi/categorie-2026.py workpdf data
node tests/foi/save-guard-qa.mjs
FOI_REPORT=ricerche.csv FOI_FORMS=griglie.csv node tests/foi/browser-italia.cjs data
cmp ricerche.csv docs/foi/2026-12-29-block60-ricerche.csv
git show 091c67e5a5a1565d70d92bf9790bbd7f1086653b:index.html > prima-del-67.html
node tests/foi/pwa-italia.cjs prima-del-67.html
```

L’aggiornamento dalla 34.18.114, il rinvio, l’annullamento e la riapertura offline sono stati verificati localmente in Chromium con sessione simulata. Restano da provare l’app installata su iPhone con un account reale e da chiudere i [quattro confronti documentali preesistenti](2026-12-28-master-block44-italia.md). Nessuna modifica a Clienti, genetica, valutazione AI o giudizi personali.
