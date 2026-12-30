DO $$
BEGIN
    IF to_regclass('public.lecture') IS NOT NULL
       AND EXISTS (SELECT 1 FROM public.lecture) THEN
        RAISE EXCEPTION 'Cannot drop public.lecture: the table contains data.';
    END IF;

    IF to_regclass('public.avis_livre') IS NOT NULL
       AND EXISTS (SELECT 1 FROM public.avis_livre) THEN
        RAISE EXCEPTION 'Cannot drop public.avis_livre: the table contains data.';
    END IF;
END $$;

DROP TABLE IF EXISTS public.avis_livre;
DROP TABLE IF EXISTS public.lecture;
