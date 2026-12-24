package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.dto.AvisDto;
import tn.isgb.bookclub.dto.AvisRequest;
import tn.isgb.bookclub.service.AvisService;

@RestController
@RequestMapping("/api")
public class AvisController {
    private final AvisService avisService;

    public AvisController(AvisService avisService) {
        this.avisService = avisService;
    }

    @GetMapping("/livres/{livreId}/avis")
    public ResponseEntity<List<AvisDto>> consulterAvis(@PathVariable Long livreId) {
        return ResponseEntity.ok(avisService.consulterAvisDuLivre(livreId));
    }

    @GetMapping("/lecteurs/me/avis")
    public ResponseEntity<List<AvisDto>> consulterMesAvis(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(avisService.consulterMesAvis(idLecteur(jwt)));
    }

    @PostMapping("/livres/{livreId}/avis")
    public ResponseEntity<AvisDto> publier(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId,
            @RequestBody AvisRequest requete) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(avisService.publier(idLecteur(jwt), livreId, requete));
    }

    @PutMapping("/lecteurs/me/avis/{avisId}")
    public ResponseEntity<AvisDto> modifier(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long avisId,
            @RequestBody AvisRequest requete) {
        return ResponseEntity.ok(avisService.modifier(idLecteur(jwt), avisId, requete));
    }

    @DeleteMapping("/lecteurs/me/avis/{avisId}")
    public ResponseEntity<Void> supprimer(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long avisId) {
        avisService.supprimer(idLecteur(jwt), avisId);
        return ResponseEntity.noContent().build();
    }

    private Long idLecteur(Jwt jwt) {
        return Long.valueOf(jwt.getSubject());
    }
}
