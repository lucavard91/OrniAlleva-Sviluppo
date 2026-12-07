begin;
do $$begin if (select count(*) from public.ob_global_genetic_safety_v1 where previsione_autorizzata)<>519 then raise exception 'Import not confirmed'; end if; if not exists(select from public.ob_app_releases where channel='development' and version='34.18.38') then raise exception 'Release changed';end if;end$$;
update public.ob_app_releases set version='34.18.39',title='OrniAlleva Sviluppo — genetica: blocco di 50 completato',notes=ARRAY['24 ulteriori associazioni abilitate negli ambiti verificati: 50 nuove rispetto all’inizio del blocco.','Pastello-Bruno di cardinalino e lucherino, Blu 1/2 degli Agapornis, facce gialle degli ondulati e Cannella-Blu della rosella.','Genotipi espliciti, limiti degli incroci e fonti visibili; Grigio recessivo inglese identificato come modello storico.'],active=true,published_at=now() where channel='development' and version='34.18.38';
commit;
select * from public.ob_app_releases where channel='development';
