# MASTER FOI 100 – blocco 3 (24/12/2026)

Executed on Sviluppo, then Clienti, with readback:
- 8 active Taeniopygia guttata Charcoal exhibition variants linked to verified FOI source records: base Grigio/Bruno to FOI_EFI_2025; six combinations to FOI_EFI_2026. Recognition/publication only; no genetic or AI scoring changes. Official publication: https://www.foi.it/news/nuovi-standard-efi.html ; ratification: https://www.foi.it/verbali/consiglio-direttivo-federale/verbale-cdf-11-novembre-2025.html .
- Original archived FOI PDF EFI_Estrildidi_Fringillidi_Ibridi_2026_09_07(1).pdf, page 1, visually inspected. Actual form: Struttura 25, Colore 25, Disegno 25, Piumaggio 15, Portamento-Condizioni 10; white/apigmented merge colour/design 50. Printed form differs from earlier proposed redistribution; no numerical changes. 71 ordinary and 71 white templates in each DB matched exactly; stored metadata.master_foi_form_check_20261224.
- Three PARTIAL standards updated with scoped review metadata: Diamante Mandarino (Charcoal recognition, form), Organetto (form and 2027 ring change Y to B for rostrata/islandica only, https://www.foi.it/circolari/circolare-n-3-2026.html), Canarini di Colore (OdG approval 6 Feb 2026, https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-del-6-febbraio-2026.html ; ratification/publication of full revised criteria not confirmed). All three stay PARTIAL. No claim of full descriptive verification or AI numerical readiness.
- Final readback on both: 3 partial reviews, 8 linked Charcoal variants, 142 exact form checks, 637 genetic authorizations, zero genetic queue. No app version bump; no UI or persistence end-to-end testing.

## Repeatable exact-form audit
```sql
with a as (
 select t.id,t.metadata->>'grid_code' code,
 jsonb_agg(jsonb_build_array(f.criterion_name,f.official_max) order by f.sort_order) grid
 from ob_judging_sheet_templates t
 join ob_judging_sheet_fields f on f.template_id=t.id
 where t.is_current and t.official_sheet and t.source_id='src:foi:efi:scheda-2026-09-07'
 group by t.id
)
select code,count(*) n,count(*) filter(where
 (code='EFI_STANDARD' and grid='[["Struttura",25],["Colore",25],["Disegno",25],["Piumaggio",15],["Portamento - Condizioni",10]]'::jsonb)
 or (code='EFI_WHITE' and grid='[["Struttura",25],["Colore e Disegno",50],["Piumaggio",15],["Portamento - Condizioni",10]]'::jsonb)
) exact_matches from a group by code;
```

Open: full individual descriptive documents, FOI/COM/OMJ comparison, remaining group-only standards, actual subject route and persistence/browser/genealogy tests.
