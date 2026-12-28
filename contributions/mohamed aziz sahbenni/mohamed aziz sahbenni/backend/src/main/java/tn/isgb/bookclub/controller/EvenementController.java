package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.dto.EvenementDto;
import tn.isgb.bookclub.service.EvenementService;

/** Endpoints de consultation publique et de gestion administrative des événements. */
@RestController
@RequestMapping("/api")
public class EvenementController {

    @Autowired
    private EvenementService evenementService;

    /** Liste les événements à venir pour les lecteurs et visiteurs. */
    @GetMapping("/evenements")
    public ResponseEntity<List<EvenementDto>> consulterEvenementsAVenir() {
        return ResponseEntity.ok(evenementService.consulterEvenementsAVenir());
    }

    /** Liste tous les événements pour l'administration, y compris les événements passés. */
    @GetMapping("/admin/evenements")
    public ResponseEntity<List<EvenementDto>> consulterTousLesEvenements() {
        // SecurityConfig restricts this route to ADMIN.
        return ResponseEntity.ok(evenementService.consulterTousLesEvenements());
    }

    /** Crée un événement. */
    @PostMapping("/admin/evenements")
    public ResponseEntity<EvenementDto> ajouterEvenement(@RequestBody EvenementDto evenementDto) {
        // SecurityConfig restricts this route to ADMIN.
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(evenementService.ajouterEvenement(evenementDto));
    }

    /** Modifie un événement existant. */
    @PutMapping("/admin/evenements/{evenementId}")
    public ResponseEntity<EvenementDto> modifierEvenement(
            @PathVariable Long evenementId,
            @RequestBody EvenementDto evenementDto) {
        // SecurityConfig restricts this route to ADMIN.
        return ResponseEntity.ok(evenementService.modifierEvenement(evenementId, evenementDto));
    }

    /** Supprime un événement. */
    @DeleteMapping("/admin/evenements/{evenementId}")
    public ResponseEntity<Void> supprimerEvenement(@PathVariable Long evenementId) {
        // SecurityConfig restricts this route to ADMIN.
        evenementService.supprimerEvenement(evenementId);
        return ResponseEntity.noContent().build();
    }
}
