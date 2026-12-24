package tn.isgb.bookclub.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.LivreCatalogueDto;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.LivreRepository;

/** Exposes only approved books to visitors and readers. */
@Service
public class CatalogueService {

    private final LivreRepository livreRepository;

    public CatalogueService(LivreRepository livreRepository) {
        this.livreRepository = livreRepository;
    }

    @Transactional(readOnly = true)
    public List<LivreCatalogueDto> consulterCatalogue() {
        return livreRepository.findByStatut(StatutLivre.VALIDE).stream()
                .map(livre -> new LivreCatalogueDto(
                        livre.getId(), livre.getTitre(), livre.getAuteur(), livre.getDescription(),
                        livre.getLecteur().getPrenom(), livre.getLecteur().getNom(),
                        livre.getCouvertureUrl(), livre.getLienContenu(), livre.getContenuPdfUrl()))
                .toList();
    }
}
