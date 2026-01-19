-- ============================================
-- TI World Cup Database Schema
-- PostgreSQL 15+ with Supabase
-- Migration: 00001_initial_schema
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- PROFILES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
    pseudo VARCHAR(20) NOT NULL UNIQUE,
    avatar_url TEXT,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    CONSTRAINT pseudo_length CHECK (char_length(pseudo) >= 3 AND char_length(pseudo) <= 20),
    CONSTRAINT pseudo_format CHECK (pseudo ~ '^[a-zA-Z0-9_]+$')
);

-- Index for faster lookups
CREATE INDEX IF NOT EXISTS idx_profiles_user_id ON public.profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_profiles_pseudo ON public.profiles(pseudo);

-- ============================================
-- MATCHES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.matches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    team_home VARCHAR(50) NOT NULL,
    team_away VARCHAR(50) NOT NULL,
    flag_home VARCHAR(10) NOT NULL DEFAULT '🏳️',
    flag_away VARCHAR(10) NOT NULL DEFAULT '🏳️',
    match_date TIMESTAMPTZ NOT NULL,
    lockout_time TIMESTAMPTZ NOT NULL,
    score_home SMALLINT CHECK (score_home >= 0 AND score_home <= 99),
    score_away SMALLINT CHECK (score_away >= 0 AND score_away <= 99),
    status VARCHAR(20) DEFAULT 'upcoming' CHECK (status IN ('upcoming', 'live', 'finished')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    created_by UUID REFERENCES public.profiles(id),
    
    CONSTRAINT valid_lockout CHECK (lockout_time < match_date)
);

-- Index for date-based queries
CREATE INDEX IF NOT EXISTS idx_matches_match_date ON public.matches(match_date);
CREATE INDEX IF NOT EXISTS idx_matches_status ON public.matches(status);

-- ============================================
-- PREDICTIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.predictions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    match_id UUID REFERENCES public.matches(id) ON DELETE CASCADE NOT NULL,
    predicted_home SMALLINT NOT NULL CHECK (predicted_home >= 0 AND predicted_home <= 99),
    predicted_away SMALLINT NOT NULL CHECK (predicted_away >= 0 AND predicted_away <= 99),
    points SMALLINT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    CONSTRAINT unique_user_match UNIQUE (user_id, match_id)
);

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_predictions_user_id ON public.predictions(user_id);
CREATE INDEX IF NOT EXISTS idx_predictions_match_id ON public.predictions(match_id);

-- ============================================
-- LEADERBOARD VIEW
-- ============================================
CREATE OR REPLACE VIEW public.leaderboard AS
SELECT 
    p.id as user_id,
    p.pseudo,
    p.avatar_url,
    COALESCE(SUM(pr.points), 0)::INTEGER as total_points,
    COUNT(CASE WHEN pr.points = 3 THEN 1 END)::INTEGER as exact_scores,
    COUNT(CASE WHEN pr.points = 1 THEN 1 END)::INTEGER as correct_results,
    COUNT(pr.id)::INTEGER as predictions_count,
    DENSE_RANK() OVER (ORDER BY COALESCE(SUM(pr.points), 0) DESC) as rank
FROM public.profiles p
LEFT JOIN public.predictions pr ON p.id = pr.user_id
GROUP BY p.id, p.pseudo, p.avatar_url
ORDER BY total_points DESC, exact_scores DESC;

-- ============================================
-- FUNCTIONS & TRIGGERS
-- ============================================

-- Function to calculate points for a prediction
CREATE OR REPLACE FUNCTION calculate_prediction_points(
    pred_home SMALLINT,
    pred_away SMALLINT,
    actual_home SMALLINT,
    actual_away SMALLINT
) RETURNS SMALLINT AS $$
BEGIN
    -- Exact score: 3 points
    IF pred_home = actual_home AND pred_away = actual_away THEN
        RETURN 3;
    END IF;
    
    -- Correct result (1N2): 1 point
    IF (pred_home > pred_away AND actual_home > actual_away) OR
       (pred_home < pred_away AND actual_home < actual_away) OR
       (pred_home = pred_away AND actual_home = actual_away) THEN
        RETURN 1;
    END IF;
    
    -- Wrong: 0 points
    RETURN 0;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Trigger function to update points when match result is entered
CREATE OR REPLACE FUNCTION update_predictions_points()
RETURNS TRIGGER AS $$
BEGIN
    -- Only run when score is being set or updated
    IF NEW.score_home IS NOT NULL AND NEW.score_away IS NOT NULL THEN
        UPDATE public.predictions
        SET 
            points = calculate_prediction_points(
                predicted_home, 
                predicted_away, 
                NEW.score_home, 
                NEW.score_away
            ),
            updated_at = NOW()
        WHERE match_id = NEW.id;
        
        -- Update match status to finished
        NEW.status := 'finished';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger on matches table
DROP TRIGGER IF EXISTS trigger_update_predictions_points ON public.matches;
CREATE TRIGGER trigger_update_predictions_points
    BEFORE UPDATE ON public.matches
    FOR EACH ROW
    WHEN (NEW.score_home IS DISTINCT FROM OLD.score_home 
          OR NEW.score_away IS DISTINCT FROM OLD.score_away)
    EXECUTE FUNCTION update_predictions_points();

-- Function to auto-set lockout time
CREATE OR REPLACE FUNCTION set_lockout_time()
RETURNS TRIGGER AS $$
BEGIN
    -- Set lockout to 1 hour before match
    NEW.lockout_time := NEW.match_date - INTERVAL '1 hour';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-set lockout on insert/update
DROP TRIGGER IF EXISTS trigger_set_lockout_time ON public.matches;
CREATE TRIGGER trigger_set_lockout_time
    BEFORE INSERT OR UPDATE OF match_date ON public.matches
    FOR EACH ROW
    EXECUTE FUNCTION set_lockout_time();

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for updated_at
DROP TRIGGER IF EXISTS trigger_profiles_updated_at ON public.profiles;
CREATE TRIGGER trigger_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at();

DROP TRIGGER IF EXISTS trigger_predictions_updated_at ON public.predictions;
CREATE TRIGGER trigger_predictions_updated_at
    BEFORE UPDATE ON public.predictions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at();

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.predictions ENABLE ROW LEVEL SECURITY;

-- PROFILES POLICIES
DROP POLICY IF EXISTS "Profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Profiles are viewable by everyone" 
    ON public.profiles FOR SELECT 
    USING (true);

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" 
    ON public.profiles FOR UPDATE 
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own profile" ON public.profiles;
CREATE POLICY "Users can insert own profile" 
    ON public.profiles FOR INSERT 
    WITH CHECK (auth.uid() = user_id);

-- MATCHES POLICIES
DROP POLICY IF EXISTS "Matches are viewable by everyone" ON public.matches;
CREATE POLICY "Matches are viewable by everyone" 
    ON public.matches FOR SELECT 
    USING (true);

DROP POLICY IF EXISTS "Admins can insert matches" ON public.matches;
CREATE POLICY "Admins can insert matches" 
    ON public.matches FOR INSERT 
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.profiles 
            WHERE user_id = auth.uid() AND is_admin = true
        )
    );

DROP POLICY IF EXISTS "Admins can update matches" ON public.matches;
CREATE POLICY "Admins can update matches" 
    ON public.matches FOR UPDATE 
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles 
            WHERE user_id = auth.uid() AND is_admin = true
        )
    );

DROP POLICY IF EXISTS "Admins can delete matches" ON public.matches;
CREATE POLICY "Admins can delete matches" 
    ON public.matches FOR DELETE 
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles 
            WHERE user_id = auth.uid() AND is_admin = true
        )
        AND NOT EXISTS (
            SELECT 1 FROM public.predictions WHERE match_id = id
        )
    );

-- PREDICTIONS POLICIES
DROP POLICY IF EXISTS "Users can view predictions" ON public.predictions;
CREATE POLICY "Users can view predictions" 
    ON public.predictions FOR SELECT 
    USING (
        user_id = (SELECT id FROM public.profiles WHERE user_id = auth.uid())
        OR EXISTS (
            SELECT 1 FROM public.matches 
            WHERE id = match_id AND lockout_time < NOW()
        )
    );

DROP POLICY IF EXISTS "Users can insert own predictions before lockout" ON public.predictions;
CREATE POLICY "Users can insert own predictions before lockout" 
    ON public.predictions FOR INSERT 
    WITH CHECK (
        user_id = (SELECT id FROM public.profiles WHERE user_id = auth.uid())
        AND EXISTS (
            SELECT 1 FROM public.matches 
            WHERE id = match_id AND lockout_time > NOW()
        )
    );

DROP POLICY IF EXISTS "Users can update own predictions before lockout" ON public.predictions;
CREATE POLICY "Users can update own predictions before lockout" 
    ON public.predictions FOR UPDATE 
    USING (
        user_id = (SELECT id FROM public.profiles WHERE user_id = auth.uid())
        AND EXISTS (
            SELECT 1 FROM public.matches 
            WHERE id = match_id AND lockout_time > NOW()
        )
    );

-- Grant permissions
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

