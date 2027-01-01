-- Solo lettura. Confronta le griglie di gruppo con le voci e i massimi salvati.
-- Attesi 379 modelli su 338 specie, 2.172 voci e 608 righe OP.
with griglie as (
 select t.id,t.taxon_id,t.metadata::jsonb as m,tx.scientific_name,
 coalesce(t.metadata->'foi_italia_efi_scope60',t.metadata->'foi_italia_op_scope58')::jsonb as stato,
 coalesce(t.metadata->'foi_italia_grid_block37',t.metadata->'foi_italia_grid_block33',t.metadata->'foi_italia_grid_block32',t.metadata->'foi_italia_grid_block31')::jsonb as prova
 from public.ob_judging_sheet_templates t join public.ob_taxa tx on tx.id=t.taxon_id
 where tx.active and t.is_current
   and t.organization_id='FOI' and t.official_sheet and t.status='VERIFIED'
 and (t.metadata->'foi_italia_efi_scope60' is not null or t.metadata->'foi_italia_op_scope58' is not null)
), campi as (
 select template_id, jsonb_agg(jsonb_build_array(criterion_name,official_max) order by sort_order) as voci,sum(official_max) as totale
 from public.ob_judging_sheet_fields where template_id in (select id from griglie) group by template_id
)
select m->>'grid_code' as griglia, count(*) as schede,count(distinct taxon_id) as specie,
 count(*) filter(where g.prova->>'state'='FOI_PRINTED_SCALE_CHECKED'
   and g.prova->'scale'=c.voci and c.totale=100
   and g.stato->>'scientific'=g.scientific_name and g.stato->>'taxon_id'=g.taxon_id::text
   and g.stato->>'standard_confirmed'='false') as corrispondenti,
 sum(jsonb_array_length(c.voci)) as voci,
 sum(coalesce(jsonb_array_length(m#>'{foi_italia_op_table53,rows}'),0)+coalesce(jsonb_array_length(m#>'{foi_italia_op_alias68,forms}'),0)) as forme
 from griglie g left join campi c on c.template_id=g.id group by 1 order by 1;

-- I riferimenti descrittivi includono documenti parziali e storici.
-- Attesi al 1 gennaio 2027, 120 specie, 202 riferimenti, nessuna conferma di vigenza integrale.
select count(distinct v.taxon_id) as specie,
 count(*) as riferimenti,
 count(*) filter(where v.metadata#>>'{foi_italia_review,state}'='FOI_VIGENTE_VERIFICATO') as vigenti
from public.ob_standard_versions v
join public.ob_sources s on s.id=v.source_id
join public.ob_taxa t on t.id=v.taxon_id
where v.is_current and v.status<>'SUPERSEDED' and t.active and s.organization_id='FOI'
 and v.metadata#>>'{foi_italia_review,state}' in ('FOI_SOURCE_REVIEW_REQUIRED','FOI_VIGENTE_VERIFICATO');
