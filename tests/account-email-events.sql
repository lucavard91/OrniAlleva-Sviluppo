-- Run with migration in one rollback-only transaction.
-- Synthetic auth and profile; never delivers email.
do $$
declare u uuid:=gen_random_uuid(); n int;
begin
 insert into auth.users(id,email,raw_user_meta_data,raw_app_meta_data,is_anonymous)
 values(u,'fixture-'||u::text||'@example.invalid',jsonb_build_object('nome','Fixture','username','f'||left(replace(u::text,'-',''),16)),'{}',false);
 if (select count(*) from ob_mail_private.account_events where user_id=u and event_type='registration_received')<>1 then raise exception 'Registration event missing';end if;
 if exists(select from ob_mail_private.account_events where user_id=u and event_type='account_activated') then raise exception 'Premature activation event';end if;
 update public.profili_utenti set attivo=true,approvato_at=now(),sospeso_at=null,prova_gratuita=true,prova_gratuita_inizio=current_date,prova_gratuita_fine=(current_date+interval '1 month')::date,scadenza=(current_date+interval '1 month')::date where user_id=u;
 if (select count(*) from ob_mail_private.account_events where user_id=u and event_type='account_activated')<>1 then raise exception 'Activation event missing';end if;
 update public.profili_utenti set attivo=false,sospeso_at=now() where user_id=u;
 update public.profili_utenti set attivo=true,sospeso_at=null where user_id=u;
 update public.profili_utenti set approvato_at=now() where user_id=u;
 select count(*) into n from ob_mail_private.account_events where user_id=u;
 if n<>2 then raise exception 'Duplicate events';end if;
 if has_table_privilege('authenticated','ob_mail_private.account_events','SELECT') or has_table_privilege('anon','ob_mail_private.account_events','SELECT') then raise exception 'Queue exposed';end if;
end$$;
select 'PASS registration, activation, duplicate prevention, private queue' result;
