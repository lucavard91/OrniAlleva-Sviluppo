# Standard FOI – blocco 20 – 28 dicembre 2026

Solo Sviluppo, progetto OrniAlleva-Test-Ospiti. Baseline blocco 19: 181/458 taxa con record, 237 record, 1521 criteri. Inseriti 6 riferimenti PARTIAL con 22 criteri; 3 criteri supplementari su Carpodacus erythrinus, totale +25. Nessun nuovo censimento o placeholder.

## Fonti effettivamente consultate
- KBOF 2023, Asian exotics: https://www2.kbofonline.be/website_media/Standaardeisen/Exoten/4-2023-Standaardeisen_exoten_Azie_2023.pdf p.14, Chloris ambigua (Carduelis ambigua, maschio); fonte src:kbof:asian-exotics:2023.
- NBvV 2008–2024: https://www.nbvv.nl/wp-content/uploads/uitheemse-sijsen-en-groenlingen-2008-2024.pdf, Spinus notatus (notata) pp.36–37, Spinus xanthogastrus (xanthogastra) pp.40–41, Spinus tristis p.44, Chloris sinica pp.56–57. Fonte src:nbvv:exotic-siskins-greenfinches:2024. Spinus tristis è una voce di riconoscimento, non uno standard completo. Nessuna tabella di mutazioni riprodotta.
- NBvV 2008–2020: https://www.nbvv.nl/wp-content/uploads/Forpus-dwergpapegaaien-overige-soorten-2008-2020.pdf pp.44–45, Forpus sclateri. Fonte preesistente NBVV_FORPUS_OTHER_2020. La fonte dichiara espressamente che la descrizione è una guida, non uno standard individuale. Classificato come SPECIES_RECOGNITION_ONLY e titolo non standard.
- KBOF 2017: https://www2.kbofonline.be/website_media/Standaardeisen/Europese/2017-standaard_Europese-V1_0.pdf pagina PDF 59, Roodmus (Carpodacus erythrynus nel documento): taglia, forma, portamento e due difetti espliciti. Fonte src:kbof:european-birds:2017 attribuita ai singoli criteri supplementari; precedente riferimento COM/OMJ preservato e status PARTIAL invariato.
- Indice ufficiale FOI https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026 conferma Forpus 2025 e altri documenti elencati, ma non è stato possibile recuperarne il testo. Anche la scheda FOI Diamante mascherato rimane da recuperare.
- Testo indicizzato leggibile. Tentativi di screenshot PDF non riusciti. Sintesi fattuali brevi, nessuna trascrizione integrale. Nessuna attribuzione di equivalenza FOI o vigenza, nessun punteggio o esclusione inferiti. Le due guide sono esplicitamente marcate non standard; le altre quattro sono descrizioni federali estere parziali.

## Risultati
187/458 taxa con almeno un record (40,83%), 271 senza record. 243 record: 135 VERIFIED, 87 PARTIAL, 21 UNVERIFIED. 1546 criteri. 14/14 test SQL passati: 6 taxa, 25 criteri, riferimenti parziali, distinzione 4 descrizioni/2 guide, fonti e pagine, no AI/penalità/esclusioni inferite, no duplicati, 6 griglie ordinarie FOI da 100 punti, 3 supplementi Carpodaco con fonte autonoma, 576 griglie ufficiali, 4069 campi correnti, 637 previsioni genetiche, release 34.18.111 attiva e 181 specie precedenti preservate. Nessun nuovo standard FOI verificato. Nessuna modifica Clienti, AI, genetica, frontend o griglie; nessun collaudo browser autenticato.

Query:
- select * from ob_standard_versions where metadata->>'master_descriptive_block20'='2026-12-28';
- select * from ob_standard_criteria where metadata->>'master_descriptive_supplement_block20'='2026-12-28';

Residuo: 271 taxa senza record; 87 PARTIAL e 21 UNVERIFIED (record). Priorità alla ricerca dei testi FOI vigenti e al completamento delle descrizioni esistenti, evitando ulteriori censimenti. Non trasferire su Clienti.
