# Standard FOI – blocco 17 – 27 dicembre 2026

Solo Sviluppo, progetto OrniAlleva-Test-Ospiti. Baseline blocco 16: 149/458 specie documentate, 205 record, 1433 criteri. Inseriti 22 riferimenti esteri PARTIAL, 44 voci fattuali (taglia e caratteri cromatici), 28 riscontri del solo indice FOI. Nessun nuovo standard FOI vigente verificato. is_current indica record consultabile non vigenza documentale. Nessuna modifica di frontend, AI, genetica, griglie o Clienti.

## Fonti
- Pyrrhura, versione 1.0, 2017, giudici AOB, KBOF e NBvV: https://www2.kbofonline.be/website_media/Standaardeisen/Parkieten/2017_Internationale__Standaard__pyrrhura_versie_1_0.pdf (nuova fonte src:kbof-aob-nbvv:pyrrhura:2017, ospitata KBOF; non COM/OMJ). Specie e pagine: cruentata 7–9, perlata 45, lepida lepida 46, melanura melanura 47, rupicola sandiae 49–50, egregia egregia 53, rhodocephala 56–57, hoffmanni hoffmanni 60, picta 62–63, roseifrons roseifrons 66, leucotis 69–70, griseipectus 72–73, pfrimeri 75–76, emma 77–78. Sottospecie dichiarate; non equiparate a tutte le forme. Pacif﻿ica e chapmani non importate a causa del rango storico differente; altre voci senza descrizione non importate.
- KBOF 2019, fonte preesistente src:kbof:lories-parakeets:2019: https://www2.kbofonline.be/website_media/Standaardeisen/Parkieten/2019_beschijving_lorries_en_grote_parkieten_V1.0__.pdf . Psitteuteles iris iris pp.13–14, Eos bornea bornea p.15, Trichoglossus haematodus p.19, T. rubritorquis p.20, Loriculus vernalis p.25, L. philippensis philippensis (maschio) p.26, Poicephalus senegalus senegalus p.31, P. meyeri meyeri p.34.
- Indice KBOF: https://www.kbof.be/standaardeisen .
- Indice pubblico FOI: https://www.foi.it/ondulati-ed-altri-psittaciformi . 28 taxa dei generi Charmosyna, Coracopsis, Cyanopsitta, Deroptyus, Enicognathus, Geoffroyus, Glossopsitta, Hapalopsittaca; confrontati con la lista pubblica consultata, non ricerca esaustiva e non prova di assenza di standard. L'indice 2026 FOI elenca anche il documento Pyrrhura 2025, testo non recuperato; non equiparare le edizioni.
- Testo PDF indicizzato consultato, tentativi di screenshot non riusciti. Nessuna riproduzione integrale né inferenza di penalità, esclusioni o punteggi. Per verificare edizioni vigenti occorrono documenti originali leggibili.

## Esito e collaudo
171/458 taxa con almeno un record (37,34%), 287 senza record. 227 record correnti, 135 VERIFIED, 71 PARTIAL, 21 UNVERIFIED; 1477 criteri. 14/14 controlli SQL passati: 22 taxa distinti, 44 criteri, isolamento estero, fonti e pagine, no AI o punteggio/esclusione inferiti, no duplicati, 22 griglie ordinarie FOI da 100 punti, 50 taxa trattati, 28 riscontri indice, 576 griglie ufficiali, 4069 campi correnti, 637 previsioni genetiche, release 34.18.111 attiva e 149 specie precedenti preservate. Nessun collaudo browser autenticato; collegamento griglie tramite percorso preesistente per taxon/fonte, non equivalenza dei testi.

Query di ripresa:
- select * from ob_standard_versions where metadata->>'master_descriptive_block17'='2026-12-27';
- select scientific_name,metadata->'foi_descriptive_inventory_block17_20261227' from ob_taxa where metadata ? 'foi_descriptive_inventory_block17_20261227';

Prossimo blocco: FOI/COM/OMJ prima delle fonti estere, recuperare testi aggiornati e completare descrizioni parziali, mantenere separate copertura bibliografica e standard verificati. Non trasferire su Clienti.
