package tn.isgb.bookclub.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Informations de profil visibles par l'utilisateur connecté. */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class UtilisateurProfilDto {

    private Long id;
    private String prenom;
    private String nom;
    private String email;
    private String adresse;
    private String ville;
    private String etat;
    private String role;
}
