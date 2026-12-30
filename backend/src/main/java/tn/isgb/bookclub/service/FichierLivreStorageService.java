package tn.isgb.bookclub.service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import tn.isgb.bookclub.exception.RequeteInvalideException;

/** Validates uploaded PDF files and retains helpers for legacy disk files. */
@Service
public class FichierLivreStorageService {

    public static final long MAX_SIZE_BYTES = 50L * 1024 * 1024;
    private final Path directory;

    public FichierLivreStorageService(
            @Value("${app.upload.book-files-dir:uploads/book-files}") String directory) {
        this.directory = Path.of(directory).toAbsolutePath().normalize();
    }

    public String store(MultipartFile file) {
        if (file == null || file.isEmpty()) return null;
        try {
            ValidatedUpload upload = validerEtLire(file);
            Files.createDirectories(directory);
            String filename = UUID.randomUUID() + ".pdf";
            Files.write(directory.resolve(filename), upload.bytes());
            return filename;
        } catch (IOException exception) {
            throw new IllegalStateException("Le fichier PDF ne peut pas être enregistré.", exception);
        }
    }

    public ValidatedUpload validerEtLire(MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) return null;
        if (file.getSize() > MAX_SIZE_BYTES) {
            throw new RequeteInvalideException("Le fichier PDF ne doit pas dépasser 50 Mo.");
        }
        try (var input = file.getInputStream()) {
            byte[] signature = input.readNBytes(5);
            if (!new String(signature, StandardCharsets.US_ASCII).equals("%PDF-")) {
                throw new RequeteInvalideException("Le fichier envoyé n’est pas un PDF valide.");
            }
        }
        return new ValidatedUpload(file.getBytes(), "application/pdf");
    }

    public void delete(String publicUrl) {
        if (publicUrl == null) return;
        String filename = publicUrl;
        if (filename.contains("/") || filename.contains("\\") || filename.isBlank()) return;
        try {
            Files.deleteIfExists(directory.resolve(filename).normalize());
        } catch (IOException exception) {
            throw new IllegalStateException("Le fichier PDF ne peut pas être supprimé.", exception);
        }
    }

    public Path getDirectory() {
        return directory;
    }

    public Path resolve(String filename) {
        if (filename == null || filename.isBlank() || filename.contains("/") || filename.contains("\\")) return null;
        Path resolved = directory.resolve(filename).normalize();
        return resolved.startsWith(directory) ? resolved : null;
    }
}
