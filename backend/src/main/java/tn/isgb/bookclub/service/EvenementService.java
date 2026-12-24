package tn.isgb.bookclub.service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.EvenementDto;
import tn.isgb.bookclub.dto.LivreCatalogueDto;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.Evenement;
import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.EvenementRepository;
import tn.isgb.bookclub.repository.LivreRepository;

/** Logique métier de consultation et de gestion des événements. */
@Service
public class EvenementService {

    @Autowired
    private EvenementRepository evenementRepository;

    @Autowired
    private LivreRepository livreRepository;

    /** Retourne les événements dont la période n'est pas terminée. */
    @Transactional(readOnly = true)
    public List<EvenementDto> consulterEvenementsAVenir() {
        LocalDateTime now = LocalDateTime.now();
        return evenementRepository.findAllByOrderByDateAsc().stream()
                .filter(evenement -> (evenement.getDateFin() == null ? evenement.getDate() : evenement.getDateFin())
                        .compareTo(now) >= 0)
                .map(this::convertirEnDto)
                .toList();
    }

    /** Retourne tous les événements, y compris ceux déjà passés, pour l'administration. */
    @Transactional(readOnly = true)
    public List<EvenementDto> consulterTousLesEvenements() {
        return evenementRepository.findAllByOrderByDateAsc().stream()
                .map(this::convertirEnDto)
                .toList();
    }

    /** Enregistre un nouvel événement et ses livres publiés. */
    @Transactional
    public EvenementDto ajouterEvenement(EvenementDto evenementDto) {
        verifierEvenement(evenementDto);
        Evenement evenement = convertirEnEntite(evenementDto);
        evenement.setId(null);
        evenement.setLivres(resoudreLivres(evenementDto.livreIds()));
        return convertirEnDto(evenementRepository.save(evenement));
    }

    /** Modifie un événement existant et sa sélection de livres publiés. */
    @Transactional
    public EvenementDto modifierEvenement(Long evenementId, EvenementDto evenementDto) {
        verifierEvenement(evenementDto);
        Evenement evenement = evenementRepository.findById(evenementId)
                .orElseThrow(() -> new EntityNotFoundException("Événement introuvable : " + evenementId));

        evenement.setTitre(evenementDto.titre().trim());
        evenement.setDescription(evenementDto.description().trim());
        evenement.setDate(evenementDto.date());
        evenement.setDateFin(evenementDto.dateFin() == null ? evenementDto.date() : evenementDto.dateFin());
        evenement.setLieu(evenementDto.lieu().trim());
        evenement.setLivres(resoudreLivres(evenementDto.livreIds()));
        return convertirEnDto(evenementRepository.save(evenement));
    }

    /** Supprime l'événement identifié. */
    @Transactional
    public void supprimerEvenement(Long evenementId) {
        Evenement evenement = evenementRepository.findById(evenementId)
                .orElseThrow(() -> new EntityNotFoundException("Événement introuvable : " + evenementId));
        evenementRepository.delete(evenement);
    }

    private void verifierEvenement(EvenementDto evenementDto) {
        if (evenementDto == null
                || evenementDto.titre() == null || evenementDto.titre().isBlank()
                || evenementDto.description() == null || evenementDto.description().isBlank()
                || evenementDto.date() == null
                || (evenementDto.dateFin() != null && evenementDto.dateFin().isBefore(evenementDto.date()))
                || evenementDto.lieu() == null || evenementDto.lieu().isBlank()) {
            throw new RequeteInvalideException(
                    "Le titre, la description, la date et le lieu sont obligatoires. La fin doit être après le début.");
        }
    }

    private EvenementDto convertirEnDto(Evenement evenement) {
        List<Livre> livres = evenement.getLivres();
        return new EvenementDto(
                evenement.getId(),
                evenement.getTitre(),
                evenement.getDescription(),
                evenement.getDate(),
                evenement.getDateFin(),
                evenement.getLieu(),
                livres.stream().filter(livre -> livre.getStatut() == StatutLivre.VALIDE)
                        .map(Livre::getId).toList(),
                livres.stream()
                        .filter(livre -> livre.getStatut() == StatutLivre.VALIDE)
                        .map(this::convertirLivre)
                        .toList());
    }

    private Evenement convertirEnEntite(EvenementDto evenementDto) {
        Evenement evenement = new Evenement();
        evenement.setTitre(evenementDto.titre().trim());
        evenement.setDescription(evenementDto.description().trim());
        evenement.setDate(evenementDto.date());
        evenement.setDateFin(evenementDto.dateFin() == null ? evenementDto.date() : evenementDto.dateFin());
        evenement.setLieu(evenementDto.lieu().trim());
        return evenement;
    }

    private List<Livre> resoudreLivres(List<Long> livreIds) {
        if (livreIds == null || livreIds.isEmpty()) return new ArrayList<>();
        Set<Long> ids = livreIds.stream().filter(Objects::nonNull).collect(Collectors.toSet());
        List<Livre> livres = livreRepository.findAllById(ids).stream()
                .filter(livre -> livre.getStatut() == StatutLivre.VALIDE)
                .toList();
        if (livres.size() != ids.size()) {
            throw new RequeteInvalideException("Sélectionnez uniquement des livres publiés du catalogue.");
        }
        return new ArrayList<>(livres);
    }

    private LivreCatalogueDto convertirLivre(Livre livre) {
        return new LivreCatalogueDto(livre.getId(), livre.getTitre(), livre.getAuteur(), livre.getDescription(),
                livre.getLecteur().getPrenom(), livre.getLecteur().getNom(), livre.getCouvertureUrl(),
                livre.getLienContenu(), livre.getContenuPdfUrl());
    }
}
