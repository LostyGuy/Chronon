CREATE TABLE IF NOT EXISTS public.event_details (
    event_id bigint PRIMARY KEY
        REFERENCES public.events (event_id) ON DELETE CASCADE,
    type text NOT NULL DEFAULT 'lecture'
        CHECK (type IN ('lecture', 'lab', 'exercise', 'project')),
    change_status text NOT NULL DEFAULT 'none'
        CHECK (change_status IN ('none', 'roomChanged', 'cancelled')),
    room text NOT NULL DEFAULT '',
    building text NOT NULL DEFAULT '',
    instructor text NOT NULL DEFAULT '',
    subgroup text NOT NULL DEFAULT 'Wszystkie',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.event_details ENABLE ROW LEVEL SECURITY;
