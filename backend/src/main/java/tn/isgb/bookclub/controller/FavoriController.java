package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.dto.LecteurFavoriDto;
import tn.isgb.bookclub.dto.LivreFavoriDto;
import tn.isgb.bookclub.service.FavoriService;

/** Favorite endpoints use the reader identity from the verified JWT. */
@RestController
@RequestMapping("/api/lecteurs/me")
public class FavoriController {

    private final FavoriService favoriService;

    public FavoriController(FavoriService favoriService) {
        this.favoriService = favoriService;
    }

    @PostMapping("/favoris/{livreId}")
    public ResponseEntity<Void> ajouterFavori(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId) {
        favoriService.ajouterFavori(idLecteur(jwt), livreId);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/favoris/{livreId}")
    public ResponseEntity<Void> retirerFavori(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId) {
        favoriService.retirerFavori(idLecteur(jwt), livreId);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/favoris")
    public ResponseEntity<List<LivreFavoriDto>> consulterFavoris(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(favoriService.consulterFavoris(idLecteur(jwt)));
    }

    @GetMapping("/livres/{livreId}/favoris/lecteurs")
    public ResponseEntity<List<LecteurFavoriDto>> consulterLecteursAyantFavori(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId) {
        return ResponseEntity.ok(favoriService.consulterLecteursAyantFavori(idLecteur(jwt), livreId));
    }

    private Long idLecteur(Jwt jwt) {
        return Long.valueOf(jwt.getSubject());
    }
}
