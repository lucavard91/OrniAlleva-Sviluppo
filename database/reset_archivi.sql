-- Reset selettivo: nessun soggetto o foto viene cancellato.
create or replace function public.ob_reset_archivi(p_allevamento_id uuid, p_archivi text[])
returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  v_uid uuid := auth.uid();
  v_result jsonb := '{}'::jsonb;
  v_n bigint;
  v_table text;
  v_breeding jsonb := null;
begin
  if v_uid is null then raise exception 'Accesso richiesto'; end if;
  if p_archivi is null or cardinality(p_archivi)=0 or exists(
    select 1 from unnest(p_archivi) a where a is null or a not in ('stagioni','alimentazione','salute','contabilita','contatti_allevatori')
  ) then raise exception 'Selezione archivi non valida'; end if;
  perform 1 from public.allevamenti where id=p_allevamento_id and user_id=v_uid for update;
  if not found then raise exception 'Allevamento non disponibile per questo account'; end if;
  if 'stagioni'=any(p_archivi) then
    v_breeding := public.ob_reset_allevamento(p_allevamento_id,'stagioni');
  end if;
  for v_table in select distinct a from unnest(p_archivi) a where a<>'stagioni' loop
    execute format('delete from public.%I where allevamento_id=$1 and user_id=$2',v_table) using p_allevamento_id,v_uid;
    get diagnostics v_n=row_count;
    v_result := v_result || jsonb_build_object(v_table,v_n);
  end loop;
  return jsonb_build_object('allevamento_id',p_allevamento_id,'archivi_eliminati',v_result,'reset_stagioni',v_breeding);
end;
$$;
revoke all on function public.ob_reset_archivi(uuid,text[]) from public,anon;
grant execute on function public.ob_reset_archivi(uuid,text[]) to authenticated;
