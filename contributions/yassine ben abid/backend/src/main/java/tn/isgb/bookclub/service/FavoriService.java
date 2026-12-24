package tn.isgb.bookclub.service;

import java.time.LocalDateTime;
import java.util.List;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.LecteurFavoriDto;
import tn.isgb.bookclub.dto.LivreFavoriDto;
import tn.isgb.bookclub.exception.AccesRefuseException;
import tn.isgb.bookclub.exception.LivreNonValideException;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.Favori;
import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.FavoriRepository;
import tn.isgb.bookclub.repository.LecteurRepository;
import tn.isgb.bookclub.repository.EvenementRepository;
import tn.isgb.bookclub.repository.LivreRepository;

/** Logique métier des opérations sur les favoris. */
// Même organisation que les services todoList : @Service et dépendances injectées avec @Autowired.
@Service
public class FavoriService {

    @Autowired
    private FavoriRepository favoriRepository;

    @Autowired
    private LecteurRepository lecteurRepository;

    @Autowired
    private LivreRepository livreRepository;

    @Autowired
    private EvenementRepository evenementRepository;

    /** Retourne les livres favoris d'un lecteur. */
    @Transactional(readOnly = true)
    public List<LivreFavoriDto> consulterFavoris(Long lecteurId) {
        if (!lecteurRepository.existsById(lecteurId)) {
            throw new EntityNotFoundException("Lecteur introuvable : " + lecteurId);
        }

        // DTO Book Club : contrairement au todoList, on ne renvoie pas l'entité liée directement à l'API.
        return favoriRepository.findByLecteurIdAvecLivre(lecteurId).stream()
                .map(favori -> new LivreFavoriDto(
                        favori.getLivre().getId(),
                        favori.getLivre().getTitre(),
                        favori.getLivre().getAuteur(),
                        favori.getLivre().getDescription(),
                        favori.getLivre().getCouvertureUrl(),
                        favori.getLivre().getLienContenu(),
                        favori.getLivre().getContenuPdfUrl(),
                        favori.getDateAjout()))
                .toList();
    }

    /** Retourne les lecteurs ayant favorisé un livre appartenant au lecteur connecté. */
    @Transactional(readOnly = true)
    public List<LecteurFavoriDto> consulterLecteursAyantFavori(Long proprietaireId, Long livreId) {
        Livre livre = livreRepository.findById(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Livre introuvable : " + livreId));

        // Règle Book Club : seul le propriétaire du livre peut consulter ses lecteurs intéressés.
        if (!livre.getLecteur().getId().equals(proprietaireId)) {
            throw new AccesRefuseException("Ce livre n'appartient pas à ce lecteur.");
        }

        // DTO Book Club : expose le nom du lecteur, jamais son email ou son mot de passe hashé.
        return favoriRepository.findByLivreIdAvecLecteur(livreId).stream()
                .map(favori -> new LecteurFavoriDto(
                        favori.getLecteur().getId(),
                        favori.getLecteur().getPrenom(),
                        favori.getLecteur().getNom(),
                        favori.getDateAjout()))
                .toList();
    }

    /** Ajoute un favori sans créer de doublon si la demande est répétée. */
    @Transactional
    public void ajouterFavori(Long lecteurId, Long livreId) {
        if (!lecteurRepository.existsById(lecteurId)) {
            throw new EntityNotFoundException("Lecteur introuvable : " + lecteurId);
        }
        Livre livre = livreRepository.findById(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Livre introuvable : " + livreId));
        // Règle Book Club : un livre soumis doit être validé avant d'être ajouté aux favoris.
        if (livre.getStatut() != StatutLivre.VALIDE) {
            throw new LivreNonValideException("Un livre non validé ne peut pas être ajouté aux favoris.");
        }
        if (evenementRepository.estLivreReserveParEvenementActif(livreId, LocalDateTime.now())) {
            throw new RequeteInvalideException(
                    "Ce livre est réservé à un événement et ne peut pas être ajouté aux favoris pour le moment.");
        }
        if (favoriRepository.existsByLecteur_IdAndLivre_Id(lecteurId, livreId)) {
            return;
        }

        Favori favori = new Favori();
        favori.setLecteur(lecteurRepository.getReferenceById(lecteurId));
        favori.setLivre(livre);
        favoriRepository.save(favori);
    }

    /** Retire un favori ; répéter la demande ne produit pas d'erreur. */
    @Transactional
    public void retirerFavori(Long lecteurId, Long livreId) {
        favoriRepository.findByLecteur_IdAndLivre_Id(lecteurId, livreId)
                .ifPresent(favoriRepository::delete);
    }
}
