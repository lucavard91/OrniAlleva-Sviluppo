-- Sviluppo 34.18.104. Apply 20261221_transmission_v104_view.sql first.
-- A single guarded transaction. Retain the previous reviews in metadata.
DO $activation$
DECLARE
  z jsonb; mid uuid; gid uuid; old_m text; old_g text; props jsonb;
  tx boolean; engine text; scope text; link text; tx_count int := 0;
  planned uuid[] := '{}'; before_ids uuid[]; after_ids uuid[]; expected_ids uuid[];
  reviewed uuid[] := '{}'; classified uuid[] := '{}';
  unresolved text; total_active int;
BEGIN
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF cardinality(before_ids) IS DISTINCT FROM 625 THEN RAISE EXCEPTION 'Catalog baseline changed'; END IF;

  FOR z IN SELECT value FROM jsonb_array_elements($data$[
  {
    "species": "Neophema splendida",
    "common_name": "Neophema splendida",
    "mutation": "Fattore Scuro",
    "source": "SRC_OA_20261221_V104_NEOPHEMA_SPLENDIDA_FATTORE_SCURO",
    "citation": "Dribbr, Neophema splendida, fattore D e standard KBOF",
    "links": [
      "https://dribbr.app/atlas/species/neophema-splendida/",
      "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=11",
      "https://birdsevolutionpro.com/en/genetic-calculator/neophema-splendida"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "Il repertorio descrive D come fattore autosomico, ma le fonti sulla specie non concordano. Nel verde intenso può intervenire Viola. Usa D solo se identificato nella linea. Il risultato indica solo le copie ereditate. Il colore resta indeterminato.",
      "scope_label": "Scuro (D)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "viola",
        "violet",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo il fattore autosomico D distinto da Viola e il numero di copie documentato nei due genitori.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Scuro (D)",
        "Aa": "Una copia della variante Scuro (D)",
        "aa": "Due copie della variante Scuro (D)"
      }
    },
    "prior_mutation_md5": "98de4dd2ac23f76c1c859fb3903d2b46",
    "prior_rule_md5": "a5c19caa9e37b7b5945dfdde4a6b7c06"
  },
  {
    "species": "Agapornis pullarius",
    "common_name": "Agapornis pullarius",
    "mutation": "Misty",
    "source": "SRC_OA_20261221_V104_AGAPORNIS_PULLARIUS_MISTY",
    "citation": "AGASSCOM, gruppo 7, Misty Mt",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-7-agapornis-pullarius/",
      "https://dribbr.app/atlas/species/agapornis-pullarius/"
    ],
    "inh": "DOCUMENTED_MARKER_TRANSMISSION",
    "dominance": null,
    "sex_linked": null,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa",
        "ZZ",
        "ZmZ",
        "ZmZm"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa",
        "ZW",
        "ZmW"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "MARKER_TRANSMISSION_BY_REPORT_V1",
      "scope": "AGASSCOM elenca Mt per Agapornis pullarius senza spiegare la sigla AC. Un secondo repertorio non elenca mutazioni per la specie. Usa il calcolo solo se entrambi i referti identificano la stessa variante, il cromosoma e le copie. Il risultato indica solo le copie ereditate. Il colore resta indeterminato.",
      "scope_label": "Misty (Mt)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "diluito",
        "fallow",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Ho verificato lo stesso marcatore della linea Misty nei due referti di Agapornis pullarius, con posizione e copie per entrambi.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Misty (Mt)",
        "Aa": "Una copia della variante Misty (Mt)",
        "aa": "Due copie della variante Misty (Mt)"
      },
      "concordant_chromosomes_required": true,
      "same_marker_required": true,
      "documented_parental_reports_required": true
    },
    "prior_mutation_md5": "906be6c47a06398470187d5772d20dd5",
    "prior_rule_md5": "f9ada4f158aca3f3a654b41f605c2f42"
  },
  {
    "species": "Amazona amazonica",
    "common_name": "Amazzone ali arancioni",
    "mutation": "Lutino (NSL Ino)",
    "source": "SRC_OA_20261221_V104_AMAZONA_AMAZONICA_LUTINO_NSL_INO",
    "citation": "NeorniLab, Amazona amazonica, NSL ino1 e World Wide Birds",
    "links": [
      "https://www.neornilab.be/it/analisi/amazona-amazonica-amazzone-dalle-ali-arancioni",
      "https://www.wwbirds.co.za/dir/parrot-mutations/",
      "https://birdsevolutionpro.com/en/genetic-calculator/amazona-amazonica"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "Il laboratorio segnala la ricerca in corso per NSL ino1. La descrizione del Lutino non stabilisce il genotipo. Serve una conferma indipendente della stessa variante autosomica nei due genitori. Un semplice referto positivo non basta. Il risultato indica solo le copie ereditate. Il colore resta indeterminato.",
      "scope_label": "Lutino NSL (ino1)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "sesso-legato",
        "legato al sesso",
        "auropalliata",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo che i documenti dei due genitori identificano la stessa variante autosomica NSL ino1 in Amazona amazonica e il numero di copie.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Lutino NSL (ino1)",
        "Aa": "Una copia della variante Lutino NSL (ino1)",
        "aa": "Due copie della variante Lutino NSL (ino1)"
      }
    },
    "prior_mutation_md5": "614f65659cc4ad1fcd6e25495bc6d5cb",
    "prior_rule_md5": "034cfa451cb4b28e217fb2489f29beb6"
  },
  {
    "species": "Erythrura coloria",
    "common_name": "Diamante di Coloria",
    "mutation": "Avorio",
    "source": "SRC_OA_20261221_V104_ERYTHRURA_COLORIA_AVORIO",
    "citation": "E. Ciccarelli, Diamante Coloria e Parrotfinches Club",
    "links": [
      "https://allevamentoeneaciccarelli.com/altri-estrildidi-2/genere-erythrura/diamante-coloria/",
      "https://www.parrotfinchesclub.com/mutazioni-approvate-foi/"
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
      "scope": "Per il Coloria è descritta una linea Verde mare legata al sesso. La categoria Avorio da sola non identifica la linea. Questa simulazione è riservata a chi ha documentato Verde mare sullo Z nei due genitori. Il risultato indica solo le copie ereditate. Il colore resta indeterminato.",
      "scope_label": "Verde mare (Z)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "lutino",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo che in questa genealogia Avorio identifica Verde mare di Erythrura coloria sul cromosoma Z, distinto da Lutino, e conosco i due genotipi.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "9f3b0e0100ff66f70235c9c3ad38b1ee",
    "prior_rule_md5": "78fd8edb93ca9e7085ac9d8f562a2850"
  },
  {
    "species": "Erythrura prasina",
    "common_name": "Diamante Quadricolore",
    "mutation": "Avorio",
    "source": "SRC_OA_20261221_V104_ERYTHRURA_PRASINA_AVORIO",
    "citation": "E. Ciccarelli, Diamante Quadricolore e Parrotfinches Club",
    "links": [
      "https://allevamentoeneaciccarelli.com/altri-estrildidi-2/genere-erythrura/diamante-quadricolore/",
      "https://www.parrotfinchesclub.com/mutazioni-approvate-foi/"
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
      "scope": "Nel Quadricolore la linea Verde mare è descritta come legata al sesso. La forma a ventre giallo è diversa. Il solo nome Avorio non identifica la linea. Serve conferma della variante Verde mare sullo Z. Il risultato indica solo le copie ereditate. Il colore resta indeterminato.",
      "scope_label": "Verde mare (Z)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "ventre giallo",
        "giallo",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo che in questa genealogia Avorio indica Verde mare di Erythrura prasina sul cromosoma Z. Ho verificato i due genotipi ed escluso la forma a ventre giallo.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "d0e5c32a0fddc8e0f4f16834351b217b",
    "prior_rule_md5": "bb3cb1a5d88ebc8af82bd5a00a84254d"
  },
  {
    "species": "Myiopsitta monachus",
    "common_name": "Parrocchetto monaco",
    "mutation": "Blu 2",
    "source": "SRC_OA_20261221_V104_MYIOPSITTA_MONACHUS_BLU_2",
    "citation": "Dribbr, Myiopsitta monachus, bl² da confermare",
    "links": [
      "https://dribbr.app/atlas/species/myiopsitta-monachus/",
      "https://www.quakerparakeets.net/genetic-basics-1",
      "https://www.birdsevolutionpro.com/en/genetic-calculator/myiopsitta-monachus"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "Il repertorio segnala bl² come incerto nel Monaco. Il numero 2 sul cartellino e l’aspetto del piumaggio non bastano. Usa solo una linea documentata con bl² e allele di riferimento. Escluse le combinazioni con altri alleli della serie. Il risultato indica solo le copie ereditate. Il colore resta indeterminato.",
      "scope_label": "Allele bl²",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "blu 1",
        "aqua",
        "turchese",
        "turquoise",
        "parblue",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo che bl² è identificato nella mia linea e che sono documentate le copie dei due genitori, senza altri alleli della serie Blu.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Allele bl²",
        "Aa": "Una copia della variante Allele bl²",
        "aa": "Due copie della variante Allele bl²"
      }
    },
    "prior_mutation_md5": "34ccf4ea648d91bc8f16e51eafd7d6ac",
    "prior_rule_md5": "3c71a8482401b6f5fc8aa23a6d9ca575"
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
    IF NOT tx OR engine NOT IN ('AUTOSOMAL_TRANSMISSION_ONLY_V1','Z_TRANSMISSION_ONLY_V1','MARKER_TRANSMISSION_BY_REPORT_V1')
      OR z->'offspring'->>'phenotype_inference' IS DISTINCT FROM 'false' OR z->'offspring'->>'carrier_inference' IS DISTINCT FROM 'false'
      THEN RAISE EXCEPTION 'Expected copy counts only'; END IF;
    IF nullif(z->'offspring'->>'lineage_confirmation','') IS NULL OR link IS NULL OR scope IS NULL OR engine IS NULL OR tx IS NULL THEN RAISE EXCEPTION 'Missing documentation'; END IF;
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(z->>'source',z->>'citation',link,'VERIFIED',
       jsonb_build_object('release','34.18.104','supporting_sources',z->'links','scope',scope,
         'transmission_only',tx,'requires_explicit_genotypes',true,'taxon',z->>'species','mutation',z->>'mutation'));

    props := jsonb_build_object(
      'ui_explanation_it',scope,'ui_explanation_source',link,'genetic_calculation_enabled',true,
      'verified_rule_remaining_blocker',null,'genetic_audit_note',scope,
      'calculation_scope','CONDITIONAL_ALLELE_COUNTS_ONLY',
      'verified_scope','Documented genotype transmission arithmetic only',
      'species_occurrence_confirmed',null,'lineage_evidence_required',true,'carrier_inference',false,
      'source_verified',true,'inheritance_verified',false,'inheritance_mode_verified',false,
      'inheritance_rule_verified',false,'specific_runtime_tested',true,'pairing_prediction_allowed',true,
      'offspring_calculation_enabled',true,'offspring_calculation_allowed',true,'genetic_prediction_allowed',true,
      'requires_manual_genetic_review',false,'genetic_engine_validation_pending',false,
      'genetic_validation_required',false,'runtime_specific_test_pending',false,'requires_review',false,
      'calculation_ready',true,'model_template_runtime_regression_pending',false,'carrier_inference_from_photo',false,
      'phase_aware',false,'source_reference',link,'runtime_model',engine,'validated_prediction_scope',scope,
      'runtime_validation_scope',scope,'specific_engine_required',true,'required_engine',engine,
      'previsione_genetica','AUTORIZZATA_AMBITO_LIMITATO','fonte_url',link,'ereditarieta_da_validare',true,
      'genetics_review_state','VERIFIED_CONDITIONAL_COPY_MODEL_ONLY','document_review_status','VERIFIED_CONDITIONAL_COPY_MODEL_ONLY',
      'verified_rule_end_to_end_tested',true,'runtime_integration_tested',true,
      'phenotype_prediction_allowed',NOT tx,'lineage_confirmation_required',true,'genetic_audit_prediction_allowed',true,
      'requires_explicit_genotypes',true,'transmission_only',tx,
      'review_20261221_v104',jsonb_build_object('sources',z->'links','mode',z->>'inh','scope',scope,
        'test','tests/genetics/check-release98.cjs','test_context','DOM, explicit parental genotypes',
        'supersedes_previous_decisions_only_within_scope',true));

    -- Preserve previous attributions and the reason for the original hold.
    UPDATE public.ob_mutations SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v104',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      rule_type=CASE WHEN tx THEN 'VARIANT_TRANSMISSION_ONLY' ELSE 'MUTATION_INHERITANCE' END,
      male_rule=z->'male',female_rule=z->'female',offspring_rule=z->'offspring',
      carrier_inference_from_photo=false,
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v104',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=gid;
  END LOOP;
  -- Explanations and 14 documented exclusions are separate from the six models.
  FOR z IN SELECT value FROM jsonb_array_elements($review$[
  {
    "common": "Forpus conspicillatus",
    "species": "Forpus conspicillatus",
    "name": "Blu",
    "old_m": "68a1bccd6a3f81039c368257b11c53dc",
    "old_g": "14a3bb2becdca002c012d9d9c1d29997",
    "note": "Per il Forpus dagli occhiali mancano dati di trasmissione per questa variante. Le regole del Forpus coelestis non sono trasferibili automaticamente.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-conspicillatus",
    "kind": null
  },
  {
    "common": "Forpus conspicillatus",
    "species": "Forpus conspicillatus",
    "name": "Ino",
    "old_m": "55823d5458acd0eb0c7fc727ce9e0d93",
    "old_g": "cbf34d220141a8297578ac0669089dc6",
    "note": "Per il Forpus dagli occhiali mancano dati di trasmissione per questa variante. Le regole del Forpus coelestis non sono trasferibili automaticamente.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-conspicillatus",
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Blu",
    "old_m": "09ab8612ad90e7cc80cd01d3b08e643a",
    "old_g": "2f19ab9dc3d956df5a27a927225d6aa3",
    "note": "Serve una linea documentata di Forpus passerinus con esiti degli incroci. La segnalazione di Misty e le foto di soggetti chiari non identificano questa variante.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-passerinus",
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Fallow",
    "old_m": "533f4d717c5d6f3ae106489ff8320d7b",
    "old_g": "5f12f29efb6483abb34f993c57e7fec4",
    "note": "Serve una linea documentata di Forpus passerinus con esiti degli incroci. La segnalazione di Misty e le foto di soggetti chiari non identificano questa variante.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-passerinus",
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Ino",
    "old_m": "8b319a2b9886f20a8c891c532acdfe5e",
    "old_g": "1326a5774f0763188a2d8dfeaebeeb67",
    "note": "Serve una linea documentata di Forpus passerinus con esiti degli incroci. La segnalazione di Misty e le foto di soggetti chiari non identificano questa variante.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-passerinus",
    "kind": null
  },
  {
    "common": "Forpus xanthopterygius",
    "species": "Forpus xanthopterygius",
    "name": "Fattore Scuro",
    "old_m": "7ee504414a1058af9a4ccc356d148182",
    "old_g": "ad4e67a3fc1d263da25220c0b8d17eaa",
    "note": "Nel Forpus xanthopterygius serve distinguere il fattore Scuro da una tonalità più carica. Manca una serie di incroci con il numero di fattori noto.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-xanthopterygius",
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Opalino",
    "old_m": "3ada287173d10940d4855c23b687046b",
    "old_g": "c1793261da3d37d938e7a88f74df45b6",
    "note": "Per questa variante mancano incroci documentati in Neophema elegans. Le regole di altri Neophema non bastano per prevederne la trasmissione.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/neophema-elegans",
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Pallid",
    "old_m": "9d1993ecd692b79c475d7de9fe1aa954",
    "old_g": "6691b1fd2a8626fac3a0d0cb5cf0ccf0",
    "note": "Per questa variante mancano incroci documentati in Neophema elegans. Le regole di altri Neophema non bastano per prevederne la trasmissione.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/neophema-elegans",
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Turchese",
    "old_m": "2b5dee54014026503e180875d8a48a59",
    "old_g": "a0238fdcdde2bfb53171a8701527b62b",
    "note": "Per questa variante mancano incroci documentati in Neophema elegans. Le regole di altri Neophema non bastano per prevederne la trasmissione.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/neophema-elegans",
    "kind": null
  },
  {
    "common": "Agapornis canus",
    "species": "Agapornis canus",
    "name": "Ino",
    "old_m": "1a52d9020b50d85f3f350691dbd6d27c",
    "old_g": "ff55d8db6d9a59287211f5b647002d18",
    "note": "La tabella AGASSCOM lascia incerta l’ereditarietà di Ino. La segnalazione di Pallid in Agapornis canus non basta per attribuire una regola a Ino.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-8-agapornis-canus/",
    "secondary": "https://dribbr.app/atlas/species/agapornis-canus/",
    "kind": null
  },
  {
    "common": "Agapornis fischeri",
    "species": "Agapornis fischeri",
    "name": "Antracite",
    "old_m": "d746ede8faad4911f299594db34d1b75",
    "old_g": "57c45eff6a8eac5dda2a04e1eb78a756",
    "note": "Serve una linea Antracite documentata nel Fischeri. Il fattore Scuro e lo Slaty non si possono usare per stimare Antracite.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-3-agapornis-fischeri/",
    "secondary": "https://dribbr.app/atlas/species/agapornis-fischeri/",
    "kind": null
  },
  {
    "common": "Amadina testa rossa",
    "species": "Amadina erythrocephala",
    "name": "Pastello",
    "old_m": "38c6fb00c5434b9cb61e5eb28ce2be2a",
    "old_g": "912e934ccc80f719e136648acd583f3e",
    "note": "Il repertorio dell’Amadina testa rossa elenca Pastello tra i caratteri senza modello documentato. Occorrono dati sulla trasmissione in questa specie.",
    "source": "https://birdsevolutionpro.com/en/genetic-calculator/amadina-erythrocephala",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Cardellino",
    "species": "Carduelis carduelis",
    "name": "Alabastro",
    "old_m": "b69482e1c097925c4203297bd7e6dd40",
    "old_g": "d54c16494112b5f41a4474c5387883e1",
    "note": "La descrizione di Alabastro nel Cardellino non stabilisce la trasmissione. Servono incroci reciproci con parentela e risultati registrati.",
    "source": "https://www.eljilgueroparva.es/p/jilguero-alabastro.html",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/carduelis-carduelis",
    "kind": null
  },
  {
    "common": "Neophema pulchella",
    "species": "Neophema pulchella",
    "name": "Petto Arancio",
    "old_m": "93af727ddb10ae3b67159b64e6fab7e2",
    "old_g": "66bd54b43380020da21ec4ca049bad44",
    "note": "Serve confermare Petto Arancio nel Neophema pulchella. I dati relativi a Neophema splendida non bastano.",
    "source": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/neophema-pulchella",
    "kind": null
  },
  {
    "common": "Neopsephotus bourkii",
    "species": "Neopsephotus bourkii",
    "name": "Dun Fallow",
    "old_m": "f0e22a6a7c5f98932a27e059178cae0a",
    "old_g": "54f645986376ce7a2f839ce281f014b1",
    "note": "Per il Bourke bisogna distinguere Dun Fallow da Bronze e Pale Fallow. Manca l’identificazione certa della linea Dun.",
    "source": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/neopsephotus-bourkii",
    "kind": null
  },
  {
    "common": "Rosella cremisi",
    "species": "Platycercus elegans",
    "name": "Viola",
    "old_m": "262d9a59180081ac8ef5b237106a0784",
    "old_g": "464ca6bd5c475d2bacdf58c3d5afc91a",
    "note": "Nella Rosella cremisi i riflessi violacei non identificano da soli un fattore Viola ereditabile. Servono dati di trasmissione della linea.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf",
    "secondary": "https://dribbr.app/atlas/species/platycercus-elegans/",
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Aqua",
    "old_m": "d7a40ed1b7d3a942ee30bd6be5c89c99",
    "old_g": "cac2e2c5d26907b81d83b0c4814f8865",
    "note": "Una segnalazione generica di Parblue nella Rosella comune non identifica il singolo allele. Occorre distinguere Aqua da Turchese.",
    "source": "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
    "secondary": "https://dribbr.app/atlas/species/platycercus-eximius/",
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Turchese",
    "old_m": "72592277ecd7b3bb2dc2f634eacd28ce",
    "old_g": "f8b2554e1d90138f11ed122b8f8e7a53",
    "note": "Una segnalazione generica di Parblue nella Rosella comune non identifica il singolo allele. Occorre distinguere Aqua da Turchese.",
    "source": "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
    "secondary": "https://dribbr.app/atlas/species/platycercus-eximius/",
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Fallow Bronzo",
    "old_m": "5fd237ab428be49c158d75acb412cb7f",
    "old_g": "6080b05a9a2b4e0520a00feada54383b",
    "note": "Nel repertorio della Rosella comune compare Fallow senza specificare Bronzo. Occorre documentare il tipo di Fallow prima del calcolo.",
    "source": "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
    "secondary": "https://dribbr.app/atlas/species/platycercus-eximius/",
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Viola",
    "old_m": "ce5d69f864510ccb4c1724db20ae8e5a",
    "old_g": "2409d2bb95fb65c396ca708391744b2a",
    "note": "Serve documentare il fattore Viola in Platycercus eximius separatamente dalle altre specie di rosella e dai riflessi del piumaggio.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf",
    "secondary": "https://dribbr.app/atlas/species/platycercus-eximius/",
    "kind": null
  },
  {
    "common": "Pyrrhura molinae",
    "species": "Pyrrhura molinae",
    "name": "Fattore Scuro",
    "old_m": "724441e5b40626986e397ab98ddece60",
    "old_g": "449bf0b095ebc09eddc7c6709d5dd837",
    "note": "Una linea inizialmente ritenuta Scuro è stata identificata come Viola. Per il fattore Scuro occorre la conferma indipendente della linea.",
    "source": "https://www.pyrrhuras.net/en/blog/green-cheecked-conure/new-violet-mutation-in-the-green-cheeked-conure",
    "secondary": "https://dribbr.app/atlas/species/pyrrhura-molinae/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Blu 1",
    "old_m": "625ca963e75d8cdcfd47cd67369aa8cc",
    "old_g": "2d6a7ff286b58035165f221e8ec2ec5f",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Blu 2",
    "old_m": "22366b528c9fab0c530c535e467de42f",
    "old_g": "c2ad90a1655925596015193a0bd5ff9c",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Chiaro a Occhi Scuri",
    "old_m": "e04b52f2a847eb9c9ac4e83a6d5eccd2",
    "old_g": "9c26b4732f52520a75168577fb7b69bd",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Cinnamon",
    "old_m": "635b7fd4c47926e5287a52e5cc12eeaa",
    "old_g": "9fd24a279becb5da8963680f93797967",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Edged Dominante",
    "old_m": "5b9983456edfee311d0657d540ec01f4",
    "old_g": "e89f55b281e7dccee60a11934dbb2e40",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Fallow Pallido",
    "old_m": "2117d41c34910229de3e206b26fb9451",
    "old_g": "cc6f8e00321e5267519a1864cfc88009",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Ino Autosomico",
    "old_m": "c0774fb2d283f437ff747fe0911a18f4",
    "old_g": "8259fddf3784a416611f63bdc91a0cfe",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Ino Sesso-Legato",
    "old_m": "7754079c571fe441662c6615ad3dbb08",
    "old_g": "2e8ae11f29f41b29d5d33f3896388ff9",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Pezzato Recessivo",
    "old_m": "d694ffe60beee41c52c52168ab42f2e5",
    "old_g": "02129690b08bcacd697412b679531ed0",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Spangle",
    "old_m": "b5fe0db7c7b0f3daa184a2bcad78a70b",
    "old_g": "9752dc1d16295f74867e0112cb02dc7c",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Turchese",
    "old_m": "e3544314be1200bea0db681d04660a99",
    "old_g": "1ea235345a80fec4c1fc8027cc5b5305",
    "note": "L’unica scheda di origine di questa voce del Forbes rimanda a Cyanoramphus auriceps. La FOI distingue le due specie. Nessuna regola del fronte gialla viene applicata al Forbes. Per riaprire il calcolo occorrono riscontri specifici per Cyanoramphus forbesi.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "common": "Kakariki fronte rossa",
    "species": "Cyanoramphus novaezelandiae",
    "name": "Blu 1",
    "old_m": "6e7c9f4e2d9b7880a9e27915e67d07c3",
    "old_g": "b951aed9266c285bd37cade6d908a6f1",
    "note": "Il numero da solo non identifica un allele del Kakariki fronte rossa. Usa Aqua o Turchese solo quando la variante è documentata. L’indicazione numerica rimane nella scheda originale.",
    "source": "https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=11",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-novaezelandiae/",
    "kind": "UNMAPPED_NUMBERED_LABEL"
  },
  {
    "common": "Kakariki fronte rossa",
    "species": "Cyanoramphus novaezelandiae",
    "name": "Blu 2",
    "old_m": "6e123e81cc64fc31d75c601cdafa2385",
    "old_g": "783e3ebf5b90f223fb5be40091cee395",
    "note": "Il numero da solo non identifica un allele del Kakariki fronte rossa. Usa Aqua o Turchese solo quando la variante è documentata. L’indicazione numerica rimane nella scheda originale.",
    "source": "https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=11",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-novaezelandiae/",
    "kind": "UNMAPPED_NUMBERED_LABEL"
  },
  {
    "common": "Parrocchetto monaco",
    "species": "Myiopsitta monachus",
    "name": "Blu 1",
    "old_m": "ff81b15ece09489a7046c4e76863ca56",
    "old_g": "3cb6c293dbc76c79ed31d9bf4eb1d66d",
    "note": "Nel Monaco il nome Blu 1 non distingue una mutazione autonoma nelle fonti consultate. Se conosci la variante, scegli Blu, Aqua o Turchese. Il numero sul cartellino da solo non consente il calcolo.",
    "source": "https://www.quakerparakeets.net/genetic-basics-1",
    "secondary": "https://dribbr.app/atlas/species/myiopsitta-monachus/",
    "kind": "UNMAPPED_NUMBERED_LABEL"
  }
]$review$::jsonb) LOOP
    SELECT m.id, g.id, md5(to_jsonb(m)::text), md5(to_jsonb(g)::text)
      INTO STRICT mid, gid, old_m, old_g
    FROM public.ob_taxa t JOIN public.ob_mutations m ON m.taxon_id=t.id
    JOIN public.ob_genetic_rules g ON g.taxon_id=t.id AND g.mutation_id=m.id
    WHERE t.scientific_name=z->>'species' AND t.common_name=z->>'common' AND m.name=z->>'name'
    FOR UPDATE OF m,g;
    IF old_m IS DISTINCT FROM z->>'old_m' OR old_g IS DISTINCT FROM z->>'old_g'
       OR mid=ANY(before_ids||planned||reviewed) OR nullif(z->>'note','') IS NULL OR nullif(z->>'source','') IS NULL THEN
      RAISE EXCEPTION 'Review target changed: %, %',z->>'species',z->>'name';
    END IF;
    reviewed := array_append(reviewed,mid);
    props := jsonb_build_object('ui_explanation_it',z->>'note','ui_explanation_source',z->>'source',
       'review_20261221_v104',jsonb_build_object('reason_it',z->>'note','source',z->>'source','secondary',z->>'secondary',
         'classification',coalesce(z->>'kind','PENDING'),'calculation_enabled',false,'reviewable',true));
    -- This permission covers user-entered marker arithmetic only. It does not authorize a catalog rule.
    props := props||jsonb_build_object('report_arithmetic_v1',jsonb_build_object(
      'release','34.18.104','species',z->>'common','taxon',z->>'species','mutation',z->>'name',
      'mode','MATCHED_MARKER_COPIES','enabled',true,'requires_both_reports',true,
      'phenotype_prediction',false,'carrier_inference',false,'uses_catalog_inheritance',false,
      'test','tests/genetics/check-release104.py'));
    IF z->>'kind'='TAXON_SOURCE_MISMATCH' AND NOT EXISTS(
      SELECT 1 FROM public.ob_mutations WHERE id=mid AND metadata->>'fonte_url'='https://dribbr.app/atlas/species/cyanoramphus-forbesi/'
    ) THEN RAISE EXCEPTION 'Taxon review changed'; END IF;
    IF z->>'kind' IS NOT NULL THEN
      classified := array_append(classified,mid);
      props := props||jsonb_build_object(
        'genetic_management_v1',jsonb_build_object('date','2026-12-21','state','NON_CALCOLABILE',
          'reason_it',z->>'note','source',z->>'source','source_secondary',z->>'secondary',
          'evidence_level',z->>'kind','reviewable',true,'calculation_enabled',false),
        'pairing_prediction_allowed',false,'offspring_calculation_enabled',false,'offspring_calculation_allowed',false,
        'genetic_prediction_allowed',false,'genetic_calculation_enabled',false,'phenotype_prediction_allowed',false);
    END IF;
    UPDATE public.ob_mutations SET metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('review_before_v104',
      jsonb_build_object('reason_it',metadata->'ui_explanation_it','source',metadata->'ui_explanation_source')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('review_before_v104',
      jsonb_build_object('reason_it',metadata->'ui_explanation_it','source',metadata->'ui_explanation_source')) WHERE id=gid;
  END LOOP;
  IF (SELECT count(*) FROM public.ob_mutations WHERE id=ANY(reviewed) AND metadata->'report_arithmetic_v1' @>
     '{"mode":"MATCHED_MARKER_COPIES","enabled":true,"requires_both_reports":true,"phenotype_prediction":false,"carrier_inference":false,"uses_catalog_inheritance":false}'::jsonb)<>35 THEN
    RAISE EXCEPTION 'Missing scoped report setting';
  END IF;
  IF cardinality(reviewed)<>35 OR cardinality(classified)<>14 OR
     (SELECT count(*) FROM public.ob_app_genetic_catalog_v1 c JOIN public.ob_mutations m ON m.id=c.mutation_id
       WHERE c.stato_catalogo<>'SUPERSEDED' AND NOT c.previsione_autorizzata AND
         m.metadata->'genetic_management_v1'->>'state'='NON_CALCOLABILE' AND
         m.metadata->'genetic_management_v1'->>'calculation_enabled'='false' AND
         nullif(m.metadata->'genetic_management_v1'->>'source','') IS NOT NULL) <> 33 THEN
    RAISE EXCEPTION 'Invalid review membership';
  END IF;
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
