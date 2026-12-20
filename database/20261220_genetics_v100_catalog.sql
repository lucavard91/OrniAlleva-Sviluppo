-- Sviluppo 34.18.100. Only catalog explanations and current technical state.
-- Preserve prior review decisions and every permission. No animal or profile data.
DO $catalog$
DECLARE
  item jsonb; mid uuid; entry record; note text; scope text; old_ui text;
  ids uuid[]; current_ids uuid[]; modified integer:=0;
BEGIN
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF cardinality(ids) IS DISTINCT FROM 597 THEN RAISE EXCEPTION 'Catalog changed'; END IF;
  FOR entry IN
    SELECT m.id, g.id AS gid, m.metadata AS md, g.metadata AS gd, m.source_id, g.offspring_rule
      FROM public.ob_mutations m INNER JOIN public.ob_genetic_rules g ON m.id=g.mutation_id
      WHERE m.source_id=g.source_id AND m.source_id LIKE 'SRC_OA_20261220%'
        AND m.metadata ?| ARRAY['review_20261220_v98','review_20261220_v99']
        AND m.id=ANY(ids) AND g.status='VERIFIED' AND m.status='VERIFIED' FOR UPDATE OF m,g
  LOOP
    scope:=entry.offspring_rule->>'scope';
    IF scope IS NULL OR scope IS DISTINCT FROM entry.md->>'validated_prediction_scope'
      OR scope IS DISTINCT FROM entry.gd->>'validated_prediction_scope'
      OR entry.md ? 'catalog_explanation_20261220' THEN RAISE EXCEPTION 'Review changed'; END IF;
    old_ui:=entry.md->>'ui_explanation_it';
    note:=CASE WHEN (entry.offspring_rule->>'transmission_only')::boolean THEN 'Solo trasmissione. ' ELSE '' END||scope;
    UPDATE public.ob_mutations SET metadata=metadata||jsonb_build_object(
      'catalog_explanation_20261220',jsonb_build_object('previous_text',old_ui,
        'previous_issue',entry.md->'genetic_audit_issue','previous_note',entry.md->'genetic_audit_note',
        'previous_action',entry.md->'genetics_review_action','previous_state',entry.md->'genetic_inheritance_state',
        'previous_enabled',entry.md->'genetic_calculation_enabled'),
      'ui_explanation_it',note,'ui_explanation_source',entry.md->>'source_reference',
      'genetic_audit_note',scope,'genetic_audit_issue','EXPLICIT_LINEAGE_AND_GENOTYPES_REQUIRED',
      'genetics_review_action','USE_VERIFIED_SCOPE_ONLY','genetic_inheritance_state','SCOPED_MODEL',
      'genetic_calculation_enabled',true,'lineage_confirmation_required',true) WHERE id=entry.id;
    UPDATE public.ob_genetic_rules SET metadata=metadata||jsonb_build_object(
      'catalog_explanation_20261220',jsonb_build_object('previous_blocker',entry.gd->'verified_rule_remaining_blocker',
        'previous_registry_status',entry.gd->'verified_rule_runtime_registry_status','previous_enabled',entry.gd->'genetic_calculation_enabled'),
      'verified_rule_remaining_blocker','UNIDENTIFIED_LINE_OR_UNDOCUMENTED_CROSS',
      'verified_rule_runtime_registry_status','READY_WITHIN_EXPLICIT_SCOPE',
      'genetic_calculation_enabled',true,'lineage_confirmation_required',true) WHERE id=entry.gid;
    modified:=modified+1;
  END LOOP;
  IF modified<>22 THEN RAISE EXCEPTION 'Expected 22 scoped entries'; END IF;
  FOR item IN SELECT value FROM jsonb_array_elements($notes$[
  {
    "species": "Forpus passerinus",
    "mutation": "Blu",
    "info": "La documentazione della specie descrive Misty. Per questa voce manca una conferma specifica della trasmissione."
  },
  {
    "species": "Forpus passerinus",
    "mutation": "Fallow",
    "info": "La documentazione della specie descrive Misty. Per questa voce manca una conferma specifica della trasmissione."
  },
  {
    "species": "Forpus passerinus",
    "mutation": "Ino",
    "info": "La documentazione della specie descrive Misty. Per questa voce manca una conferma specifica della trasmissione."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Blu 1",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Blu 2",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Chiaro a Occhi Scuri",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Cinnamon",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Edged Dominante",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Fallow Pallido",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Ino Autosomico",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Ino Sesso-Legato",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Pezzato Recessivo",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Spangle",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Kakariki di Forbes",
    "mutation": "Turchese",
    "info": "Lo standard FOI distingue il Forbes dal Kakariki fronte rossa. Per questa mutazione manca una conferma specifica nel Forbes."
  },
  {
    "species": "Neophema elegans",
    "mutation": "Blu",
    "info": "Lo standard dell’Elegante consultato non conferma questa variante. Una regola dello Splendido non è sufficiente."
  },
  {
    "species": "Neophema elegans",
    "mutation": "Opalino",
    "info": "Lo standard dell’Elegante consultato non conferma questa variante. Una regola dello Splendido non è sufficiente."
  },
  {
    "species": "Neophema elegans",
    "mutation": "Pallid",
    "info": "Lo standard dell’Elegante consultato non conferma questa variante. Una regola dello Splendido non è sufficiente."
  },
  {
    "species": "Neophema elegans",
    "mutation": "Turchese",
    "info": "Lo standard dell’Elegante consultato non conferma questa variante. Una regola dello Splendido non è sufficiente."
  },
  {
    "species": "Neophema elegans",
    "mutation": "Viola",
    "info": "Lo standard dell’Elegante consultato non conferma questa variante. Una regola dello Splendido non è sufficiente."
  },
  {
    "species": "Neophema petrophila",
    "mutation": "Cannella",
    "info": "Nella specie sono stati segnalati possibili casi di Fallow e Cannella. L’ereditarietà resta da confermare."
  },
  {
    "species": "Neophema petrophila",
    "mutation": "Fallow",
    "info": "Nella specie sono stati segnalati possibili casi di Fallow e Cannella. L’ereditarietà resta da confermare."
  },
  {
    "species": "Neophema pulchella",
    "mutation": "Petto Arancio",
    "info": "Il Petto Arancio è documentato nello Splendido. Manca una conferma per Neophema pulchella."
  },
  {
    "species": "Neophema splendida",
    "mutation": "Fattore Scuro",
    "info": "Nello Splendido il fattore Viola può dare l’impressione di un verde scuro. Il colore visibile non permette di distinguere i due fattori. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=11"
  },
  {
    "species": "Neopsephotus bourkii",
    "mutation": "Dun Fallow",
    "info": "Nel Bourke sono descritti più tipi di Fallow. Manca una conferma specifica del Dun Fallow."
  },
  {
    "species": "Psittacula eupatria",
    "mutation": "Opalino",
    "info": "Le fonti consultate non confermano ancora la trasmissione dell’Opalino nell’Alessandrino."
  },
  {
    "species": "Agapornis roseicollis",
    "mutation": "Blu",
    "info": "Nel Roseicollis la dicitura Blu può indicare il colore visibile. Non identifica da sola la variante genetica. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf#page=20"
  },
  {
    "species": "Bolborhynchus lineola",
    "mutation": "Cannella",
    "info": "Una linea belga chiamata in passato Cannella è stata identificata come Grigio Ala. Le due diciture non sono equivalenti per tutte le linee. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://az-agz-farben-genetik.jimdofree.com/katharin-graufl/"
  },
  {
    "species": "Pyrrhura molinae",
    "mutation": "Fattore Scuro",
    "info": "In una linea di Pyrrhura molinae ritenuta inizialmente Scuro, le prove di allevamento hanno indicato Viola. Serve la conferma della tua linea. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://www.pyrrhuras.net/en/blog/green-cheecked-conure/new-violet-mutation-in-the-green-cheeked-conure"
  },
  {
    "species": "Parrocchetto monaco",
    "mutation": "Blu 1",
    "info": "Nel Monaco il numero accanto a Blu non permette di scegliere fra Blu, Aqua e Turchese. Usa solo la variante identificata nella tua linea. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://www.quakerparakeets.net/genetic-basics-1"
  },
  {
    "species": "Parrocchetto monaco",
    "mutation": "Blu 2",
    "info": "Nel Monaco il numero accanto a Blu non permette di scegliere fra Blu, Aqua e Turchese. Usa solo la variante identificata nella tua linea. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://www.quakerparakeets.net/genetic-basics-1"
  },
  {
    "species": "Kakariki fronte rossa",
    "mutation": "Blu 1",
    "info": "Per il Kakariki fronte rossa i numeri 1 e 2 non identificano con certezza Aqua e Turchese. Mantieni il genotipo sconosciuto se hai solo il numero. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=11"
  },
  {
    "species": "Kakariki fronte rossa",
    "mutation": "Blu 2",
    "info": "Per il Kakariki fronte rossa i numeri 1 e 2 non identificano con certezza Aqua e Turchese. Mantieni il genotipo sconosciuto se hai solo il numero. Per una variante già identificata puoi usare la scelta guidata in Genetica.",
    "reference": "https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=11"
  }
]$notes$::jsonb) LOOP
    SELECT m.id INTO STRICT mid FROM public.ob_mutations m JOIN public.ob_taxa t ON t.id=m.taxon_id
      WHERE t.common_name=item->>'species' AND m.name=item->>'mutation'
        AND m.status<>'SUPERSEDED' AND NOT (m.id=ANY(ids))
        AND m.metadata->>'ui_explanation_it' IS NULL
        AND (m.metadata?'review_batch30_20261219' OR item?'reference')
      FOR UPDATE OF m;
    UPDATE public.ob_mutations SET metadata=coalesce(metadata,'{}'::jsonb)||jsonb_build_object(
      'ui_explanation_it','Calcolo sospeso. '||(item->>'info'),
      'ui_explanation_source',coalesce(item->>'reference',metadata->'review_batch30_20261219'->'sources'->>0),
      'catalog_explanation_20261220',jsonb_build_object('revision','34.18.100','calculation_enabled',false))
    WHERE id=mid;
    modified:=modified+1;
  END LOOP;
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO current_ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF modified<>54 OR current_ids IS DISTINCT FROM ids THEN RAISE EXCEPTION 'Unexpected permissions or annotation count'; END IF;
END $catalog$;

SELECT count(*) AS explained, count(*) FILTER(WHERE c.previsione_autorizzata) AS scoped,
  count(*) FILTER(WHERE m.metadata?'review_batch30_20261219') AS in_first_group
FROM public.ob_mutations m JOIN public.ob_app_genetic_catalog_v1 c ON m.id=c.mutation_id
WHERE m.metadata?'catalog_explanation_20261220' AND m.metadata->>'ui_explanation_it'<>'';
