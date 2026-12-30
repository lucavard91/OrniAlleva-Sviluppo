-- Controllo di sola lettura
WITH data AS (
 SELECT DISTINCT taxon_id,metadata->'foi_italia_op_table53' doc FROM public.ob_judging_sheet_templates
 WHERE metadata?'foi_italia_op_table53'
), valid AS (
 SELECT t.id,j.id template_id,d.doc,j.metadata->'foi_italia_op_table53' old,md5((j.metadata-'foi_italia_op_alias68'-'foi_italia_op_show67'-'foi_italia_op_show66'-'foi_italia_op_table53'-'foi_italia_op_scope58'-'foi_italia_op_lookup59')::text) as fingerprint
 FROM data d JOIN public.ob_taxa t ON t.id=d.taxon_id AND t.active AND t.group_code='PSITTACIFORMI'
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=t.id AND j.is_current AND j.status='VERIFIED' AND j.official_sheet
 WHERE j.organization_id='FOI' AND j.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED'
 AND t.scientific_name=d.doc->>'scientific' AND t.id::text=d.doc->>'taxon_id'
 AND d.doc->>'issuer'='FOI' AND d.doc->>'standard_confirmed'='false'
 AND d.doc->>'sha256'='33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae' AND d.doc->>'valid_from'='2026-07-15'
 AND d.doc->>'edition'='2026-06-26'
), rows AS (
 SELECT taxon_id,e FROM data CROSS JOIN LATERAL jsonb_array_elements(doc->'rows') e
 WHERE jsonb_array_length(e)=5 AND length(e->>0)>5 AND (e->>2)::integer BETWEEN 1 AND 20
 AND e->>3 ~ '^[0-9]+(,[0-9]+)?$' AND (e->>4)::integer IN (2,3,4,5,7)
), audit AS (
 SELECT (SELECT count(*)=388 AND count(DISTINCT template_id)=388 AND count(DISTINCT id)=383
 AND md5(string_agg(template_id::text||':'||fingerprint,'|' ORDER BY template_id))='8c6e2df2e77df05737d2e6b7006d9342'
 AND bool_and(old IS NULL OR old=doc) FROM valid)
 AND (SELECT count(*)=383 AND count(*) FILTER(WHERE doc->>'scope'='VERIFICA' AND doc->'rows'='[]'::jsonb)=3
 AND sum(jsonb_array_length(doc->'rows'))=762 FROM data)
 AND (SELECT count(*)=762 AND count(DISTINCT taxon_id)=380 AND count(*) FILTER(WHERE e->>1<>'')=108
 AND count(*) FILTER(WHERE e->>0='Psittacula eques echo' AND e->>3='42')=1
 AND count(*) FILTER(WHERE e->>0='Agapornis fischeri' AND e->>3='15')=1 FROM rows)
 AS ok,(SELECT count(*) FROM valid) AS schede,(SELECT count(*) FROM data) AS specie,
 (SELECT count(DISTINCT taxon_id) FROM rows) AS collegate,(SELECT count(*) FROM rows) AS righe,
 (SELECT count(*) FROM valid WHERE old=doc) AS gia_presenti
)
SELECT * FROM audit;
