-- Solo lettura. Controlla stato, fonti, appartenenza e unicità delle voci estratte.
WITH targets(vid,tid,src,doc) AS (
 SELECT id,taxon_id,source_id,metadata->'foi_italia_efi_profiles' FROM public.ob_standard_versions
 WHERE metadata#>>'{foi_italia_efi_profiles,block}'='48'
)
, checked AS (
 SELECT x.*, v.metadata->'foi_italia_efi_profiles' AS previous
 FROM targets x JOIN public.ob_standard_versions v ON v.id=x.vid AND v.taxon_id=x.tid AND v.source_id=x.src
 JOIN public.ob_taxa t ON t.id=x.tid AND t.group_code='EFI' AND t.active
 JOIN public.ob_sources s ON s.id=x.src AND s.organization_id='FOI'
 WHERE v.is_current AND v.status<>'SUPERSEDED' AND v.metadata#>>'{foi_italia_review,state}'='FOI_SOURCE_REVIEW_REQUIRED'
 AND x.doc->>'taxon_id'=v.taxon_id::text AND x.doc->>'version_id'=v.id::text
 AND x.doc->>'scope'='FOI_EXTRACT_REVIEW_REQUIRED' AND x.doc->>'block'='48'
 AND x.doc->>'edition_confirmed'='false' AND x.doc->>'admission_confirmed'='false'
 AND x.doc->'documents'->(x.doc->>'base')->>'sha256'=v.metadata#>>'{foi_italia_pdf_block34,sha256}'
 AND x.doc->'documents'->(x.doc->>'base')->>'pdf'=v.metadata#>>'{foi_italia_pdf_block34,document}'
 AND (SELECT count(DISTINCT j.metadata->>'grid_code') FROM public.ob_judging_sheet_templates j
   WHERE j.taxon_id=t.id AND j.is_current AND j.official_sheet AND j.organization_id='FOI'
   AND j.source_id='src:foi:efi:scheda-2026-09-07' AND j.metadata#>>'{foi_italia_grid_block31,state}'='FOI_PRINTED_SCALE_CHECKED')=2
), notices AS (
 SELECT tid,n FROM checked CROSS JOIN LATERAL jsonb_array_elements(doc->'notices') n
), supported AS (
 SELECT n FROM notices JOIN checked c USING(tid)
 WHERE (n ? 'variant_id')<>(n ? 'mutation_id') AND length(n->>'text')>30
 AND (n->>'url' LIKE 'https://www.foi.it/news-documenti-pubblicazioni/verbali/%' OR
      ((n->>'page')::int BETWEEN 1 AND (c.doc->'documents'->(c.doc->>'base')->>'length')::int
       AND n->>'reference'=c.doc->'documents'->(c.doc->>'base')->>'pdf'))
 AND (EXISTS (SELECT FROM public.ob_exhibition_variants e WHERE e.id::text=n->>'variant_id' AND e.taxon_id=c.tid AND e.active AND e.name=n->>'name')
 OR EXISTS (SELECT FROM public.ob_mutations m WHERE m.id::text=n->>'mutation_id' AND m.taxon_id=c.tid AND m.status<>'SUPERSEDED' AND m.name=n->>'name'))
), profiles AS (
 SELECT tid,doc,p FROM checked CROSS JOIN LATERAL jsonb_array_elements(doc->'profiles') p
), valid AS (
 SELECT * FROM profiles WHERE (p ? 'variant_id')<>(p ? 'mutation_id') AND jsonb_array_length(p->'items')>=1
 AND (EXISTS (SELECT FROM public.ob_exhibition_variants e WHERE e.taxon_id=tid AND e.active AND e.id::text=p->>'variant_id' AND e.name=p->>'name')
 OR EXISTS (SELECT FROM public.ob_mutations m WHERE m.taxon_id=tid AND m.status<>'SUPERSEDED' AND m.id::text=p->>'mutation_id' AND m.name=p->>'name'))
), items AS (
 SELECT tid,doc,p->>'name' AS scope,it FROM valid CROSS JOIN LATERAL jsonb_array_elements(p->'items') it
 UNION ALL SELECT tid,doc,'*',it FROM checked CROSS JOIN LATERAL jsonb_array_elements(doc->'common') it
), gate AS (
 SELECT (SELECT count(*)=4 AND bool_and(previous IS NULL OR previous=doc) FROM checked)
 AND (SELECT count(*)=5 FROM notices)
 AND (SELECT count(DISTINCT coalesce(n->>'variant_id',n->>'mutation_id'))=5 FROM supported)
 AND NOT EXISTS (SELECT FROM supported JOIN profiles ON coalesce(p->>'variant_id',p->>'mutation_id')=coalesce(n->>'variant_id',n->>'mutation_id'))
 AND (SELECT count(*)=10 FROM profiles)
 AND (SELECT count(*)=10 AND count(DISTINCT (tid,p->>'name'))=10 FROM valid)
 AND (SELECT count(*)=103 AND count(DISTINCT (tid,scope,it->>'label'))=103
 AND bool_and(coalesce(length(it->>'text')>8 AND NOT (it ? 'score') AND (it->>'page')::int BETWEEN 1
  AND (doc->'documents'->(it->>'source')->>'length')::int
  AND doc->'documents'->(it->>'source')->>'sha256' ~ '^[0-9a-f]{64}$',false)) FROM items) AS ok
)
SELECT ok AND (SELECT count(*)=4 FROM targets) AS ok, (SELECT count(*) FROM checked) AS documenti,
 (SELECT count(*) FROM valid) AS profili, (SELECT count(*) FROM supported) AS avvisi, (SELECT count(*) FROM items) AS voci,
 (SELECT count(*) FROM valid WHERE p ? 'limit') AS parziali,
 (SELECT count(*) FROM valid WHERE p ? 'mutation_id') AS mutazioni,
 (SELECT count(*) FROM valid WHERE p ? 'variant_id') AS varieta FROM gate;
