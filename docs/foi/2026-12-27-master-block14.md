# Standard FOI – blocco 14 – 27 dicembre 2026

Solo Sviluppo (Supabase OrniAlleva-Test-Ospiti). Ripresa verificata del commit c2dd0d894382cb8a1493f76a33718ddca4bda8f2. Database aggiornato e riletto; frontend e release 34.18.111 invariati. Clienti non modificato.

## Integrazioni effettive
- 50 taxa con metadata.foi_descriptive_inventory_block14_20261227: 7 prioritari o con fonte estera e 43 psittaciformi senza standard corrente, dei generi Alisterus, Amazona, Anodorhynchus, Aprosmictus, Ara e Aratinga, confrontati con l'elenco pubblico FOI delle specie con standard descrittivo. Assenza dall'indice NON equivale a inesistenza dello standard.
- Due nuovi record PARTIAL di organizzazione KBOF_BE, fonte src:kbof:oceanic-exotics:2023, 5 voci sintetiche per specie. Non sono standard FOI, né COM/OMJ. Scope UI FOI_GROUP_GRID_WITH_FOREIGN_DESCRIPTION, criteri foreign_federation_practical_summary; nessuna penalizzazione o punteggio attribuito. I dati sono sintesi fattuali in italiano, non riproduzioni della pubblicazione.
- Poephila personata (Diamante mascherato), pagina 8, e Emblema pictum (Diamante variopinto; Emblema picta nel documento), pagina 17.
- Entrambe le specie hanno griglia FOI EFI ordinaria già esistente, 5 voci e totale 100, collegata dal percorso frontend per taxon e fonte src:foi:efi:scheda-2026-09-07. Anche le griglie bianchi/apigmentati già esistenti sono rimaste inalterate. La presenza di una griglia non attesta l'ammissibilità espositiva di qualsiasi fenotipo.
- Nessun record FOI nuovo verificato. Non importare né equiparare le descrizioni estere a standard italiani.

## Fonti e limiti
- FOI elenco specie con standard: https://www.foi.it/ondulati-ed-altri-psittaciformi — conferma che molte specie sono giudicabili anche senza standard individuale. Forpus sclateri e xanthops, Northiella haematogaster narethae, Psephotus chrysopterygius e dissimilis risultano nominati.
- FOI indice 2026: https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026 — PDF Forpus_2025 e Northiella-Psephotus-Psephotellus_2025 elencati ma testo non recuperato.
- FOI EFI: https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini — Diamante Mascherato 2023 elencato, PDF non recuperato. Verbale OdG 11/02/2022, delibera 12/2021 CTN EFI: https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-11-febbraio-2022.html — approvazione per fenotipo classico e proposta di ratifica.
- KBOF indice: https://www.kbof.be/standaardeisen ; documento Oceanische Exoten 2023: https://www2.kbofonline.be/website_media/Standaardeisen/Exoten/5-2023-Standaardeisen_exoten_Oceanische_2023.pdf — testo consultato, screenshot PDF non accessibile, validità attuale non confermata.
- Sinonimo Emblema picta: https://www.fieldmuseum.org/taxonomy/2e206929-66fc-401a-982a-43a2b5ff1f70
- NBvV: https://www.nbvv.nl/tentoonstellingen-ee/standaardeisen/ — riferimenti per Psephotellus dissimilis, chrysopterygius e Northiella h. narethae 2014-2025 individuati, non riprodotti in app; sito limita riutilizzo nelle pubblicazioni. Forpus sclateri: riconoscimento non standard individuale. KBOF Forpus 2022 consultato, non contiene xanthops/sclateri.
- Restano da recuperare le edizioni FOI 2025/2023 e gli aggiornamenti dei documenti storici del blocco 13.

## Risultati database e collaudo
- 458 taxa attivi; 119 con almeno un record corrente, inclusi 2 nuovi riferimenti esteri, 339 senza record corrente: 25,98%.
- Copertura preesistente escludendo KBOF_BE: 117/458 (25,55%); nessun aumento di standard FOI verificati.
- 175 record correnti: 135 VERIFIED, 19 PARTIAL, 21 UNVERIFIED. 1.332 criteri correnti.
- 576 griglie ufficiali correnti, 4.069 campi correnti complessivi, 637 previsioni genetiche autorizzate.
- 11/11 controlli SQL passati: 50 taxa auditati; 2 riferimenti PARTIAL isolati; 10 criteri non numerici e senza AI; fonti presenti; nessun duplicato nel blocco; 2 griglie ordinarie FOI da 100 punti; 576 griglie; 4.069 campi; 637 previsioni; release attiva 34.18.111; copertura precedente invariata.
- Frontend index.html: obLoadStandardLibrary carica tutti i record non SUPERSEDED; obStandardScopeLabel riconosce FOI_GROUP_GRID_WITH_FOREIGN_DESCRIPTION; obRenderStandardJudging risolve le griglie EFI dalla specie e fonte ufficiale. Controllo statico, non collaudo browser autenticato.
- Per ripetere l'audit: select scientific_name, metadata->'foi_descriptive_inventory_block14_20261227' from ob_taxa where metadata ? 'foi_descriptive_inventory_block14_20261227'; 
- Per individuare le nuove schede: select * from ob_standard_versions where metadata->>'master_descriptive_block14'='2026-12-27';

## Prossimo obiettivo
Recuperare PDF FOI 2025/2023 o documentazione COM/OMJ con ambito specifico, distinguendo standard italiano verificato, edizioni storiche, riferimenti esteri e assenza di testo. Non attivare AI e non trasferire su Clienti.
