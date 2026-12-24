package tn.isgb.bookclub.exception;

/** Exception métier utilisée lorsqu'un lecteur n'a pas accès à une ressource. */
public class AccesRefuseException extends RuntimeException {

    public AccesRefuseException(String message) {
        super(message);
    }
}
