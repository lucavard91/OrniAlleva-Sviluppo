-- Synthetic records only; all fixture writes and resets are rolled back.
begin;
create temporary table reset_test_ctx as select id uid,gen_random_uuid() farm,gen_random_uuid() other_farm,gen_random_uuid() parent,gen_random_uuid() chick,gen_random_uuid() pair,gen_random_uuid() brood,gen_random_uuid() season,gen_random_uuid() cage from auth.users where not is_anonymous limit 1;
grant select on reset_test_ctx to authenticated;
insert into public.allevamenti(id,user_id,nome) select farm,uid,'TEST RESET rollback' from reset_test_ctx union all select other_farm,uid,'TEST PRESERVE rollback' from reset_test_ctx;
insert into public.soggetti(id,user_id,allevamento_id,nome,foto_url,gabbia) select parent,uid,farm,'Parent fixture','fixture/parent.jpg','1' from reset_test_ctx;
insert into public.soggetti(id,user_id,allevamento_id,nome,padre_id,note,foto_url,gabbia) select chick,uid,farm,'Chick fixture',parent,'Registered chick','fixture/chick.jpg','1' from reset_test_ctx;
insert into public.soggetti(user_id,allevamento_id,nome) select uid,other_farm,'Unchanged fixture' from reset_test_ctx;
insert into public.stagioni_riproduttive(id,user_id,allevamento_id,anno,stato) select season,uid,farm,2098,'attiva' from reset_test_ctx;
insert into public.coppie(id,user_id,allevamento_id,codice,maschio_id,stagione_id) select pair,uid,farm,'TESTPAIR',parent,season from reset_test_ctx;
insert into public.riproduzione(id,user_id,allevamento_id,coppia_id,stagione_id,uova,schiuse) select brood,uid,farm,pair,season,3,1 from reset_test_ctx;
insert into public.gabbie(id,user_id,allevamento_id,numero,coppia_soggetti,stagione_id) select cage,uid,farm,'1','TESTPAIR',season from reset_test_ctx;
insert into public.genealogia(user_id,allevamento_id,soggetto_id,padre) select uid,farm,chick,'Parent fixture' from reset_test_ctx;
insert into public.soggetti_foto(user_id,allevamento_id,soggetto_id,foto_url) select uid,farm,chick,'fixture/chick.jpg' from reset_test_ctx;
insert into public.calendario(user_id,allevamento_id,coppia_id,data,evento,categoria) select uid,farm,pair,'2098-01-01','Breeding fixture','Riproduzione' from reset_test_ctx;
insert into public.calendario(user_id,allevamento_id,data,evento,categoria) select uid,farm,'2098-01-02','Vet fixture','Salute' from reset_test_ctx;
insert into public.salute(user_id,allevamento_id,soggetto_id,tipo) select uid,farm,chick,'Fixture' from reset_test_ctx;
insert into public.alimentazione(user_id,allevamento_id,soggetto_id,alimento) select uid,farm,chick,'Fixture' from reset_test_ctx;
insert into public.anellini(user_id,allevamento_id,numero) select uid,farm,'TEST001' from reset_test_ctx;
insert into public.contabilita(user_id,allevamento_id,data,tipo,importo) select uid,farm,'2098-01-01','uscita',1 from reset_test_ctx;
insert into public.contatti_allevatori(user_id,allevamento_id,nome) select uid,farm,'Fixture contact' from reset_test_ctx;
insert into public.checklist_settimanale(user_id,allevamento_id,task_key) select uid,farm,'rip|'||brood::text||'|fixture' from reset_test_ctx union all select uid,farm,'sal|fixture' from reset_test_ctx;
insert into public.notifiche_stato(user_id,allevamento_id,notifica_chiave) select uid,farm,'riproduzione|'||brood::text||'|fixture' from reset_test_ctx union all select uid,farm,'calendario|2098-01-01|Breeding fixture|0' from reset_test_ctx union all select uid,farm,'salute|fixture' from reset_test_ctx;
create temporary table reset_test_before as select jsonb_agg(to_jsonb(s) order by s.id) subjects from public.soggetti s where allevamento_id in (select farm from reset_test_ctx);
grant select on reset_test_before to authenticated;
-- Force failure after the brood deletion, to verify transaction rollback.
create function pg_temp.reset_fail() returns trigger language plpgsql as $$begin if old.allevamento_id=(select farm from reset_test_ctx) then raise exception 'RESET_TEST_FAILURE';end if;return old;end$$;
create trigger reset_test_failure before delete on public.coppie for each row execute function pg_temp.reset_fail();
select set_config('request.jwt.claims',jsonb_build_object('sub',uid,'role','authenticated','is_anonymous',false)::text,true) from reset_test_ctx;
set local role authenticated;
do $$declare aid uuid:=(select farm from reset_test_ctx);begin
 begin perform public.ob_reset_allevamento(aid,'stagioni');raise exception 'Expected failure';
 exception when others then if sqlerrm<>'RESET_TEST_FAILURE' then raise;end if;end;
 if (select count(*) from public.riproduzione where allevamento_id=aid)<>1 or (select count(*) from public.calendario where allevamento_id=aid)<>2 then raise exception 'Partial deletion after failure';end if;
end$$;
reset role;
drop trigger reset_test_failure on public.coppie;
set local role authenticated;
do $$declare aid uuid:=(select farm from reset_test_ctx);r jsonb;begin
 begin perform public.ob_reset_allevamento(aid,'invalid');raise exception 'Invalid mode accepted';exception when others then if sqlerrm='Invalid mode accepted' then raise;end if;end;
 r:=public.ob_reset_allevamento(aid,'stagioni');
 if r->>'soggetti_conservati'<>'2' then raise exception 'Incorrect retained count';end if;
 if (select jsonb_agg(to_jsonb(s) order by id) from public.soggetti s where allevamento_id=aid) is distinct from (select subjects from reset_test_before) then raise exception 'Subjects or chicks changed';end if;
 if exists(select from public.coppie where allevamento_id=aid) or exists(select from public.riproduzione where allevamento_id=aid) or exists(select from public.stagioni_riproduttive where allevamento_id=aid) then raise exception 'Seasons not reset';end if;
 if (select count(*) from public.gabbie where allevamento_id=aid and coppia_soggetti='' and stagione_id is null)<>1 or (select count(*) from public.soggetti_foto where allevamento_id=aid)<>1 or (select count(*) from public.genealogia where allevamento_id=aid)<>1 then raise exception 'Cages/photos/pedigree changed';end if;
 if (select count(*) from public.calendario where allevamento_id=aid)<>1 or (select count(*) from public.checklist_settimanale where allevamento_id=aid)<>1 or (select count(*) from public.notifiche_stato where allevamento_id=aid)<>1 then raise exception 'Reminder cleanup incorrect';end if;
 if (select count(*) from public.salute where allevamento_id=aid)<>1 or (select count(*) from public.contabilita where allevamento_id=aid)<>1 then raise exception 'Nonbreeding data lost';end if;
 perform public.ob_reset_allevamento(aid,'completo');
end$$;
reset role;
do $$declare aid uuid:=(select farm from reset_test_ctx);t text;n bigint;begin
 for t in select c.table_name from information_schema.columns c join information_schema.tables t using(table_schema,table_name) where c.table_schema='public' and c.column_name='allevamento_id' and t.table_type='BASE TABLE' loop
 execute format('select count(*) from public.%I where allevamento_id=$1',t) into n using aid;
 if n<>0 then raise exception 'Residual rows in %',t;end if;end loop;
 if not exists(select from public.allevamenti where id=aid) then raise exception 'Farm deleted';end if;
 if (select count(*) from public.soggetti where allevamento_id=(select other_farm from reset_test_ctx))<>1 then raise exception 'Other farm changed';end if;
end$$;
-- The same farm is unavailable to a different authenticated identity.
select set_config('request.jwt.claims',jsonb_build_object('sub',gen_random_uuid(),'role','authenticated','is_anonymous',false)::text,true);
set local role authenticated;
do $$begin
 begin perform public.ob_reset_allevamento((select farm from reset_test_ctx),'completo');raise exception 'Foreign farm accepted';exception when others then if sqlerrm='Foreign farm accepted' then raise;end if;end;
end$$;
reset role;
rollback;
select 'PASS: seasons, chicks/photos/pedigree preserved, full reset, other farm isolated, invalid mode, authorization, error rollback; fixtures rolled back' result;
