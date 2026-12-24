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
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "groupe_signalement")
@Getter @Setter @NoArgsConstructor
public class SignalementGroupe {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "groupe_id", nullable = false,
            foreignKey = @ForeignKey(name = "fk_groupe_signalement_groupe_lecture"))
    private GroupeLecture groupe;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "rapporteur_id", nullable = false)
    private Lecteur rapporteur;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "lecteur_signale_id")
    private Lecteur lecteurSignale;

    @Column(nullable = false, length = 1000)
    private String motif;

    @Column(name = "date_signalement", nullable = false)
    private LocalDateTime dateSignalement;

    @PrePersist
    void initialiserDate() { if (dateSignalement == null) dateSignalement = LocalDateTime.now(); }
}
