package tn.isgb.bookclub.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Champs modifiables par un utilisateur sur son profil. */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ModifierProfilRequest {

    private String prenom;
    private String nom;
    private String email;
    private String adresse;
    private String ville;
    private String etat;
}
