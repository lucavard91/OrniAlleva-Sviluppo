-- Sola lettura. Controlla gli identificativi, tutti i metadati precedenti e le singole evidenze.
WITH data AS (
 SELECT taxon_id,metadata->'foi_italia_op_scope58' doc FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_op_scope58'
), valid AS (
 SELECT t.id,j.id template_id,d.doc,j.metadata->'foi_italia_op_scope58' old,md5((j.metadata-'foi_italia_op_alias68'-'foi_italia_op_show67'-'foi_italia_op_show66'-'foi_italia_op_scope58'-'foi_italia_op_lookup59')::text) fingerprint
 FROM data d JOIN public.ob_taxa t ON t.id=d.taxon_id AND t.active AND t.group_code='PSITTACIFORMI'
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=t.id AND j.is_current AND j.status='VERIFIED' AND j.official_sheet
 WHERE j.organization_id='FOI' AND j.source_id='src:foi:psittacidi:scheda-2022'
 AND j.metadata->>'grid_code' IN ('PSITTACIDI_STANDARD','PSITTACIDI_CREST')
 AND j.metadata#>>'{foi_italia_grid_block32,state}'='FOI_PRINTED_SCALE_CHECKED'
 AND j.metadata#>>'{foi_italia_op_table53,taxon_id}'=t.id::text
 AND t.scientific_name=d.doc->>'scientific' AND t.id::text=d.doc->>'taxon_id'
 AND d.doc->>'issuer'='FOI' AND d.doc->>'season'='2026'
 AND d.doc->>'category_confirmed'='false' AND d.doc->>'standard_confirmed'='false'
 AND NOT EXISTS (SELECT 1 FROM public.ob_standard_versions v WHERE v.taxon_id=t.id AND v.is_current
 AND v.metadata#>>'{foi_italia_review,state}' IN ('FOI_SOURCE_REVIEW_REQUIRED','FOI_VIGENTE_VERIFICATO'))
 AND (SELECT sum(official_max)=100 AND jsonb_agg(jsonb_build_array(criterion_name,official_max) ORDER BY sort_order)=j.metadata#>'{foi_italia_grid_block32,scale}'
 FROM public.ob_judging_sheet_fields WHERE template_id=j.id)
), codes AS (
 SELECT taxon_id,r FROM data CROSS JOIN LATERAL jsonb_array_elements(doc->'refs') r
 WHERE r->>0 IN ('C','O','B') AND r->>2 ~ '^J-[0-9]+$' AND r->>3 ~ '^J-[0-9]+$'
 AND substr(r->>2,3)::int%2=1 AND substr(r->>3,3)::int=1+substr(r->>2,3)::int
), audit AS (
 SELECT (SELECT count(*)=297 AND count(DISTINCT template_id)=297 AND count(DISTINCT id)=297
 AND md5(string_agg(template_id::text||':'||fingerprint,'|' ORDER BY template_id))='e412ae7e712048524dbb0fabb5bcbb00'
 AND bool_and(old IS NULL OR old=doc) FROM valid)
 AND (SELECT count(*)=297 AND count(*) FILTER(WHERE doc->>'state'='OMISSIONE_EDIZIONE')=12
 AND count(*) FILTER(WHERE doc->>'state'='RICERCA_APERTA')=280
 AND count(*) FILTER(WHERE doc->>'group'='APERTO' AND doc->'refs'='[]'::jsonb)=159
 AND md5(string_agg(taxon_id::text||':'||md5(doc::text),'|' ORDER BY taxon_id))='294a47078a73ebdbb166ae50d3f17066'
 AND sum(jsonb_array_length(doc->'refs'))=350 FROM data)
 AND (SELECT count(*)=350 AND count(DISTINCT taxon_id)=138 AND count(DISTINCT(taxon_id,r->>0,r->>2))=350 FROM codes)
 AS ok, (SELECT count(*) FROM valid) schede, (SELECT count(*) FROM valid WHERE doc ? 'document') fascicolo,
 (SELECT count(*) FROM valid WHERE doc->>'state'='OMISSIONE_EDIZIONE') omissioni,
 (SELECT count(DISTINCT taxon_id) FROM codes) con_gruppo,(SELECT count(*) FROM codes) rinvii,
 (SELECT count(*) FROM valid WHERE old=doc) gia_presenti
)
SELECT * FROM audit;
