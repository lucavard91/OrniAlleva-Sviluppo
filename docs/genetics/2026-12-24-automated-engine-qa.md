# Collaudo genetico automatico — 24 dicembre 2026

## Versioni esaminate
- Sviluppo 34.18.109, blob index.html cde99b99d364b65a419b895cd47cb748235a11fd
- Clienti 34.18.108, blob index.html 6a7de4384d72f5c93de95591d10250c876cc64ba

## Risultati per ciascun progetto
- 689 associazioni attive, 637 autorizzate con regola disponibile, 52 escluse senza accesso tramite lookup ordinario.
- 635 regole distinte autorizzate nel codice.
- 6430 combinazioni dei genotipi parentali proposti: 6011 accettate e confrontate con distribuzione di riferimento, 419 rifiutate coerentemente con le restrizioni implementate.
- 5080 ulteriori tentativi con genotipo sconosciuto o non valido, tutti rifiutati.
- Nessuna discrepanza nel secondo passaggio di test.
- Totale tentativi per versione: 11510; totale su entrambe: 23020.

| Modello | Regole | Incroci accettati | Incroci rifiutati |
|---|---:|---:|---:|
| AR | 272 | 2448 | 0 |
| AD | 43 | 337 | 10 |
| ID | 75 | 668 | 2 |
| ALTX | 1 | 36 | 0 |
| ATX | 11 | 99 | 0 |
| MTX | 3 | 45 | 45 |
| ZTX | 9 | 54 | 0 |
| SLR | 151 | 906 | 0 |
| AAL | 16 | 381 | 30 |
| LIN | 32 | 495 | 260 |
| ZBA | 10 | 328 | 72 |
| SLID | 4 | 24 | 0 |
| ASR | 1 | 54 | 0 |
| ADL | 4 | 16 | 0 |
| ZAL | 3 | 120 | 0 |

## Metodo e limiti
Esecuzione delle funzioni JavaScript effettive estratte dai due index.html (v21Options, v22RowsFor, motori e lookup dipendenti). Autorizzazioni ricavate dalle viste dei cataloghi attivi dei due database; risoluzione tassonomica simulata con identificativi e nomi del catalogo. Confronto delle distribuzioni per genotipo e sesso con un oracolo separato (formule mendeliane e enumerazione delle trasmissioni), somme delle probabilità, esclusione delle femmine classificate come portatrici sane con etichetta Sì, controllo dei portatori autosomici recessivi e delle regole di sola trasmissione. Primo passaggio: il test dei portatori non distingueva correttamente le regole di sola trasmissione; corretto il criterio, senza modificare il motore. Secondo passaggio: zero discrepanze. I rifiuti verificano le restrizioni definite dalle regole, non la loro validità biologica universale.
Non è stato avviato Chromium né eseguito un collaudo completo end-to-end delle schermate, delle sessioni e della genealogia. Il risultato non costituisce una nuova validazione scientifica delle singole fonti. Le 52 associazioni documentate non sono previsioni abilitate. La coda di ricerca Clienti rimane da riconciliare separatamente. Nessuna modifica alle regole, ai dati utente o alle autorizzazioni.
