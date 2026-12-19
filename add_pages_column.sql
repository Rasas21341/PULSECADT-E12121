-- Ensure documents table supports multiple pages
ALTER TABLE documents ADD COLUMN IF NOT EXISTS pages JSONB DEFAULT '[]'::jsonb;
