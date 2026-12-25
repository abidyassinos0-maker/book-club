package tn.isgb.bookclub.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Informations saisies par un lecteur pour soumettre ou modifier son livre. */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LivreRequest {

    private String titre;
    private String auteur;
    private String description;
    private String lienContenu;
}
