package tn.isgb.bookclub.controller;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.repository.LivreMediaRepository;

/** Serves book-cover bytes stored in PostgreSQL. */
@RestController
@RequestMapping("/api/livres")
public class LivreCouvertureController {

    private final LivreMediaRepository mediaRepository;

    public LivreCouvertureController(LivreMediaRepository mediaRepository) {
        this.mediaRepository = mediaRepository;
    }

    @GetMapping("/{livreId}/couverture")
    public ResponseEntity<Resource> consulter(@PathVariable Long livreId) {
        var fichier = mediaRepository.consulterCouverture(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Couverture du livre introuvable."));
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_TYPE, fichier.typeContenu())
                .cacheControl(CacheControl.noCache())
                .contentLength(fichier.contenu().length)
                .body(new ByteArrayResource(fichier.contenu()));
    }
}
