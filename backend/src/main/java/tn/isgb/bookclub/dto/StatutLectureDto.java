package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;

import tn.isgb.bookclub.model.StatutLecture;

public record StatutLectureDto(Long livreId, StatutLecture statut, LocalDateTime dateMiseAJour) {
}
