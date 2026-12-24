package tn.isgb.bookclub.dto;

/** Public registration data. Registration always creates a reader account. */
public record InscriptionRequest(
        String prenom,
        String nom,
        String email,
        String motDePasse,
        String adresse,
        String ville,
        String etat) {
}
