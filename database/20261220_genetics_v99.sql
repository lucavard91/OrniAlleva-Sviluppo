-- Sviluppo 34.18.99. Only the standard engines for explicitly specified parental genotypes.
-- A single guarded transaction. Retain the previous reviews in metadata.
DO $activation$
DECLARE
  z jsonb; mid uuid; gid uuid; old_m text; old_g text; props jsonb;
  tx boolean; engine text; scope text; link text; tx_count int := 0;
  planned uuid[] := '{}'; before_ids uuid[]; after_ids uuid[]; expected_ids uuid[];
  unresolved text; total_active int;
BEGIN
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF cardinality(before_ids) IS DISTINCT FROM 587 THEN RAISE EXCEPTION 'Catalog baseline changed'; END IF;

  FOR z IN SELECT value FROM jsonb_array_elements($data$[
  {
    "species": "Polytelis anthopeplus",
    "common_name": "Parrocchetto Regina",
    "mutation": "Turchese",
    "source": "SRC_OA_20261220_V99_POLYTELIS_ANTHOPEPLUS_TURCHESE",
    "citation": "W. S., Perruche mélanure, settembre 2019, p. 3",
    "links": [
      "https://v-assets.cdnsw.com/fs/Root/eojy0-Polytelis-anthopeplus.pdf#page=3",
      "https://www.neornilab.be/analyses/polytelis-anthopeplus-regent-parrot"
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
      "scope": "Solo Turchese recessivo della stessa linea rispetto all’ancestrale. Non usare il test blue1 come prova del Turchese. Esclusi Blu, altre varianti e incroci tra alleli diversi.",
      "scope_label": "Turchese",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "blue1",
        "blue2",
        "blu integrale",
        "aqua",
        "azzurro"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "95c4e04e1d4d17ce9fff8f2e9652ce7c",
    "prior_rule_md5": "0bc47f5fad2826fef6b067b9e0a9c7e0"
  },
  {
    "species": "Agapornis roseicollis",
    "common_name": "Agapornis roseicollis",
    "mutation": "Quartz",
    "source": "SRC_OA_20261220_V99_AGAPORNIS_ROSEICOLLIS_QUARTZ",
    "citation": "AGASSCOM, gruppo 1, Quartz",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-1-agapornis-roseicollis/"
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
      "scope": "Solo la linea recessiva Quartz indicata come Marbled tipo 2 da AGASSCOM. Non dedurre il genotipo dalle ali chiare. Esclusi Marbled comune, Jasp ed eventuali combinazioni tra linee.",
      "scope_label": "Quartz",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "marbled",
        "jasp",
        "edged",
        "ala grigia",
        "pale"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "7350b396d1ca04d72dc2552ff08a1ad4",
    "prior_rule_md5": "a8ef80679f6f4247a57568132b985bdd"
  },
  {
    "species": "Agapornis roseicollis",
    "common_name": "Agapornis roseicollis",
    "mutation": "Snowy",
    "source": "SRC_OA_20261220_V99_AGAPORNIS_ROSEICOLLIS_SNOWY",
    "citation": "AGASSCOM, gruppo 1, Snowy",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-1-agapornis-roseicollis/"
    ],
    "inh": "AUTOSOMAL_DOMINANT",
    "dominance": "DOMINANT",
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
      "scope": "Solo la linea dominante Snowy con genotipi accertati. Il calcolo distingue eterozigoti e omozigoti al concepimento. Esclusi pezzatura, perdita di pigmento acquisita ed estensione del bianco.",
      "scope_label": "Snowy",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "pezzato",
        "pied",
        "marbled",
        "ino",
        "pallid"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "1d5c6006d43fa843e7c9cfd555893338",
    "prior_rule_md5": "6f6b516a8ea15b932b7a594541333498"
  },
  {
    "species": "Agapornis fischeri",
    "common_name": "Agapornis fischeri",
    "mutation": "Grigio",
    "source": "SRC_OA_20261220_V99_AGAPORNIS_FISCHERI_GRIGIO",
    "citation": "AGASSCOM, gruppo 3, Gray GR e Slaty Slt",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-3-agapornis-fischeri/"
    ],
    "inh": "AUTOSOMAL_DOMINANT",
    "dominance": "DOMINANT",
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
      "scope": "Solo il fattore dominante GR identificato in genealogia. Il nome Slaty è ambiguo nello standard. La voce Slaty Slt resta separata. Il solo colore grigio non identifica il fattore.",
      "scope_label": "Grigio GR",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "slaty",
        "ardesia",
        "steel blue",
        "slt",
        "viola",
        "scuro"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "819716b4b24b4bbdf9e651b20484a2c0",
    "prior_rule_md5": "7c6f1fdc7719fc46447f1068aadebd3b"
  },
  {
    "species": "Agapornis personatus",
    "common_name": "Agapornis personatus",
    "mutation": "Cannella",
    "source": "SRC_OA_20261220_V99_AGAPORNIS_PERSONATUS_CANNELLA",
    "citation": "AGASSCOM, gruppo 2, Canela Cin e Pastel",
    "links": [
      "https://agasscom.org/site/pt/padroes-e-nomenclatura/mutacoes-originais/grupo-2-agapornis-personatus/",
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-2-agapornis-personatus/"
    ],
    "inh": "SEX_LINKED_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": true,
    "male": {
      "allowed": [
        "ZZ",
        "ZmZ",
        "ZmZm"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "ZW",
        "ZmW"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "Z_LINKED_RECESSIVE_RUNTIME",
      "scope": "Solo la linea Cin a trasmissione recessiva legata al sesso identificata in genealogia. Il nome Pastel è ambiguo nello standard. Esclusi Pastello autosomico, Fallow e soggetti identificati solo dal colore.",
      "scope_label": "Cannella Cin",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "pastel",
        "fallow",
        "diluito",
        "dilute",
        "ino"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "a6f227887199e4f755aee2e819d3bce6",
    "prior_rule_md5": "3c6218ec6f00d9d72b0781ab168b2127"
  },
  {
    "species": "Agapornis lilianae",
    "common_name": "Agapornis lilianae",
    "mutation": "Ciuffato",
    "source": "SRC_OA_20261220_V99_AGAPORNIS_LILIANAE_CIUFFATO",
    "citation": "AGASSCOM, gruppo 5, Crested Cr",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-5-agapornis-lilianae/"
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
      "scope": "Solo fattore Cr di linea introdotta e documentata. Si calcolano le copie al concepimento. Non si prevedono presenza, forma del ciuffo o vitalità. Un ciuffo visibile non basta a identificare Cr.",
      "scope_label": "Ciuffato Cr",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "piumaggio anomalo",
        "arricciato",
        "frill"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di Cr",
        "Aa": "Una copia di Cr",
        "AA": "Due copie di Cr"
      },
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "4fbd7343f3c4885b87072d7b18845383",
    "prior_rule_md5": "efab680a9f19d8595ad50b4b6f6cc852"
  },
  {
    "species": "Agapornis personatus",
    "common_name": "Agapornis personatus",
    "mutation": "Ciuffato",
    "source": "SRC_OA_20261220_V99_AGAPORNIS_PERSONATUS_CIUFFATO",
    "citation": "AGASSCOM, gruppo 2, Crested Cr",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-2-agapornis-personatus/",
      "https://agasscom.org/site/pt/padroes-e-nomenclatura/mutacoes-originais/grupo-2-agapornis-personatus/"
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
      "scope": "Solo fattore Cr di linea introdotta e documentata. Si calcolano le copie al concepimento. Non si prevedono presenza, forma del ciuffo o vitalità. Un ciuffo visibile non basta a identificare Cr.",
      "scope_label": "Ciuffato Cr",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "piumaggio anomalo",
        "arricciato",
        "frill"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di Cr",
        "Aa": "Una copia di Cr",
        "AA": "Due copie di Cr"
      },
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "c82386031f22fe39a59b7a24133d2d13",
    "prior_rule_md5": "1a61d56f5c5c57aa5143131db9b00622"
  },
  {
    "species": "Psittacula eupatria",
    "common_name": "Psittacula eupatria",
    "mutation": "Fattore Scuro",
    "source": "SRC_OA_20261220_V99_PSITTACULA_EUPATRIA_FATTORE_SCURO",
    "citation": "AKQ Birds, Alexandrine Mutation Reference, Dark Green, maggio 2026",
    "links": [
      "https://akqbirds.com/mutation-reference/",
      "https://akqbirds.com/bloodlines/",
      "https://www.psittacula-world.com/EN/Mutations/P-eupatria.htm"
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
      "scope": "Solo trasmissione del fattore D nel modello AKQ con genotipi documentati. Il verde scuro da solo non distingue D da Viola. Esclusi Viola, misti e previsione della tinta.",
      "scope_label": "Fattore Scuro D",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "viola",
        "violet",
        "misty",
        "grigio",
        "grey"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di D",
        "Aa": "Una copia di D",
        "AA": "Due copie di D"
      },
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "35e3958590c7aa90f51f1ff5688e31ba",
    "prior_rule_md5": "4c2e2cf28553a9889be76146258a2c4e"
  },
  {
    "species": "Psittacula eupatria",
    "common_name": "Psittacula eupatria",
    "mutation": "Pezzato Dominante",
    "source": "SRC_OA_20261220_V99_PSITTACULA_EUPATRIA_PEZZATO_DOMINANTE",
    "citation": "AKQ Birds, Alexandrine Mutation Reference, Dominant Pied, maggio 2026",
    "links": [
      "https://akqbirds.com/mutation-reference/",
      "https://www.psittacula-world.com/EN/Mutations/P-eupatria.htm"
    ],
    "inh": "AUTOSOMAL_DOMINANT",
    "dominance": "DOMINANT",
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
      "scope": "Solo trasmissione del fattore Pi secondo il modello AKQ, se la linea dominante è già provata in genealogia. L’ereditarietà della pezzatura generica è incerta. Esclusi pezzato recessivo, estensione e posizione delle macchie.",
      "scope_label": "Pezzato dominante Pi",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "recessivo",
        "recessive",
        "rp",
        "arlecchino"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di Pi",
        "Aa": "Una copia di Pi",
        "AA": "Due copie di Pi"
      },
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "13376343efb58c9323e852fa2314b99c",
    "prior_rule_md5": "7cf436720d7b354c9f5be5ea5de69315"
  },
  {
    "species": "Psittacula eupatria",
    "common_name": "Psittacula eupatria",
    "mutation": "Pezzato Recessivo",
    "source": "SRC_OA_20261220_V99_PSITTACULA_EUPATRIA_PEZZATO_RECESSIVO",
    "citation": "AKQ Birds, Alexandrine Mutation Reference, Recessive Pied, maggio 2026",
    "links": [
      "https://akqbirds.com/mutation-reference/",
      "https://akqbirds.com/bloodlines/",
      "https://www.psittacula-world.com/EN/Mutations/P-eupatria.htm",
      "https://www.neornilab.be/it/analisi/psittacula-eupatria-parrocchetto-alessandrino"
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
      "scope": "Solo trasmissione del fattore rp secondo il modello AKQ, se la linea recessiva è già provata in genealogia. Il test pied1 è in studio. Esclusi Pi dominante, pezzatura generica e previsione delle macchie.",
      "scope_label": "Pezzato recessivo rp",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "dominante",
        "dominant",
        "pied1",
        "arlecchino"
      ],
      "transmission_only": true,
      "dose_labels": {
        "AA": "Nessuna copia di rp",
        "Aa": "Una copia di rp",
        "aa": "Due copie di rp"
      },
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "e3f6f7b8de5c899436fc60783eaaddc7",
    "prior_rule_md5": "5dbece9d368ef9c1e3ba7e9eb12aa4b8"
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
    IF link IS NULL OR scope IS NULL OR engine IS NULL OR tx IS NULL THEN RAISE EXCEPTION 'Missing documentation'; END IF;
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(z->>'source',z->>'citation',link,'VERIFIED',
       jsonb_build_object('release','34.18.99','supporting_sources',z->'links','scope',scope,
         'transmission_only',tx,'requires_explicit_genotypes',true,'taxon',z->>'species','mutation',z->>'mutation'));

    props := jsonb_build_object(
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
      'review_20261220_v99',jsonb_build_object('sources',z->'links','mode',z->>'inh','scope',scope,
        'test','tests/genetics/check-release98.cjs','test_context','DOM, explicit parental genotypes',
        'supersedes_previous_decisions_only_within_scope',true));

    UPDATE public.ob_mutations SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      metadata=coalesce(metadata,'{}'::jsonb)||props WHERE id=mid;
    UPDATE public.ob_genetic_rules SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      rule_type=CASE WHEN tx THEN 'VARIANT_TRANSMISSION_ONLY' ELSE 'MUTATION_INHERITANCE' END,
      male_rule=z->'male',female_rule=z->'female',offspring_rule=z->'offspring',
      carrier_inference_from_photo=false,
      metadata=coalesce(metadata,'{}'::jsonb)||props WHERE id=gid;
  END LOOP;
  SELECT string_agg(c.specie||' '||c.mutazione||' ('||coalesce(c.motivo_controllo,'?')||')',', ') INTO unresolved
    FROM public.ob_app_genetic_catalog_v1 c WHERE c.mutation_id=ANY(planned) AND c.previsione_autorizzata IS NOT TRUE;
  IF unresolved IS NOT NULL THEN RAISE EXCEPTION 'Not authorized: %',unresolved; END IF;
  IF tx_count<>5 OR cardinality(planned) <> 10 OR
    (SELECT count(DISTINCT mutation_id) FROM public.ob_global_verified_genetic_rules
       WHERE mutation_id=ANY(planned) AND runtime_status='READY') <> 10 THEN
    RAISE EXCEPTION 'Runtime not ready for all ten models';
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
