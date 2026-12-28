WITH docs AS (
 SELECT v.id,v.taxon_id,v.metadata,s.organization_id,v.status
 FROM public.ob_standard_versions v JOIN public.ob_sources s ON s.id=v.source_id
 WHERE v.is_current AND v.metadata?'foi_italia_pdf_block35'
), fields AS (
 SELECT c.* FROM public.ob_standard_criteria c JOIN docs d ON d.id=c.standard_version_id
), notices AS (
 SELECT t.taxon_id FROM public.ob_judging_sheet_templates t WHERE t.is_current AND t.official_sheet
 AND t.metadata#>>'{foi_italia_gap_block35,state}'='NO_INDIVIDUAL_TEXT_IN_EDITION'
)
SELECT (SELECT count(DISTINCT taxon_id) FROM docs)=24 AS taxa,
 (SELECT count(*)=24 AND bool_and(organization_id='FOI' AND status='PARTIAL' AND metadata#>>'{foi_italia_review,state}'='FOI_SOURCE_REVIEW_REQUIRED') FROM docs) AS fonti,
 (SELECT count(*)=140 AND count(DISTINCT (standard_version_id,sort_order))=140 AND bool_and(length(trim(ideal))>0 AND NOT ai_enabled AND NOT numeric_scoring_enabled AND official_max IS NULL AND metadata#>>'{foi_italia_review,state}'='FOI_CRITERION_REVIEW_REQUIRED') FROM fields) AS criteri,
 (SELECT count(DISTINCT taxon_id)=10 FROM notices) AND NOT EXISTS (SELECT FROM notices n JOIN docs d USING(taxon_id)) AS avvisi,
 (SELECT count(*) FROM fields WHERE exclusions IS NOT NULL) AS non_giudizio,
 NOT EXISTS (SELECT FROM docs d WHERE NOT EXISTS (SELECT FROM public.ob_judging_sheet_templates g WHERE g.taxon_id=d.taxon_id AND g.is_current AND g.official_sheet AND g.organization_id='FOI')) AS con_griglia;
