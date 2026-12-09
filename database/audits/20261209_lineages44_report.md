# Sviluppo 34.18.44 — combinazione di due pezzature

Il Chiaro a occhi scuri del Kakariki a fronte rossa è ora calcolabile come combinazione di Pezzato dominante e Pezzato recessivo. È stato aggiunto anche il Grigio del Parrocchetto monaco, esclusivamente per la linea europea a dominanza incompleta identificata. Baseline 541/685; dopo l'importazione 543/685, con 142 associazioni residue. Questi conteggi riguardano voci del catalogo abilitate entro ambiti definiti, non il completamento universale della genetica.

## Fonti e limiti

- Kakariki: [NBvV 2014–2024](https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf), pp.10–11, definisce le due forme di pezzatura e la combinazione Gele zwartoog. [Feathered Treasures Aviary](https://www.featheredtreasuresaviary.com/kakariki-mutations.html) descrive i propri soggetti DEC della specie a fronte rossa e la distinzione dalle altre forme. È richiesto il genotipo certo di entrambi i fattori; l'aspetto giallo da solo non è sufficiente. Nessuna previsione della distribuzione delle pezzature, né del colore in combinazione con Turchese, Cinnamon o altri fattori. Non è assunta una relazione di associazione indipendente: il motore rifiuta qualsiasi genitore eterozigote a entrambi i loci. Con al massimo un locus eterozigote per genitore, le proporzioni gametiche non dipendono dalla fase o dal tasso di ricombinazione.
- Monaco: [Quaker Parakeets, Genetic Basics](https://www.quakerparakeets.net/genetic-basics-1), sezione Co-dominant, distingue il Grigio europeo dal Grey Green recessivo statunitense. Il calcolo riguarda la dose del solo fattore europeo. Non estende la regola al fenotipo Grigio generico, a linee non identificate o ai colori di fondo.

La fonte di allevamento sui Kakariki descrive tutti i figli di un DEC × ancestrale come pezzati dominanti; questo non permette di dedurre la dose del fattore dominante dal solo fenotipo. Il calcolatore mantiene separati i genotipi: un genitore AA produce tutti Aa, un Aa produce Aa/aa. Le percentuali sono teoriche al concepimento.

## Codice e validazione

Modifiche alle funzioni originali di selezione e calcolo in `index.html`; introdotto nel motore originale il calcolo di due loci autosomici AD + AR, richiamato dalla linea documentata. Nessun wrapper, blocco script aggiuntivo o CSS. Il blocco dei doppi eterozigoti vale anche per le chiamate dirette. I figli doppi eterozigoti possono apparire nei risultati, ma il loro riutilizzo come genitori resta bloccato.

- Nuovo blocco: 74 verifiche positive e 64 negative; 64 combinazioni parentali Kakariki, un esempio esplicito aggiuntivo e 9 incroci Grigio europeo. Gameti attesi definiti indipendentemente dal catalogo runtime.
- Tutta la regressione: 5.021 verifiche positive + 4.894 negative = 9.915, tutte superate.
- 543 permessi reali risolti dal runtime e quattro condizioni di autorizzazione/offline verificate.
- Reset superato, inclusa conservazione dei soggetti e pulli; 37 script inline compilati; CSS identici alla versione precedente.
- Verificati gestore Calcola, renderer e calcolo secondario in VM. Nessuna nuova prova visiva su iPhone dichiarata.

L'importazione mantiene i dati precedenti nei metadati e verifica che cambino soltanto i due permessi attesi, lasciando 685 associazioni attive. Il primo percorso execute_sql ha restituito due conferme scadute senza eseguire l'importazione; la migrazione transazionale, contenente anche DDL su tabelle temporanee, è stata poi applicata con successo tramite apply_migration. Il conteggio 543 è stato letto dal database dopo l'esecuzione.

## Casi riesaminati e ancora bloccati

L'audit `20261209_lineages44_blocked_review.json` registra cinque verifiche aggiuntive, senza abilitazione: Ciuffato dell'ondulato, Cannella del Bolborhynchus, Faded del Bourke, Coda Bianca della Tortora diamantina e Spangle del Kakariki. In particolare, la frase KBOF sull'origine nel Bourke appartiene a Marbled, non a Faded. Il ciuffo dell'ondulato non è trattato come il ciuffo letale del canarino. Non sono state inventate percentuali per diminuire il residuo.

Clienti non modificato. L'avviso di aggiornamento di Sviluppo viene attivato dopo il confronto integrale di index, service worker e file ospite pubblicati; la ricevuta separata registra l'esito finale.
