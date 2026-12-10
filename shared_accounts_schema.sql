-- Shared accounts table (civilian shared banking accounts)
-- Uses text id so no pgcrypto extension required
CREATE TABLE IF NOT EXISTS shared_accounts (
    id TEXT PRIMARY KEY DEFAULT (substr(md5(random()::text || clock_timestamp()::text), 1, 16))
);

-- Add missing columns safely if table already existed without them
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='community_id') THEN
        ALTER TABLE shared_accounts ADD COLUMN community_id TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='account_name') THEN
        ALTER TABLE shared_accounts ADD COLUMN account_name TEXT NOT NULL DEFAULT 'My Shared Account';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='description') THEN
        ALTER TABLE shared_accounts ADD COLUMN description TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='balance') THEN
        ALTER TABLE shared_accounts ADD COLUMN balance NUMERIC DEFAULT 0;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='civilian_id') THEN
        ALTER TABLE shared_accounts ADD COLUMN civilian_id TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='banking_id') THEN
        ALTER TABLE shared_accounts ADD COLUMN banking_id TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='created_by') THEN
        ALTER TABLE shared_accounts ADD COLUMN created_by TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='created_at') THEN
        ALTER TABLE shared_accounts ADD COLUMN created_at TIMESTAMPTZ DEFAULT now();
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='shared_accounts' AND column_name='updated_at') THEN
        ALTER TABLE shared_accounts ADD COLUMN updated_at TIMESTAMPTZ DEFAULT now();
    END IF;
END $$;

-- Add shared_balance column to banking_accounts
ALTER TABLE banking_accounts ADD COLUMN IF NOT EXISTS shared_balance NUMERIC DEFAULT 0;

-- Add citation columns needed for ticket payment flow
ALTER TABLE citations ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'open';
ALTER TABLE citations ADD COLUMN IF NOT EXISTS paid_at TIMESTAMPTZ;
ALTER TABLE citations ADD COLUMN IF NOT EXISTS civilian_id TEXT;

-- RLS: allow all on shared_accounts
ALTER TABLE shared_accounts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "shared_accounts_all" ON shared_accounts;
CREATE POLICY "shared_accounts_all" ON shared_accounts
    FOR ALL
    USING (true)
    WITH CHECK (true);

-- RLS on banking_accounts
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
