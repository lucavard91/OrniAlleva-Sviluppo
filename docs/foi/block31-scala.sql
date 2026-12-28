-- Solo OrniAlleva-Test-Ospiti. Verifica indipendente delle scale, senza dati degli utenti.
WITH expected(code,source_id,n,proof) AS (VALUES
  ('EFI_STANDARD', 'src:foi:efi:scheda-2026-09-07', 71, '{"document":"EFI_Estrildidi_Fringillidi_Ibridi_2026_09_07.pdf","sha256":"96ccb99dbd0d8c15bf9b7ef30805cc090f67d922784890663d6a64a77e2ca3e3","page":1,"scale":[["Struttura",25],["Colore",25],["Disegno",25],["Piumaggio",15],["Portamento - Condizioni",10]],"publication":"https://www.foi.it/news/nuova-scheda-di-giudizio-efi.html","published_on":"2026-09-07","prior_form":"EFI_2026.pdf","prior_max_feathers":10}'::jsonb),
  ('EFI_WHITE', 'src:foi:efi:scheda-2026-09-07', 71, '{"document":"EFI_Estrildidi_Fringillidi_Ibridi_2026_09_07.pdf","sha256":"96ccb99dbd0d8c15bf9b7ef30805cc090f67d922784890663d6a64a77e2ca3e3","page":1,"scale":[["Struttura",25],["Colore e Disegno",50],["Piumaggio",15],["Portamento - Condizioni",10]],"publication":"https://www.foi.it/news/nuova-scheda-di-giudizio-efi.html","published_on":"2026-09-07","prior_form":"EFI_2026.pdf","prior_max_feathers":10}'::jsonb)
), scope AS (
 SELECT t.id,t.taxon_id,t.source_id,t.metadata->>'grid_code' AS code,
        t.metadata->'foi_italia_grid_block31' AS saved,
        t.organization_id='FOI' AND t.status='VERIFIED' AND s.organization_id='FOI'
        AND NOT coalesce((t.metadata->>'scale_conflict')::boolean,false) AS eligible
 FROM public.ob_judging_sheet_templates t
 LEFT JOIN public.ob_sources s ON s.id=t.source_id
 WHERE t.is_current AND t.official_sheet AND t.source_id IN ('src:foi:efi:scheda-2026-09-07')
), measured AS (
 SELECT t.id, count(*) fields, sum(f.official_max) total,
        count(DISTINCT f.sort_order)=count(*) AND bool_and(f.numeric_field IS TRUE AND f.required IS TRUE) AS ok,
        jsonb_agg(jsonb_build_array(f.criterion_name,f.official_max) ORDER BY f.sort_order) scale
 FROM scope t JOIN public.ob_judging_sheet_fields f ON f.template_id=t.id GROUP BY t.id
), checked AS (
 SELECT t.*,m.fields,
        (t.eligible AND m.ok AND m.total=100 AND m.scale=e.proof->'scale') IS TRUE AS ok,
        e.proof || jsonb_build_object('state','FOI_PRINTED_SCALE_CHECKED','code',e.code,
          'checked_on','2026-12-28','scope','PRINTED_GRID_ONLY','category_verified',false,
          'individual_standard_verified',false,'index_url','https://www.foi.it/schede-di-giudizio') AS evidence
 FROM scope t LEFT JOIN measured m ON m.id=t.id LEFT JOIN expected e USING(code,source_id)
), gate AS (
 SELECT count(*)=142 AND count(DISTINCT taxon_id)=71 AND bool_and(ok)
   AND NOT EXISTS (SELECT FROM expected e WHERE
    (SELECT count(*) FROM checked c WHERE c.source_id=e.source_id AND c.code=e.code)<>e.n
    OR (SELECT count(DISTINCT taxon_id) FROM checked c WHERE c.source_id=e.source_id AND c.code=e.code)<>e.n)
 AS ready FROM checked
), written AS (
 UPDATE public.ob_judging_sheet_templates AS t
 SET metadata = coalesce(t.metadata,'{}'::jsonb) || jsonb_build_object('foi_italia_grid_block31',c.evidence)
 FROM checked c CROSS JOIN gate
 WHERE t.id=c.id AND gate.ready AND c.ok AND c.saved IS NULL
   AND t.metadata->'foi_italia_grid_block31' IS NULL
 RETURNING t.id
)
SELECT ready, (SELECT count(*) FROM written) AS registrate FROM gate;
