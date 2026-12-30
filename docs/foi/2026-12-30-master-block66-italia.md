# Blocco 66 · Campionati FOI 2026 e gabbie degli psittaciformi

OrniAlleva Sviluppo · 30 dicembre 2026 · Versione 34.18.114

[Registro delle 38 ricerche](2026-12-30-block66-campionati.csv) · [32 controlli sul database](2026-12-30-block66-controlli.json) · [Situazione precedente](2026-12-30-master-block65-italia.md)

## Risultati per l’allevatore

Nella pagina **Standard** la ricerca della specie mostra la categoria dei Campionati accanto alla lettera della scheda. Da **Soggetti → Scheda FOI** si può consultare lo stesso riferimento prima di compilare e durante la trascrizione. Il risultato è circoscritto ai Campionati regionali e italiano 2026. La varietà e il programma della mostra vanno controllati prima di iscrivere il soggetto.

| Esito | Specie | Scheda | Stamm | Singolo | Pagina |
|---|---:|---|---|---|---:|
| Grandi pappagalli | 22 | G | J-415 | J-416 | 25 |
| Grandi pappagalli | 14 | H | J-415 | J-416 | 25 |
| Altri parrocchetti australiani, *Eunymphichus cornutus* | 1 | H | J-319 | J-320 | 24 |

Le 37 specie avevano tutte una griglia di gruppo senza rimandi di gara nei blocchi 58 e 64. I riferimenti disponibili per le 338 voci con sola griglia di gruppo passano da 451 a **488**. Le voci coperte passano da 178 a **215**, ripartite fra 175 psittaciformi e 40 voci EFI. Restano 123 voci senza corrispondenza certa per la gara. La [FOI distingue le categorie collettive dagli standard individuali](https://www.foi.it/ondulati-ed-altri-psittaciformi). Il conteggio delle 338 ricerche documentali rimane aperto.

## Controlli sulle fonti

1. Nell’[applicativo CTN OP](https://www.ctnop.it/categorie/) ho scelto la stagione 2026, Psittaciformi, Campionati regionali e la ricerca per descrizione. Ho controllato il nome nel risultato, l’ambito regionale e italiano, la voce ancestrale e mutati, stamm e singolo, il modulo G o H e gli anni di esposizione. Il registro conserva anche il tipo di gabbia restituito.
2. Ho confrontato i due gruppi con le pagine 24 e 25 del [prospetto FOI dei Campionati](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html) e con le colonne della [scheda Psittacidi 2022](https://www.foi.it/schede-di-giudizio). Per *Amazona auropaliata* il catalogo usa *Amazona auropalliata*. L’associazione è sospesa in attesa di conferma.
3. L’[elenco CTN](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026) di specie, categorie, anelli e gabbie riporta l’edizione 26 giugno 2026, valida dal 15 luglio. A pagina 1 tutte e tre le intestazioni delle categorie riportano il 2025. Ad esempio, per *Cacatua haematuropygia* la colonna dei campionati indica J-411 e J-412. Nel prospetto 2026 questi codici corrispondono a lori, loricoli, lorichetti e tricoglossi. L’app usa J-415 e J-416, confermati dal selettore e dal prospetto. Nessun codice è stato importato dalle colonne 2025.

## Gabbie di gara

Nella pagina Standard ogni riga abbinata ha ora il tipo di gabbia dell’elenco, accanto a taglia e anni. Delle 776 righe esaminate, 762 sono attribuite a 380 voci del catalogo. Restano separate le [14 righe senza abbinamento univoco](2026-12-29-block53-da-verificare.csv). Per i tipi 1, 2, 3 e G.P. le righe sono rispettivamente 264, 268, 119 e 111.

Quattro righe di due specie richiedono un controllo con l’organizzatore. L’app segnala entrambe le indicazioni.

| Specie e sottospecie | Selettore per specie | Elenco per sottospecie |
|---|---|---|
| *Amazona autumnalis* · autumnalis, lilacina, salvini | GP | 3 |
| *Amazona festiva* · bodini | 3 | G.P. |

## Verifiche ripetibili

La [scrittura su Sviluppo](block66-campionati.sql) è già stata eseguita. Il controllo preliminare confronta le impronte delle 385 griglie, gli identificativi e la corrispondenza delle righe prima dell’inserimento della sola chiave di consultazione `foi_italia_op_show66`. La rilettura integrale ha restituito 385 corrispondenze. I test 53, 58 e 59 confrontano le impronte pregresse escludendo solo questa nuova chiave, che il [controllo 66](../../tests/foi/block66-campionati.sql) verifica separatamente. I 31 risultati precedenti restano invariati.

Il [controllo dei PDF](../../tests/foi/campionati-op.py) confronta le impronte, le colonne rilevanti dei due originali e il registro dei risultati letti sul sito. Una variazione futura del selettore richiede un nuovo confronto. Il [collaudo Chromium](../../tests/foi/browser-italia.cjs) ha verificato 117 ricerche a 390 pixel e altre 117 a 1.280 pixel, il collegamento da 910 identificativi, 576 griglie e 3.406 campi. Le 972 combinazioni di ricerca e la matrice delle griglie coincidono con le precedenti. Sono state provate anche fonti alterate, stagioni errate, codici incoerenti e varianti sconosciute.

Dalla radice del progetto, con l’[esportazione anonima](../../tests/foi/export-italia.sql) in data e gli originali in workpdf.

```sh
python3 tests/foi/campionati-op.py workpdf data
node tests/foi/save-guard-qa.mjs
FOI_REPORT=ricerche.csv node tests/foi/browser-italia.cjs data
cmp ricerche.csv docs/foi/2026-12-29-block60-ricerche.csv
git show f2c2dffa9d5fe686ff6d698ea826ab60841db41a:index.html > prima-del-66.html
node tests/foi/pwa-italia.cjs prima-del-66.html
```

L’aggiornamento dalla 34.18.113, il rinvio, l’annullamento e la riapertura offline sono stati verificati localmente con sessione simulata. Restano aperti il collaudo su iPhone installato con account reale e i [quattro confronti documentali](2026-12-28-master-block44-italia.md). Nessun intervento su Clienti, genetica, valutazione AI o storico delle valutazioni personali.
