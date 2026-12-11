-- Add pages JSONB column to documents table (if not already present)
-- Each page object can now include a "notes" field for per-page notes
ALTER TABLE documents ADD COLUMN IF NOT EXISTS pages JSONB DEFAULT '[]'::jsonb;

-- Backfill any existing single-content documents into pages array structure
-- (Handled in application code via normalizePages())
