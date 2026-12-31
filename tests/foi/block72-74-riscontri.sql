-- Blocchi 72-74. Solo lettura. Cinque riscontri d'archivio e sei razze CFPL.
-- Questi riferimenti non estendono lo standard ad altre forme o colorazioni.
WITH archivio(id,specie,stato,pagina,documento,edizione,impronta,note) AS (VALUES
 ('1c6291c1-91e3-411d-9bb4-529dd3707c52','Psittacula eques','SOLO_ECHO',10,'CTN_OP_STANDARD_Psittacula_2025.pdf','01/09/2019 v1.1',
  '8c5bea0fc8d7fb54f1c1fe9346ef8eace86821768080813e584bb702c4d804ef','7ab3d969a87cb3ee8769bb23148730b4f464ecaf3c0f234fa400ea306f463a02'),
 ('db4cd79a-b329-4b38-a3ea-52268e86fcb2','Forpus spengeli','RANGO_DIVERSO',8,'CTN_OP_STANDARD_Forpus_2025.pdf','01/09/2014 v1.1',
  'bc771ac3238abbbac7b8029ec0582bdebdf02f50d53fc0c95c3e71e6f7e23735','bd3cbd001272bd2ecccd986a30c3d21c305d3515f82600461aedca2cd7d92494'),
 ('ab81b1b3-6bee-465f-9be8-06850d9be8bd','Pyrrhura snethlageae','GRAFIA_DA_VERIFICARE',18,'CTN_OP_STANDARD_Pyrrhura_2025.pdf','16/05/2022 v1.1',
  '36e69f0ad3cae40d0084bc82049d6586741d624a359162bd03cdcf9e59041019','c5f928972f98f5a46dc2f1f811776819b023ac6a4e74bcabaafcc40a64993fd7'),
 ('b289caa5-9087-4ea4-8d05-4a5ca0c0af88','Cyanoramphus saissetti','RANGO_DIVERSO',3,'CTN_OP_STANDARD_Cyanoramphus_2025.pdf','01/07/2015 v1.1',
  '7167d9c36ce7927c31e89f241d98017e325232fafda2226609f893624cb508a2','2368f972d4f7adc10d233fc0947ccf0a8f01ecad98b04adc7aeb28eee59ee266'),
 ('8700296a-9a5e-414c-bfcc-f875ff6bf819','Cyanoramphus cookii','RANGO_DIVERSO',3,'CTN_OP_STANDARD_Cyanoramphus_2025.pdf','01/07/2015 v1.1',
  '7167d9c36ce7927c31e89f241d98017e325232fafda2226609f893624cb508a2','0c434062bd0a5afd81f2fea63a9b38328733f1745c77bd7e3a50fa9a7374653f')
), razze(id,nome,impronta) AS (VALUES
 ('4a00a2c9-2a71-4d73-a7ae-7bef6947aa68','Fife Fancy','d607c332c63962ecc7f312dde152176aa2eca9cb960334f38e0a8fab19a4e721'),
 ('325389ef-eac4-4d87-9db6-4d47324d674e','Lizard','580cfece14dc911018f1de2d0032a60a027c1edaacb15261f4bb3f71d8bb56b4'),
 ('7b1c6c3b-58d5-4b84-8c44-14e6abf54170','Salentino','5957ab71761fab4ef3d7f1ec1c9aae3cda51e5559baafc09c42771221158c79d'),
 ('c1c7dcb3-ac00-479d-be4e-6de265c10306','Ciuffato Tedesco','2c51c90a7b5d591a39fc99ff3164638e5277c96ae1f9cd2099aae2d96f6ac856'),
 ('b8927c22-5e39-430a-9099-4b1386798218','Gloster Fancy','8ed37c3321e571c6c51dec756dcec0011af245288149a981a7e0e6a4cb60861d'),
 ('0ae4f747-e688-46c4-92a7-50d93033182b','London Fancy','8a47f0870611dce71e03c08eefd3bef7b63afc9a4fe8d77b881baf70563f9eb1')
), schede AS (
 SELECT j.id,j.taxon_id,j.breed_id,j.title,j.source_id,t.scientific_name,t.group_code,
  j.metadata->'foi_italia_op_scope58' op, j.metadata->'foi_italia_scope_block43' echo,
  j.metadata->'foi_italia_grid_block33' g
 FROM public.ob_judging_sheet_templates j JOIN public.ob_taxa t ON t.id=j.taxon_id
 WHERE t.active AND j.is_current AND j.organization_id='FOI' AND j.official_sheet AND j.status='VERIFIED'
), riscontri AS (
 SELECT a.id
 FROM archivio a JOIN schede s ON s.taxon_id::text=a.id AND s.scientific_name=a.specie
 WHERE s.group_code='PSITTACIFORMI' AND s.source_id='src:foi:psittacidi:scheda-2022'
 AND op->>'taxon_id'=a.id AND op->>'scientific'=a.specie AND op->>'issuer'='FOI'
 AND op->'category_confirmed'='false'::jsonb AND op->'standard_confirmed'='false'::jsonb
 AND op->>'state'=a.stato AND op->>'document'=a.documento AND op->>'edition'=a.edizione
 AND op->>'sha256'=a.impronta AND op->>'page'=a.pagina::text
 AND (a.stato<>'SOLO_ECHO' OR (echo->>'scope'='ECHO_ONLY' AND echo->>'label'='Psittacula echo'
    AND echo->>'taxon_id'=a.id AND echo->'standard_confirmed'='false'::jsonb
    AND echo#>>'{refs,0,sha256}'=a.impronta AND echo#>>'{refs,0,page}'=a.pagina::text))
 AND a.note=encode(sha256(convert_to((SELECT '['||string_agg(v::text,',' ORDER BY i)||']'
    FROM jsonb_array_elements(CASE WHEN a.stato='SOLO_ECHO' THEN echo->'details'
        ELSE jsonb_build_array(op->'note') END) WITH ORDINALITY AS e(v,i)), 'UTF8')),'hex')
), cfpl AS (
 SELECT r.id,r.nome,g
 FROM razze r JOIN schede s ON s.breed_id::text=r.id
 JOIN public.ob_standard_versions v ON v.breed_id=s.breed_id AND v.taxon_id=s.taxon_id
  AND v.is_current AND v.organization_id='FOI' AND v.source_id='src:foi:cfpl:standard-2020' AND v.title=s.title
 WHERE s.taxon_id::text='089be9e7-9f81-4f94-a550-b7843c0d78e3'
 AND s.title='Standard FOI - '||r.nome AND g->>'code'=r.id AND g->>'breed'=r.nome
 AND g->>'section'='CFPL' AND g->>'state'='FOI_PRINTED_SCALE_CHECKED' AND g->>'sha256'=r.impronta
), verifica AS (
 SELECT (SELECT count(*) FROM riscontri) specie,(SELECT count(DISTINCT id) FROM riscontri) specie_distinte,
 (SELECT count(*) FROM cfpl) griglie,(SELECT count(DISTINCT id) FROM cfpl) razze,
 (SELECT count(*) FROM cfpl WHERE nome='Salentino' AND g->>'document'='Salentino_2026.pdf'
  AND g->'scale'='[["TAGLIA",25],["POSIZIONE",20],["FORMA DEL CORPO",20],["CIUFFO/TESTA",15],
    ["PIUMAGGIO E COLORE",10],["ZAMPE",5],["CONDIZIONI",5]]'::jsonb)=1 salentino
)
SELECT *,specie=5 AND specie_distinte=5 AND griglie=6 AND razze=6 AND salentino ok FROM verifica;
