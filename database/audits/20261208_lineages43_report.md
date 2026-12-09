# Sviluppo 34.18.43 — sei voci con ambito documentato

Verifica e importazione completate il 9 dicembre 2026. Solo repository e Supabase Sviluppo. Baseline: 685 associazioni attive, 535 autorizzate; dopo l'importazione: 541 autorizzate, 144 residue. Sono voci del catalogo, non 541 mutazioni biologiche indipendenti né copertura completa di ogni incrocio.

| Voce | Ambito abilitato | Esclusioni principali |
|---|---|---|
| Ondulato, Lacewing | Cannella-Ino identificato, aplotipi espliciti sul cromosoma Z | Maschi doppi eterozigoti; tasso di ricombinazione non presunto; altre linee e altri fattori |
| Gould, Bruno | Cinnamon recessivo legato al sesso | Bruno DH e altre linee non riconciliate; previsione dei colori di testa e petto |
| Tortora diamantina, Isabella | Linea Topaas, storicamente Agata/Isabel | Altre linee Isabella e combinazioni con Bruno |
| Diamante mandarino, Argento dominante | Diluito dominante identificato, su base grigia | Due mutati, genitori omozigoti, altre mutazioni |
| Diamante mandarino, Crema dominante | Diluito dominante autosomico + Bruno recessivo legato al sesso | Due genitori con il fattore dominante, omozigoti, altre combinazioni |
| Ondulato, Fulvo | Fallow tedesco oppure inglese identificato | Incroci fra le due linee e altri alleli dello stesso locus |

Le sei voci richiedono genotipi certi e scelta esplicita della stessa linea per entrambi i genitori. Non si deducono portatori dalle fotografie. Argento è limitato a tre combinazioni parentali; Crema a diciotto, includendo i genotipi del fattore Bruno. Lacewing offre trentadue incroci verificati e blocca gli otto che dipendono dalla ricombinazione. Le percentuali sono teoriche al concepimento, non previsioni della singola covata o della sopravvivenza.

## Fonti e riconciliazione

Fonti, sezioni, identificativi e genotipi sono registrati in `20261208_lineages43_new.json`; i dati precedenti sono preservati nei metadati dell'importazione.

- [MUTAVI, Inte Onsman: Lacewing](https://www.euronet.nl/users/hnl/lacewing.htm): osservazioni di ricombinanti e incroci Cannella × Ino. La [nota ANBC dicembre 2026](https://anbc.org.au/colours-standards-december-2026-lacewing/) accetta generalmente la combinazione di due fattori Z; le interpretazioni storiche divergenti non giustificano una regola universale a singolo locus. Questa implementazione è circoscritta alla linea Cannella-Ino documentata e non usa il tasso sperimentale come costante universale.
- [NBvV Gould 2017–2025](https://www.nbvv.nl/wp-content/uploads/Gouldamadine-2017-2025.pdf), p.15: Cinnamon recessivo Z. La scheda non identifica automaticamente Bruno DH con Cinnamon.
- [NBvV Diamantduif 2017–2025](https://www.nbvv.nl/wp-content/uploads/Diamantduif-2017-2025.pdf), pp.5–7: nomenclatura storica e Topaas autosomico recessivo.
- [Dominant Silver](https://www.zebrafinch.com/NewZebra/Pastel.html), [Dominant Cream](https://www.zebrafinch.com/NewZebra/Cream.html), [classificazione genetica](https://www.zebrafinch.com/NewZebra/Genetics.html) e [allevamento Enea Ciccarelli, Bruno diluito](https://allevamentoeneaciccarelli.com/diamante-mandarino-2/bruno-diluito/): distinguono diluizione dominante, base Bruno e combinazione Crema. Per il doppio fattore non si assume vitalità né identificazione visiva certa. I primi due siti sono stati consultati attraverso il contenuto indicizzato; l'apertura diretta non era sempre disponibile.
- [Didier Mervilde](https://www.ornitho-mutations.bestofbreeds.com/gen1.pdf), p.1: Fallow inglese e tedesco a loci distinti. [FOI 2016](https://www.foi.it/download.html?e=pdf&n=FOI_CTN_OP_Mutazioni_riconosciute_2016) e [WBO](https://www.world-budgerigar.org/colourstds.htm) supportano la nomenclatura. Fulvo riusa linee già presenti sotto Fallow: è una voce riconciliata, non una scoperta biologica.

## Implementazione e verifiche

Modificate le funzioni originali delle opzioni, del calcolo autosomico + Z e della selezione di linea; nessun nuovo blocco script, wrapper correttivo o CSS. Il modello autosomico + Z accetta soltanto AR o AD e applica i limiti degli incroci anche alla chiamata diretta. Il motore Z esistente è ora utilizzabile all'interno di una linea esplicitamente selezionata.

- Nuovo blocco: 86 casi positivi e 223 negativi, con risultati attesi da tavole di incrocio indipendenti dai metadati runtime.
- Regressione complessiva: 4.947 casi positivi e 4.830 negativi, totale 9.777, tutti superati.
- 541 permessi reali del database risolti dal catalogo; quattro stati di autorizzazione/offline verificati.
- Reset superato, inclusa conservazione dei soggetti e dei pulli.
- 37 script inline compilati; contenuti dei blocchi CSS identici alla versione precedente.
- Test eseguiti sul gestore originale Calcola, renderer e calcolo secondario in VM. Nessuna nuova prova visiva su iPhone dichiarata.

L'importazione transazionale verifica baseline, sei soli destinatari, conteggio finale e immutabilità dei permessi delle altre voci. I 144 casi restanti conservano le motivazioni specifiche in `20261208_remaining144.json`; non sono stati promossi a verificati per raggiungere un conteggio.

L'avviso di aggiornamento sarà attivato soltanto dopo il riscontro dei file pubblicati; l'esito finale viene conservato nella ricevuta di pubblicazione separata. Clienti resta alla versione precedente.
