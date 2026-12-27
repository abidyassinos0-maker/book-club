import styles from "./BookCard.module.css";
import { readingStatuses } from "../readingStatus.js";

export default function BookCard({
  book,
  favoriteView = false,
  compact = false,
  onToggleFavorite,
  onViewReaders,
  readingStatus,
  onReadingStatusChange,
  personalActionsDisabled = false,
}) {
  const coverUrl = book.coverUrl
    ? (book.coverUrl.startsWith("http") ? book.coverUrl : `${import.meta.env.VITE_API_URL ?? "http://localhost:8080"}${book.coverUrl}`)
    : null;
  return (
    <article className={`${styles.card} ${compact ? styles.compact : ""}`}>
      <div className={`${styles.cover} ${styles[book.coverTone]}`}>
        {coverUrl ? <img src={coverUrl} alt={`Couverture de ${book.title}`} /> : <>
          <span className={styles.coverInitials} aria-hidden="true">{book.cover}</span>
          <span className={styles.coverTitle}>{book.title}</span>
          <span className={styles.coverAuthor}>{book.author}</span>
        </>}
      </div>
      <div className={styles.info}>
        <h3>{book.title}</h3>
        <p className={styles.author}>
          {book.isMine ? "Ajouté par vous" : `Ajouté par ${book.submittedBy ?? book.author}`}
        </p>
        <p className={styles.description}>{book.description}</p>
        {book.contentUrl && <a className={styles.contentLink} href={book.contentUrl} target="_blank" rel="noreferrer">Ouvrir le livre numérique ↗</a>}
        {book.pdfUrl && <span className={styles.pdfBadge}>PDF disponible · lire dans Book Club</span>}
        {!personalActionsDisabled && <p className={styles.rating}>
          <span aria-hidden="true">★</span> {book.rating} · {book.reviewCount}{" "}
          avis
        </p>}
        {onReadingStatusChange && !personalActionsDisabled && (
          <label className={styles.readingStatus}>
            État de lecture
            <select
              aria-label={`État de lecture pour ${book.title}`}
              value={readingStatus ?? "A_LIRE"}
              onChange={async (event) => {
                try {
                  await onReadingStatusChange(book.id, event.target.value);
                } catch {
                  // App displays the API error and the controlled value reverts.
                }
              }}
            >
              {readingStatuses.map(({ value, label }) => <option key={value} value={value}>{label}</option>)}
            </select>
          </label>
        )}
      </div>
      <div className={styles.actions}>
        {favoriteView ? (
          <>
            <button
              type="button"
              className={styles.removeButton}
              onClick={() => onToggleFavorite(book.id)}
            >
              <span aria-hidden="true">♡</span> Retirer des favoris
            </button>
            <button
              type="button"
              className={styles.detailButton}
              onClick={() => onViewReaders(book)}
            >
              <span aria-hidden="true">◎</span> Voir le détail
            </button>
          </>
        ) : (
          <>
            {personalActionsDisabled ? (
              <span className={styles.eventReserved}>Réservé à l’événement</span>
            ) : book.isMine ? (
              <span className={styles.mineTag}>Mon livre · Favori</span>
            ) : null}
            {(!personalActionsDisabled || book.isFavorite) && <button
              type="button"
              className={
                book.isFavorite ? styles.removeButton : styles.addButton
              }
              onClick={() => onToggleFavorite(book.id)}
            >
              <span aria-hidden="true">{book.isFavorite ? "♡" : "♡"}</span>
              {book.isFavorite ? "Retirer des favoris" : "Ajouter aux favoris"}
            </button>}
            <button
              type="button"
              className={styles.detailButton}
              onClick={() => onViewReaders(book)}
            >
              <span aria-hidden="true">◎</span> Voir le détail
            </button>
            {!personalActionsDisabled && <button
              type="button"
              className={styles.rateButton}
              onClick={() => onViewReaders(book)}
            >
              <span aria-hidden="true">★</span> Noter ce livre
            </button>}
          </>
        )}
      </div>
    </article>
  );
}
