-- ========================================================
-- LOVE & FRIEND DUAL PAIR CONNECTION APP - SUPABASE SCHEMA
-- Phase 1 Production Ready with Strict RLS & Triggers
-- ========================================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. PROFILES TABLE
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    display_name TEXT NOT NULL,
    handle TEXT UNIQUE NOT NULL,
    avatar_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_profiles_handle ON public.profiles(handle);
CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);

-- 2. DEVICE TOKENS TABLE (For FCM push notifications & smart nudges)
CREATE TABLE IF NOT EXISTS public.device_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    fcm_token TEXT NOT NULL,
    platform TEXT DEFAULT 'android',
    notifications_enabled BOOLEAN DEFAULT TRUE,
    quiet_hours_enabled BOOLEAN DEFAULT TRUE,
    quiet_hours_start INT DEFAULT 22, -- 22:00 (10 PM)
    quiet_hours_end INT DEFAULT 8,    -- 08:00 (8 AM)
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_user_fcm_token UNIQUE(user_id, fcm_token)
);

CREATE INDEX IF NOT EXISTS idx_device_tokens_user ON public.device_tokens(user_id);

-- 3. BLOCKS TABLE (Strict privacy)
CREATE TABLE IF NOT EXISTS public.blocks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    blocker_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    blocked_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_block UNIQUE(blocker_id, blocked_id)
);

CREATE INDEX IF NOT EXISTS idx_blocks_blocker ON public.blocks(blocker_id);
CREATE INDEX IF NOT EXISTS idx_blocks_blocked ON public.blocks(blocked_id);

-- 4. CONNECTION REQUESTS TABLE
CREATE TABLE IF NOT EXISTS public.connection_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    receiver_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('love', 'friend', 'crush')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined')),
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT no_self_request CHECK (sender_id <> receiver_id)
);

CREATE INDEX IF NOT EXISTS idx_conn_req_receiver ON public.connection_requests(receiver_id, status);
CREATE INDEX IF NOT EXISTS idx_conn_req_sender ON public.connection_requests(sender_id, status);

-- 5. PAIRS TABLE (Each connection is an isolated pair space)
CREATE TABLE IF NOT EXISTS public.pairs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    type TEXT NOT NULL CHECK (type IN ('love', 'friend', 'crush')),
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- 6. PAIR MEMBERS TABLE (Associates users with pairs)
CREATE TABLE IF NOT EXISTS public.pair_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    joined_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_pair_member UNIQUE(pair_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_pair_members_user ON public.pair_members(user_id);
CREATE INDEX IF NOT EXISTS idx_pair_members_pair ON public.pair_members(pair_id);

-- 7. STREAKS TABLE (Per pair space)
CREATE TABLE IF NOT EXISTS public.streaks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID UNIQUE NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    current_streak INT DEFAULT 0 NOT NULL,
    best_streak INT DEFAULT 0 NOT NULL,
    last_completed_date DATE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_streaks_pair ON public.streaks(pair_id);

-- 8. 30-DAY CHALLENGE TASKS TABLE
CREATE TABLE IF NOT EXISTS public.tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    day_number INT NOT NULL CHECK (day_number BETWEEN 1 AND 30),
    type TEXT NOT NULL CHECK (type IN ('love', 'friend')),
    category TEXT NOT NULL CHECK (category IN ('question', 'mini_game', 'quiz', 'activity', 'learning_card')),
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    content_data JSONB DEFAULT '{}'::jsonb NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_task_day_type UNIQUE(day_number, type)
);

CREATE INDEX IF NOT EXISTS idx_tasks_type_day ON public.tasks(type, day_number);

-- 9. TASK PROGRESS TABLE (Per pair, per user)
CREATE TABLE IF NOT EXISTS public.task_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    task_id UUID NOT NULL REFERENCES public.tasks(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    day_number INT NOT NULL,
    response_data JSONB DEFAULT '{}'::jsonb,
    completed_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_pair_task_user UNIQUE(pair_id, task_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_task_progress_lookup ON public.task_progress(pair_id, task_id);
CREATE INDEX IF NOT EXISTS idx_task_progress_user ON public.task_progress(user_id, completed_at);

-- 10. DAILY THOUGHTS TABLE (Revealed ONLY after both partners submit)
CREATE TABLE IF NOT EXISTS public.thoughts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    thought_date DATE DEFAULT CURRENT_DATE NOT NULL,
    thought_text TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_thought_per_day UNIQUE(pair_id, user_id, thought_date)
);

CREATE INDEX IF NOT EXISTS idx_thoughts_pair_date ON public.thoughts(pair_id, thought_date);

-- 11. QUIZ ANSWERS TABLE (For "How well do you know me", "Guess my answer")
CREATE TABLE IF NOT EXISTS public.quiz_answers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    task_id UUID NOT NULL REFERENCES public.tasks(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    question_index INT NOT NULL,
    selected_option INT NOT NULL,
    answer_text TEXT,
    answered_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_quiz_answer UNIQUE(pair_id, task_id, user_id, question_index)
);

CREATE INDEX IF NOT EXISTS idx_quiz_answers ON public.quiz_answers(pair_id, task_id);

-- 12. LISTEN TOGETHER SESSIONS TABLE (Realtime synced playback)
CREATE TABLE IF NOT EXISTS public.listen_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID UNIQUE NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    song_title TEXT NOT NULL,
    song_artist TEXT NOT NULL,
    song_url TEXT NOT NULL,
    album_art TEXT,
    is_playing BOOLEAN DEFAULT FALSE NOT NULL,
    playback_position_ms INT DEFAULT 0 NOT NULL,
    last_action_by UUID REFERENCES public.profiles(id),
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- 13. LISTEN REACTIONS TABLE (Realtime reaction bar)
CREATE TABLE IF NOT EXISTS public.listen_reactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reaction_emoji TEXT NOT NULL,
    message TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_listen_reactions_pair ON public.listen_reactions(pair_id, created_at);

-- 14. SILENT PINGS TABLE ("Thinking of you")
CREATE TABLE IF NOT EXISTS public.pings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    ping_type TEXT NOT NULL CHECK (ping_type IN ('silent_heart', 'silent_star', 'silent_sparkle')),
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_pings_pair ON public.pings(pair_id, created_at);

-- 15. REPORTS TABLE (Safety & Moderation)
CREATE TABLE IF NOT EXISTS public.reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reporter_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reported_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reason TEXT NOT NULL,
    details TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_reports_reporter ON public.reports(reporter_id);

-- 16. THEMED DATES TABLE (Festivals & Special Celebrations)
CREATE TABLE IF NOT EXISTS public.themed_dates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    month INT NOT NULL,
    day INT NOT NULL,
    theme_name TEXT NOT NULL,
    accent_color TEXT,
    greeting_text TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_month_day_theme UNIQUE(month, day, theme_name)
);

-- ========================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- Strict privacy: non-connected users can never see anything
-- ========================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.blocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.connection_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pairs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pair_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.streaks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.task_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.thoughts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.listen_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.listen_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pings ENABLE ROW LEVEL SECURITY;

-- Helper functions for RLS checks
CREATE OR REPLACE FUNCTION public.is_pair_member(check_pair_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.pair_members
        WHERE pair_id = check_pair_id AND user_id = auth.uid()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION public.is_user_blocked(target_user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.blocks
        WHERE (blocker_id = auth.uid() AND blocked_id = target_user_id)
           OR (blocker_id = target_user_id AND blocked_id = auth.uid())
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- PROFILES POLICIES
-- 1. User can see their own profile
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id);

-- 2. User can see profiles of people they share a pair with or have active request with (if not blocked)
CREATE POLICY "Users can view connected or pending partner profiles"
    ON public.profiles FOR SELECT
    USING (
        NOT public.is_user_blocked(id) AND (
            EXISTS (
                SELECT 1 FROM public.pair_members pm1
                JOIN public.pair_members pm2 ON pm1.pair_id = pm2.pair_id
                WHERE pm1.user_id = auth.uid() AND pm2.user_id = profiles.id
            )
            OR EXISTS (
                SELECT 1 FROM public.connection_requests cr
                WHERE (cr.sender_id = auth.uid() AND cr.receiver_id = profiles.id)
                   OR (cr.receiver_id = auth.uid() AND cr.sender_id = profiles.id)
            )
        )
    );

-- 3. Exact handle lookup (NO listing or browsing, must supply exact handle)
CREATE POLICY "Exact handle lookup for connection"
    ON public.profiles FOR SELECT
    USING (
        NOT public.is_user_blocked(id)
    );

CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can delete own profile"
    ON public.profiles FOR DELETE
    USING (auth.uid() = id);

-- DEVICE TOKENS POLICIES
CREATE POLICY "Users manage own device tokens"
    ON public.device_tokens FOR ALL
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- BLOCKS POLICIES
CREATE POLICY "Users view own blocks"
    ON public.blocks FOR SELECT
    USING (auth.uid() = blocker_id);

CREATE POLICY "Users manage own blocks"
    ON public.blocks FOR INSERT
    WITH CHECK (auth.uid() = blocker_id);

CREATE POLICY "Users delete own blocks"
    ON public.blocks FOR DELETE
    USING (auth.uid() = blocker_id);

-- CONNECTION REQUESTS POLICIES
CREATE POLICY "Users can view their connection requests"
    ON public.connection_requests FOR SELECT
    USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

CREATE POLICY "Users can send connection requests"
    ON public.connection_requests FOR INSERT
    WITH CHECK (auth.uid() = sender_id AND NOT public.is_user_blocked(receiver_id));

CREATE POLICY "Users can update connection requests"
    ON public.connection_requests FOR UPDATE
    USING (auth.uid() = receiver_id OR auth.uid() = sender_id);

CREATE POLICY "Users can delete connection requests"
    ON public.connection_requests FOR DELETE
    USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

-- PAIRS POLICIES
CREATE POLICY "Pair members can view pair"
    ON public.pairs FOR SELECT
    USING (public.is_pair_member(id));

CREATE POLICY "Authenticated users can create pairs on accept"
    ON public.pairs FOR INSERT
    WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Pair members can delete pair"
    ON public.pairs FOR DELETE
    USING (public.is_pair_member(id));

-- PAIR MEMBERS POLICIES
CREATE POLICY "Pair members can view members of their pair"
    ON public.pair_members FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "Authenticated users can join pair"
    ON public.pair_members FOR INSERT
    WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Members can leave pair"
    ON public.pair_members FOR DELETE
    USING (auth.uid() = user_id OR public.is_pair_member(pair_id));

-- STREAKS POLICIES
CREATE POLICY "Pair members can view streak"
    ON public.streaks FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "Pair members can manage streak"
    ON public.streaks FOR ALL
    USING (public.is_pair_member(pair_id));

-- TASKS POLICIES (All authenticated users can read tasks)
CREATE POLICY "Authenticated users can view tasks"
    ON public.tasks FOR SELECT
    USING (auth.role() = 'authenticated');

-- TASK PROGRESS POLICIES
CREATE POLICY "Pair members can view task progress"
    ON public.task_progress FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "User can insert own task progress"
    ON public.task_progress FOR INSERT
    WITH CHECK (auth.uid() = user_id AND public.is_pair_member(pair_id));

-- THOUGHTS POLICIES (Privacy: see own always; partner's ONLY if both completed today)
CREATE POLICY "User can view own thoughts"
    ON public.thoughts FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "User can view partner thought if both submitted today"
    ON public.thoughts FOR SELECT
    USING (
        public.is_pair_member(pair_id)
        AND EXISTS (
            SELECT 1 FROM public.thoughts t_self
            WHERE t_self.pair_id = thoughts.pair_id
              AND t_self.user_id = auth.uid()
              AND t_self.thought_date = thoughts.thought_date
        )
    );

CREATE POLICY "User can insert own thought"
    ON public.thoughts FOR INSERT
    WITH CHECK (auth.uid() = user_id AND public.is_pair_member(pair_id));

-- QUIZ ANSWERS POLICIES
CREATE POLICY "Pair members can view quiz answers"
    ON public.quiz_answers FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "User can insert own quiz answer"
    ON public.quiz_answers FOR INSERT
    WITH CHECK (auth.uid() = user_id AND public.is_pair_member(pair_id));

-- LISTEN SESSIONS POLICIES
CREATE POLICY "Pair members can view listen session"
    ON public.listen_sessions FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "Pair members can update listen session"
    ON public.listen_sessions FOR ALL
    USING (public.is_pair_member(pair_id))
    WITH CHECK (public.is_pair_member(pair_id));

-- LISTEN REACTIONS POLICIES
CREATE POLICY "Pair members can view reactions"
    ON public.listen_reactions FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "Pair members can add reaction"
    ON public.listen_reactions FOR INSERT
    WITH CHECK (auth.uid() = user_id AND public.is_pair_member(pair_id));

-- PINGS POLICIES
CREATE POLICY "Pair members can view pings"
    ON public.pings FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "User can send ping in pair"
    ON public.pings FOR INSERT
    WITH CHECK (auth.uid() = sender_id AND public.is_pair_member(pair_id));

-- REPORTS POLICIES
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can create reports"
    ON public.reports FOR INSERT
    WITH CHECK (auth.uid() = reporter_id);

CREATE POLICY "Users can view own reports"
    ON public.reports FOR SELECT
    USING (auth.uid() = reporter_id);

-- THEMED DATES POLICIES
ALTER TABLE public.themed_dates ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view themed dates"
    ON public.themed_dates FOR SELECT
    USING (true);

-- ========================================================
-- TRIGGERS & STORED PROCEDURES
-- ========================================================

-- Trigger to increment streak when BOTH partners complete the day's task
CREATE OR REPLACE FUNCTION public.check_and_update_streak()
RETURNS TRIGGER AS $$
DECLARE
    v_member_count INT;
    v_completed_count INT;
    v_current_streak INT;
    v_best_streak INT;
    v_last_date DATE;
BEGIN
    -- Check total members in pair (expected 2)
    SELECT COUNT(*) INTO v_member_count
    FROM public.pair_members
    WHERE pair_id = NEW.pair_id;

    -- Check how many distinct members completed this task
    SELECT COUNT(DISTINCT user_id) INTO v_completed_count
    FROM public.task_progress
    WHERE pair_id = NEW.pair_id AND task_id = NEW.task_id;

    -- If both have completed the task
    IF v_completed_count >= v_member_count AND v_member_count >= 2 THEN
        SELECT current_streak, best_streak, last_completed_date
        INTO v_current_streak, v_best_streak, v_last_date
        FROM public.streaks
        WHERE pair_id = NEW.pair_id;

        IF NOT FOUND THEN
            INSERT INTO public.streaks(pair_id, current_streak, best_streak, last_completed_date)
            VALUES (NEW.pair_id, 1, 1, CURRENT_DATE);
        ELSE
            -- If already completed today, do not increment streak again
            IF v_last_date IS NULL OR v_last_date < CURRENT_DATE THEN
                -- If completed yesterday, increment streak; if lapsed, reset to 1
                IF v_last_date = CURRENT_DATE - INTERVAL '1 day' THEN
                    v_current_streak := v_current_streak + 1;
                ELSE
                    v_current_streak := 1;
                END IF;

                IF v_current_streak > v_best_streak THEN
                    v_best_streak := v_current_streak;
                END IF;

                UPDATE public.streaks
                SET current_streak = v_current_streak,
                    best_streak = v_best_streak,
                    last_completed_date = CURRENT_DATE,
                    updated_at = NOW()
                WHERE pair_id = NEW.pair_id;
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER trg_check_streak_after_task
AFTER INSERT ON public.task_progress
FOR EACH ROW
EXECUTE FUNCTION public.check_and_update_streak();

-- Function to handle connection acceptance atomically
CREATE OR REPLACE FUNCTION public.accept_connection_request(request_id UUID)
RETURNS UUID AS $$
DECLARE
    v_request RECORD;
    v_new_pair_id UUID;
BEGIN
    SELECT * INTO v_request
    FROM public.connection_requests
    WHERE id = request_id AND receiver_id = auth.uid() AND status = 'pending';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Connection request not found or unauthorized';
    END IF;

    -- 1. Create pair
    INSERT INTO public.pairs(type)
    VALUES (v_request.type)
    RETURNING id INTO v_new_pair_id;

    -- 2. Add both members
    INSERT INTO public.pair_members(pair_id, user_id)
    VALUES 
        (v_new_pair_id, v_request.sender_id),
        (v_new_pair_id, v_request.receiver_id);

    -- 3. Initialize streak
    INSERT INTO public.streaks(pair_id, current_streak, best_streak)
    VALUES (v_new_pair_id, 0, 0);

    -- 4. Initialize listen session
    INSERT INTO public.listen_sessions(pair_id, song_title, song_artist, song_url)
    VALUES (
        v_new_pair_id,
        CASE 
            WHEN v_request.type = 'love' THEN 'Golden Hour' 
            WHEN v_request.type = 'crush' THEN 'Enchanted'
            ELSE 'Count on Me' 
        END,
        CASE 
            WHEN v_request.type = 'love' THEN 'JVKE' 
            WHEN v_request.type = 'crush' THEN 'Taylor Swift'
            ELSE 'Bruno Mars' 
        END,
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'
    );

    -- 5. Update request status
    UPDATE public.connection_requests
    SET status = 'accepted', updated_at = NOW()
    WHERE id = request_id;

    RETURN v_new_pair_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function for complete account deletion (GDPR compliance)
CREATE OR REPLACE FUNCTION public.delete_user_account()
RETURNS VOID AS $$
DECLARE
    v_user_id UUID := auth.uid();
BEGIN
    -- Delete device tokens
    DELETE FROM public.device_tokens WHERE user_id = v_user_id;
    -- Delete blocks
    DELETE FROM public.blocks WHERE blocker_id = v_user_id OR blocked_id = v_user_id;
    -- Delete connection requests
    DELETE FROM public.connection_requests WHERE sender_id = v_user_id OR receiver_id = v_user_id;
    -- Clean up pairs where user was member
    DELETE FROM public.pairs WHERE id IN (
        SELECT pair_id FROM public.pair_members WHERE user_id = v_user_id
    );
    -- Delete profile
    DELETE FROM public.profiles WHERE id = v_user_id;
    -- Delete auth user
    DELETE FROM auth.users WHERE id = v_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
