package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.dto.LivreSoumisDto;
import tn.isgb.bookclub.service.LivreGestionService;
import tn.isgb.bookclub.service.LivreValidationService;

/** Endpoints d'administration pour les livres soumis a validation. */
@RestController
@RequestMapping("/api/admin/livres")
public class LivreValidationController {

    @Autowired
    private LivreValidationService livreValidationService;

    @Autowired
    private LivreGestionService livreGestionService;

    /** Liste les livres en attente de validation. */
    @GetMapping("/en-attente")
    public ResponseEntity<List<LivreSoumisDto>> consulterLivresEnAttente() {
        // SecurityConfig restricts this route to ADMIN.
        return ResponseEntity.ok(livreValidationService.consulterLivresEnAttente());
    }

    /** Valide le livre identifie. */
    @PatchMapping("/{livreId}/valider")
    public ResponseEntity<Void> validerLivre(@PathVariable Long livreId) {
        // SecurityConfig restricts this route to ADMIN.
        livreValidationService.validerLivre(livreId);
        return ResponseEntity.noContent().build();
    }

    /** Refuse le livre identifié tout en conservant la soumission. */
    @PatchMapping("/{livreId}/refuser")
    public ResponseEntity<Void> refuserLivre(@PathVariable Long livreId) {
        // SecurityConfig restricts this route to ADMIN.
        livreValidationService.refuserLivre(livreId);
        return ResponseEntity.noContent().build();
    }

    /** Removes any book from the catalogue, including its reviews, favorites and reading states. */
    @DeleteMapping("/{livreId}")
    public ResponseEntity<Void> supprimerLivre(@PathVariable Long livreId) {
        livreGestionService.supprimerLivreParAdministrateur(livreId);
        return ResponseEntity.noContent().build();
    }
}
