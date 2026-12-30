package tn.isgb.bookclub.model;

import java.time.LocalDateTime;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.EqualsAndHashCode;
import lombok.ToString;

/** A book submitted by a reader and validated by an administrator. */
@Entity
@Table(name = "livre")
@Data
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(exclude = "lecteur")
@ToString(exclude = "lecteur")
public class Livre {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String titre;

    @Column(nullable = false, length = 150)
    private String auteur;

    @Column(nullable = false, length = 2000)
    private String description;

    @Column(name = "couverture_url", length = 500)
    private String couvertureUrl;

    @Column(name = "lien_contenu", length = 2048)
    private String lienContenu;

    @Column(name = "contenu_pdf_nom", length = 100)
    @JsonIgnore
    private String contenuPdfNom;

    @Column(name = "contenu_pdf_present", nullable = false)
    private boolean contenuPdfPresent;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lecteur_id", nullable = false)
    private Lecteur lecteur;

    /** Statut métier utilisé pour distinguer attente, validation et refus. */
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private StatutLivre statut;

    /** Date à laquelle le lecteur a soumis le livre pour validation. */
    @Column(name = "date_soumission", nullable = false)
    private LocalDateTime dateSoumission;

    /** Remplit automatiquement la date à la première sauvegarde du livre. */
    @PrePersist
    private void initialiserDateSoumission() {
        if (dateSoumission == null) {
            dateSoumission = LocalDateTime.now();
        }
        if (statut == null) {
            statut = StatutLivre.EN_ATTENTE;
        }
    }

    /** Public reader route; the PDF bytes are stored separately from catalogue metadata. */
    public String getContenuPdfUrl() {
        return (!contenuPdfPresent && contenuPdfNom == null) || id == null
                ? null : "/api/livres/" + id + "/contenu";
    }
}
