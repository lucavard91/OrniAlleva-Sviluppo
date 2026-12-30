-- Solo Sviluppo. Esecuzione unica, senza modificare le colonne della griglia o i giudizi.
DO $update68$
DECLARE saved_rows integer;
BEGIN
WITH src AS (
 SELECT value AS doc FROM jsonb_array_elements($src$[{"taxon_id":"8b471ec4-ad05-4740-97f8-1beb3ca8aabc","scientific":"Ara chloroptera","selector":"Ara chloropterus","tsn":554898,"sheet":"G","page":4,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-415","J-416"],["O",12,"J-71","J-72"],["B",3,"J-123","J-124"]]},
{"taxon_id":"1e30d2d9-fd96-4a47-a04b-bb80999727ad","scientific":"Aratinga auricapillus","selector":"Aratinga auricapilla","tsn":714044,"sheet":"G","page":4,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[["Aratinga auricapilla auricapilla","Conuro a testa dorata","30",3,"2"],["Aratinga auricapilla aurifrons","Conuro a fronte dorata","30",3,"2"]],"refs":[["C",25,"J-365","J-366"],["O",12,"J-69","J-70"],["B",3,"J-103","J-104"],["B",3,"J-125","J-126"]]},
{"taxon_id":"70661f4f-c2c8-4905-9cd9-f8269faaad0d","scientific":"Cacatua goffiniana","selector":"Cacatua goffini","tsn":714024,"sheet":"H","page":6,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-415","J-416"]]},
{"taxon_id":"3f5bea40-29f4-42fb-b968-f4c685b43f82","scientific":"Eolophus roseicapilla","selector":"Eolophus roseicapillus","tsn":714023,"sheet":"H","page":8,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-415","J-416"]]},
{"taxon_id":"cd36e0c2-871a-4dad-8762-7d59e83e88c2","scientific":"Lorius albidinucha","selector":"Lorius albidinuchus","tsn":177438,"sheet":"G","page":11,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-411","J-412"]]},
{"taxon_id":"c1b297c6-a5ba-4cc2-9829-53256ac72afa","scientific":"Lorius domicella","selector":"Lorius domicellus","tsn":554813,"sheet":"G","page":11,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-411","J-412"]]},
{"taxon_id":"0c496453-e706-480a-b88b-389ddd118a7c","scientific":"Touit batavicus","selector":"Touit batavica","tsn":714057,"sheet":"G","page":19,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-413","J-414"]]},
{"taxon_id":"d7e781f4-f48c-4a75-b8a0-492adf1da3d1","scientific":"Touit dilectissimus","selector":"Touit dilectissima","tsn":714058,"sheet":"G","page":19,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-413","J-414"]]},
{"taxon_id":"2b7a33b6-0ffa-4c55-88a5-8a37825971bd","scientific":"Touit purpuratus","selector":"Touit purpurata","tsn":714059,"sheet":"G","page":19,"scope":"SINONIMO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-413","J-414"]]},
{"taxon_id":"6b9a9b9e-2b2a-4dde-9488-f6de0a249ac9","scientific":"Cyanoliseus patagonus","selector":"Cyanoliseus patagonicus","tsn":0,"sheet":"G","page":8,"scope":"CONFRONTO_STORICO","issuer":"FOI","standard_confirmed":false,"admission_confirmed":false,"season":2026,"source":"https://www.ctnop.it/categorie/","checked_on":"2026-12-30","forms":[],"refs":[["C",25,"J-413","J-414"]]}]$src$::jsonb)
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
), changed AS (
 UPDATE public.ob_judging_sheet_templates j
 SET metadata=jsonb_set(j.metadata,'{foi_italia_op_alias68}',v.doc,true)
 FROM valid v CROSS JOIN counts WHERE j.id=v.id AND j.metadata=v.original
 AND NOT EXISTS (SELECT FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_alias68')
 AND (griglie,taxa,nomi,riferimenti,forme,sinonimi,storici,g,h,perimetro)=(10,10,10,15,2,9,1,8,2,297)
 AND prima='2be71746459087febeacdfba6b8fe1b2' AND impronta='259f6773a29cf0d3f25e72e1188d1ff3'
 RETURNING j.id
)
SELECT count(*) INTO saved_rows FROM changed;
IF saved_rows<>10 THEN RAISE EXCEPTION 'Stato cambiato. Nessuna griglia aggiornata.'; END IF;
END;
$update68$;
