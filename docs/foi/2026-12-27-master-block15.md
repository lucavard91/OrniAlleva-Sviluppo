# Standard FOI – blocco 15 – 27 dicembre 2026

Solo Sviluppo. Baseline blocco 14: 119/458 taxa documentati, 175 record, 1332 criteri. Inseriti 10 riferimenti storici COM/OMJ (PARTIAL), 41 criteri descrittivi sintetici, tre fonti, senza modifiche a griglie, genetica, AI, Clienti o frontend. Nessuna dichiarazione di equivalenza FOI o validità vigente. Non raggiunta la dimensione auspicata di 50 specie per mancanza di ulteriori testi verificati nel blocco.

## Fonti e taxa
- https://www.cnjf.org/standards/standard2014fauneurV1.pdf — Standard COM/OMJ 2014, aggiornamento parziale CNJF agosto 2022: Carduelis citrinella pp.170–172 (nome storico Serinus citrinella), C. corsicana p.173 (nome storico Serinus citrinella corsica/corsicana; solo differenze esplicite), Fringilla montifringilla pp.166–169, Serinus serinus pp.174–176, Turdus merula pp.56–57, T. philomelos p.64, T. iliacus pp.72–73.
- https://www.eleveur-de-carduelines.com/PDF/standard%20fringillid%C3%A9s%202013.pdf — edizione 2012: Pinicola enucleator pp.145–146, Loxia curvirostra pp.133–135 (maschio: illustrazione, taglia dalla scheda femmina).
- https://www.ornithologies.fr/html/telecharger/pdf/standards/grosbeccassenoyauxsauvage.pdf — Coccothraustes coccothraustes pp.155–156, edizione non indicata.
- Testo indicizzato consultato, screenshot PDF non accessibili. Solo brevi sintesi fattuali del fenotipo ancestrale. Difetti descrittivi solo quando espressamente indicati, nessuna penalità numerica o esclusione. Non riprodotti testi integrali. Documenti FOI prioritari del blocco precedente ancora non recuperati.

## Integrazione e collaudo
- ob_standard_versions.metadata.master_descriptive_block15 = 2026-12-27, organization_id COM_OMJ, status PARTIAL, is_current indica record consultabile non edizione normativa vigente.
- Scope UI esistente FOI_GROUP_GRID_WITH_FOREIGN_DESCRIPTION; titolo esplicito COM/OMJ storico, criteri international_practical_summary. Collegamento tramite taxon e fonte griglia FOI EFI 2026 già presente.
- 12/12 verifiche SQL superate: 10 specie distinte, 41 criteri, isolamento internazionale, fonti/pagine, assenza punteggi o esclusioni inferiti e AI, assenza duplicati, 10 griglie ordinarie FOI da 100 punti, 576 griglie ufficiali, 4069 campi correnti, 637 previsioni genetiche, release 34.18.111 attiva, 119 specie preesistenti preservate.
- Risultato: 129/458 taxa con almeno un record (28,17%), 329 senza record. 185 record: 135 VERIFIED, 29 PARTIAL, 21 UNVERIFIED. 1373 criteri correnti. Copertura dei record precedenti al blocco 14 invariata 117/458 (25,55%).
- Nessun nuovo standard FOI verificato. Non eseguito collaudo browser autenticato; nessun cambio versione.
- Query per individuare il blocco: select * from ob_standard_versions where metadata->>'master_descriptive_block15'='2026-12-27';

## Residuo
Ricercare ulteriori fonti COM/OMJ per Carpodacus erythrinus e altri EFI mancanti; edizioni FOI Forpus, Northiella/Psephotus/Psephotellus 2025 e Diamante mascherato 2023; aggiornamenti archivi storici. Non trasferire su Clienti.
