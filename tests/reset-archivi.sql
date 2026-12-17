-- Esegue il test esclusivamente con record sintetici e rollback.
begin;
create temporary table ob_arch_test as select id uid,gen_random_uuid() farm,gen_random_uuid() other_farm from auth.users where not is_anonymous limit 1;
grant select on ob_arch_test to authenticated;
do $$begin if not exists(select from ob_arch_test) then raise exception 'Fixture account unavailable';end if;end$$;
insert into public.allevamenti(id,user_id,nome) select farm,uid,'TEST archive rollback' from ob_arch_test union all select other_farm,uid,'TEST other rollback' from ob_arch_test;
insert into public.soggetti(user_id,allevamento_id,nome) select uid,farm,'Fixture' from ob_arch_test;
insert into public.contabilita(user_id,allevamento_id,data,tipo,importo) select uid,farm,date '2098-01-01','uscita',1 from ob_arch_test union all select uid,other_farm,date '2098-01-01','uscita',1 from ob_arch_test;
insert into public.contatti_allevatori(user_id,allevamento_id,nome) select uid,farm,'Fixture contact' from ob_arch_test;
select set_config('request.jwt.claims',jsonb_build_object('sub',uid,'role','authenticated','is_anonymous',false)::text,true) from ob_arch_test;
set local role authenticated;
do $$declare aid uuid:=(select farm from ob_arch_test);r jsonb;begin
 begin perform public.ob_reset_archivi(aid,array['soggetti']);raise exception 'Invalid selection accepted';exception when others then if sqlerrm='Invalid selection accepted' then raise;end if;end;
 r:=public.ob_reset_archivi(aid,array['contabilita','contabilita']);
 if r->'archivi_eliminati'->>'contabilita'<>'1' then raise exception 'Count incorrect';end if;
 if exists(select 1 from public.contabilita where allevamento_id=aid) then raise exception 'Archive not cleared';end if;
 if (select count(*) from public.contatti_allevatori where allevamento_id=aid)<>1 or (select count(*) from public.soggetti where allevamento_id=aid)<>1 or (select count(*) from public.contabilita where allevamento_id=(select other_farm from ob_arch_test))<>1 then raise exception 'Preserved data changed';end if;
end$$;
reset role;
select set_config('request.jwt.claims',jsonb_build_object('sub',gen_random_uuid(),'role','authenticated','is_anonymous',false)::text,true);
set local role authenticated;
do $$begin
 begin perform public.ob_reset_archivi((select farm from ob_arch_test),array['contatti_allevatori']);raise exception 'Foreign farm accepted';exception when others then if sqlerrm='Foreign farm accepted' then raise;end if;end;
end$$;
reset role;
rollback;
select 'PASS: selective archive reset, invalid selection, subjects and other archives and other farms preserved, authorization; rollback' result;
