package tn.isgb.bookclub.repository;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import tn.isgb.bookclub.model.MembreGroupe;

public interface MembreGroupeRepository extends JpaRepository<MembreGroupe, Long> {
    boolean existsByGroupe_IdAndLecteur_Id(Long groupeId, Long lecteurId);
    Optional<MembreGroupe> findByGroupe_IdAndLecteur_Id(Long groupeId, Long lecteurId);
    List<MembreGroupe> findByGroupe_IdOrderByDateAdhesionAsc(Long groupeId);
}
