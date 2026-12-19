-- Enable RLS on communities table
ALTER TABLE communities ENABLE ROW LEVEL SECURITY;

-- Allow all authenticated users full access to communities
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
