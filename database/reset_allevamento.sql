-- Sviluppo only. Atomic reset; the caller's RLS policies remain in force.
create or replace function public.ob_reset_allevamento(p_allevamento_id uuid, p_modalita text)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_calendar_ids uuid[];
  v_calendar_keys text[];
  v_subjects bigint;
  v_pairs bigint;
  v_broods bigint;
  v_seasons bigint;
begin
  if v_uid is null then raise exception 'Accedi prima di eseguire il reset.'; end if;
  if p_modalita is null or p_modalita not in ('stagioni','completo') then
    raise exception 'Scegli reset stagioni oppure reset completo.';
  end if;
  perform 1 from public.allevamenti where id=p_allevamento_id and user_id=v_uid for update;
  if not found then raise exception 'Allevamento non disponibile per questo account.'; end if;

  select count(*) into v_subjects from public.soggetti where allevamento_id=p_allevamento_id;
  select count(*) into v_pairs from public.coppie where allevamento_id=p_allevamento_id;
  select count(*) into v_broods from public.riproduzione where allevamento_id=p_allevamento_id;
  select count(*) into v_seasons from public.stagioni_riproduttive where allevamento_id=p_allevamento_id;

  select coalesce(array_agg(c.id),'{}'::uuid[]),
    coalesce(array_agg('calendario|'||c.data::text||'|'||c.evento||'|'),'{}'::text[])
    into v_calendar_ids,v_calendar_keys
  from public.calendario c where c.allevamento_id=p_allevamento_id
    and (p_modalita='completo' or lower(btrim(c.categoria))='riproduzione'
      or c.coppia_id in (select id from public.coppie where allevamento_id=p_allevamento_id));
  delete from public.calendario where allevamento_id=p_allevamento_id and id=any(v_calendar_ids);
  delete from public.checklist_settimanale where allevamento_id=p_allevamento_id
    and (p_modalita='completo' or task_key like 'rip|%'
      or exists(select 1 from unnest(v_calendar_ids) c(id) where task_key like 'cal|'||c.id::text||'|%'));
  delete from public.notifiche_stato where allevamento_id=p_allevamento_id
    and (p_modalita='completo' or notifica_chiave like 'riproduzione|%'
      or exists(select 1 from unnest(v_calendar_keys) c(prefix) where starts_with(notifica_chiave,c.prefix)));

  if p_modalita='stagioni' then
    -- Keep cages and their subject assignments; unlink deleted breeding pairs.
    update public.gabbie g set coppia_soggetti=''
    where g.allevamento_id=p_allevamento_id and exists (
      select 1 from public.coppie c where c.allevamento_id=p_allevamento_id
      and nullif(lower(btrim(c.codice)),'')=lower(btrim(g.coppia_soggetti)));
    update public.gabbie set stagione_id=null where allevamento_id=p_allevamento_id and stagione_id is not null;
  end if;
  delete from public.riproduzione where allevamento_id=p_allevamento_id;
  delete from public.coppie where allevamento_id=p_allevamento_id;
  delete from public.stagioni_riproduttive where allevamento_id=p_allevamento_id;

  if p_modalita='completo' then
    delete from public.foi_valutazioni_dettagli where valutazione_id in
      (select id from public.foi_valutazioni where allevamento_id=p_allevamento_id);
    delete from public.foi_valutazioni where allevamento_id=p_allevamento_id;
    delete from public.schede_giudizio where allevamento_id=p_allevamento_id;
    delete from public.soggetti_foto where allevamento_id=p_allevamento_id;
    delete from public.genealogia where allevamento_id=p_allevamento_id;
    delete from public.alimentazione where allevamento_id=p_allevamento_id;
    delete from public.salute where allevamento_id=p_allevamento_id;
    delete from public.anellini where allevamento_id=p_allevamento_id;
    delete from public.contabilita where allevamento_id=p_allevamento_id;
    delete from public.contatti_allevatori where allevamento_id=p_allevamento_id;
    -- Subject evaluations, genetic states and cage links cascade through their FKs.
    delete from public.soggetti where allevamento_id=p_allevamento_id;
    delete from public.gabbie where allevamento_id=p_allevamento_id;
  end if;
  return jsonb_build_object('allevamento_id',p_allevamento_id,'modalita',p_modalita,
    'soggetti_conservati',case when p_modalita='stagioni' then v_subjects else 0 end,
    'coppie_eliminate',v_pairs,'covate_eliminate',v_broods,'stagioni_eliminate',v_seasons,
    'calendario_eliminato',to_jsonb(v_calendar_ids),'notifiche_calendario_eliminate',to_jsonb(v_calendar_keys));
end;
$$;
revoke all on function public.ob_reset_allevamento(uuid,text) from public, anon;
grant execute on function public.ob_reset_allevamento(uuid,text) to authenticated;
