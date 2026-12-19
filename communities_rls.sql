-- Enable RLS on communities table
ALTER TABLE communities ENABLE ROW LEVEL SECURITY;

-- Allow all authenticated users full access to communities (including DELETE)
DROP POLICY IF EXISTS "communities_all" ON communities;
CREATE POLICY "communities_all" ON communities
    FOR ALL
    TO authenticated
    USING (true)
    WITH CHECK (true);

-- Allow public read access to communities
DROP POLICY IF EXISTS "communities_public_read" ON communities;
CREATE POLICY "communities_public_read" ON communities
    FOR SELECT
    TO anon
    USING (true);

-- Allow DELETE for unauthenticated users (e.g., Discord login without Supabase session)
-- The delete button already checks authorization (Management only, not Support)
DROP POLICY IF EXISTS "communities_anon_delete" ON communities;
CREATE POLICY "communities_anon_delete" ON communities
    FOR DELETE
    TO anon
    USING (true);

-- ============================================
-- Check for foreign keys referencing communities
-- If other tables reference communities with RESTRICT,
-- you need to either CASCADE or delete related rows first
-- ============================================

-- Check existing foreign keys on communities
SELECT
    con.conname AS constraint_name,
    conrelid::regclass AS table_name,
    pg_get_constraintdef(con.oid) AS constraint_definition
FROM pg_constraint con
JOIN pg_class rel ON rel.oid = con.conrelid
WHERE contype = 'f'
  AND pg_get_constraintdef(con.oid) LIKE '%communities%';
