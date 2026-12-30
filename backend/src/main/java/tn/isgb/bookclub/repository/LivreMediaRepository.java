package tn.isgb.bookclub.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Reads and writes large book media separately from catalogue metadata. */
@Repository
public class LivreMediaRepository {

    private final JdbcTemplate jdbcTemplate;

    public LivreMediaRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public void enregistrerCouverture(Long livreId, byte[] contenu, String typeContenu) {
        jdbcTemplate.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO livre_fichier (livre_id, couverture_contenu, couverture_type)
                    VALUES (?, ?, ?)
                    ON CONFLICT (livre_id) DO UPDATE
                    SET couverture_contenu = EXCLUDED.couverture_contenu,
                        couverture_type = EXCLUDED.couverture_type
                    """);
            statement.setLong(1, livreId);
            statement.setBytes(2, contenu);
            statement.setString(3, typeContenu);
            return statement;
        });
    }

    public void enregistrerPdf(Long livreId, byte[] contenu) {
        jdbcTemplate.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO livre_fichier (livre_id, contenu_pdf, contenu_pdf_type)
                    VALUES (?, ?, 'application/pdf')
                    ON CONFLICT (livre_id) DO UPDATE
                    SET contenu_pdf = EXCLUDED.contenu_pdf,
                        contenu_pdf_type = EXCLUDED.contenu_pdf_type
                    """);
            statement.setLong(1, livreId);
            statement.setBytes(2, contenu);
            return statement;
        });
    }

    public Optional<FichierBinaire> consulterCouverture(Long livreId) {
        return consulter("SELECT couverture_contenu, couverture_type FROM livre_fichier WHERE livre_id = ? AND couverture_contenu IS NOT NULL", livreId);
    }

    public Optional<FichierBinaire> consulterPdf(Long livreId) {
        return consulter("SELECT contenu_pdf, contenu_pdf_type FROM livre_fichier WHERE livre_id = ? AND contenu_pdf IS NOT NULL", livreId);
    }

    public boolean possedeCouverture(Long livreId) {
        return jdbcTemplate.queryForObject(
                "SELECT EXISTS (SELECT 1 FROM livre_fichier WHERE livre_id = ? AND couverture_contenu IS NOT NULL)",
                Boolean.class, livreId);
    }

    public boolean possedePdf(Long livreId) {
        return jdbcTemplate.queryForObject(
                "SELECT EXISTS (SELECT 1 FROM livre_fichier WHERE livre_id = ? AND contenu_pdf IS NOT NULL)",
                Boolean.class, livreId);
    }

    private Optional<FichierBinaire> consulter(String sql, Long livreId) {
        List<FichierBinaire> resultats = jdbcTemplate.query(sql,
                (resultat, numero) -> new FichierBinaire(resultat.getBytes(1), resultat.getString(2)), livreId);
        return resultats.stream().findFirst();
    }

    public record FichierBinaire(byte[] contenu, String typeContenu) {
    }
}
