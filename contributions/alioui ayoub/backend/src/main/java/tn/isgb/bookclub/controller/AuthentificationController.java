package tn.isgb.bookclub.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;

import tn.isgb.bookclub.dto.ConnexionRequest;
import tn.isgb.bookclub.dto.InscriptionRequest;
import tn.isgb.bookclub.dto.ReponseAuthentificationDto;
import tn.isgb.bookclub.dto.UtilisateurAuthentifieDto;
import tn.isgb.bookclub.service.AuthentificationService;

/** Public reader registration and shared login endpoints. */
@RestController
@RequestMapping("/api/auth")
public class AuthentificationController {

    private final AuthentificationService authentificationService;

    public AuthentificationController(AuthentificationService authentificationService) {
        this.authentificationService = authentificationService;
    }

    @PostMapping("/register")
    public ResponseEntity<ReponseAuthentificationDto> inscrire(@RequestBody InscriptionRequest requete) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(authentificationService.inscrireLecteur(requete));
    }

    @PostMapping("/login")
    public ResponseEntity<ReponseAuthentificationDto> connecter(@RequestBody ConnexionRequest requete) {
        return ResponseEntity.ok(authentificationService.connecter(requete));
    }

    @org.springframework.web.bind.annotation.GetMapping("/me")
    public ResponseEntity<UtilisateurAuthentifieDto> consulterCompteConnecte(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(authentificationService.consulterCompte(Long.valueOf(jwt.getSubject())));
    }
}
