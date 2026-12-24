package tn.isgb.bookclub.service;

import java.util.List;
import java.util.Locale;

import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import tn.isgb.bookclub.model.Administrateur;
import tn.isgb.bookclub.model.StatutCompte;
import tn.isgb.bookclub.model.Utilisateur;
import tn.isgb.bookclub.repository.UtilisateurRepository;

/** Loads a reader or administrator from the shared account table for login. */
@Service
public class DetailsCompteService implements UserDetailsService {

    private final UtilisateurRepository utilisateurRepository;

    public DetailsCompteService(UtilisateurRepository utilisateurRepository) {
        this.utilisateurRepository = utilisateurRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        Utilisateur utilisateur = utilisateurRepository.findByEmailIgnoreCase(email.trim())
                .orElseThrow(() -> new UsernameNotFoundException("Compte introuvable."));
        String role = utilisateur instanceof Administrateur ? "ROLE_ADMIN" : "ROLE_LECTEUR";

        return User.withUsername(utilisateur.getEmail().toLowerCase(Locale.ROOT))
                .password(utilisateur.getMotDePasseHash())
                .authorities(List.of(new SimpleGrantedAuthority(role)))
                .disabled(utilisateur.getStatutCompte() == StatutCompte.SUSPENDU)
                .build();
    }
}
