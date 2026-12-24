package tn.isgb.bookclub.controller;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import tn.isgb.bookclub.dto.LivreCatalogueDto;
import tn.isgb.bookclub.service.CatalogueService;

/** Public read-only catalogue for visitors and signed-in users. */
@RestController
@RequestMapping("/api/livres")
public class CatalogueController {

    private final CatalogueService catalogueService;

    public CatalogueController(CatalogueService catalogueService) {
        this.catalogueService = catalogueService;
    }

    @GetMapping
    public ResponseEntity<List<LivreCatalogueDto>> consulterCatalogue() {
        return ResponseEntity.ok(catalogueService.consulterCatalogue());
    }
}
