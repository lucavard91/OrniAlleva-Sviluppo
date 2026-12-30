-- Sola lettura. Confronta tutte le impronte, inclusi i modelli con più griglie.
WITH src AS (
 SELECT DISTINCT metadata->'foi_italia_op_show66' AS doc
 FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_show66'
), valid AS (
 SELECT j.id,t.id taxon_id,doc,j.metadata->'foi_italia_op_show66' saved, j.metadata-'foi_italia_op_alias68'-'foi_italia_op_show67'-'foi_italia_op_show66' original
 FROM src JOIN public.ob_taxa t ON t.id=(doc->>'taxon_id')::uuid AND t.scientific_name=doc->>'scientific'
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=t.id
 WHERE t.active AND t.group_code='PSITTACIFORMI' AND j.is_current AND j.official_sheet AND j.status='VERIFIED'
 AND j.organization_id='FOI' AND j.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED'
 AND j.metadata#>>'{foi_italia_op_lookup59,taxon_id}'=t.id::text
 AND j.metadata#>>'{foi_italia_op_table53,sha256}'=doc->>'sha256'
 AND doc->>'issuer'='FOI' AND doc->'standard_confirmed'='false'::jsonb AND doc->'admission_confirmed'='false'::jsonb
 AND jsonb_array_length(doc->'cages')=jsonb_array_length(j.metadata#>'{foi_italia_op_table53,rows}')
 AND NOT EXISTS(
  SELECT FROM jsonb_array_elements(doc->'cages') WITH ORDINALITY a(row_j,n)
  WHERE a.row_j->>2 NOT IN ('1','2','3','G.P.') OR jsonb_array_length(a.row_j)<>3 OR
   (a.row_j->0) IS DISTINCT FROM (j.metadata#>'{foi_italia_op_table53,rows}')->(n::int-1)->0 OR
   (a.row_j->1) IS DISTINCT FROM (j.metadata#>'{foi_italia_op_table53,rows}')->(n::int-1)->2 OR
   (doc?'ctn' AND doc#>'{ctn,years}' IS DISTINCT FROM (j.metadata#>'{foi_italia_op_table53,rows}')->(n::int-1)->4))
 AND (NOT doc?'ctn' OR (
   j.source_id='src:foi:psittacidi:scheda-2022' AND j.metadata#>>'{foi_italia_op_scope58,group}'='APERTO'
   AND j.metadata#>>'{foi_italia_grid_block32,column}'=doc#>>'{ctn,sheet}'
   AND doc#>>'{ctn,season}'='2026' AND doc#>>'{ctn,source}'='https://www.ctnop.it/categorie/'))
), unique_taxa AS (
 SELECT DISTINCT taxon_id,doc FROM valid
), counts AS (
 SELECT (SELECT count(*) FROM valid) AS griglie,count(*) AS taxa,
  sum(jsonb_array_length(doc->'cages')) AS righe,count(*) FILTER (WHERE doc?'ctn') AS campionati,
  count(*) FILTER (WHERE doc#>>'{ctn,sheet}'='G') AS g,
  count(*) FILTER (WHERE doc#>>'{ctn,sheet}'='H') AS h,
  (SELECT md5(string_agg(id::text||':'||original::text,E'\n' ORDER BY id)) FROM valid) AS prima,
  md5(string_agg(doc::text,E'\n' ORDER BY taxon_id)) AS impronta
 FROM unique_taxa
)
SELECT (griglie,taxa,righe,campionati,g,h)=(385,380,762,37,22,15) AND prima='6267edf234b642e0c646e31f4214543a' AND impronta='af1686f71d2c037829afa4800c6df876'
 AND (SELECT count(*)=385 FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_show66')
 AND (SELECT bool_and(saved IS NOT DISTINCT FROM doc) FROM valid)
 AS ok,griglie,taxa,righe,campionati,g,h FROM counts;
