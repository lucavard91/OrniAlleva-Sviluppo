-- Verifica di sola lettura sulle otto versioni e sulle impronte dei contenuti.
WITH expected(vid,prev,content_hash) AS (VALUES
 ('f857b06f-a7d7-4f74-8b14-ebb2b42cc60f'::uuid,'bb31facb4ca35c905fc78793b6b03bf2','5e72703e540077cac22e789d5bf15f71'),
 ('9f8490ea-52a7-4541-ab9d-336a51b2db2d'::uuid,'192d6023f2f8f8596997cb226a9c2a1f','1db5d7097fc07c60cf384dc55e2e19ec'),
 ('351b1548-0fe7-415f-b5fe-e4f8b0216608'::uuid,'e26bdf0b29ba6cdeb1b2c313c0d329fa','96e6342ed1e44bfdbfaa1c92ef6f3f47'),
 ('9c63e965-5ec2-4425-aa84-d2b12b7779d7'::uuid,'4cfe36eef86fef9d211b025f36093fb3','ccd9192f9b16a5c7fb99e46eae53d00c'),
 ('9f559ba0-a982-404c-9b31-40eb97596411'::uuid,'8b34a0ce045abd30d5bee73be02974ce','085cb57af212477f7aa1c6676c8f1956'),
 ('80dc297a-1731-46b6-a1be-edff559fc41e'::uuid,'487ed67d3e7cbcf106df21bc7355be76','c6378acf6664ba2a9f35eb2d1cce1051'),
 ('3381e342-6ca0-4751-8371-cb097da47f4e'::uuid,'bd1e423011b11a1457a0042ee404874f','b738008c386d39fbbce6c0955e1e0866'),
 ('a75fdd4f-54e2-4245-a465-8f722bc0b3f9'::uuid,'31640c4bb1feda44c0a413a4ac2a60f9','b846787510b84e5e345953f29953bb51')
), source AS (
 SELECT id AS vid, metadata->'foi_italia_op_descriptions55' AS doc FROM public.ob_standard_versions WHERE metadata?'foi_italia_op_descriptions55' 
), verified AS (
 SELECT v.id,s.doc,v.metadata->'foi_italia_op_descriptions55' prior
 FROM source s JOIN expected e USING(vid)
 JOIN public.ob_standard_versions v ON v.id=s.vid
 JOIN public.ob_taxa t ON t.id=v.taxon_id AND t.active AND t.group_code='PSITTACIFORMI'
 JOIN public.ob_sources src ON src.id=v.source_id AND src.organization_id='FOI'
 WHERE v.is_current AND coalesce(v.organization_id,src.organization_id)='FOI' AND v.mutation_id IS NULL
 AND v.breed_id IS NULL AND v.exhibition_variant_id IS NULL
 AND s.doc->>'scientific'=t.scientific_name AND s.doc->>'version_id'=v.id::text
 AND s.doc->>'taxon_id'=v.taxon_id::text AND s.doc->>'issuer'='FOI'
 AND s.doc->'full_validation'='false'::jsonb
 AND v.metadata#>>'{foi_italia_review,state}'='FOI_SOURCE_REVIEW_REQUIRED'
 AND md5((v.metadata-'foi_italia_op_descriptions55')::text)=e.prev AND md5(s.doc::text)=e.content_hash
 AND (NOT v.metadata?'foi_italia_op_descriptions55' OR v.metadata->'foi_italia_op_descriptions55'=s.doc)
 AND s.doc->>'sha256'=v.metadata#>>'{foi_italia_pdf_block34,sha256}'
 AND s.doc->>'edition'=v.metadata#>>'{foi_italia_pdf_block34,edition}'
 AND s.doc->>'document'=v.metadata#>>'{foi_italia_pdf_block34,document}'
 AND s.doc->>'sha256'=v.metadata#>>'{foi_italia_op_block50,sha256}'
 AND v.metadata#>>'{foi_italia_op_block50,season}'='2026'
 AND (SELECT array_agg(x->>'name' ORDER BY x->>'name')
      FROM jsonb_array_elements(v.metadata#>'{foi_italia_op_block50,entries}') x
      WHERE x->>'state'='VOCE' AND NOT x?'variant_id')
   = (SELECT array_agg(n ORDER BY n) FROM (
       SELECT p->>'name' n FROM jsonb_array_elements(s.doc->'profiles') p
       UNION ALL SELECT jsonb_array_elements_text(s.doc->'pending')
     ) all_names)
), profiles AS (
 SELECT id,p FROM verified, LATERAL jsonb_array_elements(doc->'profiles') p
 WHERE (p->>'page')::int>1 AND (p->>'end')::int BETWEEN (p->>'page')::int AND (p->>'page')::int+1
 AND length(p->>'title')>3 AND jsonb_array_length(p->'items') BETWEEN 4 AND 8
 AND NOT EXISTS(SELECT 1 FROM jsonb_array_elements(p->'items') z
   WHERE jsonb_array_length(z)<>2 OR length(trim(z->>0))=0 OR length(trim(z->>1))=0)
), stats AS (
 SELECT count(*) AS specie,count(*) FILTER(WHERE prior=doc) AS presenti,
 sum(jsonb_array_length(doc->'pending')) AS sospesi,
 (SELECT count(DISTINCT (id,p->>'name')) FROM profiles) AS profili,
 (SELECT sum(jsonb_array_length(p->'items')) FROM profiles) AS caratteri,
 (SELECT count(*) FROM profiles WHERE p?'fault') AS difetti
 FROM verified
), result AS (
 SELECT specie=8 AND sospesi=9 AND profili=244 AND caratteri=1364 AND difetti=93 AS ready,stats.* FROM stats
)
SELECT ready AND presenti=8 AS ok, specie, profili, caratteri, difetti, sospesi, presenti FROM result;
