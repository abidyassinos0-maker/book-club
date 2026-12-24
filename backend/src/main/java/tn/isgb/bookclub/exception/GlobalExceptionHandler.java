package tn.isgb.bookclub.exception;

import java.time.LocalDateTime;

import jakarta.persistence.EntityNotFoundException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.AuthenticationException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;

/** Convertit les exceptions de l'application et de Spring MVC en réponses HTTP cohérentes. */
@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler extends ResponseEntityExceptionHandler {

    @ExceptionHandler(EntityNotFoundException.class)
    public ResponseEntity<Object> traiterRessourceIntrouvable(EntityNotFoundException exception) {
        return creerReponse(HttpStatus.NOT_FOUND, exception.getMessage(), new HttpHeaders());
    }

    @ExceptionHandler(AccesRefuseException.class)
    public ResponseEntity<Object> traiterAccesRefuse(AccesRefuseException exception) {
        return creerReponse(HttpStatus.FORBIDDEN, exception.getMessage(), new HttpHeaders());
    }

    @ExceptionHandler(LivreNonValideException.class)
    public ResponseEntity<Object> traiterLivreNonValide(LivreNonValideException exception) {
        return creerReponse(HttpStatus.CONFLICT, exception.getMessage(), new HttpHeaders());
    }

    @ExceptionHandler(CompteDejaExistantException.class)
    public ResponseEntity<Object> traiterCompteDejaExistant(CompteDejaExistantException exception) {
        return creerReponse(HttpStatus.CONFLICT, exception.getMessage(), new HttpHeaders());
    }

    @ExceptionHandler(AuthenticationException.class)
    public ResponseEntity<Object> traiterAuthentificationRefusee(AuthenticationException exception) {
        return creerReponse(HttpStatus.UNAUTHORIZED,
                "Adresse e-mail ou mot de passe incorrect.", new HttpHeaders());
    }

    @ExceptionHandler(LivreNonEnAttenteException.class)
    public ResponseEntity<Object> traiterLivreNonEnAttente(LivreNonEnAttenteException exception) {
        return creerReponse(HttpStatus.CONFLICT, exception.getMessage(), new HttpHeaders());
    }

    @ExceptionHandler(RequeteInvalideException.class)
    public ResponseEntity<Object> traiterRequeteInvalide(RequeteInvalideException exception) {
        return creerReponse(HttpStatus.BAD_REQUEST, exception.getMessage(), new HttpHeaders());
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<Object> traiterConflitBaseDeDonnees(DataIntegrityViolationException exception) {
        log.warn("La base a refusé une opération à cause d'une contrainte : {}",
                exception.getMostSpecificCause().getMessage());
        return creerReponse(HttpStatus.CONFLICT,
                "Cette opération entre en conflit avec les données existantes.", new HttpHeaders());
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Object> traiterErreurInattendue(Exception exception) {
        log.error("Erreur inattendue pendant le traitement d'une requête", exception);
        return creerReponse(HttpStatus.INTERNAL_SERVER_ERROR,
                "Une erreur interne est survenue. Réessayez plus tard.", new HttpHeaders());
    }

    /**
     * Spring MVC traite ici ses erreurs HTTP (400, 404, 405, 415, etc.). On garde
     * son statut et ses en-têtes tout en utilisant le format JSON commun de l'API.
     */
    @Override
    protected ResponseEntity<Object> handleExceptionInternal(
            Exception exception,
            Object body,
            HttpHeaders headers,
            HttpStatusCode statusCode,
            WebRequest request) {
        String message = messagePourStatut(statusCode);
        return creerReponse(statusCode, message, headers);
    }

    private String messagePourStatut(HttpStatusCode status) {
        if (status.is4xxClientError()) {
            return switch (status.value()) {
                case 400 -> "Les données de la requête sont invalides.";
                case 404 -> "La ressource demandée est introuvable.";
                case 405 -> "Cette méthode HTTP n'est pas autorisée pour cette URL.";
                case 415 -> "Le format envoyé n'est pas pris en charge.";
                case 413 -> "Le fichier PDF ne doit pas dépasser 50 Mo et l’image de couverture 4 Mo.";
                default -> "La requête ne peut pas être traitée.";
            };
        }
        return "Une erreur interne est survenue. Réessayez plus tard.";
    }

    private ResponseEntity<Object> creerReponse(HttpStatusCode status, String message, HttpHeaders headers) {
        ApiErrorResponse body = new ApiErrorResponse(status.value(), message, LocalDateTime.now());
        return ResponseEntity.status(status).headers(headers).body(body);
    }
}
