package tn.isgb.bookclub.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Inheritance;
import jakarta.persistence.InheritanceType;
import jakarta.persistence.Table;
import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.ToString;

/** Shared account data for readers and administrators. */
@Entity
@Table(name = "utilisateur")
@Inheritance(strategy = InheritanceType.JOINED)
@Data
@NoArgsConstructor
@AllArgsConstructor
public abstract class Utilisateur {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 60)
    private String prenom;

    @Column(nullable = false, length = 60)
    private String nom;

    @Column(nullable = false, unique = true, length = 150)
    private String email;

    /** Store the encoded password, never the plain-text value. */
    @Column(name = "mot_de_passe_hash", nullable = false)
    @JsonIgnore
    @ToString.Exclude
    private String motDePasseHash;

    /** Optional profile details shown and edited on the reader profile page. */
    @Column(length = 255)
    private String adresse;

    @Column(length = 100)
    private String ville;

    @Column(length = 100)
    private String etat;

    /** Account status used by the administrator to suspend or reactivate an account. */
    @Enumerated(EnumType.STRING)
    @Column(name = "statut_compte", nullable = false, length = 20,
            columnDefinition = "varchar(20) default 'ACTIF'")
    private StatutCompte statutCompte = StatutCompte.ACTIF;
}
