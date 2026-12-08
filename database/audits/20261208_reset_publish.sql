begin;
do $$begin if not exists(select from public.ob_app_releases where channel='development' and version='34.18.39') then raise exception 'Release changed';end if; if to_regprocedure('public.ob_reset_allevamento(uuid,text)') is null then raise exception 'Reset RPC missing';end if;end$$;
update public.ob_app_releases set version='34.18.40',title='OrniAlleva Sviluppo — scelta del reset allevamento',notes=ARRAY['Reset solo stagioni: conserva tutti i soggetti, compresi i pulli registrati, foto, genealogie e gabbie.','Reset completo: azzera anche contabilità, contatti e checklist dell’allevamento selezionato.','Conferme distinte e cancellazione dei dati in un’unica operazione; altri allevamenti e account conservati.'],active=true,published_at=now() where channel='development' and version='34.18.39';
commit;
select * from public.ob_app_releases where channel='development';
