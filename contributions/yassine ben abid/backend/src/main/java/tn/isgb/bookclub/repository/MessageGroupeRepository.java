package tn.isgb.bookclub.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import tn.isgb.bookclub.model.MessageGroupe;

public interface MessageGroupeRepository extends JpaRepository<MessageGroupe, Long> {
    List<MessageGroupe> findByGroupe_IdOrderByDateEnvoiAsc(Long groupeId);
}
