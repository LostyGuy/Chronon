-- NULL means "no outline colour".
ALTER TABLE public.events ALTER COLUMN highlight_color_id DROP NOT NULL;

-- The app never saved the chosen colour, so existing rows only hold the default.
UPDATE public.events SET highlight_color_id = NULL;
