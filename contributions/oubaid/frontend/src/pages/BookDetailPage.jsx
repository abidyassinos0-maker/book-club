import { useEffect, useState } from "react";
import BookCover from "../components/BookCover.jsx";
import PdfReader from "../components/PdfReader.jsx";
import { API_URL } from "../data/api.js";
import styles from "../App.module.css";
export default function BookDetailPage({ book, currentUser, onReviewChange, onBack }) {
  return (
    <>
      <section className={styles.hero} data-holiday-hero="true">
        <div>
          <button className={styles.backButton} onClick={onBack}>
            ← Retour aux livres
          </button>
          <p className={styles.eyebrow}>UN LIVRE DE LA COMMUNAUTÉ</p>
          <h1>{book.title}</h1>
          <p>
            {book.isMine ? "Votre livre" : `Ajouté par ${book.submittedBy ?? book.author}`} ·{" "}
            {book.description}
          </p>
        </div>
        <span className={styles.heroCount}>{book.readers.length} lecteurs</span>
        <div className={styles.heroMark} aria-hidden="true">
          ♧
        </div>
      </section>
      <section className={`${styles.content} ${styles.readerLayout}`}>
        <article className={styles.bookDetails}>
          <div className={styles.largeCover}>
            <BookCover book={book} large />
          </div>
          <p className={styles.readerLabel}>DANS VOTRE BIBLIOTHÈQUE</p>
          <h2>{book.title}</h2>
          <p className={styles.readerAuthor}>par {book.author}</p>
          <span className={styles.mineTag}>
            {book.isMine ? "Ajouté par vous" : `Partagé par ${book.submittedBy ?? book.author}`}
          </span>
          <p>{book.description}</p>
          {!book.isEventRestricted && <p className={styles.detailRating}>★ {book.rating} · {book.reviewCount} avis</p>}
        </article>
        <div className={styles.readerMain}>
          {book.pdfUrl ? (
            <article className={styles.bookReader}>
              <div className={styles.bookReaderHeading}>
                <div>
                  <p className={styles.readerLabel}>VOTRE ESPACE DE LECTURE</p>
                  <h2>Lire dans Book Club</h2>
                </div>
                <a href={`${API_URL}${book.pdfUrl}`} target="_blank" rel="noreferrer">Plein écran ↗</a>
              </div>
              <PdfReader title={book.title} src={`${API_URL}${book.pdfUrl}`} />
            </article>
          ) : (
            <article className={styles.readerEmpty}>
              <span aria-hidden="true">📖</span>
              <h2>Le livre numérique n’est pas disponible</h2>
              <p>Le livre a été partagé dans le catalogue, mais son contenu n’a pas été téléversé.</p>
              {book.contentUrl && <a className={styles.detailContentLink} href={book.contentUrl} target="_blank" rel="noreferrer">Consulter le lien du livre ↗</a>}
            </article>
          )}
          <div className={styles.readerCommunity}>
            <article className={styles.readersPanel}>
              <div className={styles.readersHeading}>
                <div>
                  <h2>Lecteurs favoris</h2>
                  <p>Membres qui ont gardé ce livre dans leurs favoris.</p>
                </div>
                <span>{book.readers.length}</span>
              </div>
              {book.readers.length ? (
                <ul className={styles.readerList}>
                  {book.readers.map((reader) => (
                    <li key={reader.name}>
                      <span className={`${styles.avatar} ${styles[`avatar${reader.tone}`]}`}>
                        {reader.initials}
                      </span>
                      <div><strong>{reader.name}</strong><small>Ajouté le {reader.date}</small></div>
                    </li>
                  ))}
                </ul>
              ) : (
                <p className={styles.noReaders}>Aucun lecteur n’a encore ajouté ce livre à ses favoris.</p>
              )}
            </article>
            <BookReviews book={book} currentUser={currentUser} onReviewChange={onReviewChange} isEventRestricted={book.isEventRestricted} />
          </div>
        </div>
      </section>
    </>
  );
}

function BookReviews({ book, currentUser, onReviewChange, isEventRestricted = false }) {
  const [reviews, setReviews] = useState([]);
  const [note, setNote] = useState(0);
  const [commentaire, setCommentaire] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  useEffect(() => {
    let active = true;
    fetch(`${API_URL}/api/livres/${book.id}/avis`)
      .then(async (res) => { if (!res.ok) throw new Error("Impossible de charger les avis."); return res.json(); })
      .then((data) => { if (active) setReviews(data); })
      .catch((e) => { if (active) setError(e.message); })
      .finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, [book.id]);
  async function publier(event) {
    event.preventDefault(); setError("");
    try {
      const token = sessionStorage.getItem("bookclub.accessToken");
      const response = await fetch(`${API_URL}/api/livres/${book.id}/avis`, { method: "POST", headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` }, body: JSON.stringify({ note, commentaire: commentaire.trim() }) });
      const data = await response.json().catch(() => ({}));
      if (!response.ok) throw new Error(data.message ?? "L’avis n’a pas pu être publié.");
      setReviews((all) => [data, ...all]); setNote(0); setCommentaire(""); onReviewChange?.();
    } catch (e) { setError(e.message); }
  }
  if (isEventRestricted) return <article className={styles.readersPanel}><div className={styles.readersHeading}><div><h2>Notes et avis</h2><p>Les évaluations sont suspendues pendant cet événement.</p></div></div></article>;
  return <article className={styles.readersPanel}>
    <div className={styles.readersHeading}><div><h2>Notes et avis</h2><p>Les impressions des lecteurs sur ce livre.</p></div><span>{reviews.length}</span></div>
    {loading ? <p>Chargement des avis…</p> : reviews.length ? reviews.map((review) => <div key={review.avisId} className={styles.readerRow}><strong>{review.lecteurPrenom} {review.lecteurNom}</strong><p style={{ color: "#bd762f", margin: "5px 0" }}>{"★".repeat(review.note)}{"☆".repeat(5 - review.note)}</p>{review.commentaire?.trim() && <p>{review.commentaire}</p>}<small>{new Date(review.dateCreation).toLocaleDateString("fr-FR")}</small></div>) : <p>Aucun avis pour le moment.</p>}
    {currentUser?.role === "LECTEUR" && <form onSubmit={publier} style={{ marginTop: 22, display: "grid", gap: 12 }}><h3>Noter ce livre</h3><p>Choisissez une note de 1 à 5. Le commentaire est facultatif.</p><label>Votre note <select required value={note || ""} onChange={(e) => setNote(Number(e.target.value))}><option value="" disabled>Choisir de 1 à 5</option>{[1,2,3,4,5].map((n) => <option key={n} value={n}>{n} / 5</option>)}</select></label><label>Votre commentaire (facultatif)<textarea maxLength={1000} value={commentaire} onChange={(e) => setCommentaire(e.target.value)} /></label><button type="submit">{commentaire.trim() ? "Publier mon avis" : "Enregistrer ma note"}</button>{error && <p role="alert">{error}</p>}</form>}
    {currentUser?.role !== "LECTEUR" && error && <p role="alert">{error}</p>}
  </article>;
}

