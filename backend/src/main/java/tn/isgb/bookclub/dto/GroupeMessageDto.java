package tn.isgb.bookclub.dto;

import java.time.LocalDateTime;

public record GroupeMessageDto(Long id, String auteur, String contenu, LocalDateTime dateEnvoi) { }
