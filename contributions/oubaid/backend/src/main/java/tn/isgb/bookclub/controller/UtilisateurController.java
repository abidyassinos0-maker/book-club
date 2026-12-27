package tn.isgb.bookclub.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.core.annotation.AuthenticationPrincipal;

import tn.isgb.bookclub.dto.ModifierProfilRequest;
import tn.isgb.bookclub.dto.UtilisateurProfilDto;
import tn.isgb.bookclub.service.UtilisateurService;

/** Endpoints de consultation et de modification du profil personnel. */
@RestController
@RequestMapping("/api/users/me")
public class UtilisateurController {

    @Autowired
    private UtilisateurService utilisateurService;

    /** Retourne le profil de l'utilisateur identifié par le jeton de connexion. */
    @GetMapping
    public ResponseEntity<UtilisateurProfilDto> consulterProfil(
            @AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(utilisateurService.consulterProfil(Long.valueOf(jwt.getSubject())));
    }

    /** Modifie le profil sans permettre au client de changer le rôle ou le mot de passe. */
    @PutMapping
    public ResponseEntity<UtilisateurProfilDto> modifierProfil(
            @AuthenticationPrincipal Jwt jwt,
            @RequestBody ModifierProfilRequest requete) {
        return ResponseEntity.ok(utilisateurService.modifierProfil(Long.valueOf(jwt.getSubject()), requete));
    }
}
