package tn.isgb.bookclub.service;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Locale;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.ConnexionRequest;
import tn.isgb.bookclub.dto.InscriptionRequest;
import tn.isgb.bookclub.dto.ReponseAuthentificationDto;
import tn.isgb.bookclub.dto.UtilisateurAuthentifieDto;
import tn.isgb.bookclub.exception.CompteDejaExistantException;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.Administrateur;
import tn.isgb.bookclub.model.Lecteur;
import tn.isgb.bookclub.model.StatutCompte;
import tn.isgb.bookclub.model.Utilisateur;
import tn.isgb.bookclub.repository.UtilisateurRepository;

/** Registration and login for readers and administrators. */
@Service
public class AuthentificationService {

    private static final long DUREE_JETON_MINUTES = 60;

    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtEncoder jwtEncoder;

    public AuthentificationService(
            UtilisateurRepository utilisateurRepository,
            PasswordEncoder passwordEncoder,
            AuthenticationManager authenticationManager,
            JwtEncoder jwtEncoder) {
        this.utilisateurRepository = utilisateurRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.jwtEncoder = jwtEncoder;
    }

    @Transactional
    public ReponseAuthentificationDto inscrireLecteur(InscriptionRequest requete) {
        verifierInscription(requete);
        String email = requete.email().trim().toLowerCase(Locale.ROOT);
        if (utilisateurRepository.existsByEmailIgnoreCase(email)) {
            throw new CompteDejaExistantException("Cette adresse email est déjà utilisée.");
        }

        Lecteur lecteur = new Lecteur();
        lecteur.setPrenom(requete.prenom().trim());
        lecteur.setNom(requete.nom().trim());
        lecteur.setEmail(email);
        lecteur.setMotDePasseHash(passwordEncoder.encode(requete.motDePasse()));
        lecteur.setAdresse(normaliser(requete.adresse()));
        lecteur.setVille(normaliser(requete.ville()));
        lecteur.setEtat(normaliser(requete.etat()));
        lecteur.setStatutCompte(StatutCompte.ACTIF);

        return creerReponse(utilisateurRepository.save(lecteur));
    }

    @Transactional(readOnly = true)
    public ReponseAuthentificationDto connecter(ConnexionRequest requete) {
        if (requete == null || estVide(requete.email()) || estVide(requete.motDePasse())) {
            throw new RequeteInvalideException("L'email et le mot de passe sont obligatoires.");
        }
        Authentication authentification = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        requete.email().trim().toLowerCase(Locale.ROOT), requete.motDePasse()));
        Utilisateur utilisateur = utilisateurRepository.findByEmailIgnoreCase(authentification.getName())
                .orElseThrow(() -> new IllegalStateException("Le compte authentifié est introuvable."));
        return creerReponse(utilisateur);
    }

    @Transactional(readOnly = true)
    public UtilisateurAuthentifieDto consulterCompte(Long utilisateurId) {
        Utilisateur utilisateur = utilisateurRepository.findById(utilisateurId)
                .orElseThrow(() -> new IllegalStateException("Le compte du jeton est introuvable."));
        return new UtilisateurAuthentifieDto(
                utilisateur.getId(), utilisateur.getPrenom(), utilisateur.getNom(),
                utilisateur.getEmail(), roleDe(utilisateur));
    }

    private ReponseAuthentificationDto creerReponse(Utilisateur utilisateur) {
        Instant maintenant = Instant.now();
        Instant expiration = maintenant.plus(DUREE_JETON_MINUTES, ChronoUnit.MINUTES);
        String role = roleDe(utilisateur);
        JwtClaimsSet revendications = JwtClaimsSet.builder()
                .subject(utilisateur.getId().toString())
                .issuedAt(maintenant)
                .expiresAt(expiration)
                .claim("email", utilisateur.getEmail())
                .claim("role", role)
                .build();
        String jeton = jwtEncoder.encode(JwtEncoderParameters.from(
                JwsHeader.with(MacAlgorithm.HS256).build(), revendications)).getTokenValue();

        UtilisateurAuthentifieDto compte = new UtilisateurAuthentifieDto(
                utilisateur.getId(), utilisateur.getPrenom(), utilisateur.getNom(), utilisateur.getEmail(), role);
        return new ReponseAuthentificationDto(jeton, "Bearer", expiration, compte);
    }

    private void verifierInscription(InscriptionRequest requete) {
        if (requete == null || estVide(requete.prenom()) || estVide(requete.nom())
                || estVide(requete.email()) || !requete.email().trim().matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")
                || requete.prenom().trim().length() < 2 || requete.nom().trim().length() < 2
                || requete.prenom().trim().length() > 60 || requete.nom().trim().length() > 60
                || requete.motDePasse() == null || requete.motDePasse().length() < 8) {
            throw new RequeteInvalideException(
                    "Prénom, nom, email valide et mot de passe d'au moins 8 caractères sont obligatoires.");
        }
    }

    private String roleDe(Utilisateur utilisateur) {
        return utilisateur instanceof Administrateur ? "ADMIN" : "LECTEUR";
    }

    private String normaliser(String valeur) {
        return valeur == null || valeur.isBlank() ? null : valeur.trim();
    }

    private boolean estVide(String valeur) {
        return valeur == null || valeur.isBlank();
    }
}
