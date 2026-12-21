-- Sviluppo 34.18.105. Only the two explicitly typed transmission models.
-- Abort if another release changed the underlying view or if any earlier authorization changes.
DO $migration$
DECLARE body text; guard text; needle text; before_ids uuid[]; after_ids uuid[];
BEGIN
  SELECT pg_get_viewdef('public.ob_global_verified_genetic_rules'::regclass,true) INTO body;
  IF md5(body) <> '226159f6d9f8c73bb09fe1dbc722ccff' THEN RAISE EXCEPTION 'Unexpected genetic rule view. Review changes first'; END IF;
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  guard := $scope$g.status = 'VERIFIED' AND NOT COALESCE(g.carrier_inference_from_photo,false)
                 AND g.rule_type='VARIANT_TRANSMISSION_ONLY'
                 AND m.metadata->>'specific_engine_required'='true'
                 AND m.metadata->>'required_engine'=g.offspring_rule->>'engine'
                 AND m.metadata->>'transmission_only'='true' AND g.metadata->>'transmission_only'='true'
                 AND m.metadata->>'phenotype_prediction_allowed'='false' AND g.metadata->>'phenotype_prediction_allowed'='false'
                 AND g.metadata->>'requires_explicit_genotypes'='true' AND m.metadata->>'lineage_confirmation_required'='true'
                 AND m.dominance IS NULL AND g.dominance IS NULL
                 AND m.sex_linked IS NOT DISTINCT FROM g.sex_linked
                 AND g.sex_linked IS NOT DISTINCT FROM (CASE g.inheritance_mode WHEN 'SEX_LINKED' THEN true WHEN 'AUTOSOMAL_TRANSMISSION_ONLY' THEN false ELSE NULL END)
                 AND m.status='VERIFIED' AND m.taxon_id=g.taxon_id
                 AND m.source_id=g.source_id AND m.inheritance_mode=g.inheritance_mode
                 AND m.metadata->>'specific_runtime_tested'='true'
                 AND g.metadata->>'verified_rule_end_to_end_tested'='true'
                 AND g.offspring_rule->>'engine'=g.metadata->>'runtime_model'
                 AND EXISTS (
                   SELECT 1 FROM public.ob_taxa as t
                   JOIN (VALUES
                     ('Platycercus eximius', 'Aqua', 'SRC_OA_20261221_V105_PLATYCERCUS_EXIMIUS_AQUA', 'AUTOSOMAL_TRANSMISSION_ONLY', '{"allowed":["WT/WT","WT/Aqua","WT/Blu","Aqua/Aqua","Aqua/Blu","Blu/Blu"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["WT/WT","WT/Aqua","WT/Blu","Aqua/Aqua","Aqua/Blu","Blu/Blu"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"AUTOSOMAL_ALLELE_COUNTS_V1","scope":"Una segnalazione di Aqua nella Rosella comune non dimostra l’identità della linea. Usa il calcolo solo se i due genotipi sono documentati allo stesso locus autosomico. WT indica l’allele di riferimento. Sono esclusi Turchese, Parblue generico e previsioni del colore.","scope_label":"Serie Aqua e Blu","requires_explicit_genotypes":true,"excluded_parent_traits":["turchese","turquoise","parblue","par-blue","ibrido"],"transmission_only":true,"lineage_confirmation":"Confermo per entrambi i genitori gli alleli documentati allo stesso locus autosomico e l’identificazione di Aqua distinta da Turchese.","phenotype_inference":false,"carrier_inference":false,"alleles":["WT","Aqua","Blu"],"copy_labels":{"WT/WT":"Due alleli di riferimento","WT/Aqua":"Un allele di riferimento e uno Aqua","WT/Blu":"Un allele di riferimento e uno Blu","Aqua/Aqua":"Due alleli Aqua","Aqua/Blu":"Un allele Aqua e uno Blu","Blu/Blu":"Due alleli Blu"},"requires_same_locus":true}'::jsonb),
                     ('Pyrrhura molinae', 'Fattore Scuro', 'SRC_OA_20261221_V105_PYRRHURA_MOLINAE_FATTORE_SCURO', 'AUTOSOMAL_TRANSMISSION_ONLY', '{"allowed":["AA","Aa","aa"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["AA","Aa","aa"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"AUTOSOMAL_TRANSMISSION_ONLY_V1","scope":"La tabella NBvV distingue D da Viola e indica D come incerto nella specie. Una linea descritta inizialmente come Scuro è risultata Viola. Per una linea D documentata si calcolano soltanto le copie ereditate.","scope_label":"Scuro (D)","requires_explicit_genotypes":true,"excluded_parent_traits":["viola","violet","ibrido"],"transmission_only":true,"lineage_confirmation":"Confermo che i documenti dei due genitori distinguono il fattore autosomico D da Viola e indicano il numero di copie.","phenotype_inference":false,"carrier_inference":false,"dose_labels":{"AA":"Nessuna copia del fattore Scuro (D)","Aa":"Una copia del fattore Scuro (D)","aa":"Due copie del fattore Scuro (D)"}}'::jsonb)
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
