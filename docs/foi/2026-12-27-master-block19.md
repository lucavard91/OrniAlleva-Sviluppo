# Standard FOI – blocco 19 – 27 dicembre 2026

Solo Sviluppo, progetto OrniAlleva-Test-Ospiti. Baseline blocco 18: 178/458 taxa con record, 234 record, 1508 criteri. Trattati gli ultimi 85 taxa non ancora documentati o marcati nei blocchi 14–18: 3 nuovi riferimenti PARTIAL, 13 criteri, 82 riscontri preliminari. Non si tratta di 85 standard verificati.

## Fonti e integrazioni
- COM/OMJ, archivio ospitato dalla federazione spagnola: https://com-espana.org/docs/estandar-OMJ-COM-fauna-europea_FR.pdf#page=99 . Carpodacus erythrinus, pagine stampate 98–99, caratteri cromatici distinti per maschio e femmina, data dell'edizione non confermata. Fonte src:com-omj:fauna-europea:espana-archive. L'indice CNJF COM/OMJ 2014 aggiornato parzialmente nel 2022 https://www.cnjf.org/standards/standard2014fauneurV1.pdf indica le schede alle pp.283 e 285, ma il testo non è stato recuperato. Nessuna equivalenza fra edizioni dichiarata.
- AOB/KBOF/NBvV 2017, fonte preesistente src:kbof-aob-nbvv:pyrrhura:2017: https://www2.kbofonline.be/website_media/Standaardeisen/Parkieten/2017_Internationale__Standaard__pyrrhura_versie_1_0.pdf p.48, Pyrrhura melanura pacifica e P. m. chapmani. Rango storico esplicito, solo caratteristiche riportate. Nomenclatura confrontata con https://avibase.bsc-eoc.org/species.jsp?avibaseid=97CCB702 e https://avibase.bsc-eoc.org/species.jsp?avibaseid=7A63878487BCF2AC&lang=EN ; pacifica riconosciuta specie da BirdLife https://datazone.birdlife.org/species/factsheet/choco-parakeet-pyrrhura-pacifica . Per chapmani non affermata validità universale del rango di specie. Non modificato il catalogo tassonomico.
- Indici ufficiali FOI: https://www.foi.it/ondulati-ed-altri-psittaciformi (riconoscimento anche di specie senza standard), https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026 e https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini . Testi dei PDF letti dove accessibili; screenshot non riusciti. Nessun nuovo standard FOI vigente verificato.
- Riscontri preliminari: 51 generi non nominati nell'indice pubblico FOI, 18 taxa con documento di genere indicizzato ma contenuto specifico da recuperare, 12 EFI senza titolo specifico nell'indice, 1 possibile duplicato grafico Psitteleutes iris / Psitteuteles iris da verificare. Nessuna affermazione di assenza assoluta di standard; non sono ricerche individuali esaustive. Non fusi i record.

## Risultato
458/458 taxa con record o riscontro preliminare; 181/458 con almeno un record (39,52%), 277 senza descrizione. 237 record correnti, 135 VERIFIED, 81 PARTIAL, 21 UNVERIFIED; 1521 criteri. 15/15 verifiche SQL passate: tre taxa, 13 criteri, riferimenti storici isolati, due fonti e pagine, no AI/penalità/esclusioni inferite, no duplicati nuovi, tre griglie ordinarie FOI da 100 punti, 85 taxa trattati, 82 riscontri non descrittivi, 576 griglie ufficiali, 4069 campi correnti, 637 previsioni genetiche, release 34.18.111 attiva, 178 specie preesistenti preservate, 458 taxa censiti o documentati.
Clienti, frontend, AI e genetica non modificati. Nessun collaudo browser autenticato.

## Residuo
Non ripetere censimenti per gonfiare la copertura. Cercare descrizioni effettive per 277 taxa mancanti e verificare 81 PARTIAL e 21 UNVERIFIED (conteggi record, non taxa distinti), priorità ai PDF FOI 2025 e Diamante mascherato 2023; accertare sinonimi e vigenza delle fonti. Separare standard ufficiali, riferimenti storici, schede di giudizio generiche e stato delle fonti.
Query di ripresa:
- select * from ob_standard_versions where metadata->>'master_descriptive_block19'='2026-12-27';
- select scientific_name,metadata->'foi_descriptive_inventory_block19_20261227' from ob_taxa where metadata ? 'foi_descriptive_inventory_block19_20261227';
