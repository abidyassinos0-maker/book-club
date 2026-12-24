package tn.isgb.bookclub.model;

import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.EqualsAndHashCode;
import lombok.ToString;

/** Relational representation of the Lecteur–Livre "favorise" association. */
@Entity
@Table(name = "favori", uniqueConstraints = @UniqueConstraint(
        name = "uk_favori_lecteur_livre",
        columnNames = {"lecteur_id", "livre_id"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(exclude = {"lecteur", "livre"})
@ToString(exclude = {"lecteur", "livre"})
public class Favori {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lecteur_id", nullable = false)
    private Lecteur lecteur;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "livre_id", nullable = false)
    private Livre livre;

    @Column(name = "date_ajout", nullable = false)
    private LocalDateTime dateAjout;

    /** Initialise la date lors de la première sauvegarde, comme dateCreation dans Task du todoList. */
    @PrePersist
    private void initialiserDateAjout() {
        if (dateAjout == null) {
            dateAjout = LocalDateTime.now();
        }
    }
}
