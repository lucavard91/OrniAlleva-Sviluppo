-- Solo OrniAlleva-Test-Ospiti. Una fonte di consultazione, nessuna nuova assegnazione di griglia.
DO $save70$
DECLARE n integer;
BEGIN
WITH src AS (SELECT $ctn${"id":"src:foi:op:ctn-categorie-2026-12-31","organization_id":"FOI","title":"CTN OP · Categorie a concorso 2026 · confronti per nome e forma","url":"https://www.ctnop.it/categorie/","status":"VERIFIED","version_label":"Stagione 2026 · riscontro del 31/12/2026","metadata":{"foi_italia_op_ctn70":{"issuer":"FOI","season":2026,"checked_on":"2026-12-31","scoring":false,"standard_confirmed":false,"admission_confirmed":false,"entries":[{"level":"SOLO_CTN","id":"","species":"","forms":[],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Psittacus eritacus","2"],["O",71,"Psittacus eritacus","2"],["B",123,"Psittacus eritacus","2"]]},{"level":"SOLO_CTN","id":"","species":"","forms":[],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Psittacus eritacus timneh","2"],["O",71,"Psittacus eritacus timneh","2"],["B",123,"Psittacus eritacus timneh","2"]]},{"level":"SOLO_CTN","id":"","species":"","forms":[],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Amazona auropaliata","GP"],["O",71,"Amazona auropaliata","GP"],["B",123,"Amazona auropaliata","GP"]]},{"level":"FORMA","id":"ceb30a89-31dc-4f4e-a6ad-e1afcae92a57","species":"Amazona ochrocephala","forms":[["Amazona ochrocephala belizensis",3,"G.P."]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Amazona ochrocephala belizensis","GP"],["O",71,"Amazona ochrocephala belizensis","GP"],["B",123,"Amazona ochrocephala belizensis","GP"]]},{"level":"FORMA","id":"b3ce743e-3cd7-4d10-b348-4dc51e7d38e5","species":"Amazona auropalliata","forms":[["Amazona auropalliata parvipes",2,"G.P."]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Amazona ochrocephala parvipes","GP"],["O",71,"Amazona ochrocephala parvipes","GP"],["B",123,"Amazona ochrocephala parvipes","GP"]]},{"level":"FORMA","id":"ce68e5ad-f4db-4edb-83e6-aab1abf13899","species":"Amazona oratrix","forms":[["Amazona oratrix tresmariae",3,"G.P."]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Amazona ochrocephala tresmariae","GP"],["O",71,"Amazona ochrocephala tresmariae","GP"],["B",123,"Amazona ochrocephala tresmariae","GP"]]},{"level":"SPECIE","id":"186c1b14-0483-4e26-aa83-d1a8cbd711c0","species":"Deroptyus accipitrinus","forms":[["Deroptyus accipitrinus accipitrinus",8,"3"],["Deroptyus accipitrinus fuscifrons",8,"3"]],"years":7,"sheet":"H","ancestral":false,"pairs":[["C",415,"Deroptyus accipitrinus","3"],["O",71,"Deroptyus accipitrinus","3"],["B",123,"Deroptyus accipitrinus","3"]]},{"level":"SOLO_CTN","id":"","species":"","forms":[],"years":5,"sheet":"G","ancestral":false,"pairs":[["C",319,"Prosopeia speldens","3"],["O",51,"Prosopeia speldens","3"],["B",83,"Prosopeia speldens","3"]]},{"level":"STORICO","id":"1cb2773e-b2bb-499d-b236-f2326e64b110","species":"Tanygnathus megalorynchos","forms":[["Tanygnathus megalorynchos affinis",19,"3"],["Tanygnathus megalorynchos djampeae",19,"3"],["Tanygnathus megalorynchos floris",19,"3"],["Tanygnathus megalorynchos hellmayri",19,"3"],["Tanygnathus megalorynchos magalorynchos",19,"3"],["Tanygnathus megalorynchos subaffinis",19,"3"],["Tanygnathus megalorynchos sumbensis",19,"3"]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",319,"Tanygnathus magalorynchos","3"],["O",51,"Tanygnathus magalorynchos","3"],["B",83,"Tanygnathus magalorynchos","3"]]},{"level":"SOLO_CTN","id":"","species":"","forms":[],"years":3,"sheet":"G","ancestral":false,"pairs":[["C",413,"Touit stictiptera","1"],["O",69,"Touit stictiptera","1"],["B",125,"Touit stictiptera","1"]]},{"level":"ELENCO","id":"","species":"","forms":[["Amazona Collaria",2,"3"]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Amazona collaria","3"],["O",71,"Amazona collaria","3"],["B",123,"Amazona collaria","3"]]},{"level":"ELENCO","id":"","species":"","forms":[["Ara Manilata",4,"G.P."]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Ara manilata","GP"],["O",71,"Ara manilata","GP"],["B",123,"Ara manilata","GP"]]},{"level":"ELENCO","id":"","species":"","forms":[["Ara Maracana",4,"G.P."]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Ara maracana","GP"],["O",71,"Ara maracana","GP"],["B",123,"Ara maracana","GP"]]},{"level":"BINOMIO","id":"","species":"","forms":[["ara nobilis cumanensis",4,"3"],["ara nobilis longipennis",4,"3"],["ara nobilis nobilis",4,"3"]],"years":7,"sheet":"G","ancestral":false,"pairs":[["C",415,"Ara nobilis","3"],["O",71,"Ara nobilis","3"],["B",123,"Ara nobilis","3"]]},{"level":"ELENCO","id":"","species":"","forms":[["Aratinga Jandaya",4,"2"]],"years":3,"sheet":"G","ancestral":false,"pairs":[["C",365,"Aratinga jandaya","2"],["O",69,"Aratinga jandaya","2"],["B",103,"Aratinga jandaya","2"],["B",125,"Aratinga jandaya","2"]]},{"level":"ELENCO","id":"","species":"","forms":[["barnardius z. macgillivrayi",5,"2"]],"years":3,"sheet":"G","ancestral":true,"pairs":[["C",315,"B. z. macgillivrayi","3"],["O",51,"Barnardius zonarius macgillivrayi","2"],["B",83,"Barnardius z. macgillivrayi","3"]]},{"level":"ELENCO","id":"","species":"","forms":[["geopsittacus occidentalis",10,"1"]],"years":2,"sheet":"G","ancestral":false,"pairs":[["C",319,"Geopsittacus occidentalis","1"],["O",51,"Geopsittacus occidentalis","1"],["B",83,"Geopsittacus occidentalis","1"]]},{"level":"CONFRONTO","id":"","species":"","forms":[["Platycercus e. subadelaidae",14,"3"]],"years":3,"sheet":"G","ancestral":true,"pairs":[["C",309,"Platycercus adelaidae","3"],["O",51,"Platycercus adelaidae","3"],["B",83,"Platycercus adelaidae","3"]]},{"level":"BINOMIO","id":"","species":"","forms":[["Platycercus adscitus adscitus",14,"2"]],"years":3,"sheet":"G","ancestral":true,"pairs":[["C",309,"Platycercus adscitus","2"],["O",51,"Platycercus adscitus","2"],["B",83,"Platycercus adscitus","2"]]},{"level":"CONFRONTO","id":"","species":"","forms":[["Platycercus e. flaveolus",14,"2"]],"years":3,"sheet":"G","ancestral":true,"pairs":[["C",309,"Platycercus flaveolus","2"],["O",51,"Platycercus flaveolus","2"],["B",83,"Platycercus flaveolus","2"]]}]}}}$ctn$::jsonb AS data)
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
INSERT INTO public.ob_sources(id,organization_id,title,url,status,version_label,metadata)
SELECT data->>'id',data->>'organization_id',data->>'title',data->>'url',data->>'status',data->>'version_label',
 (data->'metadata')||jsonb_build_object('scope','reference_only','document_type','selector')
FROM src CROSS JOIN totali
WHERE (nomi,risposte,sole_ctn,righe_separate,righe_collegate,specie,iniziali,parziali,confronti,senza_rinvio)=(20,61,5,12,12,5,27,2,1,24)
 AND EXISTS(SELECT FROM public.ob_app_releases WHERE channel='development' AND active AND version='34.18.117')
 AND NOT EXISTS(SELECT FROM public.ob_sources WHERE id=data->>'id' OR metadata?'foi_italia_op_ctn70');
GET DIAGNOSTICS n=ROW_COUNT;
IF n<>1 THEN RAISE EXCEPTION 'Stato inatteso. Nessuna fonte aggiunta.'; END IF;
END;
$save70$;
