-- Add a custom color column to departments so each department can save its own color
-- Run this once in the Supabase SQL editor. The community dashboard "Department Color"
-- picker (New/Edit Department) saves to departments.color as a hex value like #2563eb.
ALTER TABLE departments ADD COLUMN IF NOT EXISTS color TEXT;

-- Backfill existing departments with their type's default color (only where no color is saved yet)
UPDATE departments SET color = CASE
    WHEN lower(coalesce(type, '')) = 'police' THEN '#2563eb'
    WHEN lower(coalesce(type, '')) = 'dispatch' THEN '#d97706'
    WHEN lower(coalesce(type, '')) = 'fire' THEN '#dc2626'
    WHEN lower(coalesce(type, '')) = 'court' THEN '#7c3aed'
    ELSE '#64748b'
END
WHERE color IS NULL OR color = '';
