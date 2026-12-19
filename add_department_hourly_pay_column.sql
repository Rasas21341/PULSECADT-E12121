-- Add hourly_pay column to departments table for officer pay per hour
ALTER TABLE departments
ADD COLUMN IF NOT EXISTS hourly_pay NUMERIC DEFAULT 0;
