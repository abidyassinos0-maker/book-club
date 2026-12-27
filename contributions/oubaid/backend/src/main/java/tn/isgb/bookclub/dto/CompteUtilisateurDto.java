package tn.isgb.bookclub.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Informations non sensibles d'un compte affichées à l'administrateur. */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CompteUtilisateurDto {

    private Long id;
    private String prenom;
    private String nom;
    private String email;
    private String role;
    private String statut;
}
