-- OrniAlleva MASTER FOI 100 / 2026-12-24
-- Read-only database regression for both environments; not an end-to-end UI test.
-- Static approximation of index.html v3092OfficialTemplate / v3092OfficialCriteria.
-- Song scoring is not required to sum to 100. Field IDs, not nullable field_code,
-- identify individual judgement entries in the current frontend.
WITH f AS (
  SELECT template_id,
    count(*) FILTER (WHERE numeric_field IS DISTINCT FROM false) AS n,
    count(*) FILTER (WHERE numeric_field IS DISTINCT FROM false AND
      (official_max IS NULL OR official_max <= 0 OR nullif(btrim(criterion_name),'') IS NULL)) AS invalid,
    count(DISTINCT lower(btrim(criterion_name))) FILTER (WHERE numeric_field IS DISTINCT FROM false) AS unique_names,
    sum(official_max) FILTER (WHERE numeric_field IS DISTINCT FROM false) AS total
  FROM ob_judging_sheet_fields GROUP BY template_id
), a AS (
  SELECT t.*, coalesce(f.n,0) AS n, coalesce(f.invalid,0) AS invalid,
    coalesce(f.unique_names,0) AS unique_names, f.total
  FROM ob_judging_sheet_templates t LEFT JOIN f ON f.template_id=t.id
  WHERE t.is_current AND t.official_sheet
)
SELECT count(*) AS official_current,
  count(*) FILTER (WHERE source_id IS NULL) AS missing_source,
  count(*) FILTER (WHERE organization_id='FOI' AND status='VERIFIED' AND source_id IS NOT NULL
    AND coalesce(metadata->>'scale_conflict','false')<>'true'
    AND n>0 AND invalid=0 AND n=unique_names
    AND (metadata->>'score_kind'='song' OR total=100)
    AND (coalesce(metadata->>'criteria_count','0') IN ('0','') OR metadata->>'criteria_count'=n::text)
  ) AS passes_static_resolver_gate,
  count(*) FILTER (WHERE metadata->>'score_kind'='song') AS song_templates,
  (SELECT count(*) FROM ob_global_genetic_research_pending) AS genetic_pending,
  (SELECT count(*) FROM ob_app_genetic_catalog_v1 WHERE previsione_autorizzata) AS genetic_authorized
FROM a;
-- Executed on 2026-12-24, after database-only reconciliation:
-- Sviluppo: 576 official current, 0 missing source, 576 static pass, 4 song, 0 pending, 637 authorized.
-- Clienti: 577 official current, 1 missing source (Bossu Belga; inactive in development),
-- 576 static pass, 4 song, 0 pending, 637 authorized.
-- Clienti: 14 stale queue entries reconciled (11 existing runtime, 3 documented not calculable);
-- existing calculation authorizations unchanged, no new scientific validation claimed.
-- Gloster Fancy and Salentino source references restored in Clienti from matching development records.
-- This does not verify every external standard, subject route, browser interaction,
-- actual score persistence, genealogical UI, or historical scores.
