package tn.isgb.bookclub.model;

import java.time.LocalDateTime;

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
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

/** Association entre un lecteur et un livre avec son état de lecture personnel. */
@Entity
@Table(name = "statut_lecture", uniqueConstraints = @UniqueConstraint(
        name = "uk_statut_lecture_lecteur_livre",
        columnNames = {"lecteur_id", "livre_id"}))
@Getter
@Setter
@NoArgsConstructor
@EqualsAndHashCode(exclude = {"lecteur", "livre"})
@ToString(exclude = {"lecteur", "livre"})
public class Lecture {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lecteur_id", nullable = false)
    private Lecteur lecteur;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "livre_id", nullable = false)
    private Livre livre;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private StatutLecture statut;

    @Column(name = "date_mise_a_jour", nullable = false)
    private LocalDateTime dateMiseAJour;

    @PrePersist
    @PreUpdate
    private void actualiserDate() {
        dateMiseAJour = LocalDateTime.now();
    }
}
