package tn.isgb.bookclub.service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HexFormat;
import java.util.Map;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import tn.isgb.bookclub.exception.RequeteInvalideException;

/** Validates uploaded book covers and retains helpers for legacy disk files. */
@Service
public class CouvertureLivreStorageService {

    public static final long MAX_SIZE_BYTES = 4L * 1024 * 1024;
    private static final String PUBLIC_PREFIX = "/uploads/book-covers/";
    private static final Map<String, String> MIME_EXTENSIONS = Map.of(
            "image/jpeg", "jpg",
            "image/png", "png",
            "image/webp", "webp");

    private final Path directory;

    public CouvertureLivreStorageService(
            @Value("${app.upload.book-covers-dir:uploads/book-covers}") String directory) {
        this.directory = Path.of(directory).toAbsolutePath().normalize();
    }

    public String store(MultipartFile file) {
        try {
            ValidatedUpload upload = validerEtLire(file);
            if (upload == null) return null;
            String extension = MIME_EXTENSIONS.get(upload.contentType());
            Files.createDirectories(directory);
            String filename = UUID.randomUUID() + "." + extension;
            Files.write(directory.resolve(filename), upload.bytes());
            return PUBLIC_PREFIX + filename;
        } catch (IOException exception) {
            throw new IllegalStateException("La couverture ne peut pas être enregistrée.", exception);
        }
    }

    public ValidatedUpload validerEtLire(MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) return null;
        if (file.getSize() > MAX_SIZE_BYTES) {
            throw new RequeteInvalideException("L’image de couverture ne doit pas dépasser 4 Mo.");
        }
        String contentType = file.getContentType();
        String normalizedType = contentType == null ? null : contentType.toLowerCase(java.util.Locale.ROOT);
        String extension = normalizedType == null ? null : MIME_EXTENSIONS.get(normalizedType);
        if (extension == null) {
            throw new RequeteInvalideException("Formats acceptés : JPG, PNG et WebP.");
        }
        byte[] content = file.getBytes();
        if (!matchesImageSignature(content, extension)) {
            throw new RequeteInvalideException("Le fichier envoyé ne correspond pas à une image valide.");
        }
        return new ValidatedUpload(content, normalizedType);
    }

    public Path resolvePublicUrl(String publicUrl) {
        if (publicUrl == null || !publicUrl.startsWith(PUBLIC_PREFIX)) return null;
        String filename = publicUrl.substring(PUBLIC_PREFIX.length());
        if (filename.isBlank() || filename.contains("/") || filename.contains("\\")) return null;
        Path resolved = directory.resolve(filename).normalize();
        return resolved.startsWith(directory) ? resolved : null;
    }

    public void delete(String publicUrl) {
        if (publicUrl == null || !publicUrl.startsWith(PUBLIC_PREFIX)) return;
        String filename = publicUrl.substring(PUBLIC_PREFIX.length());
        if (filename.contains("/") || filename.contains("\\") || filename.isBlank()) return;
        try {
            Files.deleteIfExists(directory.resolve(filename).normalize());
        } catch (IOException exception) {
            throw new IllegalStateException("La couverture ne peut pas être supprimée.", exception);
        }
    }

    public Path getDirectory() {
        return directory;
    }

    private boolean matchesImageSignature(byte[] bytes, String extension) {
        return switch (extension) {
            case "jpg" -> bytes.length >= 3 && (bytes[0] & 0xff) == 0xff
                    && (bytes[1] & 0xff) == 0xd8 && (bytes[2] & 0xff) == 0xff;
            case "png" -> bytes.length >= 8 && HexFormat.of().formatHex(bytes, 0, 8).equals("89504e470d0a1a0a");
            case "webp" -> bytes.length >= 12 && ascii(bytes, 0, 4).equals("RIFF")
                    && ascii(bytes, 8, 12).equals("WEBP");
            default -> false;
        };
    }

    private String ascii(byte[] bytes, int start, int end) {
        return new String(bytes, start, end - start, java.nio.charset.StandardCharsets.US_ASCII);
    }
}
