-- RLS policies for communities and user_communities
-- Permissive access so community listing/management works for all users

-- Communities table
ALTER TABLE communities ENABLE ROW LEVEL SECURITY;
ALTER TABLE communities FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "communities_all" ON communities;
CREATE POLICY "communities_all" ON communities
    FOR ALL
    USING (true)
    WITH CHECK (true);

-- User communities membership table
ALTER TABLE user_communities ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_communities FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "user_communities_all" ON user_communities;
CREATE POLICY "user_communities_all" ON user_communities
    FOR ALL
    USING (true)
    WITH CHECK (true);
