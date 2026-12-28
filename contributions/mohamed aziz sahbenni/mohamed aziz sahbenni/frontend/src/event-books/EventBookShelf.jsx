import styles from "./EventBookShelf.module.css";

const API_URL = import.meta.env.VITE_API_URL ?? "http://localhost:8080";

export default function EventBookShelf({ books = [], onOpenBook }) {
  if (!books.length) return null;
  return (
    <section className={styles.shelf} aria-label="Livres de l’événement">
      <h4>Les livres à découvrir</h4>
      <div className={styles.grid}>
        {books.map((book) => {
          const cover = book.coverUrl;
          const imageUrl = cover ? (cover.startsWith("http") ? cover : `${API_URL}${cover}`) : null;
          return (
            <article className={styles.book} key={book.id}>
              {imageUrl ? <img className={styles.cover} src={imageUrl} alt={`Couverture de ${book.title}`} /> : <div className={styles.fallback} aria-hidden="true">{book.title?.slice(0, 2).toUpperCase()}</div>}
              <div className={styles.info}>
                <strong>{book.title}</strong>
                <span>{book.author}</span>
                {book.pdfUrl ? (
                  <a href={`${API_URL}${book.pdfUrl}`} target="_blank" rel="noreferrer">Lire le PDF →</a>
                ) : book.contentUrl ? (
                  <a href={book.contentUrl} target="_blank" rel="noreferrer">Ouvrir le livre →</a>
                ) : (
                  <button type="button" onClick={() => onOpenBook?.(book)}>Voir les détails →</button>
                )}
              </div>
            </article>
          );
        })}
      </div>
    </section>
  );
}
