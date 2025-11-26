-- ============================================
-- LUXE HOTEL - Database Initialization Script
-- ============================================
-- This script runs automatically when PostgreSQL
-- container starts for the first time
-- ============================================

-- Create extensions if needed
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Set timezone
SET timezone = 'Asia/Ho_Chi_Minh';

-- Create initial database if not exists (usually created by Docker)
-- The database name comes from POSTGRES_DB env variable

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE luxehotel_db TO luxeadmin;

-- Log initialization
DO $$
BEGIN
    RAISE NOTICE 'Luxe Hotel Database initialized successfully at %', now();
END $$;
