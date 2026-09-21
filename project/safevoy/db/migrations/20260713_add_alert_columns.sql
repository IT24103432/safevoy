-- Migration: add alert action columns and comments table
-- Run this in your Supabase SQL editor or apply via supabase CLI

-- Enable pgcrypto for UUID generation (Supabase usually has this enabled)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Add action columns to scam_hotspots
ALTER TABLE IF EXISTS public.scam_hotspots
  ADD COLUMN IF NOT EXISTS acknowledged boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS acknowledged_by text,
  ADD COLUMN IF NOT EXISTS resolved boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS resolved_by text,
  ADD COLUMN IF NOT EXISTS resolved_at timestamptz,
  ADD COLUMN IF NOT EXISTS dismissed boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS dismissed_by text;

-- Create comments table for alerts
CREATE TABLE IF NOT EXISTS public.alert_comments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  alert_id text NOT NULL REFERENCES public.scam_hotspots(id) ON DELETE CASCADE,
  author text NOT NULL,
  text text NOT NULL,
  created_at timestamptz DEFAULT now()
);
