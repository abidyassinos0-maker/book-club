package tn.isgb.bookclub.dto;

public record GroupeDto(
        Long id,
        String nom,
        String categorie,
        String description,
        boolean prive,
        String codeInvitation,
        int nombreMembres,
        String organisateur,
        boolean membre,
        boolean organisateurCourant) { }
