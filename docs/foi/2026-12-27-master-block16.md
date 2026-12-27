# Standard FOI – blocco 16 – 27 dicembre 2026

Solo Sviluppo, Supabase OrniAlleva-Test-Ospiti. Baseline blocco 15: 129/458 taxa documentati, 185 record, 1373 criteri. 50 taxa trattati: 20 nuove schede PARTIAL con 60 voci descrittive fattuali, 30 riscontri dell'indice pubblico FOI senza inserimento di standard. Nessuna attestazione di assenza assoluta di standard, equivalenza FOI o validità vigente. Fonti estere isolate mediante organization_id KBOF_BE e scope UI FOI_GROUP_GRID_WITH_FOREIGN_DESCRIPTION. I dati di sottospecie restano esplicitamente circoscritti a queste, non a tutte le forme.

## Fonti
- https://www2.kbofonline.be/website_media/Standaardeisen/Exoten/2-2023-Standaardeisen_exoten_Afrika_2023.pdf — KBOF 2023: Uraeginthus angolensis p.4, bengalus p.5, cyanocephalus p.6, Granatina granatina p.7, ianthinogaster p.8 (Uraeginthus nel documento), Crithagra leucopygia p.30, flaviventris p.31, mozambica p.32, sulphurata p.33 (Serinus nel documento).
- https://www2.kbofonline.be/website_media/Standaardeisen/Exoten/7-2023-Standaardeisen_exoten_lonchuras_2023.pdf — Lonchura castaneothorax p.12, non sharpei.
- https://www2.kbofonline.be/website_media/Standaardeisen/Exoten/3-2023-Standaardeisen_exoten_Amerika_2023.pdf — Spinus atratus p.20 (atrata nel documento).
- https://www2.kbofonline.be/website_media/Standaardeisen/Parkieten/2019_beschijving_lorries_en_grote_parkieten_V1.0__.pdf — Chalcopsitta atra atra p.3, C. duivenbodei dubois p.6, C. scintillata scintillata p.7 (grafia catalogo sintillata conservata), C. cardinalis p.9, Eos cyanogenia p.10, Lorius garrulus garrulus p.11, Loriculus galgulus p.28, Cyanoliseus patagonus patagonus p.29, Aratinga solstitialis pp.48–49.
- Indice federazione belga https://www.kbof.be/standaardeisen ; nomenclatura di Crithagra leucopygia e mozambica: https://www.gbif.org/taxon/6BGMQ e https://www.gbif.org/taxon/6BGMD.
- Indice FOI https://www.foi.it/ondulati-ed-altri-psittaciformi : 30 taxa non ancora documentati dei generi Aratinga, Bolbopsittacus, Brotogeris, Cacatua, Callocephalon e Calyptorhynchus selezionati in ordine alfabetico, esclusi quelli già marcati nel blocco 14; confronto con l'indice, non ricerca esaustiva internazionale.
- PDF KBOF consultati in testo indicizzato; screenshot non accessibili, pertanto riferimenti parziali. Solo sintesi brevi, nessuna trascrizione integrale. Non recuperate le edizioni FOI prioritarie.

## Risultati
149/458 specie con almeno un record consultabile (32,53%), 309 senza record. 205 record correnti (135 VERIFIED, 49 PARTIAL, 21 UNVERIFIED), 1433 criteri. Nessun nuovo standard FOI verificato. 14/14 verifiche SQL passate: 20 taxa, 60 criteri, isolamento estero, 4 fonti e pagine, nessuna AI/penalità/esclusione inferita, nessun duplicato, 20 griglie FOI ordinarie da 100 punti, 50 taxa trattati, 30 soli riscontri indice, 576 griglie, 4069 campi correnti, 637 previsioni genetiche, release 34.18.111 attiva, 129 specie preesistenti preservate. Frontend non modificato; nessun collaudo browser autenticato. Clienti non modificato.

Query di ripresa:
- select * from ob_standard_versions where metadata->>'master_descriptive_block16'='2026-12-27';
- select scientific_name,metadata->'foi_descriptive_inventory_block16_20261227' from ob_taxa where metadata ? 'foi_descriptive_inventory_block16_20261227';

Prossimo blocco: cercare ulteriori documenti FOI, COM/OMJ, fonti estere e testi delle specie prioritarie. Separare copertura delle descrizioni da verifica della vigenza e dal censimento di fonti non trovate. Non trasferire su Clienti prima del collaudo.
