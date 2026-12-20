-- The app already reads the same data through the underlying tables and safety view.
-- Preserve the invoker's row filters. Never grant access to anon.
DO $guard$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_class WHERE oid='public.ob_app_genetic_catalog_v1'::regclass
      AND 'security_invoker=true'=ANY(reloptions)
      AND NOT has_table_privilege('anon', oid, 'SELECT')
  ) OR EXISTS (
    SELECT 1 FROM unnest(ARRAY['public.ob_taxa','public.ob_mutations','public.ob_global_genetic_safety_v1']) AS t
    WHERE NOT has_table_privilege('authenticated', t, 'SELECT')
  ) THEN RAISE EXCEPTION 'Review catalog access before enabling this view'; END IF;
  GRANT SELECT ON public.ob_app_genetic_catalog_v1 TO authenticated;
END $guard$;
