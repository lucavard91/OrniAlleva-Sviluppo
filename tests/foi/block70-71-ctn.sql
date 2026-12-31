-- Sola lettura. Le due sottospecie e i confronti storici non certificano la specie intera.
WITH src AS (
 SELECT jsonb_build_object('id',id,'organization_id',organization_id,'title',title,'url',url,'status',status,
 'version_label',version_label,'metadata',jsonb_build_object('foi_italia_op_ctn70',metadata->'foi_italia_op_ctn70')) AS data
 FROM public.ob_sources WHERE id='src:foi:op:ctn-categorie-2026-12-31' AND metadata->>'document_type'='selector'
 AND metadata->>'scope'='reference_only' AND document_date IS NULL
)
, indice AS (
 SELECT metadata#>'{foi_italia_op_index69,rows}' AS altre
 FROM public.ob_sources WHERE id='src:foi:op:elenco-2026-06-26'
 AND md5(metadata::text)='b6cb886275b0a025b877cc6e9af759ca' AND status='VERIFIED' AND organization_id='FOI'
), voci AS (
 SELECT r->>'level' ambito,r->>'species' specie,r->>'id' taxon,r->'forms' forme,r->'pairs' codici,
        r->>'sheet' lettera,r->'years' anni
 FROM src CROSS JOIN LATERAL jsonb_array_elements(data#>'{metadata,foi_italia_op_ctn70,entries}') AS f(r)
 WHERE md5(data::text)='3867d22e20bfcf86720f7674f3e044df' AND data#>'{metadata,foi_italia_op_ctn70,scoring}'='false'::jsonb
 AND data#>'{metadata,foi_italia_op_ctn70,admission_confirmed}'='false'::jsonb
 AND data#>'{metadata,foi_italia_op_ctn70,standard_confirmed}'='false'::jsonb
), schede AS (
 SELECT t.id,t.scientific_name,j.metadata AS m
 FROM public.ob_taxa t JOIN public.ob_judging_sheet_templates j ON j.taxon_id=t.id
 WHERE t.active AND t.group_code='PSITTACIFORMI' AND j.is_current AND j.official_sheet
 AND j.organization_id='FOI' AND j.status='VERIFIED' AND j.source_id='src:foi:psittacidi:scheda-2022'
 AND j.metadata#>>'{foi_italia_op_scope58,group}'='APERTO'
 AND j.metadata#>'{foi_italia_op_scope58,refs}'='[]'
 AND j.metadata#>>'{foi_italia_op_scope58,scientific}'=t.scientific_name
 AND j.metadata#>>'{foi_italia_op_scope58,taxon_id}'=t.id::text
 AND j.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED'
), aperte AS (
 SELECT id FROM schede WHERE NOT m?'foi_italia_op_alias68' AND NOT m?'foi_italia_op_show67'
 AND m#>'{foi_italia_op_show66,ctn}' IS NULL
), collegate AS (
 SELECT DISTINCT s.id AS id_specie,forma,v.ambito
 FROM voci v JOIN schede s ON s.id::text=v.taxon AND s.scientific_name=v.specie
 CROSS JOIN LATERAL jsonb_array_elements(forme) f(forma)
 CROSS JOIN LATERAL jsonb_array_elements(s.m#>'{foi_italia_op_table53,rows}') WITH ORDINALITY a(r,i)
 WHERE s.m#>>'{foi_italia_grid_block32,column}'='G'
 AND s.m#>>'{foi_italia_op_table53,sha256}'='33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae'
 AND r->0=forma->0 AND r->2=forma->1 AND r->4=v.anni
 AND s.m#>'{foi_italia_op_show66,cages}'->(i::int-1)=forma
 AND CASE WHEN v.lettera='H' THEN s.m#>>'{foi_italia_op_show67,ctn,sheet}'='H' AND v.specie='Deroptyus accipitrinus'
          WHEN v.specie='Amazona ochrocephala' THEN s.m#>>'{foi_italia_op_show66,ctn,sheet}'='G'
          ELSE s.id IN (SELECT id FROM aperte) END
), separate AS (
 SELECT DISTINCT forma FROM voci CROSS JOIN indice CROSS JOIN LATERAL jsonb_array_elements(forme) f(forma)
 CROSS JOIN LATERAL jsonb_array_elements(altre) a(r)
 WHERE taxon='' AND forma=jsonb_build_array(r->0,r->2,r->6) AND anni=r->5
), totali AS (
 SELECT count(*) nomi,sum(jsonb_array_length(codici))::integer risposte,
 count(*) FILTER(WHERE ambito='SOLO_CTN' AND taxon='' AND forme='[]') sole_ctn,
 (SELECT count(*) FROM separate) righe_separate,(SELECT count(*) FROM collegate) righe_collegate,
 (SELECT count(DISTINCT id_specie) FROM collegate) specie,
 (SELECT count(*) FROM aperte) iniziali,
 (SELECT count(DISTINCT id_specie) FROM collegate JOIN aperte ON id=id_specie WHERE ambito='FORMA') parziali,
 (SELECT count(DISTINCT id_specie) FROM collegate JOIN aperte ON id=id_specie WHERE ambito='STORICO') confronti,
 (SELECT count(*) FROM aperte WHERE id NOT IN (SELECT id_specie FROM collegate)) senza_rinvio
 FROM voci
)
SELECT coalesce((nomi,risposte,sole_ctn,righe_separate,righe_collegate,specie,iniziali,parziali,confronti,senza_rinvio)=(20,61,5,12,12,5,27,2,1,24)
 AND (SELECT count(*)=1 FROM public.ob_sources WHERE metadata?'foi_italia_op_ctn70')
 AND NOT EXISTS(SELECT FROM public.ob_standard_versions WHERE source_id='src:foi:op:ctn-categorie-2026-12-31')
 AND NOT EXISTS(SELECT FROM public.ob_judging_sheet_templates WHERE source_id='src:foi:op:ctn-categorie-2026-12-31'),false) AS ok,*
 FROM totali;
