package tn.isgb.bookclub.service;

import java.util.List;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.LivreSoumisDto;
import tn.isgb.bookclub.exception.LivreNonEnAttenteException;
import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.LivreRepository;

/** Logique metier de consultation et validation des livres soumis. */
@Service
public class LivreValidationService {

    @Autowired
    private LivreRepository livreRepository;

    /** Retourne les livres qui attendent encore la validation d'un administrateur. */
    @Transactional(readOnly = true)
    public List<LivreSoumisDto> consulterLivresEnAttente() {
        return livreRepository.findByStatut(StatutLivre.EN_ATTENTE).stream()
                .map(this::convertirEnDto)
                .toList();
    }

    /** Valide un livre soumis afin qu'il puisse apparaitre dans le catalogue public. */
    @Transactional
    public void validerLivre(Long livreId) {
        Livre livre = livreRepository.findById(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Livre introuvable : " + livreId));

        verifierEnAttente(livre);
        livre.setStatut(StatutLivre.VALIDE);
        livreRepository.save(livre);
    }

    /** Refuse un livre soumis en conservant sa trace dans la base de données. */
    @Transactional
    public void refuserLivre(Long livreId) {
        Livre livre = livreRepository.findById(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Livre introuvable : " + livreId));

        verifierEnAttente(livre);
        livre.setStatut(StatutLivre.REFUSE);
        livreRepository.save(livre);
    }

    private void verifierEnAttente(Livre livre) {
        if (livre.getStatut() != StatutLivre.EN_ATTENTE) {
            throw new LivreNonEnAttenteException(
                    "Seul un livre en attente peut être validé ou refusé.");
        }
    }

    private LivreSoumisDto convertirEnDto(Livre livre) {
        return new LivreSoumisDto(
                livre.getId(),
                livre.getTitre(),
                livre.getAuteur(),
                livre.getDescription(),
                livre.getCouvertureUrl(),
                livre.getLienContenu(),
                livre.getContenuPdfUrl(),
                livre.getLecteur().getPrenom(),
                livre.getLecteur().getNom(),
                livre.getDateSoumission());
    }
}
