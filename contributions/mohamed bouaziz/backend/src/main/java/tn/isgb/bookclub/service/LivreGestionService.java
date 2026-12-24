package tn.isgb.bookclub.service;

import java.time.LocalDateTime;
import java.util.List;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import tn.isgb.bookclub.dto.LivreDto;
import tn.isgb.bookclub.dto.LivreRequest;
import tn.isgb.bookclub.exception.AccesRefuseException;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLivre;
import tn.isgb.bookclub.repository.FavoriRepository;
import tn.isgb.bookclub.repository.AvisRepository;
import tn.isgb.bookclub.repository.LectureRepository;
import tn.isgb.bookclub.repository.LecteurRepository;
import tn.isgb.bookclub.repository.LivreRepository;
import tn.isgb.bookclub.repository.EvenementRepository;

/** Logique métier pour soumettre, modifier et supprimer ses propres livres. */
@Service
public class LivreGestionService {

    @Autowired
    private LivreRepository livreRepository;

    @Autowired
    private EvenementRepository evenementRepository;

    @Autowired
    private LecteurRepository lecteurRepository;

    @Autowired
    private FavoriRepository favoriRepository;

    @Autowired
    private LectureRepository lectureRepository;

    @Autowired
    private AvisRepository avisRepository;

    @Autowired
    private CouvertureLivreStorageService couvertureStorage;

    @Autowired
    private FichierLivreStorageService fichierStorage;

    /** Retourne les livres d'un lecteur, y compris ceux qui attendent une décision. */
    @Transactional(readOnly = true)
    public List<LivreDto> consulterMesLivres(Long lecteurId) {
        verifierLecteurExiste(lecteurId);
        return livreRepository.findByLecteur_Id(lecteurId).stream()
                .map(this::convertirEnDto)
                .toList();
    }

    /** Soumet un livre au statut EN_ATTENTE pour qu'un administrateur l'examine. */
    @Transactional
    public LivreDto ajouterLivre(Long lecteurId, LivreRequest requete) {
        return ajouterLivre(lecteurId, requete, null);
    }

    @Transactional
    public LivreDto ajouterLivre(Long lecteurId, LivreRequest requete, MultipartFile couverture) {
        return ajouterLivre(lecteurId, requete, couverture, null);
    }

    @Transactional
    public LivreDto ajouterLivre(Long lecteurId, LivreRequest requete, MultipartFile couverture, MultipartFile contenuPdf) {
        verifierLecteurExiste(lecteurId);
        verifierRequete(requete);

        Livre livre = new Livre();
        appliquerRequete(livre, requete);
        livre.setCouvertureUrl(couvertureStorage.store(couverture));
        livre.setContenuPdfNom(fichierStorage.store(contenuPdf));
        livre.setLecteur(lecteurRepository.getReferenceById(lecteurId));
        livre.setStatut(StatutLivre.EN_ATTENTE);

        return convertirEnDto(livreRepository.save(livre));
    }

    /** Modifie un livre appartenant au lecteur et le renvoie en validation. */
    @Transactional
    public LivreDto modifierLivre(Long lecteurId, Long livreId, LivreRequest requete) {
        return modifierLivre(lecteurId, livreId, requete, null);
    }

    @Transactional
    public LivreDto modifierLivre(Long lecteurId, Long livreId, LivreRequest requete, MultipartFile couverture) {
        return modifierLivre(lecteurId, livreId, requete, couverture, null);
    }

    @Transactional
    public LivreDto modifierLivre(Long lecteurId, Long livreId, LivreRequest requete, MultipartFile couverture, MultipartFile contenuPdf) {
        verifierRequete(requete);
        Livre livre = rechercherLivre(livreId);
        verifierProprietaire(livre, lecteurId);

        String ancienneCouverture = livre.getCouvertureUrl();
        String ancienContenuPdf = livre.getContenuPdfNom();
        appliquerRequete(livre, requete);
        if (couverture != null && !couverture.isEmpty()) {
            livre.setCouvertureUrl(couvertureStorage.store(couverture));
        }
        if (contenuPdf != null && !contenuPdf.isEmpty()) {
            livre.setContenuPdfNom(fichierStorage.store(contenuPdf));
        }
        livre.setStatut(StatutLivre.EN_ATTENTE);
        livre.setDateSoumission(LocalDateTime.now());

        LivreDto resultat = convertirEnDto(livreRepository.save(livre));
        if (!java.util.Objects.equals(ancienneCouverture, livre.getCouvertureUrl())) {
            couvertureStorage.delete(ancienneCouverture);
        }
        if (!java.util.Objects.equals(ancienContenuPdf, livre.getContenuPdfNom())) {
            fichierStorage.delete(ancienContenuPdf);
        }
        return resultat;
    }

    /** Supprime le livre du lecteur et les favoris qui lui sont associés. */
    @Transactional
    public void supprimerLivre(Long lecteurId, Long livreId) {
        Livre livre = rechercherLivre(livreId);
        verifierProprietaire(livre, lecteurId);

        favoriRepository.deleteByLivre_Id(livreId);
        lectureRepository.deleteByLivre_Id(livreId);
        String couverture = livre.getCouvertureUrl();
        String contenuPdf = livre.getContenuPdfNom();
        evenementRepository.retirerLivreDesEvenements(livreId);
        livreRepository.delete(livre);
        couvertureStorage.delete(couverture);
        fichierStorage.delete(contenuPdf);
    }

    /** Allows an administrator to remove any catalogue or pending book and its dependent records. */
    @Transactional
    public void supprimerLivreParAdministrateur(Long livreId) {
        Livre livre = rechercherLivre(livreId);
        favoriRepository.deleteByLivre_Id(livreId);
        lectureRepository.deleteByLivre_Id(livreId);
        avisRepository.deleteByLivre_Id(livreId);
        String couverture = livre.getCouvertureUrl();
        String contenuPdf = livre.getContenuPdfNom();
        evenementRepository.retirerLivreDesEvenements(livreId);
        livreRepository.delete(livre);
        couvertureStorage.delete(couverture);
        fichierStorage.delete(contenuPdf);
    }

    private void verifierLecteurExiste(Long lecteurId) {
        if (!lecteurRepository.existsById(lecteurId)) {
            throw new EntityNotFoundException("Lecteur introuvable : " + lecteurId);
        }
    }

    private Livre rechercherLivre(Long livreId) {
        return livreRepository.findById(livreId)
                .orElseThrow(() -> new EntityNotFoundException("Livre introuvable : " + livreId));
    }

    private void verifierProprietaire(Livre livre, Long lecteurId) {
        if (!livre.getLecteur().getId().equals(lecteurId)) {
            throw new AccesRefuseException("Ce livre n'appartient pas à ce lecteur.");
        }
    }

    private void verifierRequete(LivreRequest requete) {
        if (requete == null
                || estVide(requete.getTitre())
                || estVide(requete.getAuteur())
                || estVide(requete.getDescription())
                || requete.getDescription().trim().length() < 5
                || requete.getTitre().trim().length() > 200
                || requete.getAuteur().trim().length() > 150
                || requete.getDescription().trim().length() > 2000
                || !lienValide(requete.getLienContenu())) {
            throw new RequeteInvalideException(
                    "Vérifiez le titre, l'auteur, la description (5 à 2000 caractères) et le lien de lecture.");
        }
    }

    private boolean lienValide(String lien) {
        if (lien == null || lien.isBlank()) return true;
        if (lien.trim().length() > 2048) return false;
        try {
            java.net.URI uri = java.net.URI.create(lien.trim());
            return uri.getHost() != null && ("https".equalsIgnoreCase(uri.getScheme())
                    || "http".equalsIgnoreCase(uri.getScheme()));
        } catch (IllegalArgumentException exception) {
            return false;
        }
    }

    private boolean estVide(String valeur) {
        return valeur == null || valeur.isBlank();
    }

    private void appliquerRequete(Livre livre, LivreRequest requete) {
        livre.setTitre(requete.getTitre().trim());
        livre.setAuteur(requete.getAuteur().trim());
        livre.setDescription(requete.getDescription().trim());
        livre.setLienContenu(requete.getLienContenu() == null || requete.getLienContenu().isBlank()
                ? null : requete.getLienContenu().trim());
    }

    private LivreDto convertirEnDto(Livre livre) {
        return new LivreDto(
                livre.getId(),
                livre.getTitre(),
                livre.getAuteur(),
                livre.getDescription(),
                livre.getCouvertureUrl(),
                livre.getLienContenu(),
                livre.getContenuPdfUrl(),
                livre.getStatut().name(),
                livre.getDateSoumission());
    }
}
