-- Sviluppo 34.18.101. Apply 20261220_transmission_v101_view.sql first.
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
  IF cardinality(before_ids) IS DISTINCT FROM 597 THEN RAISE EXCEPTION 'Catalog baseline changed'; END IF;

  FOR z IN SELECT value FROM jsonb_array_elements($data$[
  {
    "species": "Platycercus icterotis",
    "common_name": "Rosella occidentale",
    "mutation": "Diluito",
    "source": "SRC_OA_20261220_V101_PLATYCERCUS_ICTEROTIS_DILUITO",
    "citation": "iFauna, Rosela žlutolící e Birds Evolution Pro, Western Rosella",
    "links": [
      "https://www.ifauna.cz/okrasne-ptactvo/clanky/r/detail/6826/7590-rosela-zlutolici/",
      "https://birdsevolutionpro.com/en/genetic-calculator/platycercus-icterotis"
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
      "scope": "Vale per la linea australiana Dilute autosomica recessiva con genotipi certi. Pastello, Faded e altre diluizioni restano escluse.",
      "scope_label": "Diluito australiano",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "faded",
        "pastello",
        "pastel",
        "fallow"
      ],
      "transmission_only": false,
      "lineage_confirmation": "Confermo di aver identificato la linea australiana Dilute recessiva per questo incrocio."
    },
    "prior_mutation_md5": "72ad0b74e4c805e3c29ade041e7e6be6",
    "prior_rule_md5": "6f8217a333d0bee132ad20574e1c4a70"
  },
  {
    "species": "Agapornis taranta",
    "common_name": "Agapornis taranta",
    "mutation": "Becco Arancione",
    "source": "SRC_OA_20261220_V101_AGAPORNIS_TARANTA_BECCO_ARANCIONE",
    "citation": "Dribbr, Agapornis taranta, ob e KBOF, Witte Spreeuwen, ottobre 2017",
    "links": [
      "https://dribbr.app/atlas/species/agapornis-taranta/",
      "https://www.kbof.be/uploads/downloads/spreeuwen-1710_v3.pdf#page=30"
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
      "scope": "Per la variante ob della linea autosomica recessiva. Il normale colore del becco e la maschera arancione non identificano il genotipo.",
      "scope_label": "Becco arancione (ob)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "maschera arancione",
        "orange face",
        "orange mask"
      ],
      "transmission_only": false,
      "lineage_confirmation": "Confermo di aver identificato la variante recessiva ob per questo incrocio."
    },
    "prior_mutation_md5": "d44a74edd80527683516140aaa7fff7c",
    "prior_rule_md5": "063f8c01f47f8f4341fbcd473387145c"
  },
  {
    "species": "Pyrrhula pyrrhula",
    "common_name": "Ciuffolotto",
    "mutation": "Satinet",
    "source": "SRC_OA_20261220_V101_PYRRHULA_PYRRHULA_SATINET",
    "citation": "NeorniLab, Ciuffolotto, Satinette e Birds Evolution Pro, Eurasian Bullfinch",
    "links": [
      "https://www.neornilab.be/analyses/pyrrhula-pyrrhula-eurasian-bullfinch",
      "https://www.birdsevolutionpro.com/en/genetic-calculator/pyrrhula-pyrrhula",
      "https://www.vogelbund.de/wp-content/uploads/03-Cardueliden-Mutationen-2025.pdf#page=4"
    ],
    "inh": "SEX_LINKED",
    "dominance": null,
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
      "engine": "Z_TRANSMISSION_ONLY_V1",
      "scope": "Solo per una linea Satinet con trasmissione confermata sul cromosoma Z. Il calcolo distingue maschi e femmine e indica le copie ereditate. Il colore resta indeterminato.",
      "scope_label": "Satinet",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "ino autosomico",
        "fallow",
        "pastello"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo di aver identificato la variante Satinet legata al cromosoma Z per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "e56e667e3a8094128e127c69c2590e79",
    "prior_rule_md5": "dcfcfee4b5c0c2fabac2e220bdc9b488"
  },
  {
    "species": "Forpus conspicillatus",
    "common_name": "Forpus conspicillatus",
    "mutation": "Fattore Scuro",
    "source": "SRC_OA_20261220_V101_FORPUS_CONSPICILLATUS_FATTORE_SCURO",
    "citation": "D. Tornatore, Les Oiseaux du Monde, n. 394, febbraio 2022, p. 23",
    "links": [
      "https://fliphtml5.com/kpne/jkdh/22_02_ODM_NSL/"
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
      "scope": "La fonte descrive una linea in sviluppo. Il calcolo indica quante copie di D riceve la prole se il fattore è già identificato. Un piumaggio scuro o Misty non basta a riconoscerlo.",
      "scope_label": "Fattore scuro D",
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
      "lineage_confirmation": "Confermo di aver identificato il fattore D della linea a dominanza incompleta per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "89bdfa4e181e51051c5a3d4e62fe2e4b",
    "prior_rule_md5": "b516eb28516e4780e83b2f4d4d1bbab8"
  },
  {
    "species": "Forpus xanthopterygius",
    "common_name": "Forpus xanthopterygius",
    "mutation": "Ino",
    "source": "SRC_OA_20261220_V101_FORPUS_XANTHOPTERYGIUS_INO",
    "citation": "Forpus, Mutace e Birds Evolution Pro, Blue-winged Parrotlet",
    "links": [
      "https://forpus.estranky.cz/clanky/mutace/",
      "https://birdsevolutionpro.com/en/genetic-calculator/forpus-xanthopterygius"
    ],
    "inh": "SEX_LINKED",
    "dominance": null,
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
      "engine": "Z_TRANSMISSION_ONLY_V1",
      "scope": "Solo per la linea Lutino segnalata in F. xanthopterygius con trasmissione sul cromosoma Z confermata nei riproduttori. Si stimano le copie per sesso. Sono esclusi Ino autosomico, F. crassirostris e ibridi.",
      "scope_label": "Lutino",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "ino autosomico",
        "nsl",
        "crassirostris",
        "coelestis",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo di aver identificato la linea Lutino legata al cromosoma Z di F. xanthopterygius per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "2a15554dac6f6a5739a2d386a4341412",
    "prior_rule_md5": "bf9caccfb9bac1c0c4614e7d33a7906f"
  },
  {
    "species": "Agapornis lilianae",
    "common_name": "Agapornis lilianae",
    "mutation": "Pale",
    "source": "SRC_OA_20261220_V101_AGAPORNIS_LILIANAE_PALE",
    "citation": "AGASSCOM, gruppo 5, Pale Slt e Dribbr, Agapornis lilianae",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-5-agapornis-lilianae/",
      "https://dribbr.app/atlas/species/agapornis-lilianae/"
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
      "scope": "Per la variante dominante introdotta Slt che AGASSCOM chiama Pale. Si calcolano solo le copie di Slt. Sono esclusi Pale Fallow, Pastello e le combinazioni con altre varianti.",
      "scope_label": "Pale (Slt)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "pale fallow",
        "fallow pallido",
        "pastello",
        "pastel",
        "edged"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di Slt",
        "Aa": "Una copia di Slt",
        "AA": "Due copie di Slt"
      },
      "lineage_confirmation": "Confermo di aver identificato la variante dominante Slt indicata come Pale per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "2c45210be8ed3cd3f3f192c655f38278",
    "prior_rule_md5": "cb4b771e711e435b9c09f6b5fa8f4115"
  },
  {
    "species": "Polytelis anthopeplus",
    "common_name": "Parrocchetto Regina",
    "mutation": "Pezzato",
    "source": "SRC_OA_20261220_V101_POLYTELIS_ANTHOPEPLUS_PEZZATO",
    "citation": "iFauna, Mutace papoušků rodu Polytelis, parte II e standard NBvV 2023",
    "links": [
      "https://www.ifauna.cz/okrasne-ptactvo/clanky/r/detail/7206/7993-mutace-papousku-rodu-polytelis-dil-druhy",
      "https://www.nbvv.nl/wp-content/uploads/Overige-Australische-Parkieten-2010-2023.pdf"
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
      "scope": "Lo standard NBvV lascia aperta l’ereditarietà del Pezzato generico. Si calcolano solo le copie per la linea recessiva descritta da iFauna, dopo conferma nella genealogia. Sono esclusi gli altri pezzati e il giallo a occhi scuri.",
      "scope_label": "Pezzato recessivo",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "pezzato dominante",
        "dominant pied",
        "occhi scuri",
        "occhio nero",
        "faded"
      ],
      "transmission_only": true,
      "dose_labels": {
        "AA": "Nessuna copia di Pezzato recessivo",
        "Aa": "Una copia di Pezzato recessivo",
        "aa": "Due copie di Pezzato recessivo"
      },
      "lineage_confirmation": "Confermo di aver identificato la linea Pezzato recessivo documentata nella genealogia per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "72f740e8b5b8f75b89079f8543d61265",
    "prior_rule_md5": "ee36614cf74cbe2d68c98ef12db8a88f"
  },
  {
    "species": "Polytelis anthopeplus",
    "common_name": "Parrocchetto Regina",
    "mutation": "Chiaro a Occhi Scuri",
    "source": "SRC_OA_20261220_V101_POLYTELIS_ANTHOPEPLUS_CHIARO_A_OCCHI_SCURI",
    "citation": "Dribbr, Polytelis anthopeplus, Dark Eyed Clear",
    "links": [
      "https://dribbr.app/atlas/species/polytelis-anthopeplus/"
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
      "scope": "Si calcolano le copie di aᵈᵉᶜ in una linea recessiva identificata. Sono ammessi solo questo allele e quello selvatico. La dicitura Occhio Nero Giallo da sola non identifica la variante.",
      "scope_label": "Chiaro a occhi scuri (aᵈᵉᶜ)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "occhio nero giallo",
        "pezzato",
        "fallow",
        "lutino",
        "ino autosomico",
        "faded"
      ],
      "transmission_only": true,
      "dose_labels": {
        "AA": "Nessuna copia di aᵈᵉᶜ",
        "Aa": "Una copia di aᵈᵉᶜ",
        "aa": "Due copie di aᵈᵉᶜ"
      },
      "lineage_confirmation": "Confermo di aver identificato la variante aᵈᵉᶜ e l’assenza di altri alleli dello stesso locus per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "e0f81b24800112d17d09c6e6266e3167",
    "prior_rule_md5": "e31ddf14db355e6eb57ff86e7a4995c7"
  },
  {
    "species": "Psephotellus varius",
    "common_name": "Pappagallo della mulga",
    "mutation": "Grigio Dominante",
    "source": "SRC_OA_20261220_V101_PSEPHOTELLUS_VARIUS_GRIGIO_DOMINANTE",
    "citation": "Dribbr, Psephotellus varius, Dominant Grey",
    "links": [
      "https://dribbr.app/atlas/species/psephotellus-varius/"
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
      "scope": "Il calcolo indica solo quante copie del fattore autosomico dominante G vengono trasmesse. L’aspetto grigio da solo non identifica il fattore né il numero di copie.",
      "scope_label": "Grigio dominante G",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "grigio recessivo",
        "recessive grey",
        "misty"
      ],
      "transmission_only": true,
      "dose_labels": {
        "aa": "Nessuna copia di G",
        "Aa": "Una copia di G",
        "AA": "Due copie di G"
      },
      "lineage_confirmation": "Confermo di aver identificato il fattore dominante G di P. varius per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "2d361c03886096bf8fbaa5abcfdb15de",
    "prior_rule_md5": "862dcdc695094274107d78ec35761cb2"
  },
  {
    "species": "Psittacula eupatria",
    "common_name": "Psittacula eupatria",
    "mutation": "Opalino",
    "source": "SRC_OA_20261220_V101_PSITTACULA_EUPATRIA_OPALINO",
    "citation": "Dribbr, Psittacula eupatria, Opaline",
    "links": [
      "https://dribbr.app/atlas/species/psittacula-eupatria/"
    ],
    "inh": "SEX_LINKED",
    "dominance": null,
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
      "engine": "Z_TRANSMISSION_ONLY_V1",
      "scope": "Solo per l’Opalino op legato al cromosoma Z dell’Alessandrino. Si calcolano le copie per sesso con genotipi certi. Sono esclusi gli ibridi e il Parrocchetto dal collare.",
      "scope_label": "Opalino (op)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "krameri",
        "collare",
        "ibrido",
        "ibrida"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo di aver identificato la variante op legata al cromosoma Z di P. eupatria per questo incrocio.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "28c25dbc0c8751c6e680a391e0729714",
    "prior_rule_md5": "252fe63a4160f0e1d4984ddac527df01"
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
      IF engine <> 'Z_TRANSMISSION_ONLY_V1' AND (z->'offspring'->'dose_labels' ?& ARRAY['AA','Aa','aa']) IS NOT TRUE THEN
        RAISE EXCEPTION 'Missing copy counts';
      END IF;
    END IF;
    IF nullif(z->'offspring'->>'lineage_confirmation','') IS NULL OR link IS NULL OR scope IS NULL OR engine IS NULL OR tx IS NULL THEN RAISE EXCEPTION 'Missing documentation'; END IF;
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(z->>'source',z->>'citation',link,'VERIFIED',
       jsonb_build_object('release','34.18.101','supporting_sources',z->'links','scope',scope,
         'transmission_only',tx,'requires_explicit_genotypes',true,'taxon',z->>'species','mutation',z->>'mutation'));

    props := jsonb_build_object(
      'ui_explanation_it',scope,'ui_explanation_source',link,'genetic_calculation_enabled',true,
      'verified_rule_remaining_blocker',null,'genetic_audit_note',scope,
      'source_verified',true,'inheritance_verified',true,'inheritance_mode_verified',true,
      'inheritance_rule_verified',true,'specific_runtime_tested',true,'pairing_prediction_allowed',true,
      'offspring_calculation_enabled',true,'offspring_calculation_allowed',true,'genetic_prediction_allowed',true,
      'requires_manual_genetic_review',false,'genetic_engine_validation_pending',false,
      'genetic_validation_required',false,'runtime_specific_test_pending',false,'requires_review',false,
      'calculation_ready',true,'model_template_runtime_regression_pending',false,'carrier_inference_from_photo',false,
      'phase_aware',false,'source_reference',link,'runtime_model',engine,'validated_prediction_scope',scope,
      'runtime_validation_scope',scope,'specific_engine_required',engine='Z_TRANSMISSION_ONLY_V1','required_engine',engine,
      'previsione_genetica','AUTORIZZATA_AMBITO_LIMITATO','fonte_url',link,'ereditarieta_da_validare',false,
      'genetics_review_state','VERIFIED_LIMITED_SCOPE','document_review_status','VERIFIED_LIMITED_SCOPE',
      'verified_rule_end_to_end_tested',true,'runtime_integration_tested',true,
      'phenotype_prediction_allowed',NOT tx,'lineage_confirmation_required',true,'genetic_audit_prediction_allowed',true,
      'requires_explicit_genotypes',true,'transmission_only',tx,
      'review_20261220_v101',jsonb_build_object('sources',z->'links','mode',z->>'inh','scope',scope,
        'test','tests/genetics/check-release98.cjs','test_context','DOM, explicit parental genotypes',
        'supersedes_previous_decisions_only_within_scope',true));

    -- Preserve previous attributions and the reason for the original hold.
    UPDATE public.ob_mutations SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v101',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      rule_type=CASE WHEN tx THEN 'VARIANT_TRANSMISSION_ONLY' ELSE 'MUTATION_INHERITANCE' END,
      male_rule=z->'male',female_rule=z->'female',offspring_rule=z->'offspring',
      carrier_inference_from_photo=false,
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v101',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=gid;
  END LOOP;
  SELECT string_agg(c.specie||' '||c.mutazione||' ('||coalesce(c.motivo_controllo,'?')||')',', ') INTO unresolved
    FROM public.ob_app_genetic_catalog_v1 c WHERE c.mutation_id=ANY(planned) AND c.previsione_autorizzata IS NOT TRUE;
  IF unresolved IS NOT NULL THEN RAISE EXCEPTION 'Not authorized: %',unresolved; END IF;
  IF tx_count<>8 OR cardinality(planned) <> 10 OR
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
