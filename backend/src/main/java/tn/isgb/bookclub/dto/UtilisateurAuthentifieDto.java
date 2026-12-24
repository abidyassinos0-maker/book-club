package tn.isgb.bookclub.dto;

/** Safe account data returned after a successful login or registration. */
public record UtilisateurAuthentifieDto(
        Long id,
        String prenom,
        String nom,
        String email,
        String role) {
}
