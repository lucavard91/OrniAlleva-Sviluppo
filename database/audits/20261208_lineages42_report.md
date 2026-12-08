# Sviluppo 34.18.42 — dodici ulteriori voci risolte per linee identificate

Import effettivo in `pystaqeovjgbfmraaxnl`: 535 associazioni autorizzate su 685 attive, 150 residue. Prima: 523/685. Nessuna voce eliminata per cambiare il denominatore. Le 12 sono voci del catalogo rese utilizzabili entro ambiti precisi: alcune rimandano a linee già presenti sotto nomi specifici, non sono 12 mutazioni biologiche appena scoperte. Clienti non modificato.

| Specie | Voce | Linee ammesse |
|---|---|---|
| Agapornis fischeri | Ala Grigia | SL dominant greywing |
| Forpus coelestis | Fallow | Dun |
| Forpus coelestis | Pezzato | Recessivo; dominante |
| Nymphicus hollandicus | Argento Bordato | Dominant Edged / Dominant Silver |
| Nymphicus hollandicus | Fallow | Bronze |
| Ondulato di colore | Fallow | Tedesco/Bronze; inglese |
| Diamante di Gould | Dorso Giallo | Dose del Pastello europeo |
| Neophema elegans | Fallow | Bronze; Pale; Dun |
| Neophema pulchella | Fallow | Bronze; Pale |
| Neophema splendida | Fallow | Bronze; Pale; Dun |
| Neopsephotus bourkii | Fallow | Bronze; Pale |
| Diamante Mandarino | Eumo | Eumo europeo su base grigia |

## Fonti e limiti

Fonti primarie e sezioni sono registrate per ogni voce in `20261208_lineages42_new.json`: standard NBvV specifici di specie, tabella genetica degli ondulati di Didier Mervilde e documentazione del proprio allevamento di Enea Ciccarelli per l'Eumo. Gli standard che comprendono più specie sono usati solo dove indicano esplicitamente la specie interessata.

Le denominazioni generiche non vengono equiparate automaticamente. Il genitore richiede una linea esplicita, anche se ancestrale. Incroci fra linee e combinazioni con altri fattori sono bloccati. Restano esclusi la linea australiana Giallo del Gould, la previsione del colore esatto del dorso influenzata dal petto, il Charcoal australiano per Eumo, e Dun Fallow nelle specie senza riscontro.

Nelle calopsitte, lo standard NBvV distingue Marbled/Edged Dilute recessivo da Dominant Edged/Dominant Silver incompletamente dominante. Rimossi gli alias errati dalla voce Argento Bordato; valori precedenti conservati nell'audit database. La sola descrizione visiva non determina il genotipo.

Non si prevede sopravvivenza, qualità delle piume, capacità di volo, quantità/distribuzione delle pezzature o risultato di giudizio. Le percentuali sono teoriche al concepimento e valide nell'ambito indicato.

## Implementazione e verifiche

Modificati direttamente il registro e le funzioni originali `v21Options` e `v21LineageRows`. La selezione delle linee ora gestisce anche dominante autosomica, dominanza incompleta autosomica e dominanza incompleta su Z. Nessun blocco script aggiunto e CSS identico alla 34.18.41.

- Nuovi casi: 174 incroci e 602 blocchi, tramite handler Calcola, risultati HTML e secondo percorso del calcolatore.
- Tutti gli accoppiamenti tra linee differenti bloccati, inclusi genotipi formalmente validi nei due modelli.
- Regressione 34.18.41: 84/116.
- Regressione semplice: 495 associazioni, 3941/3535.
- Regressione complessa: batch350 408/142; batch400 254/212.
- Totale genetica: 4861 casi positivi e 4607 negativi, 9468 controlli.
- Tutte le 535 autorizzazioni reali Supabase mappano il codice; stati permessi pieni/parziali/vuoti e rete indisponibile verificati.
- Reset: conservazione soggetti/pulli, annullamento, cambio allevamento, errore RPC, paginazione foto e recupero ospite verificati.
- Parsing dei 37 script inline, differenze CSS e git diff controllati.

Nessun test visivo browser in questo rilascio. `20261208_remaining150.json` conserva le motivazioni degli audit precedenti per i casi ancora aperti: non è una nuova validazione scientifica di tutte le 150 voci. Il 100% non viene dichiarato.
