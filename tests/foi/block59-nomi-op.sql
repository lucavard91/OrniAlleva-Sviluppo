-- Sola lettura. Confronto delle denominazioni con le righe del blocco 53 e impronte dei modelli.
WITH data AS (
 SELECT DISTINCT taxon_id,metadata->'foi_italia_op_lookup59' doc FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_lookup59'
), valid AS (
 SELECT t.id,j.id template_id,d.doc,j.metadata->'foi_italia_op_lookup59' old,md5((j.metadata-'foi_italia_op_alias68'-'foi_italia_op_show67'-'foi_italia_op_show66'-'foi_italia_op_lookup59')::text) fingerprint
 FROM data d JOIN public.ob_taxa t ON t.id=d.taxon_id AND t.active AND t.group_code='PSITTACIFORMI'
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=t.id AND j.is_current AND j.status='VERIFIED' AND j.official_sheet
 WHERE j.organization_id='FOI' AND j.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED'
 AND j.metadata#>>'{foi_italia_op_table53,taxon_id}'=t.id::text
 AND d.doc->>'issuer'='FOI' AND d.doc->>'standard_confirmed'='false'
 AND t.scientific_name=d.doc->>'scientific' AND t.id::text=d.doc->>'taxon_id'
 AND d.doc->>'sha256'='33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae'
 AND j.metadata#>>'{foi_italia_op_table53,sha256}'=d.doc->>'sha256'
 AND (SELECT jsonb_agg(r-3 ORDER BY ord) FROM jsonb_array_elements(d.doc->'rows') WITH ORDINALITY e(r,ord))
    = (SELECT jsonb_agg((r-4)-3 ORDER BY ord) FROM jsonb_array_elements(j.metadata#>'{foi_italia_op_table53,rows}') WITH ORDINALITY e(r,ord))
), labels_check AS (
 SELECT taxon_id,r FROM data CROSS JOIN LATERAL jsonb_array_elements(doc->'rows') r
 WHERE jsonb_array_length(r)=4 AND jsonb_typeof(r->3)='string'
), audit AS (
 SELECT (SELECT count(*)=385 AND count(DISTINCT template_id)=385 AND count(DISTINCT id)=380
 AND md5(string_agg(template_id::text||':'||fingerprint,'|' ORDER BY template_id))='829ceff9eaf9113dff80e41996602dd0'
 AND bool_and(old IS NULL OR old=doc) FROM valid)
 AND (SELECT count(*)=380 AND md5(string_agg(taxon_id::text||':'||md5(doc::text),'|' ORDER BY taxon_id))='afd7ab9dd428efb8d5f5b245dfe75578' FROM data)
 AND (SELECT count(*)=762 AND count(*) FILTER(WHERE r->>3<>'')=755 AND count(DISTINCT nullif(r->>3,''))=749
 AND count(*) FILTER(WHERE r->>1<>'')=108 FROM labels_check)
 AND (SELECT count(*)=2 FROM (SELECT r->>3 FROM labels_check WHERE r->>3<>'' GROUP BY r->>3 HAVING count(DISTINCT taxon_id)>1) x)
 AS ok,(SELECT count(*) FROM valid) schede,(SELECT count(*) FROM data) specie,
 (SELECT count(*) FROM labels_check) righe,(SELECT count(*) FROM labels_check WHERE r->>3<>'') nomi,
 (SELECT count(*) FROM valid WHERE old=doc) gia_presenti
)
SELECT * FROM audit;
