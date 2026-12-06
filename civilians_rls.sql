-- Allow civilians to be saved/loaded for Discord-signed-in users (no Supabase auth session).
-- The civilians.user_id column is UUID, so Discord users are stored via a text discord_id column
-- using the raw Discord user ID (e.g. "1462256349298692267").

-- 1) Add the discord_id column used to key Discord-created civilians.
ALTER TABLE civilians ADD COLUMN IF NOT EXISTS discord_id TEXT;

-- 2) user_id must be nullable so Discord-created rows (which have no Supabase auth user) can save.
ALTER TABLE civilians ALTER COLUMN user_id DROP NOT NULL;

-- 3) Don't gate these rows behind Supabase auth RLS (matches the project's approach).
ALTER TABLE civilians ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "civilians_all" ON civilians;
CREATE POLICY "civilians_all" ON civilians
    FOR ALL
    USING (true)
    WITH CHECK (true);