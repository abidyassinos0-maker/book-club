package tn.isgb.bookclub.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

import tn.isgb.bookclub.model.Lecteur;

/** Accès aux comptes lecteurs utilisés par les fonctionnalités de lecture. */
@Repository
public interface LecteurRepository extends JpaRepository<Lecteur, Long> {
    Optional<Lecteur> findByEmailIgnoreCase(String email);
}
