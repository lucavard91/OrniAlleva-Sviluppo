-- Solo OrniAlleva-Test-Ospiti. Verifica indipendente delle scale, senza dati degli utenti.
WITH expected(code,source_id,n,proof) AS (VALUES
  ('PSITTACIDI_STANDARD', 'src:foi:psittacidi:scheda-2022', 360, '{"document":"Psittacidi_2022.pdf","sha256":"0fa08c5bc1a806c19631fecdf27c114f816cdbffceecf5fb53b029723e97ee86","page":1,"scale":[["Colore e Disegno",35],["Portamento e struttura",20],["Taglia",15],["Piumaggio",15],["Zampe dita e unghie",10],["Condizioni generali",5]],"column":"G"}'::jsonb),
  ('PSITTACIDI_CREST', 'src:foi:psittacidi:scheda-2022', 22, '{"document":"Psittacidi_2022.pdf","sha256":"0fa08c5bc1a806c19631fecdf27c114f816cdbffceecf5fb53b029723e97ee86","page":1,"scale":[["Colore e Disegno",35],["Portamento e struttura",20],["Taglia",15],["Piumaggio",10],["Ciuffo",5],["Zampe dita e unghie",10],["Condizioni generali",5]],"column":"H"}'::jsonb),
  ('A', 'src:foi:ondulato:forma-posizione-2022', 1, '{"document":"Ondulato_Forma_Posizione_2022.pdf","sha256":"cadce0c4e0494e9b50d3b742a5dd080f78c13ea2b5273c669d76ae72fbfae9bd","page":1,"scale":[["Grandezza, Forma, Proporzioni, Condizioni e Piumaggio",30],["Grandezza e forma della testa",20],["Portamento e posizione delle ali",15],["Tipo",15],["Maschera e macchie",10],["Colore",10]]}'::jsonb),
  ('B', 'src:foi:ondulato:forma-posizione-2022', 1, '{"document":"Ondulato_Forma_Posizione_2022.pdf","sha256":"cadce0c4e0494e9b50d3b742a5dd080f78c13ea2b5273c669d76ae72fbfae9bd","page":1,"scale":[["Grandezza, Forma, Proporzioni, Condizioni e Piumaggio",30],["Grandezza e forma della testa",20],["Portamento e posizione delle ali",15],["Colore",35]]}'::jsonb),
  ('C', 'src:foi:ondulato:colore-2022', 1, '{"document":"Ondulato_Colore_2022.pdf","sha256":"602b3715657feb8559eaedee37a58067a9a5fb29262bdb2b3dcc2c77cb6733ff","page":1,"scale":[["Colore",25],["Tipo",15],["Maschera",10],["Piumaggio",20],["Taglia",20],["Portamento e Condizioni generali",10]]}'::jsonb),
  ('D', 'src:foi:ondulato:colore-2022', 1, '{"document":"Ondulato_Colore_2022.pdf","sha256":"602b3715657feb8559eaedee37a58067a9a5fb29262bdb2b3dcc2c77cb6733ff","page":1,"scale":[["Colore",50],["Piumaggio",20],["Taglia",20],["Portamento e Condizioni generali",10]]}'::jsonb),
  ('E', 'src:foi:ondulato:arricciato-ciuffato-2022', 1, '{"document":"Ondulato_Colore_Arricciato_e_Ciuffati_2022.pdf","sha256":"a62ff3c5249458534cb8ebedc895b2f317fbf51f3d1b7ef5fb337de2e77077c7","page":1,"scale":[["Colore",25],["Tipo",15],["Maschera",10],["Piumaggio",10],["Ciuffo - Arricciature",20],["Taglia",15],["Portamento e Condizioni generali",5]]}'::jsonb),
  ('F', 'src:foi:ondulato:arricciato-ciuffato-2022', 1, '{"document":"Ondulato_Colore_Arricciato_e_Ciuffati_2022.pdf","sha256":"a62ff3c5249458534cb8ebedc895b2f317fbf51f3d1b7ef5fb337de2e77077c7","page":1,"scale":[["Colore",50],["Piumaggio",10],["Ciuffo - Arricciature",20],["Taglia",15],["Portamento e Condizioni generali",5]]}'::jsonb),
  ('COLORE_BIANCO_RECESSIVO', 'src:foi:canarini-colore:scheda-2026', 1, '{"document":"Canarini_di_Colore_2026.pdf","sha256":"5abd89922b54eec4f8ad8e92c9183af2e7acb5021a4e24be0e14a324d505b4b5","page":1,"scale":[["Varietà",30],["Piumaggio",20],["Proporzioni e forma",30],["Portamento",15],["Condizione e benessere",5]],"column":1,"publication":"https://www.foi.it/nuove-schede-di-giudizio"}'::jsonb),
  ('COLORE_BIANCO_DOMINANTE', 'src:foi:canarini-colore:scheda-2026', 1, '{"document":"Canarini_di_Colore_2026.pdf","sha256":"5abd89922b54eec4f8ad8e92c9183af2e7acb5021a4e24be0e14a324d505b4b5","page":1,"scale":[["Soffusioni",15],["Varietà",15],["Piumaggio",20],["Proporzioni e forma",30],["Portamento",15],["Condizione e benessere",5]],"column":2,"publication":"https://www.foi.it/nuove-schede-di-giudizio"}'::jsonb),
  ('COLORE_LIPOCROMICI', 'src:foi:canarini-colore:scheda-2026', 1, '{"document":"Canarini_di_Colore_2026.pdf","sha256":"5abd89922b54eec4f8ad8e92c9183af2e7acb5021a4e24be0e14a324d505b4b5","page":1,"scale":[["Categoria",30],["Varietà",25],["Piumaggio",15],["Proporzioni e forma",15],["Portamento",10],["Condizione e benessere",5]],"column":3,"publication":"https://www.foi.it/nuove-schede-di-giudizio"}'::jsonb),
  ('COLORE_MELANINICI_APIGMENTATI', 'src:foi:canarini-colore:scheda-2026', 1, '{"document":"Canarini_di_Colore_2026.pdf","sha256":"5abd89922b54eec4f8ad8e92c9183af2e7acb5021a4e24be0e14a324d505b4b5","page":1,"scale":[["Tipo",30],["Varietà",25],["Piumaggio",15],["Proporzioni e forma",15],["Portamento",10],["Condizione e benessere",5]],"column":4,"publication":"https://www.foi.it/nuove-schede-di-giudizio"}'::jsonb),
  ('COLORE_MELANINICI', 'src:foi:canarini-colore:scheda-2026', 1, '{"document":"Canarini_di_Colore_2026.pdf","sha256":"5abd89922b54eec4f8ad8e92c9183af2e7acb5021a4e24be0e14a324d505b4b5","page":1,"scale":[["Tipo",30],["Categoria",15],["Varietà",10],["Piumaggio",15],["Proporzioni e forma",15],["Portamento",10],["Condizione e benessere",5]],"column":5,"publication":"https://www.foi.it/nuove-schede-di-giudizio"}'::jsonb)
), scope AS (
 SELECT t.id,t.taxon_id,t.source_id,t.metadata->>'grid_code' AS code,
        t.metadata->'foi_italia_grid_block32' AS saved,
        t.organization_id='FOI' AND t.status='VERIFIED' AND s.organization_id='FOI'
        AND NOT coalesce((t.metadata->>'scale_conflict')::boolean,false) AS eligible
 FROM public.ob_judging_sheet_templates t
 LEFT JOIN public.ob_sources s ON s.id=t.source_id
 WHERE t.is_current AND t.official_sheet AND t.source_id IN ('src:foi:canarini-colore:scheda-2026','src:foi:ondulato:arricciato-ciuffato-2022','src:foi:ondulato:colore-2022','src:foi:ondulato:forma-posizione-2022','src:foi:psittacidi:scheda-2022')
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
 SELECT count(*)=393 AND count(DISTINCT taxon_id)=384 AND bool_and(ok)
   AND NOT EXISTS (SELECT FROM expected e WHERE
    (SELECT count(*) FROM checked c WHERE c.source_id=e.source_id AND c.code=e.code)<>e.n
    OR (SELECT count(DISTINCT taxon_id) FROM checked c WHERE c.source_id=e.source_id AND c.code=e.code)<>e.n)
 AS ready FROM checked
), written AS (
 UPDATE public.ob_judging_sheet_templates AS t
 SET metadata = coalesce(t.metadata,'{}'::jsonb) || jsonb_build_object('foi_italia_grid_block32',c.evidence)
 FROM checked c CROSS JOIN gate
 WHERE t.id=c.id AND gate.ready AND c.ok AND c.saved IS NULL
   AND t.metadata->'foi_italia_grid_block32' IS NULL
 RETURNING t.id
)
SELECT ready, (SELECT count(*) FROM written) AS registrate FROM gate;
