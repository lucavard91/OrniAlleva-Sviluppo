-- Sviluppo 34.18.98. Only the three explicitly typed transmission models.
-- Abort if another release changed the underlying view or if any earlier authorization changes.
DO $migration$
DECLARE body text; guard text; needle text; before_ids uuid[]; after_ids uuid[];
BEGIN
  SELECT pg_get_viewdef('public.ob_global_verified_genetic_rules'::regclass,true) INTO body;
  IF md5(body) <> 'cb8782baf0829e253ae735ce8594a987' THEN RAISE EXCEPTION 'Unexpected genetic rule view. Review changes first'; END IF;
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  guard := $scope$g.status = 'VERIFIED' AND NOT COALESCE(g.carrier_inference_from_photo,false)
                 AND m.status='VERIFIED' AND m.taxon_id=g.taxon_id
                 AND m.source_id=g.source_id AND m.inheritance_mode=g.inheritance_mode
                 AND m.metadata->>'specific_runtime_tested'='true'
                 AND g.metadata->>'verified_rule_end_to_end_tested'='true'
                 AND g.offspring_rule->>'engine'=g.metadata->>'runtime_model'
                 AND EXISTS (
                   SELECT 1 FROM public.ob_taxa as t
                   JOIN (VALUES
                     ('Amazona aestiva', 'Parblue Acquamarina', 'SRC_OA_20261220_AMAZONA_AESTIVA', 'BLUE_LOCUS_ALLELIC', '{"allowed":["WT/WT","WT/blue3","blue3/blue3","WT/blue4","blue4/blue4"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["WT/WT","WT/blue3","blue3/blue3","WT/blue4","blue4/blue4"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"SPECIES_AUTOSOMAL_ALLELIC_V1","scope":"Solo blue3 oppure blue4 rispetto all’ancestrale, con variante confermata. Esclusi blue3 con blue4 e la serie italiana blue1 e blue2. Il calcolo indica le copie ereditate, senza prevedere la tinta.","scope_label":"Acquamarina","requires_explicit_genotypes":true,"excluded_parent_traits":["italiano","italian blue","blue1","blue2"],"transmission_only":true,"alleles":["WT","blue3","blue4"],"phenotypes":{"WT/WT":"Ancestrale","WT/blue3":"Ancestrale","blue3/blue3":"Due copie di blue3","WT/blue4":"Ancestrale","blue4/blue4":"Due copie di blue4"},"unlisted_crosses":"BLOCK_ENTIRE_CROSS","unknown_phenotypes_allowed":false,"double_heterozygote_allowed":false}'::jsonb),
                     ('Psittacula alexandri', 'Aqua', 'SRC_OA_20261220_PSITTACULA_ALEXANDRI', 'BLUE_LOCUS_ALLELIC', '{"allowed":["WT/WT","WT/blue2","blue2/blue2"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["WT/WT","WT/blue2","blue2/blue2"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"SPECIES_AUTOSOMAL_ALLELIC_V1","scope":"Solo blue2 identificato nel test, rispetto all’ancestrale. NeorniLab lo elenca come Aqua e Ampligen indica Blu per l’omozigote. Il calcolo indica le copie di blue2, senza attribuire una tinta. Esclusi blue1, blue3 e gli incroci tra varianti.","scope_label":"Aqua (blue2)","requires_explicit_genotypes":true,"excluded_parent_traits":["blue1","blue3","blu integrale","parblue"],"transmission_only":true,"alleles":["WT","blue2"],"phenotypes":{"WT/WT":"Ancestrale","WT/blue2":"Ancestrale","blue2/blue2":"Due copie di blue2"},"unlisted_crosses":"BLOCK_ENTIRE_CROSS","unknown_phenotypes_allowed":false,"double_heterozygote_allowed":false}'::jsonb),
                     ('Erythrura coloria', 'Lutino', 'SRC_OA_20261220_ERYTHRURA_COLORIA', 'SEX_LINKED', '{"allowed":["ZZ","ZmZ","ZmZm"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"allowed":["ZW","ZmW"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb, '{"engine":"Z_TRANSMISSION_ONLY_V1","scope":"Solo trasmissione della variante Lutino legata al cromosoma Z con genotipi noti. La dominanza non è documentata. Si indicano le copie ereditate per sesso, senza prevedere il colore né classificare i portatori.","scope_label":"Lutino sul cromosoma Z","requires_explicit_genotypes":true,"excluded_parent_traits":["verde mare","sea green","avorio","ivory"],"transmission_only":true,"phenotype_inference":false,"carrier_inference":false}'::jsonb)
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
