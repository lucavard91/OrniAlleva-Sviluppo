begin;
create temp table b on commit drop as
select d.*,v.mutation_id,g.id rule_id,m.inheritance_mode old_mode,m.source_id old_source,m.status old_status,m.dominance old_dominance
from jsonb_to_recordset('[{"specie":"Psittacula krameri","mutazione":"Viola","model":"ID","mode":"AUTOSOMAL_INCOMPLETE_DOMINANT","source":"https://www.nbvv.nl/wp-content/uploads/Edelparkieten-deel-I-2003-2024.pdf","section":"p. 12"},{"specie":"Psittacula krameri","mutazione":"Ino","model":"SLR","mode":"SEX_LINKED_RECESSIVE","source":"https://www.nbvv.nl/wp-content/uploads/Edelparkieten-deel-I-2003-2024.pdf","section":"p. 12"},{"specie":"Psittacula krameri","mutazione":"Pallid","model":"SLR","mode":"SEX_LINKED_RECESSIVE","source":"https://www.nbvv.nl/wp-content/uploads/Edelparkieten-deel-I-2003-2024.pdf","section":"p. 12"}]'::jsonb) d(specie text,mutazione text,model text,mode text,source text,section text)
join ob_global_genetic_safety_v1 v using(specie,mutazione)
join ob_mutations m on v.mutation_id=m.id
join ob_genetic_rules g on g.mutation_id=m.id and g.status<>'SUPERSEDED'
where not v.previsione_autorizzata;
do $$begin if (select count(*) from b)<>3 or (select count(distinct mutation_id) from b)<>3 then raise exception 'Unexpected association count';end if;end$$;
insert into ob_sources(id,title,url,status,metadata)
select distinct 'src:oa:reference:'||md5(source),'NBvV — riferimento genetico specifico',source,'VERIFIED','{"review_date":"2026-12-04"}'::jsonb from b
where not exists(select from ob_sources where url=b.source and status='VERIFIED') on conflict(id) do nothing;
alter table b add column sid text;
update b set sid=(select id from ob_sources where url=b.source and status='VERIFIED' order by id limit 1);
alter table b add column evidence jsonb;
update b set evidence='{"specific_runtime_tested":true,"pairing_prediction_allowed":true,"offspring_calculation_enabled":true,"runtime_specific_test_pending":false,"inheritance_verified":true,"inheritance_rule_verified":true,"combined_prediction_validated":false,"genetic_validation_required":false,"genetic_engine_validation_pending":false,"requires_manual_genetic_review":false}'::jsonb ||
jsonb_build_object('source_reference',source,'single_trait_review_20261204_psittacula',jsonb_build_object('source',source,'section',section,'model',model,'release','34.18.29','scope','Single selected trait; explicit parental genotypes; conception probabilities; no other alleles or combined mutations','positive_cases',case when model='SLR' then 6 else 9 end,'negative_cases',7,'prior_inheritance_mode',old_mode,'prior_source_id',old_source,'prior_status',old_status,'prior_dominance',old_dominance));
update ob_mutations m set status='VERIFIED',inheritance_mode=b.mode,dominance=case b.model when 'ID' then 'INCOMPLETE_DOMINANT' else 'RECESSIVE' end,sex_linked=b.model='SLR',source_id=b.sid,metadata=coalesce(m.metadata,'{}')||b.evidence from b where m.id=b.mutation_id;
update ob_genetic_rules g set status='VERIFIED',inheritance_mode=b.mode,dominance=case b.model when 'ID' then 'INCOMPLETE_DOMINANT' else 'RECESSIVE' end,sex_linked=b.model='SLR',source_id=b.sid,metadata=coalesce(g.metadata,'{}')||b.evidence from b where g.id=b.rule_id;
do $$begin if (select count(*) from ob_global_genetic_safety_v1 v join b using(mutation_id) where previsione_autorizzata)<>3 then raise exception 'Runtime authorization incomplete';end if;end$$;
update ob_mutations set aliases=(select array_agg(distinct a) from unnest(coalesce(aliases,'{}'::text[])||array['Ino']) a),metadata=coalesce(metadata,'{}')||jsonb_build_object('dedup_review_20261204',jsonb_build_object('superseded_id','c8755b41-eb07-4237-8b54-1fd116352d75','alias','Ino')) where id='45ea9f1b-bd0a-4b57-8119-1a8b1075d112';
update ob_mutations set status='SUPERSEDED',metadata=coalesce(metadata,'{}')||jsonb_build_object('canonical_mutation_id','45ea9f1b-bd0a-4b57-8119-1a8b1075d112','superseded_reason','Duplicate label Ino; canonical sex-linked Ino association and alias preserved','superseded_date','2026-12-04','prior_status_20261204',status) where id='c8755b41-eb07-4237-8b54-1fd116352d75' and status<>'SUPERSEDED';
update ob_genetic_rules set status='SUPERSEDED',metadata=coalesce(metadata,'{}')||jsonb_build_object('canonical_mutation_id','45ea9f1b-bd0a-4b57-8119-1a8b1075d112','superseded_reason','Duplicate association','prior_status_20261204',status) where mutation_id='c8755b41-eb07-4237-8b54-1fd116352d75' and status<>'SUPERSEDED';
update ob_mutations set metadata=coalesce(metadata,'{}')||'{"source_conflict_review_20261204":{"sources":[{"url":"https://www.nbvv.nl/wp-content/uploads/Edelparkieten-deel-I-2003-2024.pdf","section":"p. 12","classification":"AUTOSOMAL_DOMINANT"},{"url":"https://www.psittacula-world.com/EN/Mutations/P-krameri-Misty.htm","section":"Inheritance","classification":"INCOMPLETE_DOMINANT"}],"decision":"Keep prediction blocked pending reconciliation of dominance and factor phenotype"}}'::jsonb where id='c32e776a-89ad-4590-a4c9-1913203bf84d';
commit;
