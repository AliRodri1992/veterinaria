-- This file runs only in an isolated Compose test database.
\set ON_ERROR_STOP on
BEGIN;
CREATE ROLE vet_grant_spec NOLOGIN;
\set runtime_role vet_grant_spec
\ir runtime.sql
CREATE TABLE public.security_grant_probe (id bigserial PRIMARY KEY);
SET LOCAL ROLE vet_grant_spec;
INSERT INTO public.security_grant_probe DEFAULT VALUES;
SELECT id FROM public.languages LIMIT 1;
DO $$
BEGIN
  IF has_schema_privilege('public', 'CREATE')
      OR has_table_privilege('public.schema_migrations', 'DELETE')
      OR has_table_privilege('public.languages', 'TRUNCATE') THEN
    RAISE EXCEPTION 'Unexpected runtime privileges';
  END IF;
END
$$;
ROLLBACK;
