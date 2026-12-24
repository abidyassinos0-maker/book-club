package tn.isgb.bookclub.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import tn.isgb.bookclub.model.Favori;

/** Accès aux données des favoris lecteur-livre. */
// Même principe que TaskRepository/UserRepository dans le projet todoList : JpaRepository + requêtes déclarées.
@Repository
public interface FavoriRepository extends JpaRepository<Favori, Long> {

    // Extension Book Club : charge aussi les livres pour préparer la réponse US-07 sans requête par favori.
    @Query("SELECT f FROM Favori f JOIN FETCH f.livre WHERE f.lecteur.id = :lecteurId")
    List<Favori> findByLecteurIdAvecLivre(@Param("lecteurId") Long lecteurId);

    // Extension Book Club pour US-08 : charge les lecteurs avec leurs favoris en une requête.
    @Query("SELECT f FROM Favori f JOIN FETCH f.lecteur WHERE f.livre.id = :livreId")
    List<Favori> findByLivreIdAvecLecteur(@Param("livreId") Long livreId);

    // Vérifie si ce livre est déjà dans les favoris de ce lecteur.
    boolean existsByLecteur_IdAndLivre_Id(Long lecteurId, Long livreId);

    // Retrouve l'association pour pouvoir la supprimer.
    Optional<Favori> findByLecteur_IdAndLivre_Id(Long lecteurId, Long livreId);

    /** Retire les favoris liés à un livre avant sa suppression. */
    @Modifying(flushAutomatically = true)
    @Query("delete from Favori f where f.livre.id = :livreId")
    void deleteByLivre_Id(@Param("livreId") Long livreId);
}
