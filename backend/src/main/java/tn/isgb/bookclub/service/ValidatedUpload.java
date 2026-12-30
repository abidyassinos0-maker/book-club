package tn.isgb.bookclub.service;

/** Validated file bytes ready to persist with their media type. */
public record ValidatedUpload(byte[] bytes, String contentType) {
}
