package tn.isgb.bookclub.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.stereotype.Repository;

import java.util.List;

import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.model.StatutLivre;

/** Accès aux données des livres. */
// Même structure que UserRepository/TaskRepository du projet todoList, adaptée à l'entité Livre.
@Repository
public interface LivreRepository extends JpaRepository<Livre, Long> {

    /** Livres selon leur statut, avec leur lecteur chargé pour construire la réponse sans requêtes répétitives. */
    @EntityGraph(attributePaths = "lecteur")
    List<Livre> findByStatut(StatutLivre statut);

    /** Livres appartenant à un lecteur, avec le propriétaire chargé pour vérifier les droits. */
    @EntityGraph(attributePaths = "lecteur")
    List<Livre> findByLecteur_Id(Long lecteurId);
}
