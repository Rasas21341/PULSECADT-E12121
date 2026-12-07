-- Enable pgcrypto for gen_random_uuid()
create extension if not exists pgcrypto;

-- Shared accounts table (civilian shared banking accounts)
CREATE TABLE IF NOT EXISTS shared_accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    community_id TEXT,
    account_name TEXT NOT NULL DEFAULT 'My Shared Account',
    description TEXT,
    balance NUMERIC DEFAULT 0,
    civilian_id TEXT,
    created_by TEXT,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- Add shared_balance column to banking_accounts
ALTER TABLE banking_accounts ADD COLUMN IF NOT EXISTS shared_balance NUMERIC DEFAULT 0;

-- Add citation columns needed for ticket payment flow
ALTER TABLE citations ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'open';
ALTER TABLE citations ADD COLUMN IF NOT EXISTS paid_at TIMESTAMPTZ;
ALTER TABLE citations ADD COLUMN IF NOT EXISTS civilian_id TEXT;

-- RLS: allow all on shared_accounts (matches project's permissive approach)
ALTER TABLE shared_accounts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "shared_accounts_all" ON shared_accounts;
CREATE POLICY "shared_accounts_all" ON shared_accounts
    FOR ALL
    USING (true)
    WITH CHECK (true);

-- RSL on banking_accounts (ensure updates allowed)
ALTER TABLE banking_accounts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "banking_accounts_all" ON banking_accounts;
CREATE POLICY "banking_accounts_all" ON banking_accounts
    FOR ALL
    USING (true)
    WITH CHECK (true);

-- RLS on citations
ALTER TABLE citations ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "citations_all" ON citations;
CREATE POLICY "citations_all" ON citations
    FOR ALL
    USING (true)
    WITH CHECK (true);
