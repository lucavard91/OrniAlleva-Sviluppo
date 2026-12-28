WITH doc AS (
 SELECT id,taxon_id,metadata->'foi_italia_colour_block36' AS m FROM public.ob_standard_versions
 WHERE is_current AND source_id='src:foi:canarini-colore:2024' AND metadata?'foi_italia_colour_block36'
), fields AS (
 SELECT c.id,c.metadata->'foi_italia_pages_block36' AS m FROM doc JOIN public.ob_standard_criteria c ON c.standard_version_id=doc.id
 WHERE NOT c.ai_enabled AND NOT c.numeric_scoring_enabled AND c.metadata#>>'{foi_italia_review,state}'='FOI_CRITERION_REVIEW_REQUIRED'
 AND c.metadata?'foi_italia_pages_block36'
), profiles AS (
 SELECT d.taxon_id,p->>'name' name,p->>'grid' code,p->'keys' AS keys FROM doc d CROSS JOIN LATERAL jsonb_array_elements(d.m->'profiles') p
), keys AS (
 SELECT p.name,p.code,x AS k FROM profiles p CROSS JOIN LATERAL jsonb_array_elements_text(p.keys) x
)
SELECT (SELECT count(*)=17 AND count(DISTINCT m->>'key')=17 FROM fields) AS criteri,
 (SELECT count(*) FROM fields WHERE m->>'previous' IS NOT NULL) AS revisioni,
 (SELECT count(DISTINCT name) FROM profiles) AS percorsi,
 (SELECT count(*) FROM keys) AS collegamenti,
 (SELECT count(*) FROM keys LEFT JOIN fields ON m->>'key'=k WHERE id IS NULL) AS mancanti,
 (SELECT count(*)-count(DISTINCT (name,k)) FROM keys) AS duplicati,
 (SELECT count(*) FROM profiles p WHERE (SELECT count(*) FROM public.ob_judging_sheet_templates t WHERE
 t.is_current AND t.taxon_id=p.taxon_id AND t.source_id='src:foi:canarini-colore:scheda-2026' AND t.official_sheet
 AND t.metadata->>'grid_code'=p.code AND t.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED')<>1) AS griglie_errate,
 (SELECT count(*) FROM profiles p JOIN public.ob_exhibition_variants v ON v.taxon_id=p.taxon_id AND v.name=p.name AND v.active) AS varianti_colore;
