# Standard FOI – blocco 18 – 27 dicembre 2026

Solo Sviluppo (OrniAlleva-Test-Ospiti). Ripresa blocco 17: 171 taxa con record, 227 record, 1477 criteri. Trattati 100 taxa: 7 nuove schede PARTIAL con 31 criteri fattuali, 93 confronti automatizzati del genere con l'indice pubblico FOI (non ricerca bibliografica individuale). Non conteggiare questi ultimi come nuove schede o assenza definitiva di standard. Nessuna modifica a Clienti, AI, genetica, frontend o griglie.

## Fonti
- KBOF e comitati ANBvV/AOB/NBvV/Parkieten Federatie, edizione gennaio 2014: https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_Psephotus_Psephotellus_en_Northiella_2014.pdf . Psephotus dissimilis (Psephotellus nel documento) pp.68–69, P. chrysopterygius (Psephotellus) pp.70–71, Northiella h. haematogaster pp.72–73, Northiella narethae (N. h. narethae nel testo storico) pp.74–75. Le descrizioni Northiella sono dichiarate principalmente di riconoscimento dalla fonte. Per narethae non importata la descrizione discordante delle spalle.
- KBOF Forpus edizione 2013: https://www.kbof.be/uploads/Standaardeisen/standaard_forpussen_versie_2013.pdf . F. xanthops pagina stampata 20 (PDF 21), F. spengeli (F. xanthopterygius spengeli nell'edizione) pagine 28–31. La descrizione è circoscritta al taxon storico e non estesa ad altre forme.
- KBOF 2019, fonte preesistente: https://www2.kbofonline.be/website_media/Standaardeisen/Parkieten/2019_beschijving_lorries_en_grote_parkieten_V1.0__.pdf , p.12 Psitteuteles goldiei, associato al record catalogo Psitteleutes goldie (Lorichetto di Goldie), grafia catalogo preservata.
- FOI elenco pubblico: https://www.foi.it/ondulati-ed-altri-psittaciformi ; indice documenti 2026: https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026 . Il primo conferma che esistono categorie senza standard individuale. Per il confronto automatizzato dei 93 taxa sono stati esclusi tutti i generi presenti nella lista e Pyrrhura/Myiopsitta (documenti nell'indice 2026), i taxa già trattati nei blocchi 14–17 e quelli con record corrente. Esito limitato al nome del genere nell'indice pubblico, sinonimi e ulteriori fonti da ricercare.
- Testo indicizzato leggibile; screenshot PDF non accessibili nei tentativi. Nessuna equivalenza FOI o validità vigente attestata, nessun punteggio o esclusione ricostruiti.

## Risultati
178/458 specie con almeno un record (38,86%), 280 senza record. 234 record correnti, 135 VERIFIED, 78 PARTIAL, 21 UNVERIFIED; 1508 criteri. 373/458 taxa con record o almeno un riscontro registrato nei blocchi 14–18 (81,44%), 85 senza record né riscontro dei blocchi indicati. Non è percentuale di completamento degli standard.
14/14 verifiche SQL passate: 7 taxa, 31 criteri, isolamento estero, 3 fonti e pagine, no AI/penalità/esclusione inferiti, no duplicati, 7 griglie ordinarie FOI da 100 punti, 100 taxa trattati, 93 soli riscontri, 576 griglie ufficiali, 4069 campi correnti, 637 previsioni genetiche, release 34.18.111 attiva e 171 specie precedenti preservate.
Nessun collaudo browser autenticato, nessun nuovo standard FOI vigente verificato.

## Residuo
Forpus sclateri e PDF FOI 2025 Forpus/Psephotus-Northiella, Diamante mascherato FOI 2023 e altre edizioni aggiornate. Migliorare i record parziali, cercare fonti specifiche delle specie senza record, controllare sinonimi, non equiparare il censimento alla copertura descrittiva. Nessun trasferimento su Clienti.

Query:
- select * from ob_standard_versions where metadata->>'master_descriptive_block18'='2026-12-27';
- select scientific_name,metadata->'foi_descriptive_inventory_block18_20261227' from ob_taxa where metadata ? 'foi_descriptive_inventory_block18_20261227';
