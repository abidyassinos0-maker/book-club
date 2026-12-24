package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Informations d'un livre affiché dans la liste des favoris. */
// DTO spécifique à Book Club : contient les champs nécessaires à US-07 sans exposer les relations JPA.
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LivreFavoriDto {

    private Long livreId;
    private String titre;
    private String auteur;
    private String description;
    private String couvertureUrl;
    private String lienContenu;
    private String contenuPdfUrl;
    private LocalDateTime dateAjout;
}
