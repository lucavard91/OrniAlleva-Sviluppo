-- Sola lettura. Riconcilia le voci senza dedurre lo standard dal nome presente in elenco.
WITH src AS (
 SELECT jsonb_build_object('id',id,'organization_id',organization_id,'title',title,'url',url,'status',status,
 'version_label',version_label,'metadata',jsonb_build_object('foi_italia_op_index69',metadata->'foi_italia_op_index69')) AS data
 FROM public.ob_sources WHERE id='src:foi:op:elenco-2026-06-26' AND document_date=date '2026-06-26'
 AND metadata->>'scope'='reference_only' AND metadata->>'document_type'='list'
),
griglie AS (
 SELECT id,taxon_id,metadata->'foi_italia_op_lookup59' AS nomi,metadata->'foi_italia_op_table53' AS misure,
 metadata#>'{foi_italia_op_show66,cages}' AS gabbie,metadata#>'{foi_italia_op_alias68,forms}' AS forme,
 coalesce(metadata#>>'{foi_italia_op_show67,ctn,cage}',metadata#>>'{foi_italia_op_show66,ctn,cage}') AS gabbia
 FROM public.ob_judging_sheet_templates WHERE group_code='PSITTACIFORMI' AND is_current
 AND status='VERIFIED' AND organization_id='FOI' AND official_sheet
), base AS (
 SELECT DISTINCT taxon_id,nomi,misure,gabbie,forme,gabbia FROM griglie
), righe AS (
 SELECT taxon_id,nome||jsonb_build_array(misure->'rows'->(i::int-1)->3,misure->'rows'->(i::int-1)->4,
 gabbie->(i::int-1)->2) AS r, gabbia FROM base
 CROSS JOIN LATERAL jsonb_array_elements(nomi->'rows') WITH ORDINALITY AS n(nome,i)
 WHERE nomi->>'taxon_id'=taxon_id::text AND misure->>'taxon_id'=taxon_id::text
 AND nomi->>'sha256'='33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae'
 AND misure->>'sha256'=nomi->>'sha256' AND nome->0=gabbie->(i::int-1)->0 AND nome->2=gabbie->(i::int-1)->1
 UNION ALL
 SELECT taxon_id,jsonb_build_array(f->0,'',4,f->1,f->2,f->3,f->4),NULL
 FROM base CROSS JOIN LATERAL jsonb_array_elements(forme) AS a(f)
 WHERE taxon_id='1e30d2d9-fd96-4a47-a04b-bb80999727ad'
 UNION ALL
 SELECT NULL::uuid,value,NULL FROM src CROSS JOIN LATERAL jsonb_array_elements(data#>'{metadata,foi_italia_op_index69,rows}')
), conteggio AS (
 SELECT (SELECT count(*) FROM griglie) AS modelli,(SELECT count(*) FROM base) AS distinte,
 count(*) AS voci,count(DISTINCT r) AS uniche,count(DISTINCT taxon_id) AS specie,
 count(DISTINCT lower(split_part(r->>0,' ',1))) AS generi,count(taxon_id) AS collegate,
 count(*) FILTER(WHERE taxon_id IS NULL) AS separate,count(*) FILTER(WHERE r->>3='') AS senza_nome_italiano,
 count(*) FILTER(WHERE gabbia<>replace(r->>6,'.','')) AS avvisi,
 md5(string_agg(coalesce(taxon_id::text,'')||':'||r::text||':'||coalesce(gabbia,''),E'\n' ORDER BY r::text COLLATE "C")) AS impronta,
 (SELECT md5(data::text) FROM src) AS fonte
 FROM righe
)
SELECT coalesce((modelli,distinte,voci,uniche,specie,generi,collegate,separate,senza_nome_italiano,avvisi)
 =(388,383,776,776,381,82,764,12,7,9)
 AND impronta='9216cb9d317097f306c5d36b188bd796' AND fonte='c7176e03531a78defd14492c61a23de5'
 AND (SELECT count(*)=1 FROM public.ob_sources WHERE metadata?'foi_italia_op_index69')
 AND NOT EXISTS(SELECT FROM public.ob_standard_versions WHERE source_id='src:foi:op:elenco-2026-06-26')
 AND NOT EXISTS(SELECT FROM public.ob_judging_sheet_templates WHERE source_id='src:foi:op:elenco-2026-06-26'),false)
 AS ok,modelli,distinte,voci,uniche,specie,generi,collegate,separate,senza_nome_italiano,avvisi FROM conteggio;
