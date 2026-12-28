SELECT count(*)=1 AS ok
FROM public.ob_judging_sheet_templates t JOIN public.ob_standard_versions v ON v.id::text=t.metadata#>>'{foi_italia_grid_block33,related_standard_id}'
WHERE t.is_current AND t.official_sheet AND t.source_id='src:foi:cfpl:bossu:delibera-2022-2023'
 AND v.breed_id=t.breed_id AND t.taxon_id=v.taxon_id AND v.is_current
 AND t.metadata#>>'{foi_italia_grid_block33,state}'='FOI_LABEL_CONFLICT'
 AND (SELECT jsonb_agg(jsonb_build_array(criterion_name,official_max) ORDER BY sort_order)
      FROM public.ob_judging_sheet_fields WHERE template_id=t.id)
     = '[["POSIZIONE",40],["FORMA DEL CORPO",25],["TESTA COLLO",15],["PIUMAGGIO",10],["TAGLIA",5],["ZAMPE/CODA",5]]'::jsonb;
