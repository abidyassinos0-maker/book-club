package tn.isgb.bookclub.exception;

/** Signale qu'une décision admin ne peut être appliquée qu'à un livre en attente. */
public class LivreNonEnAttenteException extends RuntimeException {

    public LivreNonEnAttenteException(String message) {
        super(message);
    }
}
