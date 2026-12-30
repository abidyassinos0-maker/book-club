package tn.isgb.bookclub.service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import tn.isgb.bookclub.model.Livre;
import tn.isgb.bookclub.repository.LivreMediaRepository;
import tn.isgb.bookclub.repository.LivreRepository;

/** Copies legacy local book files into PostgreSQL without deleting the originals. */
@Component
public class MigrationFichiersLivreVersBase implements ApplicationRunner {

    private static final Logger LOGGER = LoggerFactory.getLogger(MigrationFichiersLivreVersBase.class);
    private static final String URL_COUVERTURE_BASE = "/api/livres/";

    private final LivreRepository livreRepository;
    private final LivreMediaRepository mediaRepository;
    private final CouvertureLivreStorageService couvertureStorage;
    private final FichierLivreStorageService fichierStorage;

    public MigrationFichiersLivreVersBase(
            LivreRepository livreRepository,
            LivreMediaRepository mediaRepository,
            CouvertureLivreStorageService couvertureStorage,
            FichierLivreStorageService fichierStorage) {
        this.livreRepository = livreRepository;
        this.mediaRepository = mediaRepository;
        this.couvertureStorage = couvertureStorage;
        this.fichierStorage = fichierStorage;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        int couverturesMigrees = 0;
        int pdfMigres = 0;

        for (Livre livre : livreRepository.findAll()) {
            boolean livreModifie = false;
            Long livreId = livre.getId();

            if (!mediaRepository.possedeCouverture(livreId)) {
                Path cheminCouverture = couvertureStorage.resolvePublicUrl(livre.getCouvertureUrl());
                if (cheminCouverture != null && Files.isRegularFile(cheminCouverture)) {
                    try {
                        byte[] contenu = Files.readAllBytes(cheminCouverture);
                        String type = typeImage(cheminCouverture);
                        mediaRepository.enregistrerCouverture(livreId, contenu, type);
                        livre.setCouvertureUrl(URL_COUVERTURE_BASE + livreId + "/couverture");
                        couverturesMigrees++;
                        livreModifie = true;
                    } catch (IOException exception) {
                        LOGGER.warn("Impossible de migrer la couverture du livre {} : {}", livreId,
                                exception.getMessage());
                    }
                }
            } else if (livre.getCouvertureUrl() != null
                    && livre.getCouvertureUrl().startsWith("/uploads/book-covers/")) {
                livre.setCouvertureUrl(URL_COUVERTURE_BASE + livreId + "/couverture");
                livreModifie = true;
            }

            if (!mediaRepository.possedePdf(livreId) && livre.getContenuPdfNom() != null) {
                Path cheminPdf = fichierStorage.resolve(livre.getContenuPdfNom());
                if (cheminPdf != null && Files.isRegularFile(cheminPdf)) {
                    try {
                        mediaRepository.enregistrerPdf(livreId, Files.readAllBytes(cheminPdf));
                        livre.setContenuPdfPresent(true);
                        livre.setContenuPdfNom(null);
                        pdfMigres++;
                        livreModifie = true;
                    } catch (IOException exception) {
                        LOGGER.warn("Impossible de migrer le PDF du livre {} : {}", livreId,
                                exception.getMessage());
                    }
                }
            } else if (mediaRepository.possedePdf(livreId)) {
                if (!livre.isContenuPdfPresent()) {
                    livre.setContenuPdfPresent(true);
                    livreModifie = true;
                }
                if (livre.getContenuPdfNom() != null) {
                    livre.setContenuPdfNom(null);
                    livreModifie = true;
                }
            }

            if (livreModifie) livreRepository.save(livre);
        }

        if (couverturesMigrees > 0 || pdfMigres > 0) {
            LOGGER.info("Médias de livres migrés vers PostgreSQL : {} couverture(s), {} PDF(s). "
                    + "Les fichiers d’origine sont conservés dans le dossier uploads.", couverturesMigrees, pdfMigres);
        }
    }

    private String typeImage(Path chemin) {
        String nom = chemin.getFileName().toString().toLowerCase(Locale.ROOT);
        if (nom.endsWith(".png")) return "image/png";
        if (nom.endsWith(".webp")) return "image/webp";
        if (nom.endsWith(".avif")) return "image/avif";
        return "image/jpeg";
    }
}
