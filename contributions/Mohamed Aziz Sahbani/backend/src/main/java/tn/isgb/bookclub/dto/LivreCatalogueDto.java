package tn.isgb.bookclub.dto;

/** Public data for a validated book in the visitor catalogue. */
public record LivreCatalogueDto(
        Long livreId,
        String titre,
        String auteur,
        String description,
        String lecteurPrenom,
        String lecteurNom,
        String couvertureUrl,
        String lienContenu,
        String contenuPdfUrl) {
}
