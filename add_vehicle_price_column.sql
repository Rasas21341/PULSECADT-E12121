-- Add price column to vehicles table for car payments
ALTER TABLE vehicles
ADD COLUMN IF NOT EXISTS price BIGINT DEFAULT 0;
