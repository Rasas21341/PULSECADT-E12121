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
-- Fix type mismatches and orphaned data
-- ============================================

-- 1. Delete orphaned shared_accounts rows where community_id doesn't exist in communities
DELETE FROM shared_accounts
WHERE community_id IS NOT NULL
  AND community_id::text NOT IN (SELECT id::text FROM communities);

-- 2. Convert shared_accounts.community_id from text to bigint
ALTER TABLE shared_accounts ALTER COLUMN community_id TYPE bigint USING community_id::bigint;

-- 3. Also clean up other tables that might have orphaned community_id references
DELETE FROM departments WHERE community_id IS NOT NULL AND community_id NOT IN (SELECT id FROM communities);
DELETE FROM vehicles WHERE community_id IS NOT NULL AND community_id NOT IN (SELECT id FROM communities);
DELETE FROM penal_codes WHERE community_id IS NOT NULL AND community_id NOT IN (SELECT id FROM communities);
DELETE FROM roles WHERE community_id IS NOT NULL AND community_id NOT IN (SELECT id FROM communities);
DELETE FROM documents WHERE community_id IS NOT NULL AND community_id NOT IN (SELECT id FROM communities);
DELETE FROM applications WHERE community_id IS NOT NULL AND community_id NOT IN (SELECT id FROM communities);
DELETE FROM user_communities WHERE community_id IS NOT NULL AND community_id NOT IN (SELECT id FROM communities);

-- ============================================
-- Add ON DELETE CASCADE to foreign keys referencing communities
-- ============================================

-- Applications table
ALTER TABLE applications DROP CONSTRAINT IF EXISTS applications_community_id_fkey;
ALTER TABLE applications ADD CONSTRAINT applications_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Shared accounts table (now bigint)
ALTER TABLE shared_accounts DROP CONSTRAINT IF EXISTS shared_accounts_community_id_fkey;
ALTER TABLE shared_accounts ADD CONSTRAINT shared_accounts_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- User communities table (user memberships)
ALTER TABLE user_communities DROP CONSTRAINT IF EXISTS user_communities_community_id_fkey;
ALTER TABLE user_communities ADD CONSTRAINT user_communities_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Departments table
ALTER TABLE departments DROP CONSTRAINT IF EXISTS departments_community_id_fkey;
ALTER TABLE departments ADD CONSTRAINT departments_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Vehicles table
ALTER TABLE vehicles DROP CONSTRAINT IF EXISTS vehicles_community_id_fkey;
ALTER TABLE vehicles ADD CONSTRAINT vehicles_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Penal codes table
ALTER TABLE penal_codes DROP CONSTRAINT IF EXISTS penal_codes_community_id_fkey;
ALTER TABLE penal_codes ADD CONSTRAINT penal_codes_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Roles table
ALTER TABLE roles DROP CONSTRAINT IF EXISTS roles_community_id_fkey;
ALTER TABLE roles ADD CONSTRAINT roles_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- Documents table
ALTER TABLE documents DROP CONSTRAINT IF EXISTS documents_community_id_fkey;
ALTER TABLE documents ADD CONSTRAINT documents_community_id_fkey
    FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE;

-- ============================================
-- Verify all foreign keys now have CASCADE
-- ============================================
SELECT
    con.conname AS constraint_name,
    conrelid::regclass AS table_name,
    pg_get_constraintdef(con.oid) AS constraint_definition
FROM pg_constraint con
JOIN pg_class rel ON rel.oid = con.conrelid
WHERE contype = 'f'
  AND pg_get_constraintdef(con.oid) LIKE '%communities%';
