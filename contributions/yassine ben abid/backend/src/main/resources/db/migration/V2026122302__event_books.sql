-- Reusable optional event book collections. Hibernate creates these objects on a fresh database;
-- this migration upgrades databases where Flyway is already managing the schema.
DO $$
BEGIN
    IF to_regclass('public.evenement') IS NOT NULL THEN
        ALTER TABLE public.evenement ADD COLUMN IF NOT EXISTS date_fin timestamp without time zone;
    END IF;

    IF to_regclass('public.evenement') IS NOT NULL AND to_regclass('public.livre') IS NOT NULL THEN
        CREATE TABLE IF NOT EXISTS public.evenement_livre (
            evenement_id bigint NOT NULL,
            livre_id bigint NOT NULL,
            CONSTRAINT pk_evenement_livre PRIMARY KEY (evenement_id, livre_id),
            CONSTRAINT fk_evenement_livre_evenement FOREIGN KEY (evenement_id)
                REFERENCES public.evenement(id) ON DELETE CASCADE,
            CONSTRAINT fk_evenement_livre_livre FOREIGN KEY (livre_id)
                REFERENCES public.livre(id) ON DELETE CASCADE
        );
        CREATE INDEX IF NOT EXISTS idx_evenement_livre_livre_id
            ON public.evenement_livre(livre_id);
    END IF;
END $$;
