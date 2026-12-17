CREATE OR REPLACE FUNCTION public.ob_chat_direct_identity(p_user_id uuid)
 RETURNS TABLE(display_name text, email text, is_admin boolean)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
select case when p.ruolo in ('proprietario','admin_principale','admin') then 'Amministratore'
 else coalesce(nullif(btrim(concat_ws(' ',p.nome,p.cognome)),''),case when c.ruolo in ('proprietario','admin_principale','admin') then u.email end,'Chat privata') end,
 case when c.ruolo in ('proprietario','admin_principale','admin') and p.ruolo not in ('proprietario','admin_principale','admin') then u.email else null end,
 p.ruolo in ('proprietario','admin_principale','admin')
from public.profili_utenti p join public.profili_utenti c on c.user_id=auth.uid()
join auth.users u on u.id=p.user_id
where p.user_id=p_user_id and p.user_id<>c.user_id
and c.attivo is true and (c.approvato_at is not null or c.ruolo='proprietario') and c.sospeso_at is null
and (c.ruolo in ('proprietario','admin_principale','admin')
 or exists(select 1 from public.ob_chat_messages m where m.room_kind='direct' and m.deleted_at is null and
 ((m.sender_id=c.user_id and m.recipient_id=p.user_id) or (m.sender_id=p.user_id and m.recipient_id=c.user_id)))
 or (p.ruolo in ('proprietario','admin_principale','admin') and p.attivo is true and (p.approvato_at is not null or p.ruolo='proprietario') and p.sospeso_at is null))
limit 1
$function$;
revoke all on function public.ob_chat_direct_identity(uuid) from public,anon;
grant execute on function public.ob_chat_direct_identity(uuid) to authenticated;

CREATE OR REPLACE FUNCTION public.ob_chat_public_identity(p_user_id uuid)
 RETURNS TABLE(nome text, cognome text, nome_allevamento text, specie text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
select
 case when p.ruolo in ('proprietario','admin_principale','admin') then 'Amministratore OrniAlleva' else p.nome end,
 case when p.ruolo in ('proprietario','admin_principale','admin') then null else p.cognome end,
 case when p.ruolo in ('proprietario','admin_principale','admin') then null else (select a.nome from public.allevamenti a where a.user_id=p.user_id and a.attivo=true order by a.created_at asc limit 1) end,
 case when p.ruolo in ('proprietario','admin_principale','admin') then null else (select a.specie_principale from public.allevamenti a where a.user_id=p.user_id and a.attivo=true order by a.created_at asc limit 1) end
from public.profili_utenti p
where p.user_id=p_user_id and auth.uid() is not null
 and exists (select 1 from public.profili_utenti caller where caller.user_id=auth.uid() and caller.attivo is true and (caller.approvato_at is not null or caller.ruolo='proprietario') and caller.sospeso_at is null)
 and exists (select 1 from public.ob_chat_messages m where m.deleted_at is null and (
   (m.room_kind='general' and m.sender_id=p_user_id)
   or (m.room_kind='direct' and ((m.sender_id=auth.uid() and m.recipient_id=p_user_id) or (m.recipient_id=auth.uid() and m.sender_id=p_user_id)))
 )) limit 1
$function$;
revoke all on function public.ob_chat_public_identity(uuid) from public,anon;
grant execute on function public.ob_chat_public_identity(uuid) to authenticated;
