-- Sola lettura. Verifica le 85 risposte per specie e il contenuto precedente delle 385 griglie.
WITH src AS (
 SELECT metadata->'foi_italia_op_show67' AS doc FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_show67'
), sheets AS (
 SELECT id, taxon_id, metadata-'foi_italia_op_alias68'-'foi_italia_op_show67' AS original, metadata->'foi_italia_op_show67' AS saved
 FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_show66'
), valid AS (
 SELECT s.id,s.taxon_id,s.original,s.saved,doc
 FROM src JOIN public.ob_taxa t ON t.id=(doc->>'taxon_id')::uuid AND t.scientific_name=doc->>'scientific'
 JOIN sheets s ON t.id=s.taxon_id JOIN public.ob_judging_sheet_templates j ON j.id=s.id
 WHERE t.active AND t.group_code='PSITTACIFORMI' AND j.is_current AND j.official_sheet
 AND j.status='VERIFIED' AND j.organization_id='FOI' AND j.source_id='src:foi:psittacidi:scheda-2022'
 AND j.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED'
 AND j.metadata#>>'{foi_italia_grid_block32,column}'='G'
 AND j.metadata#>>'{foi_italia_op_scope58,group}'='APERTO'
 AND j.metadata#>>'{foi_italia_op_show66,taxon_id}'=t.id::text AND j.metadata#>'{foi_italia_op_show66,ctn}' IS NULL
 AND j.metadata#>>'{foi_italia_op_show66,scientific}'=t.scientific_name
 AND doc->>'issuer'='FOI' AND doc->'standard_confirmed'='false'::jsonb AND doc->'admission_confirmed'='false'::jsonb
 AND doc#>>'{ctn,source}'='https://www.ctnop.it/categorie/' AND doc#>>'{ctn,season}'='2026'
 AND doc#>>'{ctn,pair,0}'='C' AND (doc#>>'{ctn,pair,1}',doc#>>'{ctn,pair,2}',doc#>>'{ctn,pair,3}')
 IN (('24','J-319','J-320'),('25','J-411','J-412'),('25','J-413','J-414'),('25','J-415','J-416'))
 AND doc#>>'{ctn,sheet}'=CASE WHEN t.scientific_name='Deroptyus accipitrinus' THEN 'H' ELSE 'G' END
 AND doc#>'{ctn,check_sheet}'=to_jsonb(t.scientific_name='Deroptyus accipitrinus')
 AND NOT EXISTS(SELECT FROM jsonb_array_elements(j.metadata#>'{foi_italia_op_table53,rows}') r WHERE r->4 IS DISTINCT FROM doc#>'{ctn,years}')
 AND doc#>'{ctn,names}'=CASE
   WHEN t.scientific_name='Aratinga nenday' AND j.metadata#>'{foi_italia_op_table53,rows}'='[["Nandayus nenday","Aratinga nenday",12,"29",3]]'::jsonb
     THEN '["Nandayus nenday"]'::jsonb
   WHEN t.scientific_name IN ('Amazona barbadensis','Amazona farinosa','Amazona leucocephala','Amazona mercenaria')
   THEN (SELECT jsonb_agg(r->0 ORDER BY n) FROM jsonb_array_elements(j.metadata#>'{foi_italia_op_table53,rows}') WITH ORDINALITY q(r,n))
   ELSE jsonb_build_array(t.scientific_name) END
), counts AS (
 SELECT count(*) AS griglie,count(DISTINCT taxon_id) AS taxa,sum(jsonb_array_length(doc#>'{ctn,names}')) AS nomi,
 count(*) FILTER (WHERE doc#>>'{ctn,sheet}'='G') AS g,count(*) FILTER (WHERE doc#>>'{ctn,sheet}'='H') AS h,
 (SELECT md5(string_agg(id::text||':'||original::text,E'\n' ORDER BY id)) FROM sheets) AS prima,
 md5(string_agg(doc::text,E'\n' ORDER BY taxon_id)) AS impronta FROM valid
)
SELECT (griglie,taxa,nomi,g,h)=(85,85,95,84,1) AND prima='8f3bd7e5d91f0b61af378f08b12c80f4' AND impronta='62a7914e1943a93bbb0d9cb9592dff2b'
 AND (SELECT count(*)=85 FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_show67')
 AND (SELECT bool_and(saved IS NOT DISTINCT FROM doc) FROM valid)
 AS ok,griglie,taxa,nomi,g,h FROM counts;
