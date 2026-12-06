-- Allow civilians to be saved/loaded for Discord-signed-in users (no Supabase auth session).
-- These users are stored with user_id = 'discord-<discordId>'.
-- This mirrors the project's approach of not gating these tables behind Supabase auth RLS.

ALTER TABLE civilians ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "civilians_all" ON civilians;
CREATE POLICY "civilians_all" ON civilians
    FOR ALL
    USING (true)
    WITH CHECK (true);