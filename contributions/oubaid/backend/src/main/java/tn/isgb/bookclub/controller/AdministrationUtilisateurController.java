package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.dto.CompteUtilisateurDto;
import tn.isgb.bookclub.service.UtilisateurService;

/** Endpoints de gestion des comptes destinés à l'administrateur. */
@RestController
@RequestMapping("/api/users")
public class AdministrationUtilisateurController {

    @Autowired
    private UtilisateurService utilisateurService;

    /** Retourne les comptes sans leurs mots de passe. */
    @GetMapping
    public ResponseEntity<List<CompteUtilisateurDto>> consulterComptes() {
        // SecurityConfig restricts this route to ADMIN.
        return ResponseEntity.ok(utilisateurService.consulterComptes());
    }

    /** Bascule le statut d'un compte entre actif et suspendu. */
    @PatchMapping("/{utilisateurId}/statut")
    public ResponseEntity<CompteUtilisateurDto> basculerStatut(@PathVariable Long utilisateurId) {
        // SecurityConfig restricts this route to ADMIN.
        return ResponseEntity.ok(utilisateurService.basculerStatut(utilisateurId));
    }

    /** Supprime un compte. */
    @DeleteMapping("/{utilisateurId}")
    public ResponseEntity<Void> supprimerCompte(@PathVariable Long utilisateurId) {
        // SecurityConfig restricts this route to ADMIN.
        utilisateurService.supprimerCompte(utilisateurId);
        return ResponseEntity.noContent().build();
    }
}
