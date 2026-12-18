# MASTER-100 — blocco V34.18.93 (18 dicembre 2026)

Ambiente esclusivo: Sviluppo, progetto pystaqeovjgbfmraaxnl. Versione applicativa invariata. Commit applicativo di partenza: 789939f4d930e6217b9f9a610fea015e2d077aa2.

## Risoluzioni effettive

Sono state registrate tre classificazioni genetic_management_v1 NON_CALCOLABILE, rivedibili, con previsione disabilitata. Non sono nuove abilitazioni. I precedenti campi di modello sono conservati in genetic_management_prior_model_v1; le tre regole sono PARTIAL, senza offspring_rule e senza autorizzazione al calcolo.

- Agapornis fischeri — Ciuffato (e8c162f6-930d-4d2d-a5d8-992d7d69db60): descrizione degli incroci Epil e interpretazione multifattoriale con espressione dominante incompleta nel Compendium 2016, citato in https://aviculturist.org/birds/fischers-lovebird/the-mutations-and-which-are-really-fischers ; il modello non consente percentuali validate.
- Agapornis roseicollis — Ciuffato (9dbaea0c-012a-4456-ac83-41671c7553cd): resoconto di test storici e classificazione multifattoriale senza formula predittiva: https://africanlovebirdbreedingtips.blogspot.com/2024/10/crested-agapornis-roseicollis.html .
- Agapornis roseicollis — Pezzato Progressivo (207421ef-34e9-4113-96ab-17532641b49f): il Compendium descrive Mottle occasionale e multifattoriale nella specie, mentre AGASSCOM indica recessivo. Non assimilare a pezzato recessivo stabile. https://aviculturist.org/birds/rosy-faced-lovebird/how-the-colour-genetics-work ; https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-1-agapornis-roseicollis/ .

Riferimento trasversale: elenco di simboli di Dirk Van den Abeele, MUTAVI 29/07/2019, copia indicizzata https://ru.scribd.com/document/485276121/symbols (crested multifattoriale dominante e mottle multifattoriale). Il testo del Compendium non è stato consultato direttamente; alcune fonti sono sintesi indicizzate. Classificazioni rivedibili, non dichiarazioni di impossibilità genetica assoluta.

## Altri 20 casi sottoposti a triage (nessuna abilitazione)

- A. fischeri: Faccia Arancio, Grigio. La sintesi 2026 di KinBird riferisce un aggiornamento OGVZW 17/08/2025 per orange face AR, ma la pagina integrale recuperata presenta ancora una diversa interpretazione del locus. Recuperare fonte primaria: https://lovebirdgenetics.com/blog/yellow-face-lovebird-genetics/ . Grigio/Slaty: non risolta l'identità.
- A. roseicollis: Quartz, Snowy, Violet Tipo 2, Blu, Occhi Rossi. Tabella AGASSCOM già nota; non risolve identità o linee. Mantenere blocchi precedenti.
- N. elegans: Opalino, Pallid, Viola. Il gruppo specialistico non dimostra linee specifiche con ereditarietà certa: https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet .
- N. petrophila: Cannella, Fallow. Presenza riportata come probabile, non segregazione dimostrata: https://www.neophemastudiegroep.com/de-neophemasoorten/rotsparkiet .
- P. eupatria: Fattore Scuro, Opalino, Pezzato Dominante, Pezzato Recessivo. Identità e segregazione specifiche ancora da risolvere. https://www.psittacula-world.com/EN/Mutations/P-eupatria.htm ; https://www.neornilab.be/it/analisi/psittacula-eupatria-parrocchetto-alessandrino .
- Bolborhynchus lineola: Cannella. Presenza europea riferita, ereditarietà non provata dalla fonte consultata: https://linniesociety.org/about-linnies/colors/ .
- Pyrrhura molinae: Fattore Scuro. Non confondere Violet e Dark. Standard NBvV distingue le due voci, ma non basta per autorizzare il caso.
- Amadina fasciata: Grigio; Amadina erythrocephala: Pastello. Nessun nuovo modello verificabile. Non classificare come non calcolabile per la sola mancanza di fonti.

## Verifiche effettive

Query post-modifica: tre regole bloccate, tre classificazioni presenti, zero sovrapposizioni fra classificati non calcolabili e autorizzati. Eseguita la funzione originale v239ManagementCounts estratta da index.html (righe 13111-13118) con l'inventario effettivo di Supabase: 6/6 asserzioni superate (totale, disponibili, esclusi, gestiti, aperti, esclusi non autorizzati). Nessun test browser/iPhone eseguito.

| Contatore | Prima | Dopo |
|---|---:|---:|
| Totali | 710 | 710 |
| Superate | 25 | 25 |
| Attive | 685 | 685 |
| Calcolabili | 572 | 572 |
| Non calcolabili documentate | 8 | 11 |
| Gestite | 580 | 583 |
| Aperte | 105 | 102 |
| Copertura calcolabile | 83,50% | 83,50% |
| Copertura complessiva | 84,67% | 85,11% |

L'app legge genetic_management_v1 dinamicamente; non necessario modificare codice o aumentare versione per questa correzione di dati. Nessuna modifica Clienti, nessuna nuova versione applicativa, nessun rilascio V34.18.94. Prossimo obiettivo: nuove evidenze positive per sbloccare associazioni calcolabili, non ripetere i medesimi controlli.
