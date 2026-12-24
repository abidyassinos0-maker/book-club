package tn.isgb.bookclub.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import tn.isgb.bookclub.model.Administrateur;
import tn.isgb.bookclub.model.StatutCompte;
import tn.isgb.bookclub.model.Utilisateur;
import tn.isgb.bookclub.repository.UtilisateurRepository;

/** Optionally creates the first administrator from local environment settings. */
@Configuration
public class AdministrateurInitialiseur {

    @Bean
    ApplicationRunner initialiserAdministrateur(
            UtilisateurRepository utilisateurRepository,
            PasswordEncoder passwordEncoder,
            @Value("${app.admin.email:}") String email,
            @Value("${app.admin.password:}") String password,
            @Value("${app.admin.first-name:}") String firstName,
            @Value("${app.admin.last-name:}") String lastName) {
        return arguments -> {
            if (email.isBlank() && password.isBlank() && firstName.isBlank() && lastName.isBlank()) {
                return;
            }
            if (email.isBlank() || password.length() < 8 || firstName.isBlank() || lastName.isBlank()) {
                throw new IllegalStateException(
                        "Configure ADMIN_EMAIL, ADMIN_PASSWORD (8+ chars), ADMIN_FIRST_NAME and ADMIN_LAST_NAME together.");
            }
            Utilisateur existant = utilisateurRepository.findByEmailIgnoreCase(email.trim()).orElse(null);
            if (existant instanceof Administrateur) {
                return;
            }
            if (existant != null) {
                throw new IllegalStateException("ADMIN_EMAIL is already used by a reader account.");
            }

            Administrateur administrateur = new Administrateur();
            administrateur.setPrenom(firstName.trim());
            administrateur.setNom(lastName.trim());
            administrateur.setEmail(email.trim().toLowerCase(java.util.Locale.ROOT));
            administrateur.setMotDePasseHash(passwordEncoder.encode(password));
            administrateur.setStatutCompte(StatutCompte.ACTIF);
            utilisateurRepository.save(administrateur);
        };
    }
}
