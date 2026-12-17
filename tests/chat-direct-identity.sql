begin;
create temporary table ob_identity_fixture as select gen_random_uuid() a,gen_random_uuid() b,gen_random_uuid() c;
grant select on ob_identity_fixture to authenticated;
insert into auth.users(id,email,raw_user_meta_data,raw_app_meta_data,is_anonymous)
select a,'fixture-'||a||'@example.invalid',jsonb_build_object('nome','Nome amministratore','username','f'||left(replace(a::text,'-',''),16)),'{}'::jsonb,false from ob_identity_fixture
union all select b,'fixture-'||b||'@example.invalid',jsonb_build_object('nome','Nome utente','cognome','Test','username','f'||left(replace(b::text,'-',''),16)),'{}'::jsonb,false from ob_identity_fixture
union all select c,'fixture-'||c||'@example.invalid',jsonb_build_object('nome','Estraneo','username','f'||left(replace(c::text,'-',''),16)),'{}'::jsonb,false from ob_identity_fixture;
update public.profili_utenti set attivo=true,approvato_at=now(),ruolo=case when user_id=(select a from ob_identity_fixture) then 'admin' else 'utente' end where user_id in (select a from ob_identity_fixture union select b from ob_identity_fixture union select c from ob_identity_fixture);
insert into public.ob_chat_messages(sender_id,recipient_id,room_kind,body) select a,b,'direct','Fixture' from ob_identity_fixture;
select set_config('request.jwt.claims',jsonb_build_object('sub',a,'role','authenticated')::text,true) from ob_identity_fixture;
set local role authenticated;
do $$declare x record;begin select * into x from public.ob_chat_direct_identity((select b from ob_identity_fixture));if x.display_name is distinct from 'Nome utente Test' or x.email is distinct from ('fixture-'||(select b from ob_identity_fixture)||'@example.invalid') or x.is_admin is distinct from false then raise exception 'Admin identity incorrect';end if;end$$;
reset role;
select set_config('request.jwt.claims',jsonb_build_object('sub',b,'role','authenticated')::text,true) from ob_identity_fixture;
set local role authenticated;
do $$declare x record;begin select * into x from public.ob_chat_direct_identity((select a from ob_identity_fixture));if x.display_name is distinct from 'Amministratore' or x.email is not null or x.is_admin is distinct from true then raise exception 'Admin mask incorrect';end if;if exists(select from public.ob_chat_direct_identity((select c from ob_identity_fixture))) then raise exception 'Unrelated profile visible';end if;end$$;
reset role;
select 'PASS identity, administrator alias, email restricted, unrelated user blocked' result;
rollback;