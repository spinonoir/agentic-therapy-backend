-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Create initial database objects if needed
-- This file runs when the PostgreSQL container starts for the first time
