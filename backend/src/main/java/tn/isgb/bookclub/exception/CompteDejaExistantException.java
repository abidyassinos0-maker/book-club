package tn.isgb.bookclub.exception;

/** Raised when a registration email is already in use. */
public class CompteDejaExistantException extends RuntimeException {

    public CompteDejaExistantException(String message) {
        super(message);
    }
}
