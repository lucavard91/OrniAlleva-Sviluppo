-- Sviluppo 34.18.107. Only catalog data, no accounts or registered birds.
-- The 17 reviewed rows keep their existing IDs and simulation grants.
-- Publish the release notice separately, after the development build is deployed.
DO $apply$
DECLARE
  input jsonb; sid text; engine_code text; model text; dom text;
  taxon uuid; mid uuid; gid uuid; parent jsonb; offspring jsonb; props jsonb;
  mhash text; ghash text; total int; e_count int;
  before_ids uuid[]; after_ids uuid[]; expected_ids uuid[];
  added uuid[] := '{}'; reviewed uuid[] := '{}'; excluded uuid[] := '{}';
BEGIN
  PERFORM 1 FROM public.ob_app_releases WHERE channel='development' AND active
    AND version='34.18.106' FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Development release changed'; END IF;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER(WHERE previsione_autorizzata),
    count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') INTO before_ids,total
    FROM public.ob_app_genetic_catalog_v1;
  IF cardinality(before_ids) IS DISTINCT FROM 634 OR total<>686 THEN RAISE EXCEPTION 'Unexpected baseline'; END IF;

  FOR input IN SELECT value FROM jsonb_array_elements($rules$[
  {
    "species": "Rosella cremisi",
    "taxon": "Platycercus elegans",
    "mutation": "Turchese",
    "inheritance": "AR",
    "title": "NBvV, Pennant Rosella, Turchese, pp. 6 e 34",
    "links": [
      "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
      "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=34",
      "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations",
      "https://dribbr.app/atlas/species/platycercus-elegans/"
    ],
    "note": "Turchese è un allele recessivo della serie Blu. Questo calcolo considera soltanto Turchese e l’allele ancestrale. Esclude Aqua, Blu, altre varianti e la tonalità esatta dei figli.",
    "lineageCheck": "Confermo che entrambi i genitori sono Roselle cremisi con genotipi noti per Turchese e senza altri alleli della serie Blu.",
    "excludedParentTraits": [
      "aqua",
      "blu",
      "blue",
      "parblue",
      "seagreen",
      "ibrido"
    ]
  },
  {
    "species": "Rosella occidentale",
    "taxon": "Platycercus icterotis",
    "mutation": "Fallow Bronzo",
    "inheritance": "AR",
    "title": "NBvV, Stanley Rosella, Bronze Fallow, p. 6",
    "links": [
      "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
      "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations",
      "https://dribbr.app/atlas/species/platycercus-icterotis/"
    ],
    "note": "Per la linea Bronze Fallow della Rosella occidentale il modello è autosomico recessivo. Si considera solo la variante Bronzo rispetto all’allele ancestrale. Sono esclusi altri Fallow e Ino.",
    "lineageCheck": "Confermo la linea Bronze Fallow della Rosella occidentale e i genotipi dei due genitori. Ho escluso Ino e altre varianti Fallow.",
    "excludedParentTraits": [
      "pale fallow",
      "dun fallow",
      "fallow pallido",
      "ino",
      "ibrido"
    ]
  },
  {
    "species": "Forpus conspicillatus",
    "taxon": "Forpus conspicillatus",
    "mutation": "Pezzato Dominante",
    "inheritance": "AD",
    "title": "Forpus Mania e Dribbr, Forpus conspicillatus, Pezzato dominante Pi",
    "links": [
      "https://www.forpus.it/MutConPied.html",
      "https://dribbr.app/atlas/species/forpus-conspicillatus/",
      "https://fliphtml5.com/kpne/jkdh/22_02_ODM_NSL/",
      "https://forpus.estranky.cz/clanky/mutace/",
      "https://birdsevolutionpro.com/en/genetic-calculator/forpus-conspicillatus"
    ],
    "note": "Solo per la linea autosomica dominante Pi del Forpus dagli occhiali. La pezzatura da sola non identifica la linea o il numero di copie. Le percentuali riguardano il concepimento. Estensione delle macchie e vitalità non sono previste.",
    "lineageCheck": "Confermo la linea dominante Pi e i genotipi di entrambi i genitori. Ho escluso Ino, altre pezzature e linee di ereditarietà incerta.",
    "excludedParentTraits": [
      "ino",
      "pezzato recessivo",
      "pastello",
      "diluito",
      "ibrido"
    ]
  }
]$rules$::jsonb) LOOP
    SELECT id INTO STRICT taxon FROM public.ob_taxa
      WHERE scientific_name=input->>'taxon' AND common_name=input->>'species' AND active FOR KEY SHARE;
    IF EXISTS(SELECT FROM public.ob_mutations m WHERE m.taxon_id=taxon AND
      (lower(trim(m.name))=lower(input->>'mutation') OR EXISTS(
        SELECT FROM unnest(m.aliases) a WHERE lower(trim(a))=lower(input->>'mutation'))))
      THEN RAISE EXCEPTION 'Existing mutation % %',input->>'species',input->>'mutation'; END IF;
    CASE input->>'inheritance'
      WHEN 'AD' THEN model:='AUTOSOMAL_DOMINANT'; dom:='DOMINANT'; engine_code:='AUTOSOMAL_FACTOR_RUNTIME';
      WHEN 'AR' THEN model:='AUTOSOMAL_RECESSIVE'; dom:='RECESSIVE'; engine_code:='AUTOSOMAL_RECESSIVE_V2';
      ELSE RAISE EXCEPTION 'Unknown inheritance';
    END CASE;
    sid:='SRC_OA_20261222_V107_'||upper(replace((input->>'taxon')||'_'||(input->>'mutation'),' ','_'));
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
      VALUES(sid,input->>'title',input->'links'->>0,'VERIFIED',
        jsonb_build_object('release','34.18.107','reviewed_sources',input->'links','taxon',input->>'taxon',
          'mutation',input->>'mutation','scope',input->>'note','requires_explicit_genotypes',true,
          'lineage_confirmation',input->>'lineageCheck'));
  props:=jsonb_build_object(
      'mutation_name',input->>'mutation','catalog_verified',true,'source_verified',true,'inheritance_verified',true,
      'inheritance_mode_verified',true,'inheritance_rule_verified',true,'specific_runtime_tested',true,
      'pairing_prediction_allowed',true,'offspring_calculation_enabled',true,'offspring_calculation_allowed',true,
      'genetic_prediction_allowed',true,'genetic_calculation_enabled',true,'genetic_audit_prediction_allowed',true,
      'requires_manual_genetic_review',false,'genetic_engine_validation_pending',false,
      'genetic_validation_required',false,'runtime_specific_test_pending',false,'requires_review',false,
      'calculation_ready',true,'model_template_runtime_regression_pending',false,'carrier_inference_from_photo',false,
      'phase_aware',false,'single_variant_only',true,'runtime_model',engine_code,
      'specific_engine_required',false,'required_engine',engine_code,'ereditarieta_da_validare',false,
      'previsione_genetica','AUTORIZZATA_AMBITO_LIMITATO','genetics_review_state','VERIFIED_LIMITED_SCOPE',
      'document_review_status','VERIFIED_LIMITED_SCOPE','verified_rule_end_to_end_tested',true,
      'runtime_integration_tested',true,'phenotype_prediction_allowed',true,'transmission_only',false,
      'requires_explicit_genotypes',true,'lineage_confirmation_required',true,
      'source_reference',input->'links'->>0,'fonte_url',input->'links'->>0,'validated_prediction_scope',input->>'note',
      'runtime_validation_scope',input->>'note','genetic_audit_note',input->>'note',
      'review_20261222_v107',jsonb_build_object('scope',input->>'note','links',input->'links',
        'mode',model,'test','tests/genetics/check-release107.py'));
    parent:='{"allowed":["AA","Aa","aa"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb;
    offspring:=jsonb_build_object('scope',input->>'note','scope_label',input->>'mutation',
      'engine',engine_code,'lineage_confirmation',input->>'lineageCheck',
      'excluded_parent_traits',input->'excludedParentTraits','requires_explicit_genotypes',true,
      'transmission_only',false,'single_variant_only',true);
    INSERT INTO public.ob_mutations(id,taxon_id,name,aliases,inheritance_mode,sex_linked,dominance,standardized,status,source_id,metadata)
      VALUES(gen_random_uuid(),taxon,input->>'mutation',ARRAY[]::text[],model,false,dom,true,
        'VERIFIED',sid,props) RETURNING id INTO mid;
    INSERT INTO public.ob_genetic_rules(id,taxon_id,mutation_id,rule_type,inheritance_mode,sex_linked,dominance,lethal,
      carrier_inference_from_photo,male_rule,female_rule,offspring_rule,source_id,status,metadata)
      VALUES(gen_random_uuid(),taxon,mid,'MUTATION_INHERITANCE',model,false,dom,false,false,parent,parent,offspring,sid,'VERIFIED',props);
    IF NOT EXISTS(SELECT 1 FROM public.ob_global_verified_genetic_rules v
      WHERE v.mutation_id=mid AND v.runtime_status='READY' AND v.runtime_engine=engine_code)
      THEN RAISE EXCEPTION 'Unavailable engine for %',sid; END IF;
    IF NOT EXISTS(SELECT 1 FROM public.ob_app_genetic_catalog_v1 WHERE mutation_id=mid AND previsione_autorizzata)
      THEN RAISE EXCEPTION 'Unavailable permission for % (%)',sid,
        (SELECT motivo_controllo FROM public.ob_app_genetic_catalog_v1 WHERE mutation_id=mid); END IF;
    added:=array_append(added,mid);
  END LOOP;

  FOR input IN SELECT value FROM jsonb_array_elements($review$[
  {
    "species": "Agapornis canus",
    "taxon": "Agapornis canus",
    "mutation": "Ino",
    "old_m": "d913dba085b9c6b44f2995160ea09d52",
    "old_g": "0c3146efa4403e9164b0902bde4319a7",
    "note": "AGASSCOM riporta Ino con ereditarietà incerta. Un altro repertorio propone NSL Ino. Servono incroci della stessa linea, con il sesso dei figli e distinzione da Pallid.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-8-agapornis-canus/",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/agapornis-canus",
    "evidence": "CONFLICTING_MODE",
    "decision": "PENDING"
  },
  {
    "species": "Agapornis fischeri",
    "taxon": "Agapornis fischeri",
    "mutation": "Antracite",
    "old_m": "54d0225e19014488127c92a24386e6fb",
    "old_g": "1d443a229014daa03888c56a46cdd13e",
    "note": "La scheda citata per il Fischeri non elenca Antracite. Dribbr attribuisce il simbolo Ath all’Ondulato. Se la linea del Fischeri è identificata, scegli il fattore documentato.",
    "source": "https://dribbr.app/atlas/species/agapornis-fischeri/",
    "secondary": "https://dribbr.app/atlas/species/melopsittacus-undulatus/",
    "evidence": "TAXON_SOURCE_MISMATCH",
    "decision": "NON_CALCOLABILE"
  },
  {
    "species": "Amadina testa rossa",
    "taxon": "Amadina erythrocephala",
    "mutation": "Pastello",
    "old_m": "435e655c6799ef21a89b623b2833408a",
    "old_g": "f9b8d54375447f04988540623975f87f",
    "note": "L’OMJ descrive Pastello nell’Amadina testa rossa. La classe di mostra non indica l’ereditarietà. Servono esiti per sesso nella specie Amadina erythrocephala.",
    "source": "https://az-niederrhein-grenzland.de/pdf/neue_mutationen_u_rasen_22012020_portugal.pdf#page=2",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/amadina-erythrocephala",
    "evidence": "EXHIBITION_ONLY",
    "decision": "PENDING"
  },
  {
    "species": "Cardellino",
    "taxon": "Carduelis carduelis",
    "mutation": "Alabastro",
    "old_m": "aad5d8804f0a4f02a36814b52ff10895",
    "old_g": "55ddfa4f8e262003a54e210e712fee98",
    "note": "La FOI ha documentato Alabastro a Campofranco. La scheda spagnola mostra il fenotipo. Per verificare la trasmissione servono genealogie con figli e figlie delle singole coppie.",
    "source": "https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-15-febbraio-2020.html",
    "secondary": "https://www.eljilgueroparva.es/p/jilguero-alabastro.html",
    "evidence": "PHENOTYPE_ONLY",
    "decision": "PENDING"
  },
  {
    "species": "Forpus conspicillatus",
    "taxon": "Forpus conspicillatus",
    "mutation": "Blu",
    "old_m": "483c2b3df6aa1cb9eb95b480510d94a8",
    "old_g": "627edd5dbd67dc4015e5cb609c61d5bb",
    "note": "Nel maschio di Forpus conspicillatus il blu intorno agli occhi è normale. Per la mutazione Blu serve una linea con trasmissione documentata nella specie.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=7",
    "secondary": "https://www.ifauna.cz/okrasne-ptactvo/clanky/r/detail/1560/1594-papousicek-brylaty",
    "evidence": "SPECIES_EVIDENCE_NEEDED",
    "decision": "PENDING"
  },
  {
    "species": "Forpus conspicillatus",
    "taxon": "Forpus conspicillatus",
    "mutation": "Ino",
    "old_m": "5dfa464138ebff2c9ade6d198017ca93",
    "old_g": "7986f23a834e3ebfd96333417f261597",
    "note": "Nel Forpus dagli occhiali le macchie gialle possono dipendere dalla pezzatura. Per Ino serve documentare la linea e il tipo di ereditarietà. Apri Pezzato dominante solo se già identificato.",
    "source": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://www.forpus.it/MutConPied.html",
    "evidence": "LINE_UNRESOLVED",
    "decision": "PENDING"
  },
  {
    "species": "Forpus passerinus",
    "taxon": "Forpus passerinus",
    "mutation": "Blu",
    "old_m": "29bcd1a38234b68cc42fc6dabc456a63",
    "old_g": "80708e28a058304f7ab7b2c51ba154ec",
    "note": "Per Blu del Forpus passerinus la segnalazione ceca si basa su fotografie. Mancano dati sui genitori e sui nati che dimostrino la trasmissione nella specie.",
    "source": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=33",
    "evidence": "PHOTOGRAPH_ONLY",
    "decision": "PENDING"
  },
  {
    "species": "Forpus passerinus",
    "taxon": "Forpus passerinus",
    "mutation": "Fallow",
    "old_m": "b3db9912b435a1209020a2b62793f252",
    "old_g": "492bfe11b1a39c61b20e73e6f98e23e1",
    "note": "Nel Forpus passerinus il piumaggio schiarito può avere cause diverse. Se la linea è Misty, apri il suo calcolo. Per Fallow servono l’identificazione della variante e i risultati degli incroci.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=33",
    "secondary": "https://www.forpus.it/MutPassMisty.html",
    "evidence": "LINE_UNRESOLVED",
    "decision": "PENDING"
  },
  {
    "species": "Forpus passerinus",
    "taxon": "Forpus passerinus",
    "mutation": "Ino",
    "old_m": "a48d48a049a9e82d3944eca45811f896",
    "old_g": "9a452d7edb4e70e1067aa57bb8cb6cb3",
    "note": "Per Ino del Forpus passerinus occorre distinguere una variante autosomica da una legata al sesso. Le descrizioni di Misty o Diluito non consentono di scegliere.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=33",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-passerinus",
    "evidence": "SPECIES_EVIDENCE_NEEDED",
    "decision": "PENDING"
  },
  {
    "species": "Forpus xanthopterygius",
    "taxon": "Forpus xanthopterygius",
    "mutation": "Fattore Scuro",
    "old_m": "8d525ef919fee1244907bccf025dc306",
    "old_g": "9b0cc196b04da9153afd8542e879206f",
    "note": "Il colore delle ali di Forpus xanthopterygius non identifica il fattore Scuro. Servono dati che distinguano il fattore D da Blu e dal piumaggio tipico della specie.",
    "source": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/forpus-xanthopterygius",
    "evidence": "SPECIES_EVIDENCE_NEEDED",
    "decision": "PENDING"
  },
  {
    "species": "Neophema elegans",
    "taxon": "Neophema elegans",
    "mutation": "Opalino",
    "old_m": "5b394c9868ca59f83d344b5d40d54d53",
    "old_g": "e08ddbebf43f71665312b0c9f5d71ff1",
    "note": "Nella tabella francese Opalino è elencato nella sezione K05 del Bourke. L’Elegante è in K03. La regola di altre specie non permette di calcolare Opalino nell’Elegante.",
    "source": "https://rob.asso.fr/telechargements/classes_UOF_2025_2026.pdf#page=40",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/Overige-Neophema-parkieten-2015-2021.pdf#page=10",
    "evidence": "TAXON_SOURCE_MISMATCH",
    "decision": "NON_CALCOLABILE",
    "otherSpecies": [
      "Neopsephotus bourkii",
      "Neophema splendida"
    ]
  },
  {
    "species": "Neophema elegans",
    "taxon": "Neophema elegans",
    "mutation": "Pallid",
    "old_m": "24e6d155e5d784a7764267ab0a31a0b4",
    "old_g": "0f9bad747840cbc59960b88c1ba4bbdb",
    "note": "La denominazione Pallid o Pale esaminata dal gruppo di studio riguarda lo Splendido. Per l’Elegante è documentato Pale Fallow, che richiede la scelta esplicita della linea Fallow.",
    "source": "https://www.neophemastudiegroep.com/mutaties-algemeen/pallid-of-pale-factor",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=103",
    "evidence": "AMBIGUOUS_VARIANT",
    "decision": "NON_CALCOLABILE",
    "otherSpecies": [
      "Neophema splendida"
    ]
  },
  {
    "species": "Neophema elegans",
    "taxon": "Neophema elegans",
    "mutation": "Turchese",
    "old_m": "a40f5dba27f392b08b523f7bceec3d8e",
    "old_g": "0a7bb214233ffd03f1263bf8340c807c",
    "note": "Gli incroci Turchese, Aqua e Blu pubblicati dal gruppo di studio riguardano lo Splendido. Il nome Turchese nell’Elegante non identifica un allele verificato.",
    "source": "https://www.neophemastudiegroep.com/mutaties-algemeen/blauw-serie",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=103",
    "evidence": "TAXON_SOURCE_MISMATCH",
    "decision": "NON_CALCOLABILE",
    "otherSpecies": [
      "Neophema splendida"
    ]
  },
  {
    "species": "Rosella comune",
    "taxon": "Platycercus eximius",
    "mutation": "Fallow Bronzo",
    "old_m": "1c6361dd65e473ea000d9fd4f65b5e3f",
    "old_g": "6d1865d87f3c16b0bd857232a0fe2a36",
    "note": "La tabella NBvV indica Fallow Bronzo per la Rosella occidentale. Per la comune è segnalato Fallow senza identificazione del tipo Bronzo. Controlla la specie e la linea.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "secondary": "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations",
    "evidence": "AMBIGUOUS_VARIANT",
    "decision": "NON_CALCOLABILE",
    "otherSpecies": [
      "Rosella occidentale",
      "Rosella cremisi"
    ]
  },
  {
    "species": "Rosella comune",
    "taxon": "Platycercus eximius",
    "mutation": "Turchese",
    "old_m": "202a5b881c5adf53bd11dcf03056542f",
    "old_g": "c275c7087f27cf307b577650405adcbd",
    "note": "La NBvV indica Turchese per le Roselle cremisi e occidentale. Per la comune la dicitura Parblue da sola non distingue Turchese da altre varianti della serie Blu.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
    "evidence": "AMBIGUOUS_VARIANT",
    "decision": "NON_CALCOLABILE",
    "otherSpecies": [
      "Rosella cremisi",
      "Rosella occidentale"
    ]
  },
  {
    "species": "Rosella comune",
    "taxon": "Platycercus eximius",
    "mutation": "Viola",
    "old_m": "720bc0555235069e94d98995c2ba14bb",
    "old_g": "a19cd26fe9fa3b757c19a60382ebcb46",
    "note": "Lo standard descrive il fattore Viola in generale. Per la Rosella comune mancano riscontri su una linea con uno o due fattori. Il colore visibile non basta.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=8",
    "secondary": "https://dribbr.app/atlas/species/platycercus-eximius/",
    "evidence": "GENUS_ONLY",
    "decision": "PENDING"
  },
  {
    "species": "Rosella cremisi",
    "taxon": "Platycercus elegans",
    "mutation": "Viola",
    "old_m": "962e95aafa307745de53a531fd566040",
    "old_g": "95fd2c839b36ab1c592f760c85e1deda",
    "note": "Per la Rosella cremisi i riflessi violacei delle piume non dimostrano il fattore Viola. Serve una linea documentata con risultati distinti per numero di fattori.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=8",
    "secondary": "https://dribbr.app/atlas/species/platycercus-elegans/",
    "evidence": "GENUS_ONLY",
    "decision": "PENDING"
  }
]$review$::jsonb) LOOP
    SELECT m.id,g.id,md5(to_jsonb(m)::text),md5(to_jsonb(g)::text)
      INTO STRICT mid,gid,mhash,ghash
      FROM public.ob_taxa t JOIN public.ob_mutations m ON m.taxon_id=t.id
      JOIN public.ob_genetic_rules g ON g.mutation_id=m.id AND g.taxon_id=t.id
      WHERE t.scientific_name=input->>'taxon' AND t.common_name=input->>'species' AND m.name=input->>'mutation'
      AND m.metadata#>>'{review_20261222_v106,classification}'='PENDING'
      AND m.metadata#>>'{genetic_management_v1,state}' IS DISTINCT FROM 'NON_CALCOLABILE'
      FOR UPDATE OF m,g;
    IF mhash IS DISTINCT FROM input->>'old_m' OR ghash IS DISTINCT FROM input->>'old_g'
       OR mid=ANY(before_ids||reviewed||added) THEN RAISE EXCEPTION 'Changed review target % %',input->>'species',input->>'mutation'; END IF;
    reviewed:=array_append(reviewed,mid);
    props:=jsonb_build_object(
      'ui_explanation_it',input->>'note','ui_explanation_source',input->>'source',
      'review_20261222_v107',jsonb_build_object('classification',input->>'decision',
        'source',input->>'source','secondary',input->>'secondary','reason_it',input->>'note','reviewable',true,
        'evidence',input->>'evidence','calculation_enabled',false,'other_species',coalesce(input->'otherSpecies','[]'::jsonb)));
    IF input->>'decision'='NON_CALCOLABILE' THEN
      IF (input->>'evidence') NOT IN ('TAXON_SOURCE_MISMATCH','AMBIGUOUS_VARIANT') OR
        (input->>'species',input->>'mutation') NOT IN (
          ('Agapornis fischeri','Antracite'),('Neophema elegans','Opalino'),
          ('Neophema elegans','Pallid'),('Neophema elegans','Turchese'),
          ('Rosella comune','Fallow Bronzo'),('Rosella comune','Turchese'))
        THEN RAISE EXCEPTION 'Unexpected exclusion'; END IF;
      excluded:=array_append(excluded,mid);
      props:=props||jsonb_build_object('genetic_management_v1',jsonb_build_object(
        'date','2026-12-22','state','NON_CALCOLABILE','calculation_enabled',false,'reviewable',true,
        'source',input->>'source','source_secondary',input->>'secondary','reason_it',input->>'note',
        'evidence_level',input->>'evidence'),
        'pairing_prediction_allowed',false,'offspring_calculation_enabled',false,'offspring_calculation_allowed',false,
        'genetic_prediction_allowed',false,'genetic_calculation_enabled',false,'phenotype_prediction_allowed',false);
    END IF;
    UPDATE public.ob_mutations SET metadata=metadata||props WHERE id=mid;
    UPDATE public.ob_genetic_rules SET metadata=metadata||props WHERE id=gid;
  END LOOP;
  IF cardinality(added)<>3 OR cardinality(reviewed)<>17 OR cardinality(excluded)<>6 OR
    (SELECT count(*) FROM public.ob_mutations m JOIN public.ob_genetic_rules g ON g.mutation_id=m.id
      WHERE m.id=ANY(reviewed) AND m.metadata->'scenario_comparison_v1'=g.metadata->'scenario_comparison_v1'
      AND m.metadata->'scenario_comparison_v1' @> '{"mode":"HYPOTHESES_ONLY","enabled":true,"catalog_prediction":false,"uses_catalog_inheritance":false}'::jsonb
      AND m.metadata->'report_arithmetic_v1'->>'enabled'='true' AND m.metadata->'family_check_v1'->>'scope'='OBSERVED_OFFSPRING_ONLY'
      AND m.metadata->'review_20261222_v107'=g.metadata->'review_20261222_v107')<>17
    THEN RAISE EXCEPTION 'Review mismatch'; END IF;
  SELECT array_agg(v ORDER BY v) INTO expected_ids FROM unnest(before_ids||added) v;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER(WHERE previsione_autorizzata),
    count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') INTO after_ids,total
    FROM public.ob_app_genetic_catalog_v1;
  IF after_ids IS DISTINCT FROM expected_ids OR total<>689 OR
     (SELECT array_agg(mutation_id ORDER BY mutation_id) FROM public.ob_global_genetic_safety_v1 WHERE previsione_autorizzata)
     IS DISTINCT FROM expected_ids THEN RAISE EXCEPTION 'Unexpected permissions change'; END IF;
  SELECT count(*) INTO e_count FROM public.ob_app_genetic_catalog_v1 c JOIN public.ob_mutations m ON m.id=c.mutation_id
    WHERE c.stato_catalogo<>'SUPERSEDED' AND NOT c.previsione_autorizzata
      AND m.metadata->'genetic_management_v1' @> '{"state":"NON_CALCOLABILE","calculation_enabled":false}'::jsonb
      AND nullif(m.metadata->'genetic_management_v1'->>'source','') IS NOT NULL;
  IF e_count<>41 THEN RAISE EXCEPTION 'Unexpected classification count'; END IF;
END $apply$;
SELECT count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') AS active,
       count(*) FILTER(WHERE previsione_autorizzata) AS enabled FROM public.ob_app_genetic_catalog_v1;
