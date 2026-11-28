-- ========================================================
-- VIRTUAL PET / PLANT MIGRATION & RLS
-- ========================================================

CREATE TABLE IF NOT EXISTS public.pets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pair_id UUID UNIQUE NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    name TEXT NOT NULL DEFAULT 'Blossom',
    pet_type TEXT NOT NULL CHECK (pet_type IN ('heart_plant', 'kitten', 'star_creature')),
    skin TEXT NOT NULL DEFAULT 'default',
    stage INT NOT NULL DEFAULT 1 CHECK (stage BETWEEN 1 AND 4), -- 1: Sprout/Baby, 2: Day 7, 3: Day 30, 4: Day 100
    streak_days INT NOT NULL DEFAULT 0,
    is_sad BOOLEAN NOT NULL DEFAULT FALSE,
    both_checked_in_today BOOLEAN NOT NULL DEFAULT FALSE,
    unlocked_skins JSONB NOT NULL DEFAULT '["default"]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_pets_pair ON public.pets(pair_id);

CREATE TABLE IF NOT EXISTS public.pet_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pet_id UUID NOT NULL REFERENCES public.pets(id) ON DELETE CASCADE,
    pair_id UUID NOT NULL REFERENCES public.pairs(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    event_type TEXT NOT NULL CHECK (event_type IN ('nourish', 'name_change', 'skin_change', 'stage_up', 'streak_broken', 'recovered')),
    details JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_pet_events_pet ON public.pet_events(pet_id);
CREATE INDEX IF NOT EXISTS idx_pet_events_pair ON public.pet_events(pair_id);

-- Enable RLS on both tables (Deny by default)
ALTER TABLE public.pets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pet_events ENABLE ROW LEVEL SECURITY;

-- Strict Pair Member Policies: Only members of the pair can view and modify
CREATE POLICY "Pair members can view their shared pet"
    ON public.pets FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "Pair members can update their shared pet"
    ON public.pets FOR UPDATE
    USING (public.is_pair_member(pair_id))
    WITH CHECK (public.is_pair_member(pair_id));

CREATE POLICY "Pair members can insert pet"
    ON public.pets FOR INSERT
    WITH CHECK (public.is_pair_member(pair_id));

CREATE POLICY "Pair members can view pet events"
    ON public.pet_events FOR SELECT
    USING (public.is_pair_member(pair_id));

CREATE POLICY "Pair members can record pet events"
    ON public.pet_events FOR INSERT
    WITH CHECK (public.is_pair_member(pair_id) AND auth.uid() = user_id);
