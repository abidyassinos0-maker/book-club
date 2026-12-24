package tn.isgb.bookclub.exception;

/** Raised when a reader attempts to favorite a book that is not published. */
public class LivreNonValideException extends RuntimeException {

    public LivreNonValideException(String message) {
        super(message);
    }
}
