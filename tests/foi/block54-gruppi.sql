-- Controllo in sola lettura
WITH data AS (
 SELECT DISTINCT taxon_id,metadata->'foi_italia_efi_group54' doc FROM public.ob_judging_sheet_templates
 WHERE metadata?'foi_italia_efi_group54'
), valid AS (
 SELECT t.id,j.id template_id,d.doc,j.metadata->'foi_italia_efi_group54' old,md5((j.metadata-'foi_italia_efi_group54'-'foi_italia_efi_scope60')::text) as fingerprint
 FROM data d JOIN public.ob_taxa t ON t.id=d.taxon_id AND t.active AND t.group_code='EFI'
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=t.id AND j.is_current AND j.status='VERIFIED' AND j.official_sheet
 WHERE j.organization_id='FOI' AND j.source_id='src:foi:efi:scheda-2026-09-07'
 AND j.metadata->>'grid_code' IN ('EFI_STANDARD','EFI_WHITE')
 AND t.scientific_name=d.doc->>'scientific' AND t.id::text=d.doc->>'taxon_id'
 AND d.doc->>'issuer'='FOI' AND d.doc->>'standard_confirmed'='false' AND d.doc->>'season'='2026'
 AND t.scientific_name<>'Acanthis flammea'
 AND (SELECT sum(official_max)=100 AND count(*) FILTER(WHERE lower(criterion_name)='piumaggio' AND official_max=15)=1
      FROM public.ob_judging_sheet_fields WHERE template_id=j.id)
), codes AS (
 SELECT taxon_id,r FROM data CROSS JOIN LATERAL jsonb_array_elements(doc->'refs') r
 WHERE r->>0 IN ('C','O') AND r->>2 ~ '^(GH|FH|O|P)[0-9]+$' AND r->>3 ~ '^(GH|FH|O|P)[0-9]+$'
 AND regexp_replace(r->>2,'[0-9]+','','g')=regexp_replace(r->>3,'[0-9]+','','g')
 AND regexp_replace(r->>2,'[A-Z]+','','g')::integer%2=1
 AND regexp_replace(r->>3,'[A-Z]+','','g')::integer=1+regexp_replace(r->>2,'[A-Z]+','','g')::integer
), audit AS (
 SELECT (SELECT count(*)=140 AND count(DISTINCT template_id)=140 AND count(DISTINCT id)=70
 AND md5(string_agg(template_id::text||':'||fingerprint,'|' ORDER BY template_id))='a2a6f1e4c7d8e75a991395225759e153'
 AND bool_and(old IS NULL OR old=doc) FROM valid)
 AND (SELECT count(*)=70 AND count(*) FILTER(WHERE doc->>'age_exception'='true')=8
 AND count(*) FILTER(WHERE doc->>'scope'='SPECIE')=31 AND count(*) FILTER(WHERE doc->>'scope'='GRUPPO')=29
 AND count(*) FILTER(WHERE doc->>'scope'='CONDIZIONE')=10
 AND sum(jsonb_array_length(doc->'refs'))=217 FROM data)
 AND (SELECT count(*)=217 AND count(DISTINCT (taxon_id,r->>0))=140 FROM codes)
 AS ok,(SELECT count(*) FROM valid) AS schede,(SELECT count(*) FROM data) AS specie,
 (SELECT count(*) FROM codes) AS riferimenti,(SELECT count(*) FROM valid WHERE old=doc) AS gia_presenti
)
SELECT * FROM audit;
