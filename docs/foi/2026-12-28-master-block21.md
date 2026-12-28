# Standard FOI – blocco 21 – 28 dicembre 2026

Solo Sviluppo, progetto OrniAlleva-Test-Ospiti. Baseline blocco 20: 187/458 taxa con record, 243 record, 1546 criteri. Inseriti due riferimenti NBvV parziali relativi al fenotipo ancestrale (16 criteri), ampliati tre riferimenti KBOF preesistenti (9 criteri). Totale +25. Nessun censimento ripetuto e nessuna nuova attestazione FOI vigente.

## Fonti
- NBvV, Standaard Chinese dwergkwartel, 2015–2020: https://www.nbvv.nl/wp-content/uploads/standaard-chinese-dwergkwartel-2015-2020.pdf pp.7–10, Synoicus chinensis (Excalfactoria chinensis nel documento). Fonte src:nbvv:chinese-quail:2015-2020. Taglia, forma, portamento, piumaggio, condizione, testa/becco/arti, dimorfismo e disegno.
- NBvV, Japanse kwartels, 1993–2020: https://www.nbvv.nl/wp-content/uploads/Japanse-kwartels-1993-2020.pdf pp.5–8, Coturnix japonica (Coturnix c. japonica nel documento). Fonte src:nbvv:japanese-quail:1993-2020. Taglia, forma, portamento, piumaggio, condizione, becco/arti, dimorfismo e stagionalità. Le mutazioni non sono state importate.
- KBOF, Beschrijving lori’s en grote parkieten: https://www2.kbofonline.be/website_media/Standaardeisen/Parkieten/2019_beschijving_lorries_en_grote_parkieten_V1.0__.pdf pp.3,6,7. Fonte preesistente src:kbof:lories-parakeets:2019. Tre supplementi ciascuno su Chalcopsitta atra, Chalcopsitta duivenbodei e Chalcopsitta sintillata (scintillata nel documento). Conservati ambiti delle sottospecie e record preesistenti, grafia catalogo invariata.
- Testo dei PDF consultato; tentativi di screenshot non riusciti. Sintesi fattuali, nessuna trascrizione integrale. Nessuna equivalenza FOI, validità vigente o penalità numerica attribuita. Documenti FOI prioritari non recuperati integralmente.

## Esito e collaudo
189/458 taxa con record (41,27%), 269 senza record. 245 record correnti, 135 VERIFIED, 89 PARTIAL, 21 UNVERIFIED; 1571 criteri. 15/15 verifiche SQL superate dopo correzione di una parentesi nella query di collaudo: 2 taxa, 16 criteri nuovi, 9 supplementi su 3 schede, 25 descrizioni non vuote, isolamento estero, fonti e pagine, no AI/penalità/esclusioni inferite, no duplicati, 2 griglie FOI ordinarie da 100 punti, 576 griglie ufficiali, 4069 campi correnti, 637 previsioni genetiche, release 34.18.111 attiva, 187 specie precedenti preservate e fonte per ogni nuovo criterio. Nessun collaudo browser autenticato. Nessuna modifica Clienti, AI, genetica, frontend o griglie.
Query di ripresa:
- select * from ob_standard_versions where metadata->>'master_descriptive_block21'='2026-12-28';
- select * from ob_standard_criteria where metadata->>'master_descriptive_supplement_block21'='2026-12-28';

Residuo: 269 taxa senza record e 110 record parziali/non verificati. Proseguire con fonti descrittive effettive e standard FOI aggiornati, non con ulteriori censimenti. Non trasferire su Clienti.
