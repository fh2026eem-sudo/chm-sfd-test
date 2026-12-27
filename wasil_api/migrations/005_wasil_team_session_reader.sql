-- Isolated TEST-only read access for the Neon-authenticated team session endpoint.
-- The runtime role may SET LOCAL ROLE to this NOLOGIN role only to read its own grants.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'wasil_team_reader') THEN
    CREATE ROLE wasil_team_reader NOLOGIN;
  END IF;
END
$$;

GRANT USAGE ON SCHEMA wasil TO wasil_team_reader;
GRANT SELECT ON TABLE wasil.team_access_grants TO wasil_team_reader;
GRANT wasil_team_reader TO wasil_app;
