create or replace function public.ob_chat_direct_identity(p_user_id uuid)
returns table(display_name text,email text,is_admin boolean)
language sql stable security definer set search_path='' as $$
select case when p.ruolo in ('proprietario','admin_principale','admin') then 'Amministratore'
 else coalesce(nullif(btrim(concat_ws(' ',p.nome,p.cognome)),''),case when c.ruolo in ('proprietario','admin_principale','admin') then u.email end,'Chat privata') end,
 case when c.ruolo in ('proprietario','admin_principale','admin') and p.ruolo not in ('proprietario','admin_principale','admin') then u.email else null end,
 p.ruolo in ('proprietario','admin_principale','admin')
from public.profili_utenti p join public.profili_utenti c on c.user_id=auth.uid()
join auth.users u on u.id=p.user_id
where p.user_id=p_user_id and p.user_id<>c.user_id
and c.attivo is true and c.approvato_at is not null and c.sospeso_at is null
and (c.ruolo in ('proprietario','admin_principale','admin')
 or exists(select 1 from public.ob_chat_messages m where m.room_kind='direct' and m.deleted_at is null and
 ((m.sender_id=c.user_id and m.recipient_id=p.user_id) or (m.sender_id=p.user_id and m.recipient_id=c.user_id)))
 or (p.ruolo in ('proprietario','admin_principale','admin') and p.attivo is true and p.approvato_at is not null and p.sospeso_at is null))
limit 1
$$;
revoke all on function public.ob_chat_direct_identity(uuid) from public,anon;
grant execute on function public.ob_chat_direct_identity(uuid) to authenticated;
