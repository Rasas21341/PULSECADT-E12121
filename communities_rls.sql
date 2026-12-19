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

-- ============================================
-- Check for foreign keys referencing communities
-- If other tables reference communities with RESTRICT, 
-- you need to either CASCADE or delete related rows first
-- ============================================

-- Example: if departments reference communities, cascade delete them
-- ALTER TABLE departments DROP CONSTRAINT IF EXISTS departments_community_id_fkey;
-- ALTER TABLE departments ADD CONSTRAINT departments_community_id_fkey 
--     FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Example: if vehicles reference communities, cascade delete them  
-- ALTER TABLE vehicles DROP CONSTRAINT IF EXISTS vehicles_community_id_fkey;
-- ALTER TABLE vehicles ADD CONSTRAINT vehicles_community_id_fkey
--     FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Check existing foreign keys on communities
SELECT
    con.conname AS constraint_name,
    conrelid::regclass AS table_name,
    pg_get_constraintdef(con.oid) AS constraint_definition
FROM pg_constraint con
JOIN pg_class rel ON rel.oid = con.conrelid
WHERE contype = 'f'
  AND pg_get_constraintdef(con.oid) LIKE '%communities%';
