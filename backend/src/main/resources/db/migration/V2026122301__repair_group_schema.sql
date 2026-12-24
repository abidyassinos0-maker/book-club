-- Repair legacy group tables without deleting any user data.
-- Hibernate's update mode does not replace an existing foreign key that points
-- at an obsolete table name, so align the group child tables with GroupeLecture.

DO $$
DECLARE
    child_table text;
    child_oid regclass;
    parent_oid regclass := to_regclass('public.groupe_lecture');
    group_attnum smallint;
    fk record;
BEGIN
    IF parent_oid IS NULL THEN
        -- On a fresh database Hibernate will create the tables after Flyway.
        RETURN;
    END IF;

    IF to_regclass('public.groupe_membre') IS NOT NULL THEN
        ALTER TABLE public.groupe_membre
            ADD COLUMN IF NOT EXISTS date_adhesion timestamp without time zone;
        UPDATE public.groupe_membre
           SET date_adhesion = CURRENT_TIMESTAMP
         WHERE date_adhesion IS NULL;
        ALTER TABLE public.groupe_membre
            ALTER COLUMN date_adhesion SET DEFAULT CURRENT_TIMESTAMP,
            ALTER COLUMN date_adhesion SET NOT NULL;

        ALTER TABLE public.groupe_membre
            ADD COLUMN IF NOT EXISTS role varchar(20);
        UPDATE public.groupe_membre
           SET role = 'MEMBRE'
         WHERE role IS NULL;
        ALTER TABLE public.groupe_membre
            ALTER COLUMN role SET DEFAULT 'MEMBRE',
            ALTER COLUMN role SET NOT NULL;
    END IF;

    FOREACH child_table IN ARRAY ARRAY['groupe_membre', 'groupe_message', 'groupe_signalement'] LOOP
        child_oid := to_regclass('public.' || child_table);
        IF child_oid IS NULL THEN
            CONTINUE;
        END IF;

        SELECT a.attnum INTO group_attnum
          FROM pg_attribute a
         WHERE a.attrelid = child_oid AND a.attname = 'groupe_id' AND NOT a.attisdropped;
        IF group_attnum IS NULL THEN
            CONTINUE;
        END IF;

        -- Drop only stale foreign keys that involve groupe_id and point somewhere
        -- other than the entity's actual table. Keep every other constraint.
        FOR fk IN
            SELECT c.conname
              FROM pg_constraint c
             WHERE c.contype = 'f'
               AND c.conrelid = child_oid
               AND group_attnum = ANY(c.conkey)
               AND c.confrelid <> parent_oid
        LOOP
            EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I', child_oid, fk.conname);
        END LOOP;

        IF NOT EXISTS (
            SELECT 1
              FROM pg_constraint c
             WHERE c.contype = 'f'
               AND c.conrelid = child_oid
               AND c.confrelid = parent_oid
               AND group_attnum = ANY(c.conkey)
        ) THEN
            EXECUTE format(
                'ALTER TABLE %s ADD CONSTRAINT %I FOREIGN KEY (groupe_id) REFERENCES public.groupe_lecture(id) NOT VALID',
                child_oid,
                'fk_' || child_table || '_groupe_lecture'
            );
        END IF;
    END LOOP;
END $$;
