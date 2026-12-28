package tn.isgb.bookclub.service;

import java.time.LocalDateTime;
import java.util.List;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.AvisDto;
import tn.isgb.bookclub.dto.AvisRequest;
import tn.isgb.bookclub.exception.AccesRefuseException;
import tn.isgb.bookclub.exception.LivreNonValideException;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.Avis;
import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.AvisRepository;
import tn.isgb.bookclub.repository.EvenementRepository;
import tn.isgb.bookclub.repository.LecteurRepository;
import tn.isgb.bookclub.repository.LivreRepository;

@Service
public class AvisService {
    private final AvisRepository avisRepository;
    private final LecteurRepository lecteurRepository;
    private final LivreRepository livreRepository;
    private final EvenementRepository evenementRepository;

    public AvisService(AvisRepository avisRepository, LecteurRepository lecteurRepository,
            LivreRepository livreRepository, EvenementRepository evenementRepository) {
        this.avisRepository = avisRepository;
        this.lecteurRepository = lecteurRepository;
        this.livreRepository = livreRepository;
        this.evenementRepository = evenementRepository;
    }

    @Transactional(readOnly = true)
    public List<AvisDto> consulterAvisDuLivre(Long livreId) {
        verifierLivreValide(livreId);
        return avisRepository.findByLivre_IdOrderByDateCreationDesc(livreId).stream()
                .map(this::versDto).toList();
    }

    @Transactional(readOnly = true)
    public List<AvisDto> consulterMesAvis(Long lecteurId) {
        verifierLecteurExiste(lecteurId);
        return avisRepository.findByLecteur_IdOrderByDateModificationDesc(lecteurId).stream()
                .map(this::versDto).toList();
    }

    @Transactional
    public AvisDto publier(Long lecteurId, Long livreId, AvisRequest requete) {
        verifierLecteurExiste(lecteurId);
        Livre livre = verifierLivreValide(livreId);
        verifierLivreNonReserve(livreId);
        verifierRequete(requete);
        if (avisRepository.findByLecteur_IdAndLivre_Id(lecteurId, livreId).isPresent()) {
            throw new RequeteInvalideException("Vous avez déjà publié un avis pour ce livre. Modifiez votre avis existant.");
        }
        Avis avis = new Avis();
        avis.setLecteur(lecteurRepository.getReferenceById(lecteurId));
        avis.setLivre(livre);
        appliquer(avis, requete);
        return versDto(avisRepository.save(avis));
    }

    @Transactional
    public AvisDto modifier(Long lecteurId, Long avisId, AvisRequest requete) {
        verifierRequete(requete);
        Avis avis = rechercherAvis(avisId);
        verifierProprietaire(avis, lecteurId);
        verifierLivreNonReserve(avis.getLivre().getId());
        appliquer(avis, requete);
        return versDto(avisRepository.save(avis));
    }

    @Transactional
    public void supprimer(Long lecteurId, Long avisId) {
        Avis avis = rechercherAvis(avisId);
        verifierProprietaire(avis, lecteurId);
        avisRepository.delete(avis);
    }

    private Avis rechercherAvis(Long avisId) {
        return avisRepository.findById(avisId)
                .orElseThrow(() -> new EntityNotFoundException("Avis introuvable : " + avisId));
    }

    private Livre verifierLivreValide(Long livreId) {
        Livre livre = livreRepository.findById(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Livre introuvable : " + livreId));
        if (livre.getStatut() != StatutLivre.VALIDE) {
            throw new LivreNonValideException("Un avis ne peut être publié que sur un livre validé.");
        }
        return livre;
    }

    private void verifierLecteurExiste(Long lecteurId) {
        if (!lecteurRepository.existsById(lecteurId)) {
            throw new EntityNotFoundException("Lecteur introuvable : " + lecteurId);
        }
    }

    private void verifierLivreNonReserve(Long livreId) {
        if (evenementRepository.estLivreReserveParEvenementActif(livreId, LocalDateTime.now())) {
            throw new RequeteInvalideException(
                    "Les notes et avis sont désactivés pour ce livre pendant l’événement.");
        }
    }

    private void verifierProprietaire(Avis avis, Long lecteurId) {
        if (!avis.getLecteur().getId().equals(lecteurId)) {
            throw new AccesRefuseException("Vous ne pouvez modifier ou supprimer que vos propres avis.");
        }
    }

    private void verifierRequete(AvisRequest requete) {
        if (requete == null || requete.note() < 1 || requete.note() > 5
                || (requete.commentaire() != null && requete.commentaire().trim().length() > 1000)) {
            throw new RequeteInvalideException("La note doit être entre 1 et 5 et l'avis ne peut pas dépasser 1000 caractères.");
        }
    }

    private void appliquer(Avis avis, AvisRequest requete) {
        avis.setNote(requete.note());
        // Keep the existing non-null database column; an empty string represents a rating without text.
        avis.setCommentaire(requete.commentaire() == null ? "" : requete.commentaire().trim());
    }

    private AvisDto versDto(Avis avis) {
        return new AvisDto(avis.getId(), avis.getLivre().getId(), avis.getLecteur().getPrenom(),
                avis.getLecteur().getNom(), avis.getNote(), avis.getCommentaire(),
                avis.getDateCreation(), avis.getDateModification());
    }
}
