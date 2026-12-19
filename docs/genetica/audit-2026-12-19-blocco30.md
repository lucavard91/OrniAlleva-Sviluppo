# MASTER-94 — primo blocco di 30, 19 dicembre 2026

Esito: **30 riesaminate, 0 nuove abilitazioni, 2 classificazioni corrette**. Totali invariati: 575 calcolabili, 16 non calcolabili documentate e 94 ancora aperte. Le 30 revisioni non sono 30 risoluzioni. Restano 64 voci non riesaminate in questo ciclo.

Le revisioni sono registrate nel database Sviluppo nella chiave `review_batch30_20261219`. Blu e Turchese di Neophema elegans passano da VERIFIED a PARTIAL: il problema è la validazione della mutazione nella specie, prima del motore. I modelli preesistenti restano conservati. Nessun dato di allevamento modificato. Clienti invariato; nessun nuovo numero di versione perché il codice del calcolatore non cambia.

## Esito per gruppo

| Gruppo | Voci | Risultato |
|---|---:|---|
| Kakariki di Forbes | 11 | Lo standard FOI distingue le mutazioni di novaezelandiae dal Forbesi ancestrale. Non è prova di impossibilità, ma non autorizza il trasferimento. |
| Neophema elegans | 5 | Le fonti specifiche consultate non convalidano queste cinque voci. Due falsi blocchi del motore corretti. |
| Neophema petrophila | 2 | NSG riferisce mutazioni probabili senza trasmissione documentata. |
| Neophema pulchella | 1 | Petto Arancio documentato nello Splendido; attribuzione a pulchella non verificata. |
| Neophema splendida | 1 | La fonte distingue Viola dal presunto Fattore Scuro. |
| Neopsephotus bourkii | 2 | Faded richiede chiarimento della linea; Dun Fallow non identificato nella specie. |
| Psittacula eupatria | 4 | Dark/Violet ambiguo; pezzature non uniformi; pied1 in ricerca; Opalino senza nuova prova primaria acquisita. |
| Forpus passerinus | 4 | NBvV descrive Misty; Dark compare in altre fonti, senza riconciliazione della linea. Le altre tre voci restano prive di conferma. |

## Registro individuale

| N. | Specie | Mutazione |
|---:|---|---|
| 1 | Psittacula eupatria | Fattore Scuro |
| 2 | Neophema elegans | Blu |
| 3 | Kakariki di Forbes | Ino Sesso-Legato |
| 4 | Neophema petrophila | Cannella |
| 5 | Kakariki di Forbes | Turchese |
| 6 | Kakariki di Forbes | Pezzato Recessivo |
| 7 | Kakariki di Forbes | Chiaro a Occhi Scuri |
| 8 | Kakariki di Forbes | Edged Dominante |
| 9 | Kakariki di Forbes | Ino Autosomico |
| 10 | Neophema elegans | Turchese |
| 11 | Psittacula eupatria | Opalino |
| 12 | Kakariki di Forbes | Fallow Pallido |
| 13 | Kakariki di Forbes | Cinnamon |
| 14 | Kakariki di Forbes | Spangle |
| 15 | Kakariki di Forbes | Blu 1 |
| 16 | Neophema elegans | Viola |
| 17 | Psittacula eupatria | Pezzato Recessivo |
| 18 | Forpus passerinus | Fallow |
| 19 | Neophema petrophila | Fallow |
| 20 | Neophema elegans | Opalino |
| 21 | Forpus passerinus | Fattore Scuro |
| 22 | Forpus passerinus | Ino |
| 23 | Neopsephotus bourkii | Faded |
| 24 | Neophema pulchella | Petto Arancio |
| 25 | Psittacula eupatria | Pezzato Dominante |
| 26 | Forpus passerinus | Blu |
| 27 | Neopsephotus bourkii | Dun Fallow |
| 28 | Neophema splendida | Fattore Scuro |
| 29 | Neophema elegans | Pallid |
| 30 | Kakariki di Forbes | Blu 2 |

Per ogni voce, il [registro JSON](../../database/audits/20261219_master94_batch01_30.json) contiene motivo, fonti e prova mancante. L'assenza negli standard storici non dimostra l'inesistenza attuale: tutte le conclusioni sono rivedibili con nuove fonti specifiche.

## Fonti consultate

- [foi](https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015)
- [nz](https://www.nzbirdsonline.org.nz/species/forbes-parakeet)
- [kbof](https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf)
- [elegans](https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet)
- [cnjf](https://www.ornithologies.fr/html/telecharger/pdf/standards/perrucheelegante.pdf)
- [petro](https://www.neophemastudiegroep.com/de-neophemasoorten/rotsparkiet)
- [nbvv](https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf)
- [forpus](https://www.forpus.it/MutazioniAltreSpecie.html)
- [psitt](https://www.psittacula-world.com/EN/Mutations/P-eupatria.htm)
- [lab](https://www.neornilab.be/it/analisi/psittacula-eupatria-parrocchetto-alessandrino)
- [abap](https://www.abap.be/la-perruche-de-bourkes/)
- [book](https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html)

La tesi Fürst era già citata nelle revisioni precedenti; in questo ciclo la copia UOF non è risultata apribile, mentre la ricerca ha restituito il testo del passaggio controverso. Non viene usata da sola per autorizzare né per negare una linea.

## Verifica delle modifiche

Transazione SQL con confronto delle impronte dei metadati per evitare sovrascritture concorrenti; verifica post-scrittura: 30 record revisionati, nessuna nuova autorizzazione, entrambe le cause del blocco corrette in CATALOGO_DA_VALIDARE. Il totale autorizzato è ancora 575. Nessuna nuova simulazione di incroci dichiarata: non sono stati implementati nuovi modelli.
