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
