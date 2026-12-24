# MASTER FOI 100 — blocco 2, 24 dicembre 2026

## Correzioni database eseguite e verificate
- Sviluppo prima, poi Clienti: template canonico Bossu Belga c1ad6124-25cd-43b0-9ecc-c35b2d9c61a9. Corrette le due etichette: Piumaggio (10), Zampe/Coda (5), come deliberato da FOI. Scala 40/25/15/10/5/5 = 100. Identificativi dei campi preservati, vecchie etichette in metadata. Nessuna scheda storica collegata ai due template prima dell'intervento. In Clienti archiviato (is_current=false, nessuna cancellazione) il duplicato 51c903fc-a083-4e90-a5f4-63dedd99dd2a, già inattivo in Sviluppo.
- 21 standard UNVERIFIED aggiornati in metadata.master_foi_coverage_20261224 con i riferimenti a 27 griglie ufficiali generali (15 psittaciformi, 6 EFI). Nessuna promozione dello standard descrittivo né attivazione AI.
- Fonti: https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-23-settembre-2022.html ; https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-e-ccttnn-del-19-marzo-2024-1083.html ; https://www.foi.it/schede-di-giudizio . Il PDF originale Bossu non era direttamente accessibile nella sessione: correzione basata sulla delibera e conferma FOI, verifica visiva del modulo ancora da fare.

## Risultati query post-intervento (identici sui due ambienti)
- 698 modelli correnti, 576 ufficiali, 576 passano il controllo statico delle griglie, zero privi di source_id, un solo Bossu corrente.
- 458 taxa attivi con almeno una griglia ufficiale collegata: 383 psittaciformi, 71 EFI, 3 canto, 1 canarini. Copertura per taxon, NON per ogni fenotipo; i canarini da canto hanno routing per taxon anziché breed_id.
- 159 standard correnti: 135 VERIFIED, 3 PARTIAL, 21 UNVERIFIED (ora documentati come riferimenti di gruppo con griglia presente). Non equivale alla copertura descrittiva completa del catalogo. I tre parziali restano Canarini di Colore, Organetto, Diamante Mandarino. Fonti ufficiali da approfondire: https://www.foi.it/news/nuovi-standard-efi.html (08/04/2026); https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-del-6-febbraio-2026.html .
- Genetica invariata: 637 autorizzazioni e 0 coda pendente.
- Nessun cambiamento a index.html, nessun incremento versione. Collaudo browser, salvataggio, genealogia, riconoscimento di ogni varietà e confronto descrittivo integrale ancora aperti.

## Controllo ripetibile
```sql
select count(*) as current_templates, count(*) filter(where official_sheet) as official_templates,
 count(*) filter(where official_sheet and source_id is null) as missing_source
from ob_judging_sheet_templates where is_current;

select a.group_code, count(*) as active_taxa, count(*) filter(where exists(
 select 1 from ob_judging_sheet_templates t where t.taxon_id=a.id and t.is_current
 and t.organization_id='FOI' and t.official_sheet and t.status='VERIFIED' and t.source_id is not null
)) as taxa_with_official_grid
from ob_taxa a where a.active group by 1;

select t.id, count(f.id) as fields, sum(f.official_max) as total,
 jsonb_agg(jsonb_build_array(f.criterion_name,f.official_max) order by f.sort_order) as grid
from ob_judging_sheet_templates t join ob_judging_sheet_fields f on f.template_id=t.id
where t.is_current and t.breed_id='725e9bc8-58df-44cf-b410-c96d6b6cd27f' group by t.id;
```
