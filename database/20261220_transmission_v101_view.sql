-- Sviluppo 34.18.101. Only the three explicitly typed transmission models.
-- Abort if another release changed the underlying view or if any earlier authorization changes.
DO $migration$
DECLARE body text; guard text; needle text; before_ids uuid[]; after_ids uuid[];
BEGIN
  SELECT pg_get_viewdef('public.ob_global_verified_genetic_rules'::regclass,true) INTO body;
  IF md5(body) <> 'cf24d9c1aa86ce5ea92f33aa46ed9575' THEN RAISE EXCEPTION 'Unexpected genetic rule view. Review changes first'; END IF;
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  guard := $scope$g.status = 'VERIFIED' AND NOT COALESCE(g.carrier_inference_from_photo,false)
                 AND m.status='VERIFIED' AND m.taxon_id=g.taxon_id
                 AND m.source_id=g.source_id AND m.inheritance_mode=g.inheritance_mode
                 AND m.metadata->>'specific_runtime_tested'='true'
                 AND g.metadata->>'lineage_confirmation_required'='true'
                 AND g.metadata->>'phenotype_prediction_allowed'='false'
                 AND g.metadata->>'verified_rule_end_to_end_tested'='true'
                 AND g.offspring_rule->>'engine'=g.metadata->>'runtime_model'
                 AND EXISTS (
                   SELECT 1 FROM public.ob_taxa as t
                   JOIN (VALUES
                     ('Pyrrhula pyrrhula', 'Satinet', 'SRC_OA_20261220_V101_PYRRHULA_PYRRHULA_SATINET', 'SEX_LINKED', '{"allowed":["ZZ","ZmZ","ZmZm"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["ZW","ZmW"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"Z_TRANSMISSION_ONLY_V1","scope":"Solo per una linea Satinet con trasmissione confermata sul cromosoma Z. Il calcolo distingue maschi e femmine e indica le copie ereditate. Il colore resta indeterminato.","scope_label":"Satinet","requires_explicit_genotypes":true,"excluded_parent_traits":["ino autosomico","fallow","pastello"],"transmission_only":true,"lineage_confirmation":"Confermo di aver identificato la variante Satinet legata al cromosoma Z per questo incrocio.","phenotype_inference":false,"carrier_inference":false}'::jsonb),
                     ('Forpus xanthopterygius', 'Ino', 'SRC_OA_20261220_V101_FORPUS_XANTHOPTERYGIUS_INO', 'SEX_LINKED', '{"allowed":["ZZ","ZmZ","ZmZm"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["ZW","ZmW"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"Z_TRANSMISSION_ONLY_V1","scope":"Solo per la linea Lutino segnalata in F. xanthopterygius con trasmissione sul cromosoma Z confermata nei riproduttori. Si stimano le copie per sesso. Sono esclusi Ino autosomico, F. crassirostris e ibridi.","scope_label":"Lutino","requires_explicit_genotypes":true,"excluded_parent_traits":["ino autosomico","nsl","crassirostris","coelestis","ibrido"],"transmission_only":true,"lineage_confirmation":"Confermo di aver identificato la linea Lutino legata al cromosoma Z di F. xanthopterygius per questo incrocio.","phenotype_inference":false,"carrier_inference":false}'::jsonb),
                     ('Psittacula eupatria', 'Opalino', 'SRC_OA_20261220_V101_PSITTACULA_EUPATRIA_OPALINO', 'SEX_LINKED', '{"allowed":["ZZ","ZmZ","ZmZm"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["ZW","ZmW"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"Z_TRANSMISSION_ONLY_V1","scope":"Solo per l’Opalino op legato al cromosoma Z dell’Alessandrino. Si calcolano le copie per sesso con genotipi certi. Sono esclusi gli ibridi e il Parrocchetto dal collare.","scope_label":"Opalino (op)","requires_explicit_genotypes":true,"excluded_parent_traits":["krameri","collare","ibrido","ibrida"],"transmission_only":true,"lineage_confirmation":"Confermo di aver identificato la variante op legata al cromosoma Z di P. eupatria per questo incrocio.","phenotype_inference":false,"carrier_inference":false}'::jsonb)
                   ) AS spec(species,mutation,source,mode,male,female,offspring)
                   ON spec.species=t.scientific_name
                   WHERE t.id=m.taxon_id AND spec.mutation=m.name AND spec.source=g.source_id
                     AND spec.mode=g.inheritance_mode AND spec.male=g.male_rule
                     AND spec.female=g.female_rule AND spec.offspring=g.offspring_rule
                 )$scope$;
  needle := $anchor$            WHEN lower(COALESCE(m.metadata ->> 'specific_engine_required'::text, 'false'::text)) = 'true'::text THEN $anchor$;
  IF cardinality(string_to_array(body,needle)) <> 3 THEN RAISE EXCEPTION 'Unknown view layout'; END IF;
  body := replace(body,needle||$status$'SPECIFIC_ENGINE_REQUIRED'::text$status$,
    '            WHEN '||guard||' THEN ''READY''::text'||chr(10)||needle||$status$'SPECIFIC_ENGINE_REQUIRED'::text$status$);
  body := replace(body,needle||$engine$m.metadata ->> 'required_engine'::text$engine$,
    '            WHEN '||guard||' THEN g.offspring_rule ->> ''engine'' '||chr(10)||needle||$engine$m.metadata ->> 'required_engine'::text$engine$);
  IF cardinality(string_to_array(body,guard)) <> 3 THEN RAISE EXCEPTION 'Both engine conditions are required'; END IF;
  EXECUTE 'CREATE OR REPLACE VIEW public.ob_global_verified_genetic_rules WITH (security_invoker=true) AS '||body;
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO after_ids FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF before_ids IS DISTINCT FROM after_ids THEN RAISE EXCEPTION 'Unexpected authorization change'; END IF;
END $migration$;
