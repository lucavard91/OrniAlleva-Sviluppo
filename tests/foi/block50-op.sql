-- Il blocco 55 aggiunge solo sintesi, controllate con impronte separate in block55-profili.sql.
-- Controllo di sola lettura dopo l'applicazione. Impronte dei dati iniziali del catalogo di Sviluppo.
WITH expected(vid,prev) AS (VALUES
 ('795773f0-3a71-42b3-90b9-c2d86065eb88'::uuid,'f18cdd1c80a1ee048f07565e68776eb0'),
 ('f857b06f-a7d7-4f74-8b14-ebb2b42cc60f'::uuid,'0c036057cf406d6bf27da75d18b6ce38'),
 ('9f8490ea-52a7-4541-ab9d-336a51b2db2d'::uuid,'97eb2a4135e877f7ee73999ed2bdf403'),
 ('351b1548-0fe7-415f-b5fe-e4f8b0216608'::uuid,'de811c2543de32ea1d464ee39a8b05b3'),
 ('9c63e965-5ec2-4425-aa84-d2b12b7779d7'::uuid,'61dd9caef43abf279f8036b7030c45f4'),
 ('2d3fcf96-0820-43bb-8c0b-f6b2d1e81769'::uuid,'c57576b3085319d5a434fd81cafe1937'),
 ('9f559ba0-a982-404c-9b31-40eb97596411'::uuid,'5a457872333bea3465376681f5b8125d'),
 ('80dc297a-1731-46b6-a1be-edff559fc41e'::uuid,'60073be8f594de0f9f7a9fb4ac6244bd'),
 ('3381e342-6ca0-4751-8371-cb097da47f4e'::uuid,'ace6fcc1066ac06d3b98138c2fa108d5'),
 ('deb1e3cc-a733-46b1-81ea-b8b059e06da2'::uuid,'d784283996c414d2efdd51cefadb2aae'),
 ('a75fdd4f-54e2-4245-a465-8f722bc0b3f9'::uuid,'31d08edef815690bbee62dd10f4f8192'),
 ('5e3594eb-b27b-495c-a197-8e7cf3c47bcf'::uuid,'5560520716c7b0099cbae8332e715b43')
), input AS (
 SELECT e.vid,e.prev,v.metadata->'foi_italia_op_block50' doc
 FROM expected e JOIN public.ob_standard_versions v ON v.id=e.vid
), verified AS (
 SELECT v.id,v.taxon_id,i.doc,v.metadata->'foi_italia_op_block50' prior
 FROM input i JOIN public.ob_standard_versions v ON v.id=i.vid
 JOIN public.ob_taxa t ON t.id=v.taxon_id AND t.active AND t.scientific_name ~ '^(Agapornis|Forpus) '
 JOIN public.ob_sources s ON s.id=v.source_id AND s.organization_id='FOI'
 WHERE v.is_current AND (v.organization_id='FOI' OR v.organization_id IS NULL) AND v.exhibition_variant_id IS NULL
 AND v.mutation_id IS NULL AND v.breed_id IS NULL
 AND v.metadata#>>'{foi_italia_review,state}'='FOI_SOURCE_REVIEW_REQUIRED'
 AND md5((v.metadata-'foi_italia_op_block50'-'foi_italia_op_descriptions55')::text)=i.prev
 AND v.metadata#>>'{foi_italia_pdf_block34,sha256}'=i.doc->>'sha256'
 AND v.id::text=i.doc->>'version_id' AND v.taxon_id::text=i.doc->>'taxon_id'
 AND i.doc->>'season'='2026' AND i.doc->>'full_validation'='false'
), items AS (
 SELECT v.taxon_id,i FROM verified v CROSS JOIN LATERAL jsonb_array_elements(v.doc->'entries') i
), mutations AS (
 SELECT m.id FROM items e JOIN public.ob_mutations m ON m.id=(i->>'mutation_id')::uuid AND m.taxon_id=e.taxon_id
 WHERE m.name=i->>'name' AND m.status<>'SUPERSEDED'
), variants AS (
 SELECT a.id FROM items e JOIN public.ob_exhibition_variants a ON a.id=(i->>'variant_id')::uuid AND a.taxon_id=e.taxon_id
 JOIN public.ob_standard_versions v ON v.exhibition_variant_id=a.id AND v.is_current AND v.taxon_id=a.taxon_id AND v.organization_id='FOI'
 WHERE a.active AND a.name=i->>'name' AND i->>'state'='VOCE' AND jsonb_array_length(i->'refs')=3
), codes AS (
 SELECT v FROM items CROSS JOIN LATERAL jsonb_array_elements(i->'refs') v
 WHERE i->>'state' IN ('VOCE','NON_RICONOSCIUTA') AND v->>0 IN ('C','O','B')
 AND (v->>1)::integer BETWEEN 1 AND 25 AND v->>2 ~ '^J-[0-9]+$' AND v->>3 ~ '^J-[0-9]+$'
 AND split_part(v->>2,'-',2)::int%2=1 AND split_part(v->>3,'-',2)::int=1+split_part(v->>2,'-',2)::int
), audit AS (
 SELECT (SELECT count(*)=12 AND count(distinct taxon_id)=12 AND bool_and(prior IS NULL OR prior=doc) FROM verified)
 AND (SELECT count(*)=156 AND count(distinct id)=156 FROM mutations)
 AND (SELECT count(*)=26 AND count(distinct id)=26 FROM variants)
 AND (SELECT count(*)=156 FROM public.ob_mutations WHERE status<>'SUPERSEDED' AND taxon_id IN (SELECT taxon_id FROM verified))
 AND (SELECT count(*)=501 AND count(distinct (taxon_id,lower(i->>'name')))=501
   AND count(*) FILTER(WHERE i->>'state'='NON_GIUDICATA' AND NOT i?'refs')=71
   AND count(*) FILTER(WHERE i->>'state'='NON_RICONOSCIUTA')=1
   AND count(*) FILTER(WHERE i->>'state'='VOCE')=279
   AND sum(coalesce(jsonb_array_length(i->'refs'),0))=772 FROM items)
 AND (SELECT count(*)=772 FROM codes) AS ok,
 (SELECT count(*) FROM verified) AS specie,(SELECT count(*) FROM mutations) AS mutazioni,
 (SELECT count(*) FROM variants) AS varieta,(SELECT count(*) FROM items) AS ricerche,
 (SELECT count(*) FROM codes) AS coppie_codici,(SELECT count(*) FROM verified WHERE prior=doc) AS gia_presenti
)
SELECT * FROM audit;
