-- Sviluppo 34.18.106. All changes are atomic. No changes to app accounts or husbandry data.
-- One independent entry for Misty. The 19 reviewed names do not gain catalog prediction permission.
DO $apply$
DECLARE
  input jsonb := $misty${
  "title": "NBvV, Forpus passerinus, Misty, dominanza incompleta autosomica (p. 33)",
  "links": [
    "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=33",
    "https://www.danskagapornisklub.dk/agapornis-forpus/spurvepapeg-jer/gr-nrygget",
    "https://fliphtml5.com/kpne/jkdh/22_02_ODM_NSL/",
    "https://www.forpus.it/MutazioniAltreSpecie.html"
  ],
  "scope": "Misty ha dominanza incompleta. Si calcolano assenza, singolo e doppio fattore per entrambi i sessi. Usa la regola solo per Misty identificato nella linea e per genitori con numero di fattori noto. Il colore esatto e gli altri fattori restano esclusi.",
  "label": "Misty",
  "confirmation": "Confermo Misty nella linea di Forpus passerinus e il numero di fattori in entrambi i genitori. Ho escluso il fattore Scuro e altre varianti.",
  "excluded": [
    "fallow",
    "fattore scuro",
    "dark",
    "khaki",
    "ino",
    "grigio",
    "grey",
    "ibrido"
  ]
}$misty$::jsonb;
  sid text := 'SRC_OA_20261222_FORPUS_PASSERINUS_MISTY';
  taxon uuid; new_mid uuid; before_ids uuid[]; expected_ids uuid[]; after_ids uuid[];
  item jsonb; props jsonb; parent jsonb; offspring jsonb; mid uuid; gid uuid;
  mhash text; ghash text; reviewed uuid[] := '{}'; excluded uuid[] := '{}'; total int;
BEGIN
  IF NOT EXISTS(SELECT 1 FROM public.ob_app_releases WHERE channel='development' AND active AND version='34.18.105')
    THEN RAISE EXCEPTION 'Development release changed'; END IF;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER(WHERE previsione_autorizzata),
    count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') INTO before_ids,total
    FROM public.ob_app_genetic_catalog_v1;
  IF cardinality(before_ids) IS DISTINCT FROM 633 OR total<>685 THEN RAISE EXCEPTION 'Unexpected baseline'; END IF;
  SELECT id INTO STRICT taxon FROM public.ob_taxa
    WHERE scientific_name='Forpus passerinus' AND common_name='Forpus passerinus' FOR KEY SHARE;
  IF EXISTS(SELECT FROM public.ob_mutations m WHERE m.taxon_id=taxon AND
    (lower(trim(m.name))='misty' OR EXISTS(SELECT FROM unnest(m.aliases) a WHERE lower(trim(a))='misty')))
    THEN RAISE EXCEPTION 'Misty already present'; END IF;
  INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(sid,input->>'title',input->'links'->>0,'VERIFIED',
    jsonb_build_object('release','34.18.106','supporting_sources',input->'links','taxon','Forpus passerinus',
      'mutation','Misty','scope',input->>'scope','requires_explicit_genotypes',true));
  props:=jsonb_build_object(
    'mutation_name','Misty','catalog_verified',true,'source_verified',true,'inheritance_verified',true,
    'inheritance_mode_verified',true,'inheritance_rule_verified',true,'specific_runtime_tested',true,
    'pairing_prediction_allowed',true,'offspring_calculation_enabled',true,'offspring_calculation_allowed',true,
    'genetic_prediction_allowed',true,'genetic_calculation_enabled',true,'genetic_audit_prediction_allowed',true,
    'requires_manual_genetic_review',false,'genetic_engine_validation_pending',false,
    'genetic_validation_required',false,'runtime_specific_test_pending',false,'requires_review',false,
    'calculation_ready',true,'model_template_runtime_regression_pending',false,'carrier_inference_from_photo',false,
    'phase_aware',false,'multiple_alleles',false,'runtime_model','AUTOSOMAL_FACTOR_RUNTIME',
    'specific_engine_required',false,'required_engine','AUTOSOMAL_FACTOR_RUNTIME','ereditarieta_da_validare',false,
    'previsione_genetica','AUTORIZZATA_AMBITO_LIMITATO','genetics_review_state','VERIFIED_LIMITED_SCOPE',
    'document_review_status','VERIFIED_LIMITED_SCOPE','verified_rule_end_to_end_tested',true,
    'runtime_integration_tested',true,'phenotype_prediction_allowed',true,'transmission_only',false,
    'requires_explicit_genotypes',true,'lineage_confirmation_required',true,
    'source_reference',input->'links'->>0,'fonte_url',input->'links'->>0,'validated_prediction_scope',input->>'scope',
    'runtime_validation_scope',input->>'scope','genetic_audit_note',input->>'scope',
    'review_20261222_v106',jsonb_build_object('scope',input->>'scope','links',input->'links',
      'mode','AUTOSOMAL_INCOMPLETE_DOMINANT','test','tests/genetics/check-release106.py'));
  parent:='{"allowed":["AA","Aa","aa"],"genotype_required":true,"photo_carrier_inference":false}'::jsonb;
  offspring:=jsonb_build_object('scope',input->>'scope','scope_label',input->>'label',
    'engine','AUTOSOMAL_FACTOR_RUNTIME','lineage_confirmation',input->>'confirmation','excluded_parent_traits',input->'excluded','requires_explicit_genotypes',true,
    'transmission_only',false,'factor_count',jsonb_build_object('AA',2,'Aa',1,'aa',0));
  INSERT INTO public.ob_mutations(id,taxon_id,name,aliases,inheritance_mode,sex_linked,dominance,standardized,status,source_id,metadata)
    VALUES(gen_random_uuid(),taxon,'Misty',ARRAY[]::text[],'AUTOSOMAL_INCOMPLETE_DOMINANT',false,'INCOMPLETE_DOMINANT',true,
      'VERIFIED',sid,props) RETURNING id INTO new_mid;
  INSERT INTO public.ob_genetic_rules(id,taxon_id,mutation_id,rule_type,inheritance_mode,sex_linked,dominance,lethal,
    carrier_inference_from_photo,male_rule,female_rule,offspring_rule,source_id,status,metadata)
    VALUES(gen_random_uuid(),taxon,new_mid,'MUTATION_INHERITANCE','AUTOSOMAL_INCOMPLETE_DOMINANT',false,
      'INCOMPLETE_DOMINANT',false,false,parent,parent,offspring,sid,'VERIFIED',props);
  IF NOT EXISTS(SELECT 1 FROM public.ob_global_verified_genetic_rules
    WHERE mutation_id=new_mid AND runtime_status='READY' AND runtime_engine='AUTOSOMAL_FACTOR_RUNTIME')
    THEN RAISE EXCEPTION 'Misty engine not available'; END IF;
  IF NOT EXISTS(SELECT 1 FROM public.ob_app_genetic_catalog_v1 WHERE mutation_id=new_mid AND previsione_autorizzata)
    THEN RAISE EXCEPTION 'Misty not authorized (%)',(SELECT motivo_controllo FROM public.ob_app_genetic_catalog_v1 WHERE mutation_id=new_mid); END IF;

  FOR item IN SELECT value FROM jsonb_array_elements($review$[
  {
    "species": "Forpus conspicillatus",
    "common": "Forpus conspicillatus",
    "mutation": "Blu",
    "old_m": "b5283326a1744cf5347532dfc5f3c049",
    "old_g": "e462ae5b98245343103cc1a46b697c0d",
    "reason": "Le fonti per il Forpus dagli occhiali descrivono il Pezzato e uccelli schiariti. Per Blu manca una linea identificata con incroci verificabili.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "kind": null
  },
  {
    "species": "Forpus conspicillatus",
    "common": "Forpus conspicillatus",
    "mutation": "Ino",
    "old_m": "860becfcbee81c7673d101d717f2f336",
    "old_g": "5f39b6b14a57121ddf8b9fc82167ce23",
    "reason": "Nel Forpus dagli occhiali il giallo può essere associato a Pezzato o Pastello. Non è documentata una trasmissione specifica di Ino per questa specie.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": "https://fliphtml5.com/kpne/jkdh/22_02_ODM_NSL/",
    "kind": null
  },
  {
    "species": "Forpus passerinus",
    "common": "Forpus passerinus",
    "mutation": "Blu",
    "old_m": "252b1ec2746a35b0dc168e92532a9d36",
    "old_g": "e6d2fdc6b9f49b62dfdb25cefdbd22af",
    "reason": "Il resoconto sul Blu di Forpus passerinus cita fotografie ricevute da un allevatore. Mancano esiti verificabili tra soggetti della stessa specie.",
    "ref": "https://forpus.estranky.cz/clanky/mutace/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=33",
    "kind": null
  },
  {
    "species": "Forpus passerinus",
    "common": "Forpus passerinus",
    "mutation": "Fallow",
    "old_m": "f66c1c5a15348f50dd1b0cd18fa0b136",
    "old_g": "d8bd9a5c9f3175712d1454bc364c7d35",
    "reason": "Il piumaggio schiarito del Forpus passerinus non identifica Fallow. Se i documenti indicano Misty usa il relativo calcolo. Fallow richiede una verifica distinta.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=33",
    "secondary": "https://www.danskagapornisklub.dk/agapornis-forpus/spurvepapeg-jer/gr-nrygget",
    "kind": null
  },
  {
    "species": "Forpus passerinus",
    "common": "Forpus passerinus",
    "mutation": "Ino",
    "old_m": "394a9dd92935b8e8162c62203250a264",
    "old_g": "347a51c740cf0a6528c99dbd01d951c2",
    "reason": "Nel Forpus passerinus un soggetto chiaro non identifica Ino. La descrizione di Misty è riferita a un altro fattore. Occorrono dati sul tipo di Ino e sulla sua trasmissione.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf#page=33",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "kind": null
  },
  {
    "species": "Forpus xanthopterygius",
    "common": "Forpus xanthopterygius",
    "mutation": "Fattore Scuro",
    "old_m": "2fa28adf12c142bcd5954b3ff7d2a778",
    "old_g": "07b0764fa1b57a65590dcceec64cf1d8",
    "reason": "Nel Forpus xanthopterygius il blu delle ali può essere naturale. I riscontri su Blu o su soggetti scuri di altri Forpus non dimostrano il fattore D in questa specie.",
    "ref": "https://az-agz-farben-genetik.jimdofree.com/blauflsp-blau/",
    "secondary": "https://forpus.estranky.cz/clanky/mutace/",
    "kind": null
  },
  {
    "species": "Neophema elegans",
    "common": "Neophema elegans",
    "mutation": "Opalino",
    "old_m": "0358541caa21bd5376f09fdb0f36e22d",
    "old_g": "1fa2c0d205e9501282938172725ae92e",
    "reason": "La tabella NBvV descrive Opalino nel Bourke, nello Splendido e nel Turchese. Per Neophema elegans mancano gli esiti di accoppiamenti della stessa linea.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/Overige-Neophema-parkieten-2015-2021.pdf#page=10",
    "secondary": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "kind": null
  },
  {
    "species": "Agapornis canus",
    "common": "Agapornis canus",
    "mutation": "Ino",
    "old_m": "cebe125caebee1326a5d981aafa3e894",
    "old_g": "540086fa1f7c2851ceb8672d6a957aa4",
    "reason": "AGASSCOM lascia aperta l’ereditarietà di Ino. Il possibile Pallid osservato in Agapornis canus non dimostra Ino. Nella descrizione della linea restano aperte due modalità di trasmissione.",
    "ref": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-8-agapornis-canus/",
    "secondary": "https://az-agz-farben-genetik.jimdofree.com/canus-pallid/",
    "kind": null
  },
  {
    "species": "Agapornis fischeri",
    "common": "Agapornis fischeri",
    "mutation": "Antracite",
    "old_m": "1e970108454fb355e1edbff97dccc3bf",
    "old_g": "a83dfac583f392c56e69a5223b44e539",
    "reason": "Per il Fischeri la fonte distingue Grigio, Slaty e Scuro. Antracite richiede l’identificazione della linea. Usa gli altri calcoli solo se la documentazione conferma il fattore corrispondente.",
    "ref": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-3-agapornis-fischeri/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/Agapornis-fischeri-2019-2026.pdf",
    "kind": null
  },
  {
    "species": "Amadina erythrocephala",
    "common": "Amadina testa rossa",
    "mutation": "Pastello",
    "old_m": "9a5891341ef57c2c23e7c9fa01bb6568",
    "old_g": "c3b4bce0c76d6193c0594d652bbb6ba3",
    "reason": "L’OMJ riconosce Pastello tra i fenotipi dell’Amadina testa rossa. La classe di mostra non stabilisce come si trasmetta. Servono esiti per sesso e per coppia.",
    "ref": "https://archiv.vogelbund.de/prr_fpmce-dkbtk-info2020-02.pdf#page=2",
    "secondary": "https://birdsevolutionpro.com/en/genetic-calculator/amadina-erythrocephala",
    "kind": null
  },
  {
    "species": "Carduelis carduelis",
    "common": "Cardellino",
    "mutation": "Alabastro",
    "old_m": "7eb6942330c0664b8bc801f0ce2b48d7",
    "old_g": "1edd2b2089d1bfcf446333cadf9cedba",
    "reason": "Il verbale FOI del 15 febbraio 2020 documenta la comparsa di Alabastro nel Cardellino. Non specifica il modello ereditario. Sono utili gli esiti di coppie con il carattere nel padre e poi nella madre.",
    "ref": "https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-15-febbraio-2020.html",
    "secondary": "https://www.foi.it/download.html?e=pdf&n=IO_2017_10_Art_4#page=5",
    "kind": null
  },
  {
    "species": "Neophema elegans",
    "common": "Neophema elegans",
    "mutation": "Pallid",
    "old_m": "7f2cde1a24b9866416e0fa0dd50dde10",
    "old_g": "f1bb6f68e8042210621da78bc28934a0",
    "reason": "Nel Neophema elegans il Pale Fallow è descritto separatamente. La denominazione Pallid indica un altro carattere. Per questa specie occorre documentare la linea Pallid.",
    "ref": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/Overige-Neophema-parkieten-2015-2021.pdf#page=10",
    "kind": null
  },
  {
    "species": "Neophema pulchella",
    "common": "Neophema pulchella",
    "mutation": "Petto Arancio",
    "old_m": "c31853127af946e0ccc34ee332f0ed04",
    "old_g": "11f50aabd9edf0aedb2de283666656a5",
    "reason": "Le fonti NBvV e KBOF attribuiscono Petto Arancio allo Splendido. In Neophema pulchella descrivono invece la selezione del rosso. Con il solo nome Petto Arancio in questa specie il calcolo resta escluso.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/Overige-Neophema-parkieten-2015-2021.pdf#page=10",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=12",
    "kind": "TAXON_SOURCE_MISMATCH"
  },
  {
    "species": "Neopsephotus bourkii",
    "common": "Neopsephotus bourkii",
    "mutation": "Dun Fallow",
    "old_m": "1df4b7b98a2b95324aef75371a831f37",
    "old_g": "c5a412570b978b3fec81463fdf7f1e9b",
    "reason": "Per il Bourke l’etichetta storica Dun Fallow è controversa. Lo standard distingue Pale e Bronze Fallow. Il nome Dun non identifica quale regola applicare. Verifica la linea prima di scegliere.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/Bourkeparkiet-2015-2025.pdf#page=9",
    "secondary": "https://www.bourkes-parakeet.nl/pg/classification-m.html",
    "kind": "AMBIGUOUS_HISTORICAL_LINE"
  },
  {
    "species": "Platycercus elegans",
    "common": "Rosella cremisi",
    "mutation": "Viola",
    "old_m": "61c25879d0e79084e128d2ef23a7b055",
    "old_g": "8bd86373ea11a667349808b9da8a23ac",
    "reason": "La Rosella cremisi può avere piumaggio con riflessi violacei. La descrizione generale del fattore Viola nelle Roselle non dimostra una variante ereditaria nella Rosella cremisi.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_Rosellas_-_versie_KBOF_2013.pdf#page=9",
    "kind": null
  },
  {
    "species": "Platycercus eximius",
    "common": "Rosella comune",
    "mutation": "Fallow Bronzo",
    "old_m": "ca5b59372010e98a98d4ad5323ef2259",
    "old_g": "03a18343c9b3de771629359b476ea765",
    "reason": "Nella Rosella comune esistono segnalazioni di Fallow. Mancano dati per attribuire il tipo Bronzo. Il calcolo della Rosella cremisi non è trasferibile alla comune.",
    "ref": "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "kind": null
  },
  {
    "species": "Platycercus eximius",
    "common": "Rosella comune",
    "mutation": "Turchese",
    "old_m": "91c221dfbc576d46e588808f65fdb775",
    "old_g": "4a801daf2d4128b9c77cab29344df6de",
    "reason": "Per la Rosella comune la fonte francese cita Parblue. Turchese è distinto da Aqua e non può essere dedotto da una descrizione generica della linea.",
    "ref": "https://fliphtml5.com/kpne/xbik/22_05_ODM_NSL/27/",
    "secondary": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "kind": null
  },
  {
    "species": "Platycercus eximius",
    "common": "Rosella comune",
    "mutation": "Viola",
    "old_m": "dfde57924b62d6e3a9294e857866a1ce",
    "old_g": "158c7221686ef4a8c2857446497b59f5",
    "reason": "Il violetto del piumaggio nella Rosella comune non dimostra la presenza del fattore Viola. La tabella di genere non documenta la sua trasmissione in questa specie.",
    "ref": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=6",
    "secondary": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_Rosellas_-_versie_KBOF_2013.pdf#page=9",
    "kind": null
  },
  {
    "species": "Neophema elegans",
    "common": "Neophema elegans",
    "mutation": "Turchese",
    "old_m": "40f404d1e3cfe14c6846a7dd8eb2aed7",
    "old_g": "f51af9dbace6b1df20859821659bb315",
    "reason": "La serie allelica Aqua, Turchese e Blu descritta per lo Splendido non conferma Turchese in Neophema elegans. Serve identificare l’allele nella linea dell’Elegante.",
    "ref": "https://www.neophemastudiegroep.com/mutaties-algemeen/blauw-serie",
    "secondary": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "kind": null
  }
]$review$::jsonb) LOOP
    SELECT m.id,g.id,md5(to_jsonb(m)::text),md5(to_jsonb(g)::text)
      INTO STRICT mid,gid,mhash,ghash
      FROM public.ob_taxa t JOIN public.ob_mutations m ON m.taxon_id=t.id
      JOIN public.ob_genetic_rules g ON g.mutation_id=m.id AND g.taxon_id=t.id
      WHERE t.scientific_name=item->>'species' AND t.common_name=item->>'common' AND m.name=item->>'mutation'
      AND m.metadata->'review_20261221_v105'->>'classification'='PENDING'
      FOR UPDATE OF m,g;
    IF mhash IS DISTINCT FROM item->>'old_m' OR ghash IS DISTINCT FROM item->>'old_g'
       OR mid=ANY(before_ids||reviewed) OR mid=new_mid THEN RAISE EXCEPTION 'Changed review target % %',item->>'common',item->>'mutation'; END IF;
    reviewed:=array_append(reviewed,mid);
    props:=jsonb_build_object(
      'ui_explanation_it',item->>'reason','ui_explanation_source',item->>'ref',
      'review_20261222_v106',jsonb_build_object('classification',coalesce(item->>'kind','PENDING'),
        'source',item->>'ref','secondary',item->>'secondary','reason_it',item->>'reason','reviewable',true,
        'calculation_enabled',false),
      'scenario_comparison_v1',jsonb_build_object('release','34.18.106','enabled',true,'mode','HYPOTHESES_ONLY',
        'species',item->>'common','taxon',item->>'species','mutation',item->>'mutation',
        'models',jsonb_build_array('AR','AD','SLR','SLD'),'catalog_prediction',false,'assigns_genotype',false,
        'stores_parent_data',false,'uses_catalog_inheritance',false,'test','tests/genetics/check-release106.py'));
    IF item->>'kind' IS NOT NULL THEN
      IF (item->>'kind'='TAXON_SOURCE_MISMATCH' AND item->>'species'='Neophema pulchella' AND item->>'mutation'='Petto Arancio')
        OR (item->>'kind'='AMBIGUOUS_HISTORICAL_LINE' AND item->>'species'='Neopsephotus bourkii' AND item->>'mutation'='Dun Fallow')
        THEN excluded:=array_append(excluded,mid);
      ELSE RAISE EXCEPTION 'Unexpected classification'; END IF;
      props:=props||jsonb_build_object('genetic_management_v1',jsonb_build_object(
        'date','2026-12-22','state','NON_CALCOLABILE','calculation_enabled',false,'reviewable',true,
        'source',item->>'ref','source_secondary',item->>'secondary','reason_it',item->>'reason','evidence_level',item->>'kind'),
        'pairing_prediction_allowed',false,'offspring_calculation_enabled',false,'offspring_calculation_allowed',false,
        'genetic_prediction_allowed',false,'genetic_calculation_enabled',false,'phenotype_prediction_allowed',false);
    END IF;
    UPDATE public.ob_mutations SET metadata=metadata||props WHERE id=mid;
    UPDATE public.ob_genetic_rules SET metadata=metadata||props WHERE id=gid;
  END LOOP;
  IF cardinality(reviewed)<>19 OR cardinality(excluded)<>2 OR
    (SELECT count(*) FROM public.ob_mutations m JOIN public.ob_genetic_rules g ON g.mutation_id=m.id
      WHERE m.id=ANY(reviewed) AND m.metadata->'scenario_comparison_v1'=g.metadata->'scenario_comparison_v1'
      AND m.metadata->'scenario_comparison_v1' @> '{"mode":"HYPOTHESES_ONLY","enabled":true,"catalog_prediction":false,"uses_catalog_inheritance":false}'::jsonb
      AND m.metadata->'report_arithmetic_v1'->>'enabled'='true' AND m.metadata->'family_check_v1'->>'scope'='OBSERVED_OFFSPRING_ONLY')<>19
    THEN RAISE EXCEPTION 'Review mismatch'; END IF;
  SELECT array_agg(v ORDER BY v) INTO expected_ids FROM unnest(array_append(before_ids,new_mid)) v;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER(WHERE previsione_autorizzata),
    count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') INTO after_ids,total
    FROM public.ob_app_genetic_catalog_v1;
  IF after_ids IS DISTINCT FROM expected_ids OR total<>686 OR
     (SELECT array_agg(mutation_id ORDER BY mutation_id) FROM public.ob_global_genetic_safety_v1 WHERE previsione_autorizzata)
     IS DISTINCT FROM expected_ids THEN RAISE EXCEPTION 'Unexpected change to permissions'; END IF;
  IF (SELECT count(*) FROM public.ob_app_genetic_catalog_v1 c JOIN public.ob_mutations m ON m.id=c.mutation_id
      WHERE c.stato_catalogo<>'SUPERSEDED' AND NOT c.previsione_autorizzata
        AND m.metadata->'genetic_management_v1' @> '{"state":"NON_CALCOLABILE","calculation_enabled":false}'::jsonb
        AND nullif(m.metadata->'genetic_management_v1'->>'source','') IS NOT NULL)<>35
    THEN RAISE EXCEPTION 'Unexpected classification count'; END IF;
END $apply$;
SELECT count(mutation_id) FILTER(WHERE stato_catalogo<>'SUPERSEDED') AS active,
       count(*) FILTER(WHERE previsione_autorizzata) AS enabled FROM public.ob_app_genetic_catalog_v1;
