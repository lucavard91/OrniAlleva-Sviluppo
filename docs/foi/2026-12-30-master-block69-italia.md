# Blocco 69 · Elenco CTN degli psittaciformi

OrniAlleva Sviluppo · 30 dicembre 2026 · Versione 34.18.117

[Elenco con pagine e abbinamenti](2026-12-30-block69-elenco.csv) · [35 controlli SQL](2026-12-30-block69-controlli.json) · [Blocco 68](2026-12-30-master-block68-italia.md)

## Consultazione

In **Standard FOI** aprire **Elenco CTN · 776 voci di psittaciformi**. Scegliere il genere della prima colonna dei nomi, poi la voce. Per cercare con il nome italiano si può usare **Tutti i generi**. La scheda mostra per esteso il nome di partenza e l’eventuale nome aggiornato, la taglia, la gabbia, gli anni di esposizione e la pagina del documento.

Il documento è l’[elenco CTN OP pubblicato dalla FOI](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026), edizione 26 giugno 2026, versione 1.0, valido dal 15 luglio 2026. Il nome del PDF termina con 2027. Le colonne dei concorsi intestate 2025 sono escluse. Per i codici 2026 usare i prospetti e verificare il programma della mostra.

| Riscontro | Quantità |
|---|---:|
| Voci consultabili e verificate sul PDF | 776 su 776 |
| Generi nella colonna iniziale | 82 |
| Righe collegate al catalogo | 764 |
| Specie con almeno una riga collegata | 381 su 383 psittaciformi |
| Righe consultabili separatamente | 12 |
| Righe con differenze di gabbia fra elenco e selettore | 9 |
| Righe senza nome italiano nell’elenco | 7 |

Le nove differenze e i sette nomi italiani assenti sono già compresi nelle 776 righe. Quando manca il nome italiano compare il nome scientifico. Se l’indicazione della gabbia diverge, l’app distingue il dato della singola riga da quello del selettore per la specie. I due risultati di *Forpus sclateri sclateri* a pagina 9 restano separati in base alla nuova nomenclatura stampata.

## Le dodici righe separate

Nella ricerca principale si possono inserire anche i nomi italiani e scientifici in elenco. Per esempio, **Ara nobilis** mostra tre forme distinte e **Ara di Illiger** riporta anche *Primolius maracana*. Queste voci non creano specie, griglie o punti in automatico.

| Pagine | Voci | Trattamento |
|---|---|---|
| 2, 4, 10 | Amazone a becco giallo, Ara ventre rosso, Ara di Illiger, tre forme di Ara nobile, Conuro a testa gialla e Pappagallo notturno | 8 voci consultabili per nome |
| 5, 14 | Parrocchetto di Cloncurry e Rosella guance blu | 2 voci accanto agli estratti storici del [blocco 63](2026-12-30-master-block65-italia.md) |
| 14 | Rosella di Adelaide e Rosella gialla | 2 confronti separati sotto la voce relativa alla taglia |

Per le due roselle il fascicolo e l’elenco usano denominazioni diverse. Cercare il nome italiano conserva la descrizione già presente nell’app. Si può aprire un confronto con *Platycercus e. subadelaidae* o *Platycercus e. flaveolus* senza attribuire direttamente i valori al soggetto.

La copertura dei riferimenti di gara rimane pari a 310 specie più un confronto storico limitato alla forma nominale del Conuro di Patagonia. Restano [27 specie senza un collegamento di gara](2026-12-30-block68-da-verificare.csv). Il conteggio degli standard descrittivi resta distinto. Delle 458 specie, 120 hanno almeno un riferimento descrittivo, compresi quelli parziali o storici. Per le altre 338 resta da accertare l’esistenza di un testo individuale applicabile. Restano da chiarire le [quattro schede](2026-12-28-master-block44-italia.md) e la differenza G/H di [Deroptyus accipitrinus](2026-12-30-master-block67-italia.md).

## Verifiche tecniche

La [scrittura su Sviluppo](block69-elenco.sql) aggiunge una fonte documentale a `ob_sources` con le dodici righe separate. La consultazione riutilizza 762 righe dei blocchi 53, 59 e 66 e le due del blocco 68. La fonte rimane indipendente dalle tabelle degli standard e dei punteggi. Il [controllo SQL](../../tests/foi/block69-elenco.sql) distingue i 388 modelli attivi dalle 383 specie, verifica le 776 righe e conferma che la nuova fonte non assegna griglie o standard. Gli altri 34 controlli restituiscono gli stessi risultati precedenti.

Ho confrontato il PDF, il registro CSV, i dati riletti da Supabase e l’impronta della lista usata dall’app. L’interfaccia mostra l’elenco completo solo se la verifica dei dati riesce. In caso di dati incompleti la ricerca ordinaria resta utilizzabile. Il test ha provato tutte le 776 selezioni e nove casi di dati mancanti o alterati. Un elenco di suggerimenti lungo copriva il pulsante di ricerca. Ora i suggerimenti occupano spazio sotto il campo nella pagina Standard.

Il collaudo ha superato 153 ricerche a 390 pixel e 153 a 1.280 pixel, 910 collegamenti per identificativo, 576 griglie e 3.406 campi. Le 972 combinazioni di ricerca e la matrice delle griglie coincidono con quelle precedenti. L’aggiornamento dalla 34.18.116 e la riapertura offline sono stati verificati in Chromium con sessione simulata. Resta il collaudo della PWA installata su iPhone con un account reale.

Per ripetere le prove usare il PDF originale e l’[esportazione anonima](../../tests/foi/export-italia.sql).

```sh
python3 tests/foi/elenco-69.py workpdf data
python3 tests/foi/prospetti-68.py workpdf data
node tests/foi/save-guard-qa.mjs
FOI_REPORT=ricerche.csv FOI_FORMS=griglie.csv node tests/foi/browser-italia.cjs data
cmp ricerche.csv docs/foi/2026-12-29-block60-ricerche.csv
git show 504d6bd9ddb23419a249399a752192baa6a2eebb:index.html > prima-del-69.html
node tests/foi/pwa-italia.cjs prima-del-69.html
```

Nessuna modifica a Clienti, genetica, valutazione AI o giudizi personali.
