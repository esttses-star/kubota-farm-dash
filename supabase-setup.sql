-- ============================================================
-- KUBOTA FARM: ENDLESS DASH — Supabase Live Leaderboard Setup
-- Paste and run this ENTIRE script inside your Supabase SQL Editor.
-- Ready for ~150+ concurrent team members!
-- ============================================================

CREATE TABLE IF NOT EXISTS public.leaderboard (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  player_key TEXT UNIQUE NOT NULL,        -- lowercase(nickname + '|' + department)
  nickname TEXT NOT NULL CHECK (char_length(nickname) BETWEEN 1 AND 32),
  department TEXT NOT NULL CHECK (char_length(department) BETWEEN 1 AND 60),
  best_score INTEGER NOT NULL DEFAULT 0 CHECK (best_score >= 0 AND best_score <= 500000),
  survival_time_sec INTEGER NOT NULL DEFAULT 0 CHECK (survival_time_sec >= 0 AND survival_time_sec <= 7200),
  max_combo INTEGER NOT NULL DEFAULT 1 CHECK (max_combo >= 1 AND max_combo <= 10),
  zone_reached TEXT DEFAULT 'Zone 1',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Fast index for Top ranking sort order
CREATE INDEX IF NOT EXISTS idx_leaderboard_rank
  ON public.leaderboard (best_score DESC, survival_time_sec DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE public.leaderboard ENABLE ROW LEVEL SECURITY;

-- Drop old policies if re-running script
DROP POLICY IF EXISTS "Public read leaderboard" ON public.leaderboard;
DROP POLICY IF EXISTS "Public insert score" ON public.leaderboard;
DROP POLICY IF EXISTS "Public update higher score" ON public.leaderboard;

-- 1. Anyone with the game link can read the live leaderboard
CREATE POLICY "Public read leaderboard"
  ON public.leaderboard
  FOR SELECT
  USING (true);

-- 2. Anyone can insert a new player's score (with basic anti-cheat sanity cap)
CREATE POLICY "Public insert score"
  ON public.leaderboard
  FOR INSERT
  WITH CHECK (
    best_score >= 0
    AND best_score <= (survival_time_sec * 1800 + 2500)
  );

-- 3. Anyone can update their score row (client only sends higher scores)
CREATE POLICY "Public update higher score"
  ON public.leaderboard
  FOR UPDATE
  USING (true)
  WITH CHECK (
    best_score >= 0
    AND best_score <= (survival_time_sec * 1800 + 2500)
  );
