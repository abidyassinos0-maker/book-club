package tn.isgb.bookclub.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import tn.isgb.bookclub.model.Lecture;

/** Accès aux états de lecture personnels des lecteurs. */
@Repository
public interface LectureRepository extends JpaRepository<Lecture, Long> {

    @EntityGraph(attributePaths = "livre")
    List<Lecture> findByLecteur_Id(Long lecteurId);

    Optional<Lecture> findByLecteur_IdAndLivre_Id(Long lecteurId, Long livreId);

    @Modifying(flushAutomatically = true)
    @Query("delete from Lecture l where l.livre.id = :livreId")
    void deleteByLivre_Id(@Param("livreId") Long livreId);
}
