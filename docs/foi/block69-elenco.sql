-- Solo Sviluppo. Aggiunge un riferimento documentale senza assegnare specie o punteggi.
DO $update69$
DECLARE inserted_rows integer;
BEGIN
WITH src AS (SELECT $row${"id":"src:foi:op:elenco-2026-06-26","organization_id":"FOI","title":"CTN OP · Elenco anelli per Psittaciformi suddivisi per specie","url":"https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026","status":"VERIFIED","version_label":"26/06/2026 · v1.0","metadata":{"foi_italia_op_index69":{"id":"src:foi:op:elenco-2026-06-26","issuer":"FOI","document":"Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf","edition":"2026-06-26","valid_from":"2026-07-15","checked_on":"2026-12-30","sha256":"33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae","catalog_sha256":"729ec4b2f9897fc337774eac8997d71e02be5e36f7c37f08832a3d2363382707","standard_confirmed":false,"admission_confirmed":false,"scoring":false,"rows":[["Amazona Collaria","",2,"Amazone a becco giallo","28",7,"3"],["Ara Manilata","Orthopsittaca manilatus",4,"Ara ventre rosso","50",7,"G.P."],["Ara Maracana","Primolius maracana",4,"Ara di Illiger","43",7,"G.P."],["ara nobilis nobilis","Diopsittaca n. nobilis",4,"Ara nobile","30",7,"3"],["ara nobilis cumanensis","Diopsittaca n. cumanensis",4,"Ara nobile meridionale","30",7,"3"],["ara nobilis longipennis","Diopsittaca n. longipennis",4,"Ara nobile maggiore","30",7,"3"],["Aratinga Jandaya","",4,"Conuro a testa gialla","30",3,"2"],["barnardius z. macgillivrayi","",5,"Parr. di Cloncurry","33",3,"2"],["geopsittacus occidentalis","Pezoporus occidentalis",10,"Papp. notturno","23",2,"1"],["Platycercus e. subadelaidae","",14,"Rosella di Adelaide","36",3,"3"],["Platycercus adscitus adscitus","",14,"Rosella guance blu","30",3,"2"],["Platycercus e. flaveolus","",14,"Rosella gialla","33",3,"2"]]}}}$row$::jsonb AS data),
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
INSERT INTO public.ob_sources(id,organization_id,title,url,document_date,version_label,status,metadata)
SELECT data->>'id',data->>'organization_id',data->>'title',data->>'url',date '2026-06-26',data->>'version_label',data->>'status',
 (data->'metadata')||jsonb_build_object('document_type','list','scope','reference_only')
FROM src CROSS JOIN conteggio
WHERE NOT EXISTS(SELECT FROM public.ob_sources WHERE id=data->>'id' OR metadata?'foi_italia_op_index69')
 AND (modelli,distinte,voci,uniche,specie,generi,collegate,separate,senza_nome_italiano,avvisi)
 =(388,383,776,776,381,82,764,12,7,9)
 AND impronta='9216cb9d317097f306c5d36b188bd796' AND fonte='c7176e03531a78defd14492c61a23de5';
GET DIAGNOSTICS inserted_rows = ROW_COUNT;
IF inserted_rows<>1 THEN RAISE EXCEPTION 'Stato cambiato. Nessuna fonte inserita.'; END IF;
END;
$update69$;
