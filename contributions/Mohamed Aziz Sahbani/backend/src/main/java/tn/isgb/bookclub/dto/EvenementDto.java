package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;
import java.util.List;

/** Données échangées avec le frontend pour consulter et gérer un événement. */
public record EvenementDto(
        Long id,
        String titre,
        String description,
        LocalDateTime date,
        LocalDateTime dateFin,
        String lieu,
        List<Long> livreIds,
        List<LivreCatalogueDto> livres) {
}
