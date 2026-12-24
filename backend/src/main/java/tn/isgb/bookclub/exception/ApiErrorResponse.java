package tn.isgb.bookclub.exception;

import java.time.LocalDateTime;

/** Consistent JSON error payload consumed by the React authentication page. */
public record ApiErrorResponse(int status, String message, LocalDateTime timestamp) {
}
