package tn.isgb.bookclub.repository;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import tn.isgb.bookclub.model.Evenement;

/** Accès aux événements enregistrés. */
@Repository
public interface EvenementRepository extends JpaRepository<Evenement, Long> {

    /** Événements à venir, du plus proche au plus éloigné. */
    List<Evenement> findByDateGreaterThanEqualOrderByDateAsc(LocalDateTime maintenant);

    /** Tous les événements pour l'écran d'administration. */
    List<Evenement> findAllByOrderByDateAsc();

    /** Vérifie si un livre appartient à un événement dont la période est encore ouverte. */
    @Query("select case when count(e) > 0 then true else false end from Evenement e "
            + "join e.livres livre where livre.id = :livreId "
            + "and coalesce(e.dateFin, e.date) >= :maintenant")
    boolean estLivreReserveParEvenementActif(@Param("livreId") Long livreId,
            @Param("maintenant") LocalDateTime maintenant);

    @Modifying
    @Query(value = "DELETE FROM evenement_livre WHERE livre_id = :livreId", nativeQuery = true)
    void retirerLivreDesEvenements(@Param("livreId") Long livreId);
}
