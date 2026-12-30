-- Sola lettura. Usa il medesimo filtro delle fonti italiane applicato da obItalianStandardAllowed.
WITH documenti AS (
 SELECT v.taxon_id,count(*) AS n
 FROM public.ob_standard_versions v JOIN public.ob_sources s ON s.id=v.source_id
 WHERE v.is_current AND v.status IS DISTINCT FROM 'SUPERSEDED' AND s.organization_id='FOI'
 AND v.metadata#>>'{foi_italia_review,state}' IN ('FOI_SOURCE_REVIEW_REQUIRED','FOI_VIGENTE_VERIFICATO')
 GROUP BY v.taxon_id
), aperte AS (
 SELECT t.id,t.scientific_name AS nome,t.group_code AS settore
 FROM public.ob_taxa t LEFT JOIN documenti d ON d.taxon_id=t.id WHERE t.active AND d.n IS NULL
), schede AS (
 SELECT a.*,g.id AS scheda,g.metadata->>'grid_code' AS codice,
 g.metadata->'foi_italia_scope_block43' AS indice,
 CASE a.settore WHEN 'EFI' THEN g.metadata->'foi_italia_efi_scope60'
 WHEN 'PSITTACIFORMI' THEN g.metadata->'foi_italia_op_scope58' END AS esito,
 CASE a.settore WHEN 'EFI' THEN g.metadata->'foi_italia_efi_group54'
 WHEN 'PSITTACIFORMI' THEN g.metadata->'foi_italia_op_scope58' END AS gare,
 g.metadata->'foi_italia_organetto_block49' AS storico
 FROM aperte a LEFT JOIN public.ob_judging_sheet_templates g ON g.taxon_id=a.id
 AND g.is_current AND g.official_sheet AND g.status='VERIFIED' AND g.organization_id='FOI'
), controllo AS (
 SELECT id,settore,count(scheda) AS griglie,
 count(DISTINCT esito)=1 AND count(DISTINCT codice)=CASE settore WHEN 'EFI' THEN 2 ELSE 1 END
 AND count(scheda)=CASE settore WHEN 'EFI' THEN 2 ELSE 1 END
 AND count(DISTINCT coalesce(indice,'null'))=1 AND count(DISTINCT coalesce(gare,'null'))=1
 AND bool_and(coalesce(esito->>'taxon_id'=id::text AND esito->>'scientific'=nome
 AND esito->>'issuer'='FOI' AND esito->'standard_confirmed'='false'::jsonb
 AND esito->'category_confirmed'='false'::jsonb
 AND (indice IS NULL OR (indice->>'taxon_id'=id::text AND indice->>'scientific_name'=nome
      AND indice->'standard_confirmed'='false'::jsonb))
 AND ((gare IS NOT NULL AND gare->>'taxon_id'=id::text AND gare->>'scientific'=nome
      AND gare->'standard_confirmed'='false'::jsonb AND gare->>'season'='2026')
      OR (gare IS NULL AND nome='Acanthis flammea' AND storico->>'taxon_id'=id::text
      AND storico->'standard_confirmed'='false'::jsonb)),false)) AS coerente,
 max(esito->>'state') AS stato,max(indice->>'section') AS sezione,
 coalesce(max(jsonb_array_length(gare->'refs')),0) AS rinvii
 FROM schede GROUP BY id,settore
), totali AS (
 SELECT count(*) AS aperte,count(*) FILTER(WHERE coerente IS NOT TRUE) AS errori,sum(griglie)::int AS griglie,
 count(*) FILTER(WHERE settore='PSITTACIFORMI') AS op,count(*) FILTER(WHERE settore='EFI') AS efi,
 count(*) FILTER(WHERE settore='EFI' AND sezione IN ('F','E','T')) AS efi_nell_indice,
 count(*) FILTER(WHERE sezione='OP' AND stato='SOLO_ECHO') AS echo,
 count(*) FILTER(WHERE stato='OMISSIONE_EDIZIONE') AS omissioni,
 count(*) FILTER(WHERE stato='RANGO_DIVERSO') AS rango,
 count(*) FILTER(WHERE stato='GRAFIA_DA_VERIFICARE') AS grafia,
 count(*) FILTER(WHERE stato='CITAZIONE_INDIRETTA') AS citazioni,
 count(*) FILTER(WHERE stato='RICERCA_APERTA') AS ricerca,
 count(*) FILTER(WHERE rinvii>0) AS con_rinvii,sum(rinvii)::int AS rinvii
 FROM controllo
)
SELECT aperte=338 AND errori=0 AND griglie=379 AND op=297 AND efi=41 AND efi_nell_indice=22
 AND echo=1 AND omissioni=12 AND rango=3 AND grafia=1 AND citazioni=5 AND ricerca=316
 AND con_rinvii=178 AND rinvii=451 AS ok,* FROM totali;
