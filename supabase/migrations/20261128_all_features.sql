-- ========================================================
-- COMPREHENSIVE PRODUCTION SCHEMA FOR ALL FEATURES
-- Phase 2 & 3: Gifts, Coins, Timeline, Dreams, Goals,
-- Habits, Money, Travel, Motivation, and AdMob Monetization
-- ========================================================

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ========================================================
-- 1. VIRTUAL GIFTS, COINS & SURPRISES
-- ========================================================

-- Gift Catalog (Admin / system seeded)
CREATE TABLE IF NOT EXISTS public.gift_catalog (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_en TEXT NOT NULL,
    name_ta TEXT NOT NULL,
    gift_type TEXT NOT NULL CHECK (gift_type IN ('consumable', 'growing', 'keepsake', 'timed')),
    cost_coins INT NOT NULL DEFAULT 50 CHECK (cost_coins >= 0),
    total_portions INT NOT NULL DEFAULT 1,
    emoji TEXT NOT NULL,
    description_en TEXT,
    description_ta TEXT,
    is_premium BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Gifts Sent between pair members
CREATE TABLE IF NOT EXISTS public.gifts_sent (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    catalog_id UUID REFERENCES public.gift_catalog(id) ON DELETE SET NULL,
    gift_name TEXT NOT NULL,
    gift_type TEXT NOT NULL CHECK (gift_type IN ('consumable', 'growing', 'keepsake', 'timed')),
    message TEXT,
    total_portions INT NOT NULL DEFAULT 1,
    portions_remaining INT NOT NULL DEFAULT 1,
    is_unwrapped BOOLEAN DEFAULT FALSE,
    unlock_at TIMESTAMPTZ, -- for timed gifts
    feeds_pet BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_gifts_sent_pair ON public.gifts_sent(pair_id);

-- Gift Portions Log (e.g. chocolate piece enjoyed per day)
CREATE TABLE IF NOT EXISTS public.gift_portions_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    gift_id UUID NOT NULL REFERENCES public.gifts_sent(id) ON DELETE CASCADE,
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    portion_number INT NOT NULL,
    enjoyed_date DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_gift_portion_daily UNIQUE(gift_id, enjoyed_date)
);

-- Coin Ledger (earned via streaks, tasks; strictly no real money, no negative balance)
CREATE TABLE IF NOT EXISTS public.coin_ledger (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    amount INT NOT NULL, -- positive for credit, negative for debit
    balance_after INT NOT NULL CHECK (balance_after >= 0),
    source TEXT NOT NULL CHECK (source IN ('daily_streak', 'task_completion', 'rewarded_ad', 'gift_purchase', 'daily_bonus', 'game_win')),
    details JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_coin_ledger_user ON public.coin_ledger(user_id);

-- "Open When..." Letters
CREATE TABLE IF NOT EXISTS public.open_when_letters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    topic_label TEXT NOT NULL, -- e.g. "Open when you miss me", "Open when you are stressed"
    letter_text TEXT NOT NULL,
    is_opened BOOLEAN DEFAULT FALSE,
    opened_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_open_when_pair ON public.open_when_letters(pair_id);

-- Surprise Birthday Collections (hidden from the birthday user until the day)
CREATE TABLE IF NOT EXISTS public.surprise_collections (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    creator_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    honoree_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reveal_date DATE NOT NULL,
    title TEXT NOT NULL,
    is_revealed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.surprise_collection_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    collection_id UUID NOT NULL REFERENCES public.surprise_collections(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    item_type TEXT NOT NULL CHECK (item_type IN ('message', 'photo', 'voice_note')),
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Treasure Hunts
CREATE TABLE IF NOT EXISTS public.treasure_hunts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    creator_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    final_surprise_text TEXT NOT NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.hunt_clues (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hunt_id UUID NOT NULL REFERENCES public.treasure_hunts(id) ON DELETE CASCADE,
    clue_order INT NOT NULL,
    clue_text TEXT NOT NULL,
    correct_answer TEXT NOT NULL,
    hint TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.hunt_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hunt_id UUID NOT NULL REFERENCES public.treasure_hunts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    current_clue_order INT NOT NULL DEFAULT 1,
    is_finished BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- ========================================================
-- 2. MEET-UP LOG, STORY TIMELINE, MEMORY BOOK
-- ========================================================

CREATE TABLE IF NOT EXISTS public.meetups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    creator_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    meet_date DATE NOT NULL,
    location_note TEXT NOT NULL,
    note TEXT,
    mood TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_meetups_pair ON public.meetups(pair_id);

CREATE TABLE IF NOT EXISTS public.meetup_photos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    meetup_id UUID NOT NULL REFERENCES public.meetups(id) ON DELETE CASCADE,
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    uploader_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    photo_path TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.story_milestones (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    milestone_date DATE NOT NULL,
    category TEXT NOT NULL CHECK (category IN ('first_meet', 'first_date', 'anniversary', 'streak_milestone', 'meetup', 'gift', 'custom')),
    description TEXT,
    emoji TEXT DEFAULT '✨',
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_milestones_pair ON public.story_milestones(pair_id);

CREATE TABLE IF NOT EXISTS public.memory_books (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    year INT NOT NULL,
    title TEXT NOT NULL,
    total_meetups INT NOT NULL DEFAULT 0,
    best_streak INT NOT NULL DEFAULT 0,
    highlights JSONB DEFAULT '[]'::jsonb,
    pdf_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_pair_year_memory UNIQUE(pair_id, year)
);

-- ========================================================
-- 3. FUTURE DREAMS & VISION BOARD
-- ========================================================

CREATE TABLE IF NOT EXISTS public.dreams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    creator_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    category TEXT NOT NULL CHECK (category IN ('Home', 'Travel', 'Career', 'Family', 'Wedding', 'Money', 'Fitness', 'Custom')),
    inspiration_image TEXT,
    target_date DATE,
    is_dream_of_month BOOLEAN DEFAULT FALSE,
    is_completed BOOLEAN DEFAULT FALSE,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_dreams_pair ON public.dreams(pair_id);

CREATE TABLE IF NOT EXISTS public.dream_steps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    dream_id UUID NOT NULL REFERENCES public.dreams(id) ON DELETE CASCADE,
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    step_title TEXT NOT NULL,
    is_ticked BOOLEAN DEFAULT FALSE,
    ticked_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    ticked_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.future_questionnaires (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    question_key TEXT NOT NULL,
    question_en TEXT NOT NULL,
    question_ta TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.future_answers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    questionnaire_id UUID NOT NULL REFERENCES public.future_questionnaires(id) ON DELETE CASCADE,
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    answer_text TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_user_future_answer UNIQUE(questionnaire_id, user_id)
);

CREATE TABLE IF NOT EXISTS public.future_letters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    unlock_date DATE NOT NULL,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    is_unlocked BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- ========================================================
-- 4. SHARED GOALS, HABITS, MONEY GOALS, TRAVEL DREAMS
-- ========================================================

CREATE TABLE IF NOT EXISTS public.goals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    target_value INT NOT NULL DEFAULT 100,
    current_value INT NOT NULL DEFAULT 0,
    unit TEXT NOT NULL DEFAULT 'pts',
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.habits (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    habit_name TEXT NOT NULL, -- gym, study, water, walking, reading
    emoji TEXT NOT NULL DEFAULT '✨',
    pair_habit_streak INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.habit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    habit_id UUID NOT NULL REFERENCES public.habits(id) ON DELETE CASCADE,
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    log_date DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT unique_habit_user_date UNIQUE(habit_id, user_id, log_date)
);

CREATE TABLE IF NOT EXISTS public.money_goals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    title TEXT NOT NULL, -- e.g. Trip Fund, Gift Fund (Manual only, NO bank link)
    target_amount NUMERIC(10,2) NOT NULL,
    current_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.money_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    money_goal_id UUID NOT NULL REFERENCES public.money_goals(id) ON DELETE CASCADE,
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    amount NUMERIC(10,2) NOT NULL,
    note TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.travel_wishlist (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    destination TEXT NOT NULL,
    country TEXT,
    target_season TEXT,
    is_visited BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.trip_plans (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    destination TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    budget_estimate NUMERIC(10,2),
    checklist JSONB DEFAULT '[]'::jsonb,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- ========================================================
-- 5. MOTIVATION, WINS & BIG DAY CARDS
-- ========================================================

CREATE TABLE IF NOT EXISTS public.encouragements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_type TEXT NOT NULL CHECK (pair_type IN ('love', 'friend')),
    text_en TEXT NOT NULL,
    text_ta TEXT NOT NULL,
    category TEXT DEFAULT 'daily',
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.wins (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    cheers_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.big_day_cards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    event_title TEXT NOT NULL, -- Exam, Interview, Presentation
    scheduled_for TIMESTAMPTZ NOT NULL,
    all_the_best_msg TEXT NOT NULL,
    proud_of_you_msg TEXT NOT NULL,
    is_sent BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- ========================================================
-- 6. ADMOB MONETIZATION & REWARD LOGS
-- ========================================================

CREATE TABLE IF NOT EXISTS public.ad_config (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    ad_type TEXT UNIQUE NOT NULL CHECK (ad_type IN ('rewarded', 'banner', 'native', 'interstitial', 'app_open')),
    is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    daily_cap INT NOT NULL DEFAULT 4,
    min_interval_minutes INT NOT NULL DEFAULT 30,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TABLE IF NOT EXISTS public.reward_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reward_type TEXT NOT NULL CHECK (reward_type IN ('coins', 'streak_freeze', 'pet_food', 'bonus_round')),
    amount INT NOT NULL DEFAULT 1,
    granted_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_reward_log_user_date ON public.reward_log(user_id, granted_at);

-- ========================================================
-- ROW LEVEL SECURITY (RLS) FOR ALL NEW TABLES
-- Enforces: Deny by default, Pair Member Access Only
-- ========================================================

ALTER TABLE public.gift_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gifts_sent ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gift_portions_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.coin_ledger ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.open_when_letters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.surprise_collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.surprise_collection_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.treasure_hunts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hunt_clues ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hunt_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meetups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meetup_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.story_milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.memory_books ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dreams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dream_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.future_questionnaires ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.future_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.future_letters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.habits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.habit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.money_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.money_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.travel_wishlist ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trip_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.encouragements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.big_day_cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ad_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reward_log ENABLE ROW LEVEL SECURITY;

-- Public read for seeded catalogs
CREATE POLICY "Public read gift catalog" ON public.gift_catalog FOR SELECT TO authenticated USING (true);
CREATE POLICY "Public read encouragements" ON public.encouragements FOR SELECT TO authenticated USING (true);
CREATE POLICY "Public read ad config" ON public.ad_config FOR SELECT TO authenticated USING (true);

-- User-only Coin Ledger & Reward Log
CREATE POLICY "User owns coin ledger" ON public.coin_ledger FOR ALL TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "User owns reward log" ON public.reward_log FOR ALL TO authenticated USING (auth.uid() = user_id);

-- Pair Member Policies (Deny by default; Love and Friend pairs only via is_pair_member)
CREATE POLICY "Pair members gifts_sent" ON public.gifts_sent FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members gift_portions" ON public.gift_portions_log FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members open_when" ON public.open_when_letters FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members treasure_hunts" ON public.treasure_hunts FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members meetups" ON public.meetups FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members meetup_photos" ON public.meetup_photos FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members story_milestones" ON public.story_milestones FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members memory_books" ON public.memory_books FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members dreams" ON public.dreams FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members dream_steps" ON public.dream_steps FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members future_q" ON public.future_questionnaires FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members future_answers" ON public.future_answers FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members future_letters" ON public.future_letters FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members goals" ON public.goals FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members habits" ON public.habits FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members habit_logs" ON public.habit_logs FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members money_goals" ON public.money_goals FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members money_entries" ON public.money_entries FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members travel" ON public.travel_wishlist FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members trip_plans" ON public.trip_plans FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members wins" ON public.wins FOR ALL TO authenticated USING (public.is_pair_member(pair_id));
CREATE POLICY "Pair members big_days" ON public.big_day_cards FOR ALL TO authenticated USING (public.is_pair_member(pair_id));

-- Surprise Birthday Collections: Hidden from the honoree until the reveal date
CREATE POLICY "Surprise collection secrecy" ON public.surprise_collections FOR SELECT TO authenticated
USING (
    public.is_pair_member(pair_id) AND (
        auth.uid() = creator_id OR
        (auth.uid() = honoree_id AND (is_revealed = TRUE OR CURRENT_DATE >= reveal_date))
    )
);
CREATE POLICY "Surprise collection manage" ON public.surprise_collections FOR INSERT TO authenticated
WITH CHECK (public.is_pair_member(pair_id) AND auth.uid() = creator_id);
