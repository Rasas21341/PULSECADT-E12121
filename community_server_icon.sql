-- Add server_icon column to communities table for the community dashboard server icon setting
ALTER TABLE communities ADD COLUMN IF NOT EXISTS server_icon TEXT;
