package tn.isgb.bookclub.dto;

import java.time.Instant;

/** Bearer token and safe account details returned to the React application. */
public record ReponseAuthentificationDto(
        String accessToken,
        String tokenType,
        Instant expireLe,
        UtilisateurAuthentifieDto utilisateur) {
}
