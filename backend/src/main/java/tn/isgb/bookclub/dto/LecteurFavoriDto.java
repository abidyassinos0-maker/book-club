package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Informations publiques d'un lecteur ayant ajouté un livre à ses favoris. */
// DTO spécifique à Book Club : exclut l'email et le mot de passe hashé hérités de Utilisateur.
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LecteurFavoriDto {

    private Long lecteurId;
    private String prenom;
    private String nom;
    private LocalDateTime dateAjout;
}
