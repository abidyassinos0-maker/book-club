package tn.isgb.bookclub.model;

import java.time.LocalDateTime;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.ForeignKey;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "groupe_membre", uniqueConstraints = @UniqueConstraint(columnNames = {"groupe_id", "lecteur_id"}))
@Getter @Setter @NoArgsConstructor
public class MembreGroupe {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "groupe_id", nullable = false,
            foreignKey = @ForeignKey(name = "fk_groupe_membre_groupe_lecture"))
    private GroupeLecture groupe;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lecteur_id", nullable = false)
    private Lecteur lecteur;

    @Column(nullable = false, length = 20)
    private String role = "MEMBRE";

    @Column(name = "date_adhesion", nullable = false)
    private LocalDateTime dateAdhesion;

    @PrePersist
    void initialiserDate() { if (dateAdhesion == null) dateAdhesion = LocalDateTime.now(); }
}
