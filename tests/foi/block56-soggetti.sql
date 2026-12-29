-- Controllo in sola lettura sul catalogo. Nessun soggetto o storico personale.
WITH current_grids AS (
 SELECT t.id, t.taxon_id,t.official_sheet, t.organization_id,t.status, f.id field_id,
 f.sort_order,f.criterion_name,f.official_max
 FROM public.ob_judging_sheet_templates t LEFT JOIN public.ob_judging_sheet_fields f ON f.template_id=t.id
 WHERE t.is_current
), official AS (
 SELECT count(DISTINCT taxon_id) specie, count(DISTINCT id) griglie, count(field_id) campi,
 md5(string_agg(concat_ws('|',id,taxon_id,field_id,sort_order,criterion_name,official_max),chr(10) ORDER BY id,sort_order,field_id)) AS impronta
 FROM current_grids WHERE official_sheet AND status='VERIFIED' AND organization_id='FOI'
), all_fields AS (
 SELECT count(field_id) correnti, count(field_id) FILTER(WHERE NOT official_sheet) separati,
 count(DISTINCT id) FILTER(WHERE NOT official_sheet) modelli_separati,
 count(DISTINCT id) FILTER(WHERE NOT official_sheet AND field_id IS NULL) senza_campi FROM current_grids
), varieties AS (
 SELECT count(DISTINCT v.taxon_id) specie_op, count(*) voci_op,
 count(*) FILTER(WHERE x->>'state'='NON_GIUDICATA') non_giudicate,
 count(*) FILTER(WHERE x->>'state'='VOCE') in_elenco
 FROM public.ob_standard_versions v
 CROSS JOIN LATERAL jsonb_array_elements(v.metadata#>'{foi_italia_op_block50,entries}') x
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=v.taxon_id AND j.is_current AND j.official_sheet
 AND j.source_id='src:foi:psittacidi:scheda-2022' AND j.status='VERIFIED' AND j.organization_id='FOI'
 WHERE v.is_current AND v.metadata?'foi_italia_op_block50'
)
SELECT specie=458 AND griglie=576 AND campi=3406 AND impronta='97a8eee8763c417f6ab9957a0ba9fa6b'
 AND correnti=4069 AND separati=663 AND modelli_separati=122 AND senza_campi=18
 AND specie_op=12 AND voci_op=501 AND non_giudicate=71 AND in_elenco=279 AS ok,
 * FROM official CROSS JOIN all_fields CROSS JOIN varieties;
