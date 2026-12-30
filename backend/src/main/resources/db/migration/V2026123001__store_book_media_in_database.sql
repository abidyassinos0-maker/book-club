ALTER TABLE livre
    ADD COLUMN IF NOT EXISTS contenu_pdf_present BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS livre_fichier (
    livre_id BIGINT PRIMARY KEY REFERENCES livre(id) ON DELETE CASCADE,
    couverture_contenu BYTEA,
    couverture_type VARCHAR(100),
    contenu_pdf BYTEA,
    contenu_pdf_type VARCHAR(100),
    CONSTRAINT ck_livre_fichier_couverture_type CHECK (
        (couverture_contenu IS NULL AND couverture_type IS NULL)
        OR (couverture_contenu IS NOT NULL AND couverture_type IS NOT NULL)
    ),
    CONSTRAINT ck_livre_fichier_pdf_type CHECK (
        (contenu_pdf IS NULL AND contenu_pdf_type IS NULL)
        OR (contenu_pdf IS NOT NULL AND contenu_pdf_type = 'application/pdf')
    )
);
