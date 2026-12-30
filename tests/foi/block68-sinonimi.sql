-- Sola lettura. Controllo del contenuto precedente delle 297 griglie e dei dieci confronti di nomenclatura.
WITH src AS (
 SELECT metadata->'foi_italia_op_alias68' AS doc FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_alias68'
), sheets AS (
 SELECT id, taxon_id, metadata-'foi_italia_op_alias68' AS original, metadata->'foi_italia_op_alias68' AS saved
 FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_scope58'
), valid AS (
 SELECT s.id,s.taxon_id,s.original,s.saved,doc
 FROM src JOIN public.ob_taxa t ON t.id=(doc->>'taxon_id')::uuid AND t.scientific_name=doc->>'scientific'
 JOIN sheets s ON t.id=s.taxon_id JOIN public.ob_judging_sheet_templates j ON j.id=s.id
 WHERE t.active AND t.group_code='PSITTACIFORMI' AND j.is_current AND j.official_sheet
 AND j.status='VERIFIED' AND j.organization_id='FOI' AND j.source_id='src:foi:psittacidi:scheda-2022'
 AND j.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED'
 AND j.metadata#>>'{foi_italia_grid_block32,column}'=doc->>'sheet'
 AND j.metadata#>>'{foi_italia_op_scope58,group}'='APERTO'
 AND j.metadata#>>'{foi_italia_op_scope58,taxon_id}'=t.id::text
 AND j.metadata#>>'{foi_italia_op_scope58,scientific}'=t.scientific_name
 AND j.metadata#>'{foi_italia_op_scope58,refs}'='[]'::jsonb
 AND j.metadata#>'{foi_italia_op_show66,ctn}' IS NULL AND NOT (j.metadata?'foi_italia_op_show67')
 AND j.metadata#>>'{foi_italia_op_table53,sha256}'='33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae'
 AND (j.metadata#>>'{foi_italia_op_table53,scope}'='VERIFICA')=(t.scientific_name='Aratinga auricapillus')
 AND NOT EXISTS(SELECT FROM jsonb_array_elements(j.metadata#>'{foi_italia_op_table53,rows}') r WHERE r->2 IS DISTINCT FROM doc->'page')
 AND doc->>'issuer'='FOI' AND doc->'standard_confirmed'='false'::jsonb AND doc->'admission_confirmed'='false'::jsonb
 AND doc->>'source'='https://www.ctnop.it/categorie/' AND doc->>'season'='2026'
 AND doc->>'scope'=CASE WHEN t.scientific_name='Cyanoliseus patagonus' THEN 'CONFRONTO_STORICO' ELSE 'SINONIMO' END
 AND (doc->>'tsn'='0')=(t.scientific_name='Cyanoliseus patagonus')
 AND jsonb_array_length(doc->'forms')=CASE WHEN t.scientific_name='Aratinga auricapillus' THEN 2 ELSE 0 END
 AND doc#>>'{refs,0,0}'='C'
 AND NOT EXISTS(SELECT FROM jsonb_array_elements(doc->'refs') r WHERE
    (r->>0,r->>1,r->>2,r->>3) NOT IN (('C','25','J-365','J-366'),('C','25','J-411','J-412'),
    ('C','25','J-413','J-414'),('C','25','J-415','J-416'),('O','12','J-69','J-70'),('O','12','J-71','J-72'),
    ('B','3','J-103','J-104'),('B','3','J-123','J-124'),('B','3','J-125','J-126')))
), counts AS (
 SELECT count(*) AS griglie,count(DISTINCT taxon_id) AS taxa,count(DISTINCT doc->>'selector') AS nomi,
 sum(jsonb_array_length(doc->'refs')) AS riferimenti,sum(jsonb_array_length(doc->'forms')) AS forme,
 count(*) FILTER(WHERE doc->>'scope'='SINONIMO') AS sinonimi,count(*) FILTER(WHERE doc->>'scope'='CONFRONTO_STORICO') AS storici,
 count(*) FILTER(WHERE doc->>'sheet'='G') AS g,count(*) FILTER(WHERE doc->>'sheet'='H') AS h,
 (SELECT count(*) FROM sheets) AS perimetro,
 (SELECT md5(string_agg(id::text||':'||original::text,E'\n' ORDER BY id)) FROM sheets) AS prima,
 md5(string_agg(doc::text,E'\n' ORDER BY taxon_id)) AS impronta FROM valid
)
SELECT (griglie,taxa,nomi,riferimenti,forme,sinonimi,storici,g,h,perimetro)=(10,10,10,15,2,9,1,8,2,297)
 AND prima='2be71746459087febeacdfba6b8fe1b2' AND impronta='259f6773a29cf0d3f25e72e1188d1ff3'
 AND (SELECT count(*)=10 FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_alias68')
 AND (SELECT bool_and(saved IS NOT DISTINCT FROM doc) FROM valid)
 AS ok,griglie,taxa,nomi,riferimenti,forme,sinonimi,storici,g,h,perimetro FROM counts;
