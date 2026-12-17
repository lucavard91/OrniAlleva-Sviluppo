begin;
create temporary table ob_chat_fixture as select gen_random_uuid() admin,gen_random_uuid() breeder,gen_random_uuid() outsider;
grant select on ob_chat_fixture to authenticated;
insert into auth.users(id,email,raw_user_meta_data,raw_app_meta_data,is_anonymous)
select admin,'fixture-'||admin||'@example.invalid',jsonb_build_object('nome','Secret','cognome','Admin','username','fixture-'||admin),'{}'::jsonb,false from ob_chat_fixture
union all select breeder,'fixture-'||breeder||'@example.invalid',jsonb_build_object('nome','Mario','cognome','Rossi','username','fixture-'||breeder),'{}'::jsonb,false from ob_chat_fixture
union all select outsider,'fixture-'||outsider||'@example.invalid',jsonb_build_object('nome','Outside','username','fixture-'||outsider),'{}'::jsonb,false from ob_chat_fixture;
update public.profili_utenti set attivo=true,approvato_at=now(),ruolo=case when user_id=(select admin from ob_chat_fixture) then 'admin' else 'utente' end where user_id in (select admin from ob_chat_fixture union all select breeder from ob_chat_fixture union all select outsider from ob_chat_fixture);
insert into public.ob_chat_messages(sender_id,recipient_id,room_kind,body) select admin,breeder,'direct','Fixture only' from ob_chat_fixture;
select set_config('request.jwt.claims',jsonb_build_object('sub',admin,'role','authenticated')::text,true) from ob_chat_fixture;
set local role authenticated;
do $$begin
 if (select nome from public.ob_chat_public_identity((select breeder from ob_chat_fixture))) is distinct from 'Mario' then raise exception 'Outgoing-only recipient name missing';end if;
 if (select email from public.profili_utenti where user_id=(select breeder from ob_chat_fixture)) is null then raise exception 'Admin cannot see recipient email';end if;
end$$;
reset role;
select set_config('request.jwt.claims',jsonb_build_object('sub',breeder,'role','authenticated')::text,true) from ob_chat_fixture;
set local role authenticated;
do $$begin
 if (select nome from public.ob_chat_public_identity((select admin from ob_chat_fixture))) is distinct from 'Amministratore OrniAlleva' then raise exception 'Admin alias missing';end if;
 if exists(select from public.ob_chat_public_identity((select admin from ob_chat_fixture)) where cognome is not null or nome_allevamento is not null or specie is not null) then raise exception 'Private identity leaked';end if;
 if exists(select from public.profili_utenti where user_id=(select admin from ob_chat_fixture)) then raise exception 'Admin private profile leaked';end if;
end$$;
reset role;
select set_config('request.jwt.claims',jsonb_build_object('sub',outsider,'role','authenticated')::text,true) from ob_chat_fixture;
set local role authenticated;
do $$begin if exists(select from public.ob_chat_public_identity((select breeder from ob_chat_fixture))) then raise exception 'Unrelated private identity leaked';end if;end$$;
reset role;
select 'PASS outgoing-only recipient, admin email permissions, admin alias, unrelated user isolation' result;
rollback;