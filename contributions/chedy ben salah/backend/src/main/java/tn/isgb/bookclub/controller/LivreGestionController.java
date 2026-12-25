package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.core.annotation.AuthenticationPrincipal;

import tn.isgb.bookclub.dto.LivreDto;
import tn.isgb.bookclub.dto.LivreRequest;
import tn.isgb.bookclub.service.LivreGestionService;

/** Endpoints de soumission et gestion des livres d'un lecteur. */
@RestController
@RequestMapping("/api/lecteurs/me/livres")
public class LivreGestionController {

    @Autowired
    private LivreGestionService livreGestionService;

    /** Liste les livres du lecteur, avec leur statut de validation. */
    @GetMapping
    public ResponseEntity<List<LivreDto>> consulterMesLivres(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(livreGestionService.consulterMesLivres(Long.valueOf(jwt.getSubject())));
    }

    /** Soumet un livre en attente de validation. */
    @PostMapping(consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<LivreDto> ajouterLivre(
            @AuthenticationPrincipal Jwt jwt,
            @RequestBody LivreRequest requete) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(livreGestionService.ajouterLivre(Long.valueOf(jwt.getSubject()), requete));
    }

    /** Modifie un livre à soi et le replace dans la file de validation. */
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<LivreDto> ajouterLivreAvecCouverture(
            @AuthenticationPrincipal Jwt jwt,
            @RequestPart("livre") LivreRequest requete,
            @RequestPart(value = "couverture", required = false) MultipartFile couverture,
            @RequestPart(value = "contenuPdf", required = false) MultipartFile contenuPdf) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(livreGestionService.ajouterLivre(Long.valueOf(jwt.getSubject()), requete, couverture, contenuPdf));
    }

    @PutMapping(value = "/{livreId}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<LivreDto> modifierLivre(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId,
            @RequestBody LivreRequest requete) {
        return ResponseEntity.ok(livreGestionService.modifierLivre(
                Long.valueOf(jwt.getSubject()), livreId, requete));
    }

    @PutMapping(value = "/{livreId}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<LivreDto> modifierLivreAvecCouverture(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId,
            @RequestPart("livre") LivreRequest requete,
            @RequestPart(value = "couverture", required = false) MultipartFile couverture,
            @RequestPart(value = "contenuPdf", required = false) MultipartFile contenuPdf) {
        return ResponseEntity.ok(livreGestionService.modifierLivre(
                Long.valueOf(jwt.getSubject()), livreId, requete, couverture, contenuPdf));
    }

    /** Supprime un livre à soi et les favoris correspondants. */
    @DeleteMapping("/{livreId}")
    public ResponseEntity<Void> supprimerLivre(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId) {
        livreGestionService.supprimerLivre(Long.valueOf(jwt.getSubject()), livreId);
        return ResponseEntity.noContent().build();
    }
}
