-- Sviluppo 34.18.105. Apply 20261221_transmission_v105_view.sql first.
-- A single guarded transaction. Retain the previous reviews in metadata.
DO $activation$
DECLARE
  z jsonb; mid uuid; gid uuid; old_m text; old_g text; props jsonb;
  tx boolean; engine text; scope text; link text; tx_count int := 0;
  planned uuid[] := '{}'; before_ids uuid[]; after_ids uuid[]; expected_ids uuid[];
  reviewed uuid[] := '{}';
  family jsonb := jsonb_build_object('family_check_v1',jsonb_build_object(
    'release','34.18.105','scope','OBSERVED_OFFSPRING_ONLY','models',jsonb_build_array('AR','AD','SLR','SLD'),
    'predicts_phenotypes',false,'assigns_genotypes',false,'stores_user_input',false,'test','tests/genetics/check-release105.py'));
  unresolved text; total_active int;
BEGIN
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF cardinality(before_ids) IS DISTINCT FROM 631 THEN RAISE EXCEPTION 'Catalog baseline changed'; END IF;

  FOR z IN SELECT value FROM jsonb_array_elements($data$[
  {
    "species": "Platycercus eximius",
    "common_name": "Rosella comune",
    "mutation": "Aqua",
    "source": "SRC_OA_20261221_V105_PLATYCERCUS_EXIMIUS_AQUA",
    "citation": "Platycercus eximius, segnalazione Aqua e serie allelica KBOF",
    "links": [
      "https://pennant-mutation.cmonsite.fr/mutations-platycerques-p139846.html",
      "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_Rosellas_-_versie_KBOF_2013.pdf#page=10",
      "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
      "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
      "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
    "sex_linked": false,
    "male": {
      "allowed": [
        "WT/WT",
        "WT/Aqua",
        "WT/Blu",
        "Aqua/Aqua",
        "Aqua/Blu",
        "Blu/Blu"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "WT/WT",
        "WT/Aqua",
        "WT/Blu",
        "Aqua/Aqua",
        "Aqua/Blu",
        "Blu/Blu"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_ALLELE_COUNTS_V1",
      "scope": "Una segnalazione di Aqua nella Rosella comune non dimostra l’identità della linea. Usa il calcolo solo se i due genotipi sono documentati allo stesso locus autosomico. WT indica l’allele di riferimento. Sono esclusi Turchese, Parblue generico e previsioni del colore.",
      "scope_label": "Serie Aqua e Blu",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "turchese",
        "turquoise",
        "parblue",
        "par-blue",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo per entrambi i genitori gli alleli documentati allo stesso locus autosomico e l’identificazione di Aqua distinta da Turchese.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "alleles": [
        "WT",
        "Aqua",
        "Blu"
      ],
      "copy_labels": {
        "WT/WT": "Due alleli di riferimento",
        "WT/Aqua": "Un allele di riferimento e uno Aqua",
        "WT/Blu": "Un allele di riferimento e uno Blu",
        "Aqua/Aqua": "Due alleli Aqua",
        "Aqua/Blu": "Un allele Aqua e uno Blu",
        "Blu/Blu": "Due alleli Blu"
      },
      "requires_same_locus": true
    },
    "prior_mutation_md5": "e3af838f4fb3ab8df480bdb04b45e524",
    "prior_rule_md5": "d01e3132d389fbf2f1477050a6c655e4"
  },
  {
    "species": "Pyrrhura molinae",
    "common_name": "Pyrrhura molinae",
    "mutation": "Fattore Scuro",
    "source": "SRC_OA_20261221_V105_PYRRHURA_MOLINAE_FATTORE_SCURO",
    "citation": "NBvV, Pyrrhura 2024, tabella a pagina 9, D incerto e V distinto",
    "links": [
      "https://www.nbvv.nl/wp-content/uploads/herkenning-omschrijving-pyrrhura-2019-2024.pdf#page=9",
      "https://www.pyrrhuras.net/en/blog/green-cheecked-conure/new-violet-mutation-in-the-green-cheeked-conure"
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
      "scope": "La tabella NBvV distingue D da Viola e indica D come incerto nella specie. Una linea descritta inizialmente come Scuro è risultata Viola. Per una linea D documentata si calcolano soltanto le copie ereditate.",
      "scope_label": "Scuro (D)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "viola",
        "violet",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo che i documenti dei due genitori distinguono il fattore autosomico D da Viola e indicano il numero di copie.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia del fattore Scuro (D)",
        "Aa": "Una copia del fattore Scuro (D)",
        "aa": "Due copie del fattore Scuro (D)"
      }
    },
    "prior_mutation_md5": "bcaf557f7dc031041b5332c635e14aaa",
    "prior_rule_md5": "14d2b191353187dabc3e15a02e4f46c8"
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
      IF engine = 'AUTOSOMAL_TRANSMISSION_ONLY_V1' AND (z->'offspring'->'dose_labels' ?& ARRAY['AA','Aa','aa']) IS NOT TRUE THEN
        RAISE EXCEPTION 'Missing copy counts';
      END IF;
    END IF;
    IF engine='AUTOSOMAL_ALLELE_COUNTS_V1' AND (
      z->'offspring'->'alleles' IS DISTINCT FROM '["WT","Aqua","Blu"]'::jsonb OR
      z->'male'->'allowed' IS DISTINCT FROM '["WT/WT","WT/Aqua","WT/Blu","Aqua/Aqua","Aqua/Blu","Blu/Blu"]'::jsonb OR
      z->'female' IS DISTINCT FROM z->'male' OR
      (z->'offspring'->'copy_labels' ?& ARRAY['WT/WT','WT/Aqua','WT/Blu','Aqua/Aqua','Aqua/Blu','Blu/Blu']) IS NOT TRUE OR
      z->'offspring'->>'requires_same_locus' IS DISTINCT FROM 'true'
    ) THEN RAISE EXCEPTION 'Missing allele combinations'; END IF;
    IF NOT tx OR engine NOT IN ('AUTOSOMAL_TRANSMISSION_ONLY_V1','AUTOSOMAL_ALLELE_COUNTS_V1')
      OR z->'offspring'->>'phenotype_inference' IS DISTINCT FROM 'false' OR z->'offspring'->>'carrier_inference' IS DISTINCT FROM 'false'
      THEN RAISE EXCEPTION 'Expected copy counts only'; END IF;
    IF nullif(z->'offspring'->>'lineage_confirmation','') IS NULL OR link IS NULL OR scope IS NULL OR engine IS NULL OR tx IS NULL THEN RAISE EXCEPTION 'Missing documentation'; END IF;
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(z->>'source',z->>'citation',link,'VERIFIED',
       jsonb_build_object('release','34.18.105','supporting_sources',z->'links','scope',scope,
         'transmission_only',tx,'requires_explicit_genotypes',true,'taxon',z->>'species','mutation',z->>'mutation'));

    props := family || jsonb_build_object(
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
      'review_20261221_v105',jsonb_build_object('sources',z->'links','mode',z->>'inh','scope',scope,
        'test','tests/genetics/check-release105.py','test_context','DOM, explicit parental genotypes',
        'supersedes_previous_decisions_only_within_scope',true));

    -- Preserve previous attributions and the reason for the original hold.
    UPDATE public.ob_mutations SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v105',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      rule_type=CASE WHEN tx THEN 'VARIANT_TRANSMISSION_ONLY' ELSE 'MUTATION_INHERITANCE' END,
      male_rule=z->'male',female_rule=z->'female',offspring_rule=z->'offspring',
      carrier_inference_from_photo=false,
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v105',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=gid;
  END LOOP;
  -- Review notes for 19 unresolved names do not enable predictions.
  FOR z IN SELECT value FROM jsonb_array_elements($review$[
  {
    "common": "Forpus conspicillatus",
    "species": "Forpus conspicillatus",
    "name": "Blu",
    "old_m": "19b2751adea844bb43c32ce10738cf43",
    "old_g": "606d4db9c0812c71efff660de6b6a953",
    "note": "Nel Forpus dagli occhiali la descrizione di soggetti diluiti o pezzati non identifica Blu. Servono esiti di accoppiamenti nella stessa specie.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "kind": null
  },
  {
    "common": "Forpus conspicillatus",
    "species": "Forpus conspicillatus",
    "name": "Ino",
    "old_m": "8610cc2eefb72fb2914c975f30027664",
    "old_g": "bb2d5ff5866f7b9b218a6411b39ef846",
    "note": "Un piumaggio chiaro o giallo nel Forpus dagli occhiali non identifica Ino. Occorre distinguere la linea anche da Diluito e Pezzato e verificare la trasmissione per sesso.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Blu",
    "old_m": "649048b50d1d7325b0549522143a13c5",
    "old_g": "22b267b6a1eb3a3b9788728ec197623d",
    "note": "Per il Forpus passerinus la segnalazione di Blu si basa su fotografie. Mancano incroci verificabili e la conferma della specie dei riproduttori.",
    "source": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Fallow",
    "old_m": "69035c89f6e71e006a8c50c166ee5447",
    "old_g": "d64e0d7f58ab67dddf26dcd0cfa5a66e",
    "note": "Nel Forpus passerinus una diluizione del piumaggio non basta per riconoscere Fallow. Occorrono l’identificazione della variante e i risultati degli incroci nella stessa linea.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Ino",
    "old_m": "cb579712189bbdf60b0c0ceb15114335",
    "old_g": "3b7258ba8335a1371dd580655230f940",
    "note": "Nel Forpus passerinus la segnalazione di uccelli chiari non stabilisce Ino né distingue un fattore autosomico da uno sul cromosoma Z.",
    "source": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "kind": null
  },
  {
    "common": "Forpus xanthopterygius",
    "species": "Forpus xanthopterygius",
    "name": "Fattore Scuro",
    "old_m": "9859207d6ce8a501337e4f5b9c1d21e6",
    "old_g": "769635c103ba7af4af3bd8f35db79031",
    "note": "Nel Forpus xanthopterygius il blu scuro del piumaggio naturale non dimostra la presenza del fattore D. Servono genealogie con dosi documentate.",
    "source": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Opalino",
    "old_m": "c2366a29ee548d7df23c5f5e85c5de2b",
    "old_g": "db462e96e1fe85a6130e713a771e986d",
    "note": "Il repertorio del Neophema elegans non documenta Opalino con incroci verificabili. Non si può attribuire la regola di altre specie del genere.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=8",
    "kind": null
  },
  {
    "common": "Agapornis canus",
    "species": "Agapornis canus",
    "name": "Ino",
    "old_m": "20c4f01c4975edc39024a139f0bdb48a",
    "old_g": "b4ee21aaf6b2bbf1443f605df89a4d9f",
    "note": "AGASSCOM indica Ino come incerto in Agapornis canus. La segnalazione di un possibile Pallid non documenta la trasmissione di Ino.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-8-agapornis-canus/",
    "secondary": "https://s88e1a5120c04eff2.jimcontent.com/download/version/1353081508/module/6997743486/name/Grauk%C3%B6pfchen%20Pallid.pdf#page=2",
    "kind": null
  },
  {
    "common": "Agapornis fischeri",
    "species": "Agapornis fischeri",
    "name": "Antracite",
    "old_m": "aa283f2ee91e7231dfac222ed9ae8d8e",
    "old_g": "ce60d7d30064210e1eca70a0df03c679",
    "note": "Per il Fischeri occorre documentare una linea Antracite separata da Scuro, Grigio e Slaty. La tonalità da sola non distingue questi fattori.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-3-agapornis-fischeri/",
    "secondary": "https://dribbr.app/atlas/species/agapornis-fischeri/",
    "kind": null
  },
  {
    "common": "Amadina testa rossa",
    "species": "Amadina erythrocephala",
    "name": "Pastello",
    "old_m": "11b99d3e87b9d4793ebacd95bd258093",
    "old_g": "3c8a89a33de51eeb304cfaea5e6bd7d2",
    "note": "Pastello compare nelle classi espositive dell’Amadina testa rossa. Il repertorio della specie lascia aperta l’ereditarietà. Servono esiti per sesso e per coppia.",
    "source": "https://birdsevolutionpro.com/en/genetic-calculator/amadina-erythrocephala",
    "secondary": "https://hos.com.hr/wp-content/uploads/2024/10/Pravila_-2024HR_OrniSinj.pdf#page=22",
    "kind": null
  },
  {
    "common": "Cardellino",
    "species": "Carduelis carduelis",
    "name": "Alabastro",
    "old_m": "56e954ffd3c966bc07c46ef3db11032c",
    "old_g": "c7aa00e59bc3aea867a7746be40c3129",
    "note": "Le fotografie del Cardellino Alabastro non stabiliscono il meccanismo ereditario. Confronta gli esiti delle coppie con il carattere nel padre e poi nella madre.",
    "source": "https://www.eljilgueroparva.es/p/jilguero-alabastro.html",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/carduelis-carduelis",
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Pallid",
    "old_m": "4ca7538af616eef9c1309c0a9d67aef6",
    "old_g": "aeb72af7337a2934088d5b55cebe2517",
    "note": "Pallid in un’altra specie di Neophema non identifica la stessa variante nel Neophema elegans. Servono dati distinti per figli e figlie della linea.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=8",
    "kind": null
  },
  {
    "common": "Neophema pulchella",
    "species": "Neophema pulchella",
    "name": "Petto Arancio",
    "old_m": "916f649c5b133e8b5a1831f89c0ad0fa",
    "old_g": "ec8fdac5205e1e0317eb579f2b5f3c11",
    "note": "Petto Arancio è descritto per lo Splendido. Per Neophema pulchella mancano dati della linea che distinguano il carattere da variazioni di colore del petto.",
    "source": "https://www.nbvv.nl/wp-content/uploads/Turquoisine-parkiet-2015-2025.pdf",
    "secondary": "https://www.neophemastudiegroep.com/de-neophemasoorten/turquoisineparkiet",
    "kind": null
  },
  {
    "common": "Neopsephotus bourkii",
    "species": "Neopsephotus bourkii",
    "name": "Dun Fallow",
    "old_m": "cf505cd3e3b368308484a3a11eda1530",
    "old_g": "779d5b25a1d4e76256fb2fc20b399cd0",
    "note": "Nel Bourke sono descritti Pale Fallow e Bronze Fallow. Per Dun Fallow occorre identificare la linea e documentare la sua trasmissione separatamente.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/bourkeparkiet",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=8",
    "kind": null
  },
  {
    "common": "Rosella cremisi",
    "species": "Platycercus elegans",
    "name": "Viola",
    "old_m": "15a8fdae9c325a653e2f955148adc08e",
    "old_g": "2752d30b54eb24c9779074050e58dadc",
    "note": "I riflessi violacei nella Rosella cremisi non identificano il fattore ereditabile Viola. La tabella di specie non conferma questa attribuzione.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_Rosellas_-_versie_KBOF_2013.pdf#page=9",
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Fallow Bronzo",
    "old_m": "925ee8125a96d62aca6750739582a71a",
    "old_g": "fc8ece783dd7afe3368739ac86510a60",
    "note": "Nel repertorio della Rosella comune compare Fallow senza indicazione del tipo. Occorre distinguere la variante Bronzo e verificarne la trasmissione nella linea.",
    "source": "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
    "secondary": "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations",
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Turchese",
    "old_m": "6aa148ab3bcc9f6baf72e7dfceb5105a",
    "old_g": "47939e2d89107a12e779a5e339548071",
    "note": "La segnalazione di Aqua nella Rosella comune non identifica Turchese. La documentazione della Rosella cremisi non può essere trasferita alla comune.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "secondary": "https://pennant-mutation.cmonsite.fr/mutations-platycerques-p139846.html",
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Viola",
    "old_m": "98db086cfbe14a1351711a784ae35e77",
    "old_g": "47ea1b965566f696525a4ebbcf94972a",
    "note": "La tabella delle Roselle non documenta il fattore Viola nella Rosella comune. Servono dati della specie distinti dai riflessi blu o violacei.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_Rosellas_-_versie_KBOF_2013.pdf#page=9",
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Turchese",
    "old_m": "39ab4a3c4562e3a9f910fe46f5694d81",
    "old_g": "7086a7720278a67f8b5198c5077b67ee",
    "note": "Per il Neophema elegans un colore intermedio o una linea Blu non dimostrano l’allele Turchese. Serve documentarne il rapporto con Blu.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=8",
    "kind": null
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
    props := family || jsonb_build_object('ui_explanation_it',z->>'note','ui_explanation_source',z->>'source',
       'review_20261221_v105',jsonb_build_object('reason_it',z->>'note','source',z->>'source','secondary',z->>'secondary',
         'classification',coalesce(z->>'kind','PENDING'),'calculation_enabled',false,'reviewable',true));
    UPDATE public.ob_mutations SET metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('review_before_v105',
      jsonb_build_object('reason_it',metadata->'ui_explanation_it','source',metadata->'ui_explanation_source')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('review_before_v105',
      jsonb_build_object('reason_it',metadata->'ui_explanation_it','source',metadata->'ui_explanation_source')) WHERE id=gid;
  END LOOP;
  IF (SELECT count(*) FROM public.ob_mutations WHERE id=ANY(reviewed||planned) AND metadata @> family AND metadata->'report_arithmetic_v1' @>
     '{"mode":"MATCHED_MARKER_COPIES","enabled":true,"requires_both_reports":true,"phenotype_prediction":false,"carrier_inference":false,"uses_catalog_inheritance":false}'::jsonb)<>21 THEN
    RAISE EXCEPTION 'Missing scoped report setting';
  END IF;
  IF cardinality(reviewed)<>19 OR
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
  IF tx_count<>2 OR cardinality(planned) <> 2 OR
    (SELECT count(DISTINCT mutation_id) FROM public.ob_global_verified_genetic_rules
       WHERE mutation_id=ANY(planned) AND runtime_status='READY') <> 2 THEN
    RAISE EXCEPTION 'Runtime not ready for both models';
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
