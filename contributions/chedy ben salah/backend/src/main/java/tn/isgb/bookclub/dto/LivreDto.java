package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Réponse sans exposition directe de l'entité JPA. */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LivreDto {

    private Long id;
    private String titre;
    private String auteur;
    private String description;
    private String couvertureUrl;
    private String lienContenu;
    private String contenuPdfUrl;
    private String statut;
    private LocalDateTime dateSoumission;
}
