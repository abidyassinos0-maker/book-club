package tn.isgb.bookclub.service;

import java.time.LocalDateTime;
import java.util.List;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.StatutLectureDto;
import tn.isgb.bookclub.dto.StatutLectureRequest;
import tn.isgb.bookclub.exception.LivreNonValideException;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.Lecture;
import tn.isgb.bookclub.model.Lecteur;
import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLecture;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.LectureRepository;
import tn.isgb.bookclub.repository.LecteurRepository;
import tn.isgb.bookclub.repository.EvenementRepository;
import tn.isgb.bookclub.repository.LivreRepository;

/** Gestion des états de lecture d'un lecteur. */
@Service
public class StatutLectureService {

    private final LectureRepository lectureRepository;
    private final LecteurRepository lecteurRepository;
    private final LivreRepository livreRepository;
    private final EvenementRepository evenementRepository;

    public StatutLectureService(
            LectureRepository lectureRepository,
            LecteurRepository lecteurRepository,
            LivreRepository livreRepository,
            EvenementRepository evenementRepository) {
        this.lectureRepository = lectureRepository;
        this.lecteurRepository = lecteurRepository;
        this.livreRepository = livreRepository;
        this.evenementRepository = evenementRepository;
    }

    @Transactional(readOnly = true)
    public List<StatutLectureDto> consulterStatuts(Long lecteurId) {
        verifierLecteur(lecteurId);
        return lectureRepository.findByLecteur_Id(lecteurId).stream()
                .map(this::versDto)
                .toList();
    }

    @Transactional
    public StatutLectureDto modifierStatut(Long lecteurId, Long livreId, StatutLectureRequest requete) {
        Lecteur lecteur = lecteurRepository.findById(lecteurId)
                .orElseThrow(() -> new EntityNotFoundException("Lecteur introuvable : " + lecteurId));
        Livre livre = livreRepository.findById(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Livre introuvable : " + livreId));

        if (requete == null || requete.statut() == null) {
            throw new RequeteInvalideException("Un état de lecture valide est obligatoire.");
        }
        if (livre.getStatut() != StatutLivre.VALIDE) {
            throw new LivreNonValideException("Seuls les livres validés peuvent avoir un état de lecture.");
        }
        if (evenementRepository.estLivreReserveParEvenementActif(livreId, LocalDateTime.now())) {
            throw new RequeteInvalideException(
                    "Ce livre est réservé à un événement et ne peut pas être ajouté à votre état de lecture pour le moment.");
        }

        Lecture lecture = lectureRepository.findByLecteur_IdAndLivre_Id(lecteurId, livreId)
                .orElseGet(() -> {
                    Lecture nouvelle = new Lecture();
                    nouvelle.setLecteur(lecteur);
                    nouvelle.setLivre(livre);
                    return nouvelle;
                });
        lecture.setStatut(requete.statut());
        return versDto(lectureRepository.save(lecture));
    }

    private void verifierLecteur(Long lecteurId) {
        if (!lecteurRepository.existsById(lecteurId)) {
            throw new EntityNotFoundException("Lecteur introuvable : " + lecteurId);
        }
    }

    private StatutLectureDto versDto(Lecture lecture) {
        return new StatutLectureDto(lecture.getLivre().getId(), lecture.getStatut(), lecture.getDateMiseAJour());
    }
}
