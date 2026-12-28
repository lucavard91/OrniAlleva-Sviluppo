-- Solo Sviluppo. I due documenti e i verbali usano la stessa scala ma assegnano la coda a voci diverse.
WITH target AS (
 SELECT t.id,v.id AS standard_id
 FROM public.ob_judging_sheet_templates t
 JOIN public.ob_standard_versions v ON v.breed_id=t.breed_id AND v.taxon_id=t.taxon_id
 WHERE t.id='c1ad6124-25cd-43b0-9ecc-c35b2d9c61a9' AND t.source_id='src:foi:cfpl:bossu:delibera-2022-2023'
   AND v.id='1ce97031-f003-498d-aeff-b39f6ee35086' AND v.is_current AND v.organization_id='FOI'
   AND t.is_current AND t.organization_id='FOI' AND t.official_sheet AND t.standard_version_id IS NULL
   AND NOT (t.metadata ? 'foi_italia_grid_block33')
   AND (SELECT jsonb_agg(jsonb_build_array(criterion_name,official_max) ORDER BY sort_order)
        FROM public.ob_judging_sheet_fields WHERE template_id=t.id)
       = '[["POSIZIONE",40],["FORMA DEL CORPO",25],["TESTA COLLO",15],["PIUMAGGIO",10],["TAGLIA",5],["ZAMPE/CODA",5]]'::jsonb
)
UPDATE public.ob_judging_sheet_templates t SET

 metadata=t.metadata || jsonb_build_object('form_visual_check_pending',false,
  'correction_basis','OdG 23/09/2022 e 19/03/2024. Verificata divergenza dal modulo stampato e dalle norme CFPL 2023.',
  'foi_italia_grid_block33',jsonb_build_object(
   'state','FOI_LABEL_CONFLICT','document','Bossu_belga_08_2023.pdf','sha256','3c59ff3d0781e328116ab0148863493951c847353055ff62d00a45de5584cd47',
   'page',1,'checked_on','2026-12-28','related_standard_id',x.standard_id,'scope','CFPL_BOSSU','category_verified',false,
   'technical_reference','Criteri_Giudizio_CFPL_agg_8_2023.pdf, pp. 71 e 73',
   'minutes',jsonb_build_array('https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-23-settembre-2022.html','https://www.foi.it/verbale-odg-e-ccttnn-del-19-marzo-2024-1083'),
   'note','Il modulo FOI del 2023 abbina la coda al piumaggio (10 punti) e assegna 5 punti alle zampe. I verbali FOI indicano piumaggio (10) e zampe con coda (5). La griglia qui riportata segue i verbali. Verifica le voci sulla scheda del giudice prima di trascrivere i punti.'))
FROM target x WHERE x.id=t.id AND t.standard_version_id IS NULL
RETURNING t.id,t.metadata#>>'{foi_italia_grid_block33,state}' AS conflict;
