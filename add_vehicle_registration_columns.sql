-- Add vehicle registration columns so a vehicle can be registered to a company
ALTER TABLE vehicles
ADD COLUMN IF NOT EXISTS registration_type TEXT DEFAULT 'personal',
ADD COLUMN IF NOT EXISTS company TEXT;