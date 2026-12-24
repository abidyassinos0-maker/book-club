package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.dto.StatutLectureDto;
import tn.isgb.bookclub.dto.StatutLectureRequest;
import tn.isgb.bookclub.service.StatutLectureService;

/** Endpoints des états de lecture associés au lecteur connecté. */
@RestController
@RequestMapping("/api/lecteurs/me")
public class StatutLectureController {

    private final StatutLectureService statutLectureService;

    public StatutLectureController(StatutLectureService statutLectureService) {
        this.statutLectureService = statutLectureService;
    }

    @GetMapping("/statuts-lecture")
    public ResponseEntity<List<StatutLectureDto>> consulterStatuts(@AuthenticationPrincipal Jwt jwt) {
        return ResponseEntity.ok(statutLectureService.consulterStatuts(idLecteur(jwt)));
    }

    @PutMapping("/livres/{livreId}/statut-lecture")
    public ResponseEntity<StatutLectureDto> modifierStatut(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable Long livreId,
            @RequestBody StatutLectureRequest requete) {
        return ResponseEntity.ok(statutLectureService.modifierStatut(idLecteur(jwt), livreId, requete));
    }

    private Long idLecteur(Jwt jwt) {
        return Long.valueOf(jwt.getSubject());
    }
}
