package tn.isgb.bookclub.dto;

/** Credentials used by both readers and administrators. */
public record ConnexionRequest(String email, String motDePasse) {
}
