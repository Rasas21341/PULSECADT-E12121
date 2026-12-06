-- Allow civilians to be saved/loaded for Discord-signed-in users (no Supabase auth session).
-- The civilians.user_id column is UUID, so Discord users are stored via a text discord_id column
-- using the raw Discord user ID (e.g. "1462256349298692267").

ALTER TABLE civilians ADD COLUMN IF NOT EXISTS discord_id TEXT;

-- This mirrors the project's approach of not gating these tables behind Supabase auth RLS.
ALTER TABLE civilians ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "civilians_all" ON civilians;
CREATE POLICY "civilians_all" ON civilians
    FOR ALL
    USING (true)
    WITH CHECK (true);