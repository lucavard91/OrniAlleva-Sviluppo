-- Development only. Keep the 11 selectable, with the old proposals in the audit metadata.
-- This does not change calculation permissions or the data stored in any user's aviary.
DO $apply$
DECLARE
  input jsonb; ms public.ob_mutations%ROWTYPE; gs public.ob_genetic_rules%ROWTYPE;
  props jsonb; trial jsonb; archived jsonb; reviewed uuid[] := '{}';
  before_ids uuid[]; after_ids uuid[]; count_before int; count_after int; proposals int := 0;
BEGIN
  PERFORM 1 FROM public.ob_app_releases WHERE channel='development' AND active
    AND version='34.18.107' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Development release changed'; END IF;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER(WHERE previsione_autorizzata),
    count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') INTO before_ids,count_before
    FROM public.ob_app_genetic_catalog_v1;
  IF cardinality(before_ids) IS DISTINCT FROM 637 OR count_before<>689 THEN RAISE EXCEPTION 'Unexpected baseline'; END IF;
  FOR input IN SELECT value FROM jsonb_array_elements($items$[
  {
    "species": "Agapornis canus",
    "taxon": "Agapornis canus",
    "mutation": "Ino",
    "old_m": "8f061b82b684645b2b490f21a9dc0d00",
    "old_g": "ba5535ad8499df08b763aa7c2ff49017",
    "note": "AGASSCOM lascia aperta l’ereditarietà di Ino. Il Club Italiano Allevatori Agapornis segnala un possibile Pallido. Verifica la linea e confronta i risultati di figli e figlie tenendo distinti i due caratteri.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-8-agapornis-canus/",
    "secondary": "https://agapornisclub.altervista.org/canus/",
    "evidence": "UNRESOLVED_VARIANT"
  },
  {
    "species": "Amadina testa rossa",
    "taxon": "Amadina erythrocephala",
    "mutation": "Pastello",
    "old_m": "c646c0c2aee4ce80e027c989888fb7a0",
    "old_g": "aa7103d72c0186f7ea1d13ce1de4c50f",
    "note": "L’OMJ riconosce Pastello come classe di mostra. Lo standard olandese per l’Amadina testa rossa non indica come si trasmette. Riporta separatamente maschi e femmine della stessa linea, senza includere i Gola tagliata.",
    "source": "https://www.vogelbund.de/wp-content/uploads/Nouvelles-2020-1.pdf#page=28",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/Afrikaanse-Prachtvinken-en-Crithagra-soorten-2019-2026.pdf#page=14",
    "evidence": "EXHIBITION_ONLY"
  },
  {
    "species": "Cardellino",
    "taxon": "Carduelis carduelis",
    "mutation": "Alabastro",
    "old_m": "37be78e55893305fc17011b2c23b377a",
    "old_g": "cdb088c1e03b0495ad9f95374a8ab629",
    "note": "La FOI ha descritto Alabastro a Campofranco. Nei risultati di Fringillia compare anche insieme ad Agata o Pastello. Indica soltanto la presenza di Alabastro, distinguendo le coppie con padre o madre che lo manifesta.",
    "source": "https://www.foi.it/verbale-odg-15-febbraio-2020",
    "secondary": "https://belgobird.forumactif.com/t8075-classement-deschardonnerets-a-fringillia",
    "evidence": "PHENOTYPE_ONLY"
  },
  {
    "species": "Forpus conspicillatus",
    "taxon": "Forpus conspicillatus",
    "mutation": "Blu",
    "old_m": "ec7e408f71c102d8761740a33008ffaa",
    "old_g": "686d4ebe4d8058b8ff5e9387500e5c1f",
    "note": "Il club ceco mostra un Forpus dagli occhiali indicato come Blu. La foto non documenta la trasmissione. Distingui la mutazione dall’anello blu tipico del maschio e verifica la specie dei genitori.",
    "source": "https://www.forpus-klub.cz/fotogalerie/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=7",
    "evidence": "PHOTOGRAPH_ONLY",
    "otherSpecies": [
      "Forpus coelestis"
    ]
  },
  {
    "species": "Forpus conspicillatus",
    "taxon": "Forpus conspicillatus",
    "mutation": "Ino",
    "old_m": "094c9036424e4a2386860adae4e515b8",
    "old_g": "a1a0e867d3503fd76f34ab3cabe7fd6e",
    "note": "Gli incroci Blu e Ino del resoconto italiano riguardano il Forpus coelestis. Per il Forpus dagli occhiali sono riportati due nati da genitori ancestrali. Verifica la linea e distingui Ino dalla pezzatura gialla.",
    "source": "https://www.voofla.com/IT/Rome/203255386357564/Allevamento-Pappagalli-IL-DODO",
    "secondary": "https://www.forpus.it/MutConPied.html",
    "evidence": "CROSS_IN_OTHER_SPECIES",
    "otherSpecies": [
      "Forpus coelestis"
    ]
  },
  {
    "species": "Forpus passerinus",
    "taxon": "Forpus passerinus",
    "mutation": "Blu",
    "old_m": "51dad1cfca555846e99d7f7ebfc562bb",
    "old_g": "b59a3fd999119fc817da20813c1eb77f",
    "note": "Per il Forpus passerinus sono segnalate fotografie di soggetti blu. Gli incroci con esiti documentati nel resoconto italiano riguardano il Forpus coelestis. Servono genitori e nati della stessa specie.",
    "source": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://www.voofla.com/IT/Rome/203255386357564/Allevamento-Pappagalli-IL-DODO",
    "evidence": "PHOTOGRAPH_ONLY",
    "otherSpecies": [
      "Forpus coelestis"
    ]
  },
  {
    "species": "Forpus passerinus",
    "taxon": "Forpus passerinus",
    "mutation": "Fallow",
    "old_m": "ff711efa9b4d12ec4ddfa1481aeb91f9",
    "old_g": "e3c6b6995e28b9c4ab524bc44c066520",
    "note": "Fallow può indicare varianti diverse. Nello standard del Forpus coelestis è descritto Dun Fallow. Per il Forpus passerinus servono una linea identificata e i suoi incroci. Scegli Misty solo se già confermato.",
    "source": "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/Forpus-Coelestis-2008-2024-1.pdf#page=4",
    "evidence": "VARIANT_AND_SPECIES_UNRESOLVED",
    "otherSpecies": [
      "Forpus coelestis"
    ]
  },
  {
    "species": "Forpus passerinus",
    "taxon": "Forpus passerinus",
    "mutation": "Ino",
    "old_m": "4a6b86a26a0759038d8edd86c9e34f1d",
    "old_g": "ffe4f67a89d98d9fc0a0a856cdf5b112",
    "note": "La galleria del club ceco riporta Albino e Lutino nel Forpus passerinus. Mancano dati sui genitori per distinguere Ino autosomico da Ino legato al sesso. Confronta separatamente maschi e femmine.",
    "source": "https://www.forpus-klub.cz/fotogalerie/",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "evidence": "PHOTOGRAPH_ONLY",
    "otherSpecies": [
      "Forpus coelestis"
    ]
  },
  {
    "species": "Forpus xanthopterygius",
    "taxon": "Forpus xanthopterygius",
    "mutation": "Fattore Scuro",
    "old_m": "be14776765d9266c9d464e12b5dd1517",
    "old_g": "888c52eecf6fab5ef8ba4d62a0084aeb",
    "note": "Nel Forpus xanthopterygius lo standard olandese consultato non documenta il fattore Scuro. Le segnalazioni di Blu non provano il fattore D. Separa le osservazioni di singolo e doppio fattore quando puoi distinguerli.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=20",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "evidence": "UNRESOLVED_DOSE",
    "otherSpecies": [
      "Forpus coelestis"
    ],
    "factorTrial": true
  },
  {
    "species": "Rosella comune",
    "taxon": "Platycercus eximius",
    "mutation": "Viola",
    "old_m": "02144d3076ee4de223b14bf50c905bc7",
    "old_g": "7ecfc9e1c8938cdd525f298858c6d4b3",
    "note": "Nella Rosella comune alcune penne sono naturalmente blu violacee. Lo standard descrive in generale il fattore Viola. Per confermarlo nella specie servono linee con singolo e doppio fattore distinguibili.",
    "source": "https://absa.asn.au/wp-content/uploads/2015/08/Eastern-Rosella.pdf#page=1",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=8",
    "evidence": "NATURAL_TINT_AND_FACTOR",
    "factorTrial": true
  },
  {
    "species": "Rosella cremisi",
    "taxon": "Platycercus elegans",
    "mutation": "Viola",
    "old_m": "ddf9133fd68a3d7995fffa701ba26f87",
    "old_g": "ea46403fb8300c898579a33a7081a119",
    "note": "La Rosella cremisi può avere guance blu violacee nella forma naturale. Lo standard descrive il fattore Viola in generale. Servono incroci di una linea della specie con singolo e doppio fattore distinguibili.",
    "source": "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=8",
    "evidence": "NATURAL_TINT_AND_FACTOR",
    "factorTrial": true
  }
]$items$::jsonb) LOOP
    SELECT m.* INTO STRICT ms FROM public.ob_taxa t JOIN public.ob_mutations m ON t.id=m.taxon_id
      WHERE t.scientific_name=input->>'taxon' AND t.common_name=input->>'species' AND m.name=input->>'mutation'
      AND m.metadata#>>'{review_20261222_v107,classification}'='PENDING'
      AND m.metadata#>>'{genetic_management_v1,state}' IS DISTINCT FROM 'NON_CALCOLABILE' FOR UPDATE OF m;
    SELECT g.* INTO STRICT gs FROM public.ob_genetic_rules g
      WHERE g.taxon_id=ms.taxon_id AND g.mutation_id=ms.id FOR UPDATE;
    IF md5(to_jsonb(ms)::text) IS DISTINCT FROM input->>'old_m' OR md5(to_jsonb(gs)::text) IS DISTINCT FROM input->>'old_g'
       OR ms.id=ANY(before_ids||reviewed) OR ms.metadata?'review_20261222_v108' THEN
      RAISE EXCEPTION 'Changed or duplicate target % %',input->>'species',input->>'mutation';
    END IF;
    reviewed:=array_append(reviewed,ms.id);
    props:=jsonb_build_object(
      'ui_explanation_it',input->>'note','ui_explanation_source',input->>'source',
      'review_20261222_v108',jsonb_build_object('classification','PENDING','reviewable',true,
        'reason_it',input->>'note','evidence',input->>'evidence','calculation_enabled',false,
        'source',input->>'source','secondary',input->>'secondary','other_species',coalesce(input->'otherSpecies','[]'::jsonb),
        'observations','MULTIPLE_FAMILIES_SAME_LINE','stores_subject_data',false),
      'requires_manual_genetic_review',true,'pairing_prediction_allowed',false,
      'offspring_calculation_enabled',false,'inheritance_verified',false,'specific_runtime_tested',false);
    IF input->'factorTrial'='true'::jsonb THEN
      IF (input->>'taxon',input->>'mutation') NOT IN (('Platycercus elegans','Viola'),('Platycercus eximius','Viola'),('Forpus xanthopterygius','Fattore Scuro'))
        THEN RAISE EXCEPTION 'Unexpected factor trial'; END IF;
      trial:=jsonb_build_object('enabled',true,'mode','HYPOTHETICAL_DOSES_ONLY','model','ID','release','34.18.108',
        'species',input->>'species','taxon',input->>'taxon','mutation',input->>'mutation',
        'catalog_prediction',false,'assigns_genotype',false,'uses_catalog_inheritance',false,'stores_parent_data',false,
        'test','tests/genetics/check-release108.py');
      props:=props||jsonb_build_object('factor_scenario_v1',trial);
    END IF;
    IF ms.status='VERIFIED' THEN
      IF NOT (input->>'species' LIKE 'Forpus %' AND ms.source_id='MUTAVI_PSITTACIFORM_GENETICS'
              AND gs.status='VERIFIED' AND ms.inheritance_mode=gs.inheritance_mode) IS TRUE
        THEN RAISE EXCEPTION 'Incorrect historical proposal'; END IF;
      proposals:=proposals+1;
      archived:=jsonb_build_object(
        'mutation',to_jsonb(ms)-'metadata','rule',to_jsonb(gs)-'metadata',
        'flags',jsonb_build_object('catalog',ms.metadata->'catalog_verified','rule_catalog',gs.metadata->'catalog_verified','mutation',ms.metadata->'inheritance_verified','rule',gs.metadata->'inheritance_verified'),
        'source_scope','PSITTACIFORMES','reason','NO_VERIFIED_MODE_FOR_SPECIES_AND_LINE');
      props:=props||jsonb_build_object('prior_proposal_v108',archived,'catalog_verified',false);
      UPDATE public.ob_mutations SET status='PARTIAL',inheritance_mode=NULL,dominance=NULL,sex_linked=NULL,
        source_id=NULL,metadata=metadata||props WHERE id=ms.id;
      UPDATE public.ob_genetic_rules SET status='PARTIAL',rule_type='PHENOTYPE_INHERITANCE_PENDING',
        inheritance_mode=NULL,dominance=NULL,sex_linked=NULL,lethal=NULL,male_rule=NULL,female_rule=NULL,
        offspring_rule=NULL,source_id=NULL,metadata=metadata||props WHERE id=gs.id;
    ELSE
      IF ms.status IS DISTINCT FROM 'PARTIAL' OR ms.inheritance_mode IS NOT NULL OR gs.inheritance_mode IS NOT NULL
        THEN RAISE EXCEPTION 'Unexpected non-Forpus record'; END IF;
      UPDATE public.ob_mutations SET metadata=metadata||props WHERE id=ms.id;
      UPDATE public.ob_genetic_rules SET metadata=metadata||props WHERE id=gs.id;
    END IF;
  END LOOP;
  IF proposals<>6 OR cardinality(reviewed)<>11 OR
     (SELECT count(*) FROM public.ob_app_genetic_catalog_v1 c JOIN public.ob_mutations m ON m.id=c.mutation_id
       JOIN public.ob_genetic_rules g ON g.mutation_id=m.id AND g.taxon_id=m.taxon_id
       WHERE c.mutation_id=ANY(reviewed) AND c.mutazione_selezionabile AND NOT c.previsione_autorizzata
       AND c.ereditarieta IS NULL AND c.stato_catalogo='PARTIAL' AND g.status='PARTIAL' AND g.inheritance_mode IS NULL
       AND m.metadata->'review_20261222_v108'=g.metadata->'review_20261222_v108'
       AND m.metadata->'scenario_comparison_v1'=g.metadata->'scenario_comparison_v1'
       AND m.metadata->'scenario_comparison_v1' @> '{"mode":"HYPOTHESES_ONLY","enabled":true,"catalog_prediction":false,"uses_catalog_inheritance":false}'::jsonb
       AND m.metadata#>>'{report_arithmetic_v1,enabled}'='true' AND m.metadata#>>'{family_check_v1,scope}'='OBSERVED_OFFSPRING_ONLY')<>11
     OR (SELECT count(*) FROM public.ob_mutations m JOIN public.ob_genetic_rules g ON g.mutation_id=m.id
       WHERE m.id=ANY(reviewed) AND m.metadata->'factor_scenario_v1'=g.metadata->'factor_scenario_v1'
       AND m.metadata#>>'{factor_scenario_v1,enabled}'='true')<>3
    THEN RAISE EXCEPTION 'Incomplete or inconsistent review'; END IF;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER(WHERE previsione_autorizzata),
    count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') INTO after_ids,count_after FROM public.ob_app_genetic_catalog_v1;
  IF before_ids IS DISTINCT FROM after_ids OR count_after<>count_before OR
     (SELECT array_agg(mutation_id ORDER BY mutation_id) FROM public.ob_global_genetic_safety_v1 WHERE previsione_autorizzata)
     IS DISTINCT FROM before_ids THEN RAISE EXCEPTION 'Changed catalog permissions'; END IF;
END $apply$;
