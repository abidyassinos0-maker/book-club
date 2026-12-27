package tn.isgb.bookclub.service;

import java.util.List;
import java.util.Locale;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.dto.CompteUtilisateurDto;
import tn.isgb.bookclub.dto.ModifierProfilRequest;
import tn.isgb.bookclub.dto.UtilisateurProfilDto;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.Administrateur;
import tn.isgb.bookclub.model.StatutCompte;
import tn.isgb.bookclub.model.Utilisateur;
import tn.isgb.bookclub.repository.UtilisateurRepository;

/** Logique métier de consultation du profil et de gestion des comptes. */
@Service
public class UtilisateurService {

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    /** Consulte le profil de l'utilisateur identifié temporairement par son ID. */
    @Transactional(readOnly = true)
    public UtilisateurProfilDto consulterProfil(Long utilisateurId) {
        return convertirProfil(rechercherUtilisateur(utilisateurId));
    }

    /** Modifie les informations personnelles sans exposer ni changer le rôle ou le mot de passe. */
    @Transactional
    public UtilisateurProfilDto modifierProfil(Long utilisateurId, ModifierProfilRequest requete) {
        verifierProfil(requete);
        Utilisateur utilisateur = rechercherUtilisateur(utilisateurId);
        String email = requete.getEmail().trim().toLowerCase(Locale.ROOT);

        if (!email.equalsIgnoreCase(utilisateur.getEmail())
                && utilisateurRepository.existsByEmailAndIdNot(email, utilisateurId)) {
            throw new RequeteInvalideException("Cette adresse email est déjà utilisée.");
        }

        utilisateur.setPrenom(requete.getPrenom().trim());
        utilisateur.setNom(requete.getNom().trim());
        utilisateur.setEmail(email);
        utilisateur.setAdresse(normaliserOptionnel(requete.getAdresse()));
        utilisateur.setVille(normaliserOptionnel(requete.getVille()));
        utilisateur.setEtat(normaliserOptionnel(requete.getEtat()));

        return convertirProfil(utilisateurRepository.save(utilisateur));
    }

    /** Liste les comptes sans inclure les mots de passe. */
    @Transactional(readOnly = true)
    public List<CompteUtilisateurDto> consulterComptes() {
        return utilisateurRepository.findAll(Sort.by(Sort.Direction.ASC, "nom"))
                .stream()
                .map(this::convertirCompte)
                .toList();
    }

    /** Bascule le compte entre actif et suspendu. */
    @Transactional
    public CompteUtilisateurDto basculerStatut(Long utilisateurId) {
        Utilisateur utilisateur = rechercherUtilisateur(utilisateurId);
        utilisateur.setStatutCompte(utilisateur.getStatutCompte() == StatutCompte.SUSPENDU
                ? StatutCompte.ACTIF
                : StatutCompte.SUSPENDU);
        return convertirCompte(utilisateurRepository.save(utilisateur));
    }

    /** Supprime le compte identifié. */
    @Transactional
    public void supprimerCompte(Long utilisateurId) {
        Utilisateur utilisateur = rechercherUtilisateur(utilisateurId);
        utilisateurRepository.delete(utilisateur);
    }

    private Utilisateur rechercherUtilisateur(Long utilisateurId) {
        return utilisateurRepository.findById(utilisateurId)
                .orElseThrow(() -> new EntityNotFoundException("Utilisateur introuvable : " + utilisateurId));
    }

    private void verifierProfil(ModifierProfilRequest requete) {
        if (requete == null
                || estVide(requete.getPrenom())
                || estVide(requete.getNom())
                || estVide(requete.getEmail())
                || !requete.getEmail().trim().matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new RequeteInvalideException("Le prénom, le nom et une adresse email valide sont obligatoires.");
        }
    }

    private boolean estVide(String valeur) {
        return valeur == null || valeur.isBlank();
    }

    private String normaliserOptionnel(String valeur) {
        return valeur == null || valeur.isBlank() ? null : valeur.trim();
    }

    private String roleDe(Utilisateur utilisateur) {
        return utilisateur instanceof Administrateur ? "Administrateur" : "Lecteur";
    }

    private String statutDe(Utilisateur utilisateur) {
        return utilisateur.getStatutCompte().name().toLowerCase(Locale.ROOT);
    }

    private UtilisateurProfilDto convertirProfil(Utilisateur utilisateur) {
        return new UtilisateurProfilDto(
                utilisateur.getId(), utilisateur.getPrenom(), utilisateur.getNom(), utilisateur.getEmail(),
                utilisateur.getAdresse(), utilisateur.getVille(), utilisateur.getEtat(), roleDe(utilisateur));
    }

    private CompteUtilisateurDto convertirCompte(Utilisateur utilisateur) {
        return new CompteUtilisateurDto(
                utilisateur.getId(), utilisateur.getPrenom(), utilisateur.getNom(), utilisateur.getEmail(),
                roleDe(utilisateur), statutDe(utilisateur));
    }
}
