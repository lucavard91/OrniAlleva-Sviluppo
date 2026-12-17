-- Execute with schema and account-email-events fixture inside a rollback-only transaction.
select set_config('request.jwt.claims','{"role":"service_role"}',true);
set local role service_role;
do $$declare x record;begin
 select * into x from public.ob_account_mail_claim(10);
 if x.event_type is distinct from 'registration_received' then raise exception 'Registration not first';end if;
 if exists(select from public.ob_account_mail_claim(10)) then raise exception 'Duplicate lease';end if;
 if not public.ob_account_mail_finish(x.user_id,x.event_type,x.lease_id,true) then raise exception 'Finish failed';end if;
 if exists(select from public.ob_account_mail_claim(10)) then raise exception 'Activation before address verification';end if;
end$$;
reset role;
update auth.users set email_confirmed_at=now() where id in (select user_id from ob_mail_private.account_events);
set local role service_role;
do $$declare x record;begin select * into x from public.ob_account_mail_claim(10);if x.event_type is distinct from 'account_activated' then raise exception 'Activation not queued';end if;if not public.ob_account_mail_finish(x.user_id,x.event_type,x.lease_id,true) then raise exception 'Finish failed';end if;if exists(select from public.ob_account_mail_claim(10)) then raise exception 'Duplicate mail';end if;end$$;
reset role;
select 'PASS worker claim, mail order, verified address, finish, duplicate lease' result;