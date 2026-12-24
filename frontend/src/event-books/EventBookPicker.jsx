import styles from "./EventBookPicker.module.css";

export default function EventBookPicker({ books, selectedIds, onChange }) {
  const selected = new Set(selectedIds.map(Number));

  function toggle(id) {
    const numericId = Number(id);
    onChange(selected.has(numericId)
      ? selectedIds.filter((selectedId) => Number(selectedId) !== numericId)
      : [...selectedIds, numericId]);
  }

  return (
    <fieldset className={styles.picker}>
      <legend>Livres associés à l’événement <span>({selectedIds.length} sélectionné{selectedIds.length === 1 ? "" : "s"})</span></legend>
      <p>Choisissez les livres publiés que les lecteurs retrouveront dans cet événement.</p>
      {books.length ? (
        <div className={styles.options}>
          {books.map((book) => (
            <label className={`${styles.option} ${selected.has(Number(book.id)) ? styles.checked : ""}`} key={book.id}>
              <input type="checkbox" checked={selected.has(Number(book.id))} onChange={() => toggle(book.id)} />
              {book.coverUrl ? <img src={book.coverUrl.startsWith("http") ? book.coverUrl : `${import.meta.env.VITE_API_URL ?? "http://localhost:8080"}${book.coverUrl}`} alt="" /> : <span className={styles.cover}>{book.title?.slice(0, 2).toUpperCase()}</span>}
              <span className={styles.bookText}><strong>{book.title}</strong><small>{book.author}</small></span>
            </label>
          ))}
        </div>
      ) : <span className={styles.none}>Aucun livre publié disponible.</span>}
    </fieldset>
  );
}
