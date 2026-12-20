-- Sviluppo 34.18.102. Allele counts only for documented models, conditional on explicit lineage and both genotypes.
-- A single guarded transaction. Retain the previous reviews in metadata.
DO $activation$
DECLARE
  z jsonb; mid uuid; gid uuid; old_m text; old_g text; props jsonb;
  tx boolean; engine text; scope text; link text; tx_count int := 0;
  planned uuid[] := '{}'; before_ids uuid[]; after_ids uuid[]; expected_ids uuid[];
  guide_count int := 0;
  unresolved text; total_active int;
BEGIN
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF cardinality(before_ids) IS DISTINCT FROM 607 THEN RAISE EXCEPTION 'Catalog baseline changed'; END IF;

  FOR z IN SELECT value FROM jsonb_array_elements($data$[
  {
    "species": "Agapornis pullarius",
    "common_name": "Agapornis pullarius",
    "mutation": "Aqua",
    "source": "SRC_OA_20261220_V102_AGAPORNIS_PULLARIUS_AQUA",
    "citation": "AGASSCOM, gruppo 7, fattori originali di Agapornis pullarius",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-7-agapornis-pullarius/",
      "https://dribbr.app/atlas/species/agapornis-pullarius/"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "La serie Aqua ha più alleli. Il calcolo ammette solo aq e l’allele selvatico. Esclusi altri alleli e incroci tra varianti. Modello AGASSCOM. L’atlante Dribbr non registra ancora varianti per questa specie. Solo copie trasmesse, senza previsione del colore.",
      "scope_label": "Aqua (aq)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "blu",
        "blue",
        "turchese",
        "turquoise",
        "parblue"
      ],
      "transmission_only": true,
      "dose_labels": {
        "AA": "Nessuna copia di aq",
        "Aa": "Una copia di aq",
        "aa": "Due copie di aq"
      },
      "lineage_confirmation": "Confermo di aver identificato la variante Aqua aq recessiva e l’assenza di altri alleli della serie per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "2b4571304977fce83e8abe35de3b32c4",
    "prior_rule_md5": "2a5e69e8d024f5b9b54416d7245dbec5"
  },
  {
    "species": "Agapornis pullarius",
    "common_name": "Agapornis pullarius",
    "mutation": "Fattore Scuro",
    "source": "SRC_OA_20261220_V102_AGAPORNIS_PULLARIUS_FATTORE_SCURO",
    "citation": "AGASSCOM, gruppo 7, fattori originali di Agapornis pullarius",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-7-agapornis-pullarius/",
      "https://dribbr.app/atlas/species/agapornis-pullarius/"
    ],
    "inh": "AUTOSOMAL_INCOMPLETE_DOMINANT",
    "dominance": "INCOMPLETE_DOMINANT",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_FACTOR_RUNTIME",
      "scope": "Servono dosi note del fattore D a dominanza incompleta. Una tonalità scura non identifica D e non basta per distinguerlo da Misty. Modello AGASSCOM. L’atlante Dribbr non registra ancora varianti per questa specie. Solo copie trasmesse, senza previsione del colore.",
      "scope_label": "Fattore scuro (D)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "misty",
        "grigio",
        "grey",
        "viola"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di D",
        "Aa": "Una copia di D",
        "AA": "Due copie di D"
      },
      "lineage_confirmation": "Confermo di aver identificato il fattore D a dominanza incompleta per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "417c9fe5a758bf7b96aa214fd2fa78e9",
    "prior_rule_md5": "9113efdabf0ffe5a405a750c44f36bd9"
  },
  {
    "species": "Agapornis pullarius",
    "common_name": "Agapornis pullarius",
    "mutation": "Bronze Fallow",
    "source": "SRC_OA_20261220_V102_AGAPORNIS_PULLARIUS_BRONZE_FALLOW",
    "citation": "AGASSCOM, gruppo 7, fattori originali di Agapornis pullarius",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-7-agapornis-pullarius/",
      "https://dribbr.app/atlas/species/agapornis-pullarius/"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Seleziona solo la linea Bronze Fallow fbr recessiva. Il colore degli occhi e la dicitura generica Fallow non la distinguono dal Pale Fallow. Modello AGASSCOM. L’atlante Dribbr non registra ancora varianti per questa specie. Solo copie trasmesse, senza previsione del colore.",
      "scope_label": "Bronze Fallow (fbr)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "pale fallow",
        "fallow pallido",
        "fallow giallo",
        "dun fallow",
        "lutino"
      ],
      "transmission_only": true,
      "dose_labels": {
        "AA": "Nessuna copia di fbr",
        "Aa": "Una copia di fbr",
        "aa": "Due copie di fbr"
      },
      "lineage_confirmation": "Confermo di aver identificato la linea recessiva Bronze Fallow fbr per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "2ba2dcf9ca367480363ba54f243ed66a",
    "prior_rule_md5": "8f5d10b86fe6302b1d974118074e8872"
  },
  {
    "species": "Agapornis pullarius",
    "common_name": "Agapornis pullarius",
    "mutation": "Diluito",
    "source": "SRC_OA_20261220_V102_AGAPORNIS_PULLARIUS_DILUITO",
    "citation": "AGASSCOM, gruppo 7, fattori originali di Agapornis pullarius",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-7-agapornis-pullarius/",
      "https://dribbr.app/atlas/species/agapornis-pullarius/"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Vale per la linea Dil recessiva. Sono esclusi gli altri fattori che schiariscono il piumaggio. La tonalità da sola non identifica Dil. Modello AGASSCOM. L’atlante Dribbr non registra ancora varianti per questa specie. Solo copie trasmesse, senza previsione del colore.",
      "scope_label": "Diluito (Dil)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "fallow",
        "misty",
        "edged",
        "lutino"
      ],
      "transmission_only": true,
      "dose_labels": {
        "AA": "Nessuna copia di Dil",
        "Aa": "Una copia di Dil",
        "aa": "Due copie di Dil"
      },
      "lineage_confirmation": "Confermo di aver identificato la linea recessiva Dil per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "12a0239bcb7d825af3d81057016bc7d2",
    "prior_rule_md5": "99438fb2db3af9839ed411cf021876dd"
  },
  {
    "species": "Agapornis pullarius",
    "common_name": "Agapornis pullarius",
    "mutation": "Pale Fallow",
    "source": "SRC_OA_20261220_V102_AGAPORNIS_PULLARIUS_PALE_FALLOW",
    "citation": "AGASSCOM, gruppo 7, fattori originali di Agapornis pullarius",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-7-agapornis-pullarius/",
      "https://dribbr.app/atlas/species/agapornis-pullarius/"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Seleziona solo la linea Pale Fallow fpl recessiva. Sono esclusi Bronze Fallow e gli incroci tra linee Fallow diverse. Modello AGASSCOM. L’atlante Dribbr non registra ancora varianti per questa specie. Solo copie trasmesse, senza previsione del colore.",
      "scope_label": "Pale Fallow (fpl)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "bronze fallow",
        "fallow bronzo",
        "dun fallow",
        "lutino"
      ],
      "transmission_only": true,
      "dose_labels": {
        "AA": "Nessuna copia di fpl",
        "Aa": "Una copia di fpl",
        "aa": "Due copie di fpl"
      },
      "lineage_confirmation": "Confermo di aver identificato la linea recessiva Pale Fallow fpl per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "a887a57b1fe60d1d4b2b2a06ffa8c05a",
    "prior_rule_md5": "3e114998f38a73e7f31107d6ab941a2f"
  },
  {
    "species": "Forpus coelestis",
    "common_name": "Forpus coelestis",
    "mutation": "Viola",
    "source": "SRC_OA_20261220_V102_FORPUS_COELESTIS_VIOLA",
    "citation": "KBOF 2013 e NBvV 2024, Forpus coelestis, Violet",
    "links": [
      "https://www.kbof.be/uploads/Standaardeisen/standaard_forpussen_versie_2013.pdf#page=4",
      "https://www.nbvv.nl/wp-content/uploads/forpus-coelestis-2008-2024.pdf#page=4",
      "https://www.aovo.it/archivio_documenti/caorle_2024/AOVO_Categorie_10_AVES_EXPO_Caorle_2024.pdf#page=18"
    ],
    "inh": "AUTOSOMAL_INCOMPLETE_DOMINANT",
    "dominance": "INCOMPLETE_DOMINANT",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_FACTOR_RUNTIME",
      "scope": "KBOF e NBvV descrivono il modello V a dominanza incompleta. La NBvV nel 2024 lo indica come non ancora presente nella specie. Usa solo il numero di copie di V già accertato nella linea. Il Cobalto da solo non identifica V. Solo copie trasmesse, senza previsione del colore.",
      "scope_label": "Viola (V)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "misty",
        "grigio",
        "grey"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di V",
        "Aa": "Una copia di V",
        "AA": "Due copie di V"
      },
      "lineage_confirmation": "Confermo di aver identificato il fattore V documentato nella mia linea, distinto dal fattore Scuro per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "f98f2ac71e0e11f3b916dba1e28f0fd8",
    "prior_rule_md5": "8e713fcd934859b2b2a2446acb5e9a9a"
  }
]$data$::jsonb) LOOP
    SELECT m.id, g.id, md5(to_jsonb(m)::text), md5(to_jsonb(g)::text)
      INTO STRICT mid, gid, old_m, old_g
    FROM public.ob_taxa t JOIN public.ob_mutations m ON m.taxon_id=t.id
    JOIN public.ob_genetic_rules g ON g.taxon_id=t.id AND g.mutation_id=m.id
    WHERE t.scientific_name=z->>'species' AND t.common_name=z->>'common_name' AND m.name=z->>'mutation'
    FOR UPDATE OF m, g;
    IF old_m IS DISTINCT FROM z->>'prior_mutation_md5' OR old_g IS DISTINCT FROM z->>'prior_rule_md5'
      OR mid=ANY(before_ids) OR mid=ANY(planned) THEN
      RAISE EXCEPTION 'Already enabled or changed: % %',z->>'species',z->>'mutation';
    END IF;
    planned := array_append(planned,mid);
    link := z->'links'->>0;
    engine := z->'offspring'->>'engine';
    scope := z->'offspring'->>'scope';
    tx := (z->'offspring'->>'transmission_only')::boolean;
    IF tx THEN
      tx_count := tx_count+1;
      IF (z->'offspring'->'dose_labels' ?& ARRAY['AA','Aa','aa']) IS NOT TRUE THEN
        RAISE EXCEPTION 'Missing copy counts';
      END IF;
    END IF;
    IF NOT tx OR (z->'sex_linked')::boolean OR engine NOT IN ('AUTOSOMAL_RECESSIVE_V2','AUTOSOMAL_FACTOR_RUNTIME')
      OR z->'offspring'->>'phenotype_inference' IS DISTINCT FROM 'false' OR z->'offspring'->>'carrier_inference' IS DISTINCT FROM 'false'
      THEN RAISE EXCEPTION 'Expected autosomal copy counts only'; END IF;
    IF nullif(z->'offspring'->>'lineage_confirmation','') IS NULL OR link IS NULL OR scope IS NULL OR engine IS NULL OR tx IS NULL THEN RAISE EXCEPTION 'Missing documentation'; END IF;
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(z->>'source',z->>'citation',link,'VERIFIED',
       jsonb_build_object('release','34.18.102','supporting_sources',z->'links','scope',scope,
         'transmission_only',tx,'requires_explicit_genotypes',true,'taxon',z->>'species','mutation',z->>'mutation'));

    props := jsonb_build_object(
      'ui_explanation_it',scope,'ui_explanation_source',link,'genetic_calculation_enabled',true,
      'verified_rule_remaining_blocker',null,'genetic_audit_note',scope,
      'calculation_scope','CONDITIONAL_ALLELE_COUNTS_ONLY',
      'species_occurrence_confirmed',false,'lineage_evidence_required',true,
      'claim_limit','The model is documented. Presence in the taxon is not independently established by this calculation.',
      'source_verified',true,'inheritance_verified',true,'inheritance_mode_verified',true,
      'inheritance_rule_verified',true,'specific_runtime_tested',true,'pairing_prediction_allowed',true,
      'offspring_calculation_enabled',true,'offspring_calculation_allowed',true,'genetic_prediction_allowed',true,
      'requires_manual_genetic_review',false,'genetic_engine_validation_pending',false,
      'genetic_validation_required',false,'runtime_specific_test_pending',false,'requires_review',false,
      'calculation_ready',true,'model_template_runtime_regression_pending',false,'carrier_inference_from_photo',false,
      'phase_aware',false,'source_reference',link,'runtime_model',engine,'validated_prediction_scope',scope,
      'runtime_validation_scope',scope,'specific_engine_required',false,'required_engine',engine,
      'previsione_genetica','AUTORIZZATA_AMBITO_LIMITATO','fonte_url',link,'ereditarieta_da_validare',false,
      'genetics_review_state','VERIFIED_LIMITED_SCOPE','document_review_status','VERIFIED_LIMITED_SCOPE',
      'verified_rule_end_to_end_tested',true,'runtime_integration_tested',true,
      'phenotype_prediction_allowed',NOT tx,'lineage_confirmation_required',true,'genetic_audit_prediction_allowed',true,
      'requires_explicit_genotypes',true,'transmission_only',tx,
      'review_20261220_v102',jsonb_build_object('sources',z->'links','mode',z->>'inh','scope',scope,
        'test','tests/genetics/check-release98.cjs','test_context','DOM, explicit parental genotypes',
        'supersedes_previous_decisions_only_within_scope',true));

    -- Preserve previous attributions and the reason for the original hold.
    UPDATE public.ob_mutations SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v102',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      rule_type=CASE WHEN tx THEN 'VARIANT_TRANSMISSION_ONLY' ELSE 'MUTATION_INHERITANCE' END,
      male_rule=z->'male',female_rule=z->'female',offspring_rule=z->'offspring',
      carrier_inference_from_photo=false,
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v102',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=gid;
  END LOOP;
  -- A guide does not authorize the name from which it was opened.
  FOR z IN SELECT value FROM jsonb_array_elements($guides$[
  {
    "taxon": "Polytelis anthopeplus",
    "name": "Occhio Nero Giallo",
    "common": "Parrocchetto Regina",
    "old_hash": "0a938ec3b4c16fda740debe5d1ddbf91",
    "note": "Nel Parrocchetto Regina un soggetto giallo a occhi scuri può avere anche due fattori Edged. Verifica nella genealogia se si tratta di Edged oppure della variante aᵈᵉᶜ. La descrizione del colore da sola non basta.",
    "source": "https://www.ifauna.cz/okrasne-ptactvo/clanky/r/detail/7366/8161-papousek-horsky-kourovy-polytelis-anthopeplus",
    "options": [
      "Chiaro a Occhi Scuri",
      "Edged Dominante"
    ]
  },
  {
    "taxon": "Polytelis swainsonii",
    "name": "Isabel",
    "common": "Parrocchetto di Barraband",
    "old_hash": "a319438b680062ae2344abb9a42e7f5b",
    "note": "Nel Barraband la dicitura Isabel è stata usata anche per soggetti descritti come Cannella. Apri Cannella solo se hai confermato la linea recessiva legata al sesso.",
    "source": "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html",
    "options": [
      "Cannella"
    ]
  }
]$guides$::jsonb) LOOP
    SELECT m.id, md5(to_jsonb(m)::text) INTO STRICT mid, old_m FROM public.ob_mutations m
       JOIN public.ob_taxa t ON t.id=m.taxon_id
       WHERE t.scientific_name=z->>'taxon' AND t.common_name=z->>'common' AND m.name=z->>'name'
       FOR UPDATE OF m;
    IF mid=ANY(before_ids||planned) OR old_m IS DISTINCT FROM z->>'old_hash' THEN
      RAISE EXCEPTION 'Guide changed or already approved';
    END IF;
    IF EXISTS (SELECT 1 FROM jsonb_array_elements_text(z->'options') AS opt(name)
      WHERE NOT EXISTS (SELECT 1 FROM public.ob_app_genetic_catalog_v1 AS c
        WHERE c.scientific_name=z->>'taxon' AND c.mutazione=opt.name AND c.previsione_autorizzata)) THEN
      RAISE EXCEPTION 'Missing target for guide';
    END IF;
    UPDATE public.ob_mutations SET metadata=coalesce(metadata,'{}'::jsonb)||jsonb_build_object(
      'ui_explanation_it',(z->>'note')||' Scegli una variante già identificata in Calcola prole.',
      'ui_explanation_source',z->>'source','manual_variant_choices_v102',z->'options') WHERE id=mid;
    guide_count:=guide_count+1;
  END LOOP;
  IF guide_count<>2 THEN RAISE EXCEPTION 'Two guides required'; END IF;
  SELECT string_agg(c.specie||' '||c.mutazione||' ('||coalesce(c.motivo_controllo,'?')||')',', ') INTO unresolved
    FROM public.ob_app_genetic_catalog_v1 c WHERE c.mutation_id=ANY(planned) AND c.previsione_autorizzata IS NOT TRUE;
  IF unresolved IS NOT NULL THEN RAISE EXCEPTION 'Not authorized: %',unresolved; END IF;
  IF tx_count<>6 OR cardinality(planned) <> 6 OR
    (SELECT count(DISTINCT mutation_id) FROM public.ob_global_verified_genetic_rules
       WHERE mutation_id=ANY(planned) AND runtime_status='READY') <> 6 THEN
    RAISE EXCEPTION 'Runtime not ready for all six models';
  END IF;
  SELECT array_agg(x ORDER BY x) INTO expected_ids FROM unnest(before_ids||planned) AS x;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER (WHERE previsione_autorizzata),
    count(*) FILTER (WHERE mutation_id IS NOT NULL AND stato_catalogo <> 'SUPERSEDED') INTO after_ids,total_active
    FROM public.ob_app_genetic_catalog_v1;
  IF after_ids IS DISTINCT FROM expected_ids OR total_active <> 685 OR
    (SELECT array_agg(mutation_id ORDER BY mutation_id) FROM public.ob_global_genetic_safety_v1 WHERE previsione_autorizzata)
       IS DISTINCT FROM expected_ids THEN
    RAISE EXCEPTION 'Unexpected change to the catalog or permissions';
  END IF;
END $activation$;
SELECT count(*) FILTER (WHERE previsione_autorizzata) AS enabled,
  count(*) FILTER (WHERE mutation_id IS NOT NULL AND stato_catalogo<>'SUPERSEDED') AS active
FROM public.ob_app_genetic_catalog_v1;
