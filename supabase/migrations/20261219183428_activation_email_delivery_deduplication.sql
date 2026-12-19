create table public.ob_activation_email_deliveries (
 user_id uuid not null references auth.users(id) on delete cascade,
 approved_at timestamptz not null,
 status text not null check (status in ('sending','sent','failed','uncertain')),
 attempt_id uuid not null default gen_random_uuid(),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 primary key(user_id, approved_at)
);
alter table public.ob_activation_email_deliveries enable row level security;
revoke all on table public.ob_activation_email_deliveries from public, anon, authenticated;
grant select, insert, update on table public.ob_activation_email_deliveries to service_role;
