package tn.isgb.bookclub.controller;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.LivreRepository;
import tn.isgb.bookclub.repository.LivreMediaRepository;
import tn.isgb.bookclub.service.FichierLivreStorageService;

/** Delivers only approved book PDFs to the in-app reader. */
@RestController
@RequestMapping("/api/livres")
public class LivreContenuController {

    private final LivreRepository livreRepository;
    private final FichierLivreStorageService storage;
    private final LivreMediaRepository mediaRepository;

    public LivreContenuController(LivreRepository livreRepository, FichierLivreStorageService storage,
            LivreMediaRepository mediaRepository) {
        this.livreRepository = livreRepository;
        this.storage = storage;
        this.mediaRepository = mediaRepository;
    }

    @GetMapping("/{livreId}/contenu")
    public ResponseEntity<Resource> lireContenu(@PathVariable Long livreId) throws IOException {
        Livre livre = livreRepository.findById(livreId)
                .filter(item -> item.getStatut() == StatutLivre.VALIDE)
                .orElseThrow(() -> new EntityNotFoundException("Contenu du livre introuvable."));
        var pdf = mediaRepository.consulterPdf(livreId);
        if (pdf.isPresent()) {
            byte[] contenu = pdf.get().contenu();
            return reponsePdf(livreId, contenu.length, new ByteArrayResource(contenu));
        }

        Path file = storage.resolve(livre.getContenuPdfNom());
        if (file == null || !Files.isRegularFile(file)) throw new EntityNotFoundException("Contenu du livre introuvable.");

        return reponsePdf(livreId, Files.size(file), new UrlResource(file.toUri()));
    }

    private ResponseEntity<Resource> reponsePdf(Long livreId, long taille, Resource resource) {
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .contentLength(taille)
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        ContentDisposition.inline().filename("book-" + livreId + ".pdf").build().toString())
                .header("Content-Security-Policy",
                        "frame-ancestors 'self' http://localhost:5173 http://127.0.0.1:5173")
                .body(resource);
    }
}
