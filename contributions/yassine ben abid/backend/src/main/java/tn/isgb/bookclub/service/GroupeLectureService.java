package tn.isgb.bookclub.service;

import java.security.SecureRandom;
import java.util.HexFormat;
import java.util.List;
import java.util.Locale;

import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tn.isgb.bookclub.dto.GroupeDto;
import tn.isgb.bookclub.dto.GroupeMessageDto;
import tn.isgb.bookclub.dto.GroupeMembreDto;
import tn.isgb.bookclub.dto.GroupeRequest;
import tn.isgb.bookclub.dto.GroupeSignalementRequest;
import tn.isgb.bookclub.exception.AccesRefuseException;
import tn.isgb.bookclub.exception.RequeteInvalideException;
import tn.isgb.bookclub.model.GroupeLecture;
import tn.isgb.bookclub.model.Lecteur;
import tn.isgb.bookclub.model.MessageGroupe;
import tn.isgb.bookclub.model.MembreGroupe;
import tn.isgb.bookclub.model.SignalementGroupe;
import tn.isgb.bookclub.model.Utilisateur;
import tn.isgb.bookclub.repository.GroupeLectureRepository;
import tn.isgb.bookclub.repository.LecteurRepository;
import tn.isgb.bookclub.repository.MessageGroupeRepository;
import tn.isgb.bookclub.repository.MembreGroupeRepository;

/** Persistence and access rules for reader book groups. */
@Service
public class GroupeLectureService {
    private static final SecureRandom RANDOM = new SecureRandom();

    private final GroupeLectureRepository groupes;
    private final MembreGroupeRepository membres;
    private final MessageGroupeRepository messages;
    private final LecteurRepository lecteurs;

    public GroupeLectureService(GroupeLectureRepository groupes, MembreGroupeRepository membres,
            MessageGroupeRepository messages, LecteurRepository lecteurs) {
        this.groupes = groupes;
        this.membres = membres;
        this.messages = messages;
        this.lecteurs = lecteurs;
    }

    @Transactional(readOnly = true)
    public List<GroupeDto> lister(Long lecteurId) {
        Lecteur lecteur = trouverLecteur(lecteurId);
        return groupes.findAll().stream().map(g -> dto(g, lecteurId)).toList();
    }

    @Transactional
    public GroupeDto creer(Long lecteurId, GroupeRequest requete) {
        Lecteur lecteur = trouverLecteur(lecteurId);
        valider(requete);
        GroupeLecture groupe = new GroupeLecture();
        appliquer(groupe, requete);
        groupe.setOrganisateur(lecteur);
        groupe.setCodeInvitation(requete.prive() ? nouveauCode() : null);
        groupes.save(groupe);
        ajouterMembre(groupe, lecteur, "ORGANISATEUR");
        return dto(groupe, lecteurId);
    }

    @Transactional
    public GroupeDto modifier(Long lecteurId, Long groupeId, GroupeRequest requete) {
        GroupeLecture groupe = trouverGroupe(groupeId);
        exigerOrganisateur(groupe, lecteurId);
        valider(requete);
        appliquer(groupe, requete);
        if (requete.prive() && groupe.getCodeInvitation() == null) groupe.setCodeInvitation(nouveauCode());
        if (!requete.prive()) groupe.setCodeInvitation(null);
        return dto(groupes.save(groupe), lecteurId);
    }

    @Transactional
    public GroupeDto rejoindre(Long lecteurId, Long groupeId, String code) {
        Lecteur lecteur = trouverLecteur(lecteurId);
        GroupeLecture groupe = trouverGroupe(groupeId);
        if (groupe.isPrive() && (code == null || !code.equalsIgnoreCase(groupe.getCodeInvitation()))) {
            throw new AccesRefuseException("Un code d’invitation valide est requis pour ce groupe privé.");
        }
        if (!membres.existsByGroupe_IdAndLecteur_Id(groupeId, lecteurId)) ajouterMembre(groupe, lecteur, "MEMBRE");
        return dto(groupe, lecteurId);
    }

    @Transactional
    public GroupeDto rejoindreParCode(Long lecteurId, String code) {
        if (code == null || code.isBlank()) throw new RequeteInvalideException("Le code d’invitation est obligatoire.");
        GroupeLecture groupe = groupes.findByCodeInvitation(code.trim())
                .orElseThrow(() -> new EntityNotFoundException("Code d’invitation introuvable."));
        return rejoindre(lecteurId, groupe.getId(), code.trim());
    }

    @Transactional(readOnly = true)
    public List<GroupeMessageDto> consulterMessages(Long lecteurId, Long groupeId) {
        exigerMembre(groupeId, lecteurId);
        return messages.findByGroupe_IdOrderByDateEnvoiAsc(groupeId).stream()
                .map(m -> new GroupeMessageDto(m.getId(), nomComplet(m.getAuteur()), m.getContenu(), m.getDateEnvoi()))
                .toList();
    }

    @Transactional
    public GroupeMessageDto envoyerMessage(Long lecteurId, Long groupeId, String contenu) {
        exigerMembre(groupeId, lecteurId);
        if (contenu == null || contenu.isBlank() || contenu.trim().length() > 2000)
            throw new RequeteInvalideException("Le message doit contenir entre 1 et 2000 caractères.");
        MessageGroupe message = new MessageGroupe();
        message.setGroupe(trouverGroupe(groupeId));
        message.setAuteur(trouverLecteur(lecteurId));
        message.setContenu(contenu.trim());
        message = messages.save(message);
        return new GroupeMessageDto(message.getId(), nomComplet(message.getAuteur()), message.getContenu(), message.getDateEnvoi());
    }

    @Transactional(readOnly = true)
    public List<GroupeMembreDto> consulterMembres(Long lecteurId, Long groupeId) {
        exigerMembre(groupeId, lecteurId);
        return membres.findByGroupe_IdOrderByDateAdhesionAsc(groupeId).stream()
                .map(m -> new GroupeMembreDto(m.getLecteur().getId(), nomComplet(m.getLecteur()), m.getRole()))
                .toList();
    }

    @Transactional
    public void signaler(Long lecteurId, Long groupeId, GroupeSignalementRequest requete) {
        exigerMembre(groupeId, lecteurId);
        if (requete == null || requete.motif() == null || requete.motif().isBlank() || requete.motif().trim().length() > 1000)
            throw new RequeteInvalideException("Le motif du signalement est obligatoire (1000 caractères maximum).");
        Lecteur cible = null;
        if (requete.membreSignaleId() != null) {
            exigerMembre(groupeId, requete.membreSignaleId());
            if (requete.membreSignaleId().equals(lecteurId)) throw new RequeteInvalideException("Vous ne pouvez pas vous signaler vous-même.");
            cible = trouverLecteur(requete.membreSignaleId());
        }
        SignalementGroupe signalement = new SignalementGroupe();
        signalement.setGroupe(trouverGroupe(groupeId));
        signalement.setRapporteur(trouverLecteur(lecteurId));
        signalement.setLecteurSignale(cible);
        signalement.setMotif(requete.motif().trim());
        signalement.getGroupe().getSignalements().add(signalement);
    }

    @Transactional
    public GroupeDto inviter(Long lecteurId, Long groupeId, String email) {
        GroupeLecture groupe = trouverGroupe(groupeId);
        exigerOrganisateur(groupe, lecteurId);
        if (email == null || email.isBlank()) throw new RequeteInvalideException("L’adresse e-mail est obligatoire.");
        Utilisateur compte = lecteurs.findByEmailIgnoreCase(email.trim().toLowerCase(Locale.ROOT))
                .orElseThrow(() -> new EntityNotFoundException("Aucun lecteur ne possède cette adresse e-mail."));
        if (!(compte instanceof Lecteur lecteurInvite)) throw new EntityNotFoundException("Aucun lecteur ne possède cette adresse e-mail.");
        if (!membres.existsByGroupe_IdAndLecteur_Id(groupeId, lecteurInvite.getId())) ajouterMembre(groupe, lecteurInvite, "MEMBRE");
        return dto(groupe, lecteurId);
    }

    @Transactional
    public void retirerMembre(Long lecteurId, Long groupeId, Long cibleId) {
        GroupeLecture groupe = trouverGroupe(groupeId);
        exigerOrganisateur(groupe, lecteurId);
        MembreGroupe cible = membres.findByGroupe_IdAndLecteur_Id(groupeId, cibleId)
                .orElseThrow(() -> new EntityNotFoundException("Ce lecteur n’est pas membre du groupe."));
        if (cible.getRole().equals("ORGANISATEUR")) throw new RequeteInvalideException("L’organisateur ne peut pas être retiré du groupe.");
        membres.delete(cible);
    }

    @Transactional
    public void quitter(Long lecteurId, Long groupeId) {
        MembreGroupe membre = membres.findByGroupe_IdAndLecteur_Id(groupeId, lecteurId)
                .orElseThrow(() -> new EntityNotFoundException("Vous n’êtes pas membre de ce groupe."));
        if (membre.getRole().equals("ORGANISATEUR")) throw new RequeteInvalideException("Transférez l’organisation ou supprimez le groupe avant de le quitter.");
        membres.delete(membre);
    }

    @Transactional
    public void supprimer(Long lecteurId, Long groupeId) {
        GroupeLecture groupe = trouverGroupe(groupeId);
        exigerOrganisateur(groupe, lecteurId);
        groupes.delete(groupe);
    }

    private GroupeDto dto(GroupeLecture groupe, Long lecteurId) {
        boolean organisateur = groupe.getOrganisateur().getId().equals(lecteurId);
        boolean membre = organisateur || membres.existsByGroupe_IdAndLecteur_Id(groupe.getId(), lecteurId);
        return new GroupeDto(groupe.getId(), groupe.getNom(), groupe.getCategorie(), groupe.getDescription(), groupe.isPrive(),
                organisateur ? groupe.getCodeInvitation() : null, groupe.getMembres().size(), nomComplet(groupe.getOrganisateur()), membre, organisateur);
    }

    private void appliquer(GroupeLecture groupe, GroupeRequest requete) {
        groupe.setNom(requete.nom().trim());
        groupe.setCategorie(requete.categorie().trim());
        groupe.setDescription(requete.description().trim());
        groupe.setPrive(requete.prive());
    }

    private void valider(GroupeRequest requete) {
        if (requete == null || vide(requete.nom()) || vide(requete.categorie()) || vide(requete.description())
                || requete.nom().trim().length() > 100 || requete.categorie().trim().length() > 60
                || requete.description().trim().length() > 1000)
            throw new RequeteInvalideException("Nom, catégorie et description valides sont obligatoires (100, 60 et 1000 caractères maximum).");
    }

    private void ajouterMembre(GroupeLecture groupe, Lecteur lecteur, String role) {
        MembreGroupe membre = new MembreGroupe();
        membre.setGroupe(groupe);
        membre.setLecteur(lecteur);
        membre.setRole(role);
        membres.save(membre);
        groupe.getMembres().add(membre);
    }

    private GroupeLecture trouverGroupe(Long groupeId) {
        return groupes.findById(groupeId).orElseThrow(() -> new EntityNotFoundException("Groupe introuvable : " + groupeId));
    }

    private Lecteur trouverLecteur(Long lecteurId) {
        return lecteurs.findById(lecteurId).orElseThrow(() -> new EntityNotFoundException("Lecteur introuvable : " + lecteurId));
    }

    private void exigerMembre(Long groupeId, Long lecteurId) {
        if (!membres.existsByGroupe_IdAndLecteur_Id(groupeId, lecteurId)) throw new AccesRefuseException("Rejoignez ce groupe pour accéder à son contenu.");
    }

    private void exigerOrganisateur(GroupeLecture groupe, Long lecteurId) {
        if (!groupe.getOrganisateur().getId().equals(lecteurId)) throw new AccesRefuseException("Seul l’organisateur peut effectuer cette action.");
    }

    private String nouveauCode() {
        byte[] octets = new byte[8];
        String code;
        do { RANDOM.nextBytes(octets); code = HexFormat.of().withUpperCase().formatHex(octets); }
        while (groupes.findByCodeInvitation(code).isPresent());
        return code;
    }

    private String nomComplet(Utilisateur utilisateur) { return (utilisateur.getPrenom() + " " + utilisateur.getNom()).trim(); }
    private boolean vide(String texte) { return texte == null || texte.isBlank(); }
}
