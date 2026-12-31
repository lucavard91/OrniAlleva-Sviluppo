-- Eseguire in sola lettura. Salvare il risultato di ogni SELECT come array JSON <tabella>.json.
-- Esclusi gli account e i dati degli allevatori. Solo il catalogo per le prove locali.

select id,common_name,scientific_name,aliases,rank,group_code,active,jsonb_strip_nulls(jsonb_build_object('name_it',metadata->>'name_it','italian_name',metadata->>'italian_name','label_it',metadata->>'label_it','display_name_it',metadata->>'display_name_it')) metadata
from public.ob_taxa order by id;

select id,name,taxon_id,group_code,aliases,status
from public.ob_breeds order by id;

select id,taxon_id,breed_id,name,aliases,status
from public.ob_mutations order by id;

select id,taxon_id,form_id,name,aliases,active,status,source_id,jsonb_build_object('foi_italia_categories51',metadata->'foi_italia_categories51') metadata
from public.ob_exhibition_variants order by id;

select id,taxon_id,name,scientific_name,aliases,active,status
from public.ob_taxon_forms order by id;

select id,organization_id,title,url,status,version_label,
 jsonb_strip_nulls(jsonb_build_object('foi_italia_supplement63',metadata->'foi_italia_supplement63','foi_italia_op_index69',metadata->'foi_italia_op_index69','foi_italia_op_ctn70',metadata->'foi_italia_op_ctn70')) metadata
from public.ob_sources order by id;

select organization_id,id,title,taxon_id,breed_id,mutation_id,exhibition_variant_id,form_id,status,is_current,version_label,source_id,(select jsonb_object_agg(e.key,e.value) from jsonb_each(metadata) e where e.key in ('foi_italia_review','foi_phase1_scope','foi_italia_pdf_block34','foi_italia_pdf_block60','foi_italia_pdf_block35','foi_italia_pdf_block41','foi_italia_colour_block36','foi_italia_forms_block39','foi_italia_efi_profiles','foi_italia_op_block50','foi_italia_op_descriptions55','foi_italia_canary52','official_description_document','description_scope','current_edition_confirmed','foi_phase1_inventory_note') or e.key like 'foi_italia_content_block%') metadata
from public.ob_standard_versions order by id;

select id,standard_version_id,criterion_name,sort_order,official_max,ideal,defects,exclusions,coalesce((select jsonb_object_agg(e.key,e.value) from jsonb_each(metadata) e where e.key in ('type','scope','source_url','source_edition','source_page','source_pages','source_document','phenotype_scope','foi_italia_review','foi_italia_pages_block36','foi_italia_literal_block34','foi_italia_page57','foi_italia_page60') or e.key ~ '^foi_italia_(content|supplement|discrepancy|correction)_block'),'{}'::jsonb) metadata
from public.ob_standard_criteria order by id;

select id,taxon_id,title,version_label,source_id,standard_version_id,breed_id,mutation_id,form_id,exhibition_variant_id,sex,group_code,status,is_current,official_sheet,organization_id, (select jsonb_object_agg(e.key,e.value) from jsonb_each(metadata) e where e.key in ('grid_code','criteria_count','score_kind','official_individual_total_max','selection_label','subject_scope','numeric_grid_verified','grid_total','scale_conflict','shared_official_grid','sex','variant_key','variant_name','all_forms','all_mutations','all_variants','exact_mutation_required','foi_italia_gap_block35','foi_italia_scope_block43','foi_italia_organetto_block49','foi_italia_op_table53','foi_italia_op_lookup59','foi_italia_op_show66','foi_italia_op_show67','foi_italia_op_alias68','foi_italia_op_scope58','foi_italia_efi_group54','foi_italia_efi_scope60','foi_italia_minutes_block44','foi_italia_grid_block31','foi_italia_grid_block32','foi_italia_grid_block33','foi_italia_grid_block37','foi_italia_decision_block37')) metadata
from public.ob_judging_sheet_templates order by id;

select id,template_id,criterion_name,sort_order,numeric_field,required,official_max, jsonb_strip_nulls(jsonb_build_object('direction',metadata->>'direction')) metadata
from public.ob_judging_sheet_fields order by id;
