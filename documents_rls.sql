-- Disable RLS on documents table entirely
ALTER TABLE documents DISABLE ROW LEVEL SECURITY;

-- Also drop any existing policies that might conflict
DROP POLICY IF EXISTS "documents_select" ON documents;
DROP POLICY IF EXISTS "documents_insert" ON documents;
DROP POLICY IF EXISTS "documents_update" ON documents;
DROP POLICY IF EXISTS "documents_delete" ON documents;
