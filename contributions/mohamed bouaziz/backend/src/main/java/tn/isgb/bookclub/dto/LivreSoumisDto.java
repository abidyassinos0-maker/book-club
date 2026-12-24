package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Donnees utiles a l'administrateur pour examiner un livre soumis. */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LivreSoumisDto {

    private Long livreId;
    private String titre;
    private String auteur;
    private String description;
    private String couvertureUrl;
    private String lienContenu;
    private String contenuPdfUrl;
    private String lecteurPrenom;
    private String lecteurNom;
    private LocalDateTime dateSoumission;
}
