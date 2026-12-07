-- Run only after Pages serves all three verified 34.18.38 assets and the import passes.
begin;
do $$begin
 if (select count(*) from ob_global_genetic_safety_v1 v join ob_mutations m on m.id=v.mutation_id where m.status<>'SUPERSEDED' and v.previsione_autorizzata)<>495 then
  raise exception 'Genetic import not confirmed';
 end if;
 if (select count(*) from ob_app_releases where channel='development' and version='34.18.30')<>1 then
  raise exception 'Development release changed; review before publishing';
 end if;
end$$;
update ob_app_releases set version='34.18.38',title='OrniAlleva Sviluppo — genetica: serie alleliche e combinazioni',
 notes=array['26 nuove associazioni abilitate nel proprio ambito verificato e un sinonimo unificato.','Serie Blu con genotipi espliciti; Satiné e Pastello Bruno con due fattori legati al sesso.','23 voci del blocco restano sospese per fonti o identità genetica insufficienti.'],
 update_url='./',active=true,published_at=now()
where channel='development' and version='34.18.30';
commit;
