import styles from "./BookCover.module.css";

export default function BookCover({ book, large = false }) {
  const coverUrl = book.coverUrl
    ? (book.coverUrl.startsWith("http") ? book.coverUrl : `${import.meta.env.VITE_API_URL ?? "http://localhost:8080"}${book.coverUrl}`)
    : null;
  return (
    <div
      className={`${styles.cover} ${styles[book.coverTone]} ${large ? styles.large : ""}`}
      aria-label={`Couverture de ${book.title}`}
    >
      {coverUrl ? <img src={coverUrl} alt={`Couverture de ${book.title}`} /> : <span>{book.cover}</span>}
    </div>
  );
}
