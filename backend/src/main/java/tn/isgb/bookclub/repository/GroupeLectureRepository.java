package tn.isgb.bookclub.repository;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import tn.isgb.bookclub.model.GroupeLecture;

public interface GroupeLectureRepository extends JpaRepository<GroupeLecture, Long> {
    Optional<GroupeLecture> findByCodeInvitation(String codeInvitation);
}
