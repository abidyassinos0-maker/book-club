import { useMemo, useState } from "react";
import BookCover from "../components/BookCover.jsx";
import styles from "./AdminBooksPage.module.css";

export default function AdminBooksPage({ books = [], onDelete }) {
  const [query, setQuery] = useState("");
  const [pendingId, setPendingId] = useState(null);
  const visibleBooks = useMemo(() => books.filter((book) =>
    `${book.title} ${book.author} ${book.submittedBy ?? ""}`.toLocaleLowerCase("fr").includes(query.trim().toLocaleLowerCase("fr"))), [books, query]);

  async function remove(book) {
    if (!window.confirm(`Supprimer définitivement « ${book.title} » et ses avis, favoris et états de lecture ?`)) return;
    setPendingId(book.id);
    try { await onDelete(book.id); } finally { setPendingId(null); }
  }

  return <section className={styles.page}>
    <header className={styles.hero}><div><p>ADMINISTRATION · CATALOGUE</p><h1>Gérer les livres</h1><span>Supprimez les livres publiés ou en attente de validation.</span></div><strong>{books.length} livres</strong></header>
    <div className={styles.content}>
      <label className={styles.search}><span aria-hidden="true">⌕</span><input type="search" value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Rechercher un titre, un auteur…" /></label>
      {visibleBooks.length ? <div className={styles.grid}>{visibleBooks.map((book) => <article className={styles.card} key={book.id}>
        <BookCover book={book} />
        <div className={styles.info}><div className={styles.top}><span>{book.status === "EN_ATTENTE" ? "En attente" : book.status === "REFUSE" ? "Refusé" : "Publié"}</span>{book.submittedBy && <small>Ajouté par {book.submittedBy}</small>}</div><h2>{book.title}</h2><p>{book.author}</p></div>
        <button type="button" disabled={pendingId === book.id} onClick={() => remove(book)}>{pendingId === book.id ? "Suppression…" : "Supprimer"}</button>
      </article>)}</div> : <p className={styles.empty}>{books.length ? "Aucun livre ne correspond à cette recherche." : "Aucun livre dans le catalogue."}</p>}
    </div>
  </section>;
}
