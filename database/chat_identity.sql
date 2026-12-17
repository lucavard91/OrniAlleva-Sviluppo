create or replace function public.ob_chat_public_identity(p_user_id uuid)
returns table(nome text,cognome text,nome_allevamento text,specie text)
language sql stable security definer set search_path='' as $$
select
 case when p.ruolo in ('proprietario','admin_principale','admin') then 'Amministratore OrniAlleva' else p.nome end,
 case when p.ruolo in ('proprietario','admin_principale','admin') then null else p.cognome end,
 case when p.ruolo in ('proprietario','admin_principale','admin') then null else (select a.nome from public.allevamenti a where a.user_id=p.user_id and a.attivo=true order by a.created_at asc limit 1) end,
 case when p.ruolo in ('proprietario','admin_principale','admin') then null else (select a.specie_principale from public.allevamenti a where a.user_id=p.user_id and a.attivo=true order by a.created_at asc limit 1) end
from public.profili_utenti p
where p.user_id=p_user_id and auth.uid() is not null
 and exists (select 1 from public.profili_utenti caller where caller.user_id=auth.uid() and caller.attivo is true and caller.approvato_at is not null and caller.sospeso_at is null)
 and exists (select 1 from public.ob_chat_messages m where m.deleted_at is null and (
   (m.room_kind='general' and m.sender_id=p_user_id)
   or (m.room_kind='direct' and ((m.sender_id=auth.uid() and m.recipient_id=p_user_id) or (m.recipient_id=auth.uid() and m.sender_id=p_user_id)))
 )) limit 1
$$;
revoke all on function public.ob_chat_public_identity(uuid) from public,anon;
grant execute on function public.ob_chat_public_identity(uuid) to authenticated;
