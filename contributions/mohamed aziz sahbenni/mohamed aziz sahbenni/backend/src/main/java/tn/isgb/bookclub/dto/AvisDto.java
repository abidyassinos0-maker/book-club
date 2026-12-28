package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;

public record AvisDto(
        Long avisId,
        Long livreId,
        String lecteurPrenom,
        String lecteurNom,
        short note,
        String commentaire,
        LocalDateTime dateCreation,
        LocalDateTime dateModification) {
}
