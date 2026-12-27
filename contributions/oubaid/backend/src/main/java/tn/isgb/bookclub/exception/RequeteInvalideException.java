package tn.isgb.bookclub.exception;

/** Signale une règle de validation métier qui rend la requête invalide. */
public class RequeteInvalideException extends RuntimeException {

    public RequeteInvalideException(String message) {
        super(message);
    }
}
