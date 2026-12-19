-- ============================================
-- Fix: Allow deleting communities by cascading to related records
-- ============================================

-- Enable RLS on communities table
ALTER TABLE communities ENABLE ROW LEVEL SECURITY;

-- Allow all authenticated users full access (including DELETE)
DROP POLICY IF EXISTS "communities_all" ON communities;
CREATE POLICY "communities_all" ON communities
    FOR ALL
    TO authenticated
    USING (true)
    WITH CHECK (true);

-- Allow public read
DROP POLICY IF EXISTS "communities_public_read" ON communities;
CREATE POLICY "communities_public_read" ON communities
    FOR SELECT
    TO anon
    USING (true);

-- Allow DELETE for unauthenticated users (Discord login without Supabase session)
DROP POLICY IF EXISTS "communities_anon_delete" ON communities;
CREATE POLICY "communities_anon_delete" ON communities
    FOR DELETE
    TO anon
    USING (true);

-- ============================================
-- Add ON DELETE CASCADE to foreign keys referencing communities
-- ============================================

-- Applications table (already has CASCADE per schema, but ensure it)
ALTER TABLE applications DROP CONSTRAINT IF EXISTS applications_community_id_fkey;
ALTER TABLE applications ADD CONSTRAINT applications_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Shared accounts table
ALTER TABLE shared_accounts DROP CONSTRAINT IF EXISTS shared_accounts_community_id_fkey;
ALTER TABLE shared_accounts ADD CONSTRAINT shared_accounts_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- ============================================
-- List all foreign keys that reference communities
-- (to verify they all have CASCADE now)
-- ============================================
SELECT
    con.conname AS constraint_name,
    conrelid::regclass AS table_name,
    pg_get_constraintdef(con.oid) AS constraint_definition
FROM pg_constraint con
JOIN pg_class rel ON rel.oid = con.conrelid
WHERE contype = 'f'
  AND pg_get_constraintdef(con.oid) LIKE '%communities%';
