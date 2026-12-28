package tn.isgb.bookclub.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import tn.isgb.bookclub.model.Avis;

@Repository
public interface AvisRepository extends JpaRepository<Avis, Long> {
    @EntityGraph(attributePaths = "lecteur")
    List<Avis> findByLivre_IdOrderByDateCreationDesc(Long livreId);

    @EntityGraph(attributePaths = {"lecteur", "livre"})
    List<Avis> findByLecteur_IdOrderByDateModificationDesc(Long lecteurId);

    Optional<Avis> findByLecteur_IdAndLivre_Id(Long lecteurId, Long livreId);

    @Modifying(flushAutomatically = true)
    @Query("delete from Avis a where a.livre.id = :livreId")
    void deleteByLivre_Id(@Param("livreId") Long livreId);

    @Query("select a.livre.id as livreId, count(a) as nombreAvis, avg(a.note) as noteMoyenne "
            + "from Avis a where a.livre.id in :livreIds group by a.livre.id")
    List<ResumeAvis> resumerParLivres(@Param("livreIds") List<Long> livreIds);

    interface ResumeAvis {
        Long getLivreId();
        Long getNombreAvis();
        Double getNoteMoyenne();
    }
}
