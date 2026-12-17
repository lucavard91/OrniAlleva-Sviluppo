-- Prepared in development only. No email is sent by this migration.
-- Delivery worker must use an authenticated server-side mail provider.
create schema if not exists ob_mail_private;
revoke all on schema ob_mail_private from public, anon, authenticated;
create table ob_mail_private.account_events (
  user_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null check(event_type in ('registration_received','account_activated')),
  created_at timestamptz not null default now(),
  sent_at timestamptz,
  primary key(user_id,event_type)
);
alter table ob_mail_private.account_events enable row level security;
revoke all on table ob_mail_private.account_events from public, anon, authenticated;
create function ob_mail_private.enqueue_account_event()
returns trigger language plpgsql security definer set search_path='' as $$
begin
  if not exists(select 1 from auth.users u where u.id=new.user_id and not coalesce(u.is_anonymous,false) and nullif(btrim(u.email),'') is not null) then
    return new;
  end if;
  if tg_op='INSERT' then
    if new.approvato_at is null and new.attivo is not true then
      insert into ob_mail_private.account_events(user_id,event_type)
      values(new.user_id,'registration_received') on conflict do nothing;
    end if;
  elsif new.attivo is true and new.approvato_at is not null and new.sospeso_at is null
    and (old.attivo is distinct from true or old.approvato_at is null or old.sospeso_at is not null) then
    insert into ob_mail_private.account_events(user_id,event_type)
    values(new.user_id,'account_activated') on conflict do nothing;
  end if;
  return new;
end;
$$;
revoke all on function ob_mail_private.enqueue_account_event() from public, anon, authenticated;
create trigger ob_mail_account_registration after insert on public.profili_utenti
for each row execute function ob_mail_private.enqueue_account_event();
create trigger ob_mail_account_activation after update of attivo,approvato_at,sospeso_at on public.profili_utenti
for each row execute function ob_mail_private.enqueue_account_event();

-- Worker queue: service-role only; no email addresses persisted in the queue.
alter table ob_mail_private.account_events add column lease_until timestamptz, add column lease_id uuid, add column attempts integer not null default 0, add column next_attempt_at timestamptz not null default now();
create function public.ob_account_mail_claim(p_limit integer default 10)
returns table(user_id uuid,event_type text,email text,nome text,lease_id uuid)
language plpgsql security definer set search_path='' as $$
begin
 if auth.role() is distinct from 'service_role' then raise exception 'Not authorized'; end if;
 return query
 with picked as (
 select e.user_id,e.event_type from ob_mail_private.account_events e
 join auth.users u on u.id=e.user_id join public.profili_utenti p on p.user_id=e.user_id
 where e.sent_at is null and e.next_attempt_at<=now() and (e.lease_until is null or e.lease_until<now()) and e.attempts<8
 and u.email is not null
 and (e.event_type='registration_received' or (u.email_confirmed_at is not null and p.attivo is true and p.approvato_at is not null and p.sospeso_at is null and (p.illimitato is true or p.scadenza is null or p.scadenza>=current_date)))
 and (e.event_type='registration_received' or not exists(select 1 from ob_mail_private.account_events prev where prev.user_id=e.user_id and prev.event_type='registration_received' and prev.sent_at is null))
 order by e.created_at limit greatest(1,least(coalesce(p_limit,10),25)) for update of e skip locked
 ), claimed as (
 update ob_mail_private.account_events e set lease_until=now()+interval '2 minutes',lease_id=gen_random_uuid(),attempts=e.attempts+1 from picked k where e.user_id=k.user_id and e.event_type=k.event_type returning e.user_id,e.event_type,e.lease_id
 )
 select k.user_id,k.event_type,u.email::text,p.nome::text,k.lease_id from claimed k join auth.users u on u.id=k.user_id join public.profili_utenti p on p.user_id=k.user_id;
end$$;
revoke all on function public.ob_account_mail_claim(integer) from public,anon,authenticated;
grant execute on function public.ob_account_mail_claim(integer) to service_role;
create function public.ob_account_mail_finish(p_user_id uuid,p_event_type text,p_lease_id uuid,p_sent boolean)
returns boolean language plpgsql security definer set search_path='' as $$
begin
 if auth.role() is distinct from 'service_role' then raise exception 'Not authorized';end if;
 update ob_mail_private.account_events e set sent_at=case when p_sent then now() else e.sent_at end,lease_until=null,lease_id=null,next_attempt_at=now()+interval '15 minutes' where e.user_id=p_user_id and e.event_type=p_event_type and e.lease_id=p_lease_id and e.sent_at is null;
 return found;
end$$;
revoke all on function public.ob_account_mail_finish(uuid,text,uuid,boolean) from public,anon,authenticated;
grant execute on function public.ob_account_mail_finish(uuid,text,uuid,boolean) to service_role;
