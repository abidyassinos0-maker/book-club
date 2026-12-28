import { useEffect, useState } from "react";
import "./MyReviews.css";
const API = import.meta.env.VITE_API_URL ?? "http://localhost:8080";

const SHELF_COLORS = ["#1b4f9c", "#b5792f", "#2f7a5b", "#8c3b3b", "#4a3f8f", "#c9a227", "#2f6f8f"];

function Shelf() {
  return (
    <div className="shelf" aria-hidden="true">
      {Array.from({ length: 46 }).map((_, i) => (
        <span
          key={i}
          style={{
            height: 34 + ((i * 7) % 5) * 5,
            background: SHELF_COLORS[(i * 3) % SHELF_COLORS.length],
          }}
        />
      ))}
    </div>
  );
}

function StarPicker({ value, onChange }) {
  return (
    <div className="stars" role="radiogroup" aria-label="Note sur 5">
      {[1, 2, 3, 4, 5].map((n) => (
        <button
          key={n}
          type="button"
          role="radio"
          aria-checked={value === n}
          aria-label={`${n} sur 5`}
          className={n <= value ? "star star--on" : "star"}
          onClick={() => onChange(n)}
        >
          ★
        </button>
      ))}
    </div>
  );
}

function StarDisplay({ value }) {
  return (
    <span className="stars-display" role="img" aria-label={`${value} sur 5`}>
      {"★".repeat(value)}
      <span className="stars-display__off">{"★".repeat(5 - value)}</span>
    </span>
  );
}

export default function MyReviews() {
  const [reviews, setReviews] = useState([]);
  const [loading, setLoading] = useState(true);
  const [editingId, setEditingId] = useState(null);
  const [draft, setDraft] = useState({ rating: 0, text: "" });
  const [deletingId, setDeletingId] = useState(null);
  const [error, setError] = useState("");

  async function api(path, options = {}) {
    const token = sessionStorage.getItem("bookclub.accessToken");
    const response = await fetch(`${API}${path}`, { ...options, headers: { ...(options.body ? { "Content-Type": "application/json" } : {}), Authorization: `Bearer ${token}`, ...options.headers } });
    if (!response.ok) { const body = await response.json().catch(() => ({})); throw new Error(body.message ?? "La requête a échoué."); }
    return response.status === 204 ? null : response.json();
  }
  useEffect(() => {
    let active = true;
    Promise.all([api("/api/lecteurs/me/avis"), api("/api/lecteurs/me/livres"), api("/api/livres")])
      .then(([avis, livres, catalogue]) => {
        const byId = new Map([...catalogue.map((book) => [book.livreId, book]), ...livres.map((book) => [book.id, book])]);
        if (active) setReviews(avis.map((r) => ({ id: r.avisId, livreId: r.livreId, bookTitle: byId.get(r.livreId)?.titre ?? `Livre #${r.livreId}`, author: byId.get(r.livreId)?.auteur ?? "", coverUrl: byId.get(r.livreId)?.couvertureUrl ?? null, contentUrl: byId.get(r.livreId)?.lienContenu ?? null, cover: "#2f6f8f", rating: r.note, text: r.commentaire, date: r.dateCreation })));
      })
      .catch((e) => { if (active) setError(e.message); })
      .finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, []);

  const startEdit = (review) => {
    setDeletingId(null);
    setError("");
    setEditingId(review.id);
    setDraft({ rating: review.rating, text: review.text });
  };

  const cancelEdit = () => {
    setEditingId(null);
    setError("");
  };

  const saveEdit = async (id) => {
    if (draft.rating < 1) {
      setError("Choisissez une note entre 1 et 5.");
      return;
    }
    if (draft.text.trim().length > 1000) {
      setError("Votre avis ne peut pas dépasser 1000 caractères.");
      return;
    }

    try {
      const updated = await api(`/api/lecteurs/me/avis/${id}`, { method: "PUT", body: JSON.stringify({ note: draft.rating, commentaire: draft.text.trim() }) });

      setReviews((prev) => prev.map((r) => r.id === id ? { ...r, rating: updated.note, text: updated.commentaire, date: updated.dateModification } : r));
      setEditingId(null);
      setError("");
    } catch (e) { setError(e.message); }
  };

  const deleteReview = async (id) => {
    try { await api(`/api/lecteurs/me/avis/${id}`, { method: "DELETE" });
    setReviews((prev) => prev.filter((r) => r.id !== id));
    setDeletingId(null);
    } catch (e) { setError(e.message); }
  };

  return (
    <div className="page">
      {/* La barre de navigation Book Club est le composant commun de l'équipe : ne pas la recopier ici. */}
      <section className="banner">
        <div className="banner__inner">
          <h1>Mes avis</h1>
          <p>Retrouvez, modifiez ou supprimez les avis que vous avez publiés.</p>
        </div>
      </section>

      <main className="content">
        {loading && <p className="empty">Chargement de vos avis…</p>}
        {!loading && error && <p className="error" role="alert">{error}</p>}
        {!loading && !error && reviews.length === 0 && (
          <p className="empty">
            Vous n'avez publié aucun avis. Ouvrez la fiche d'un livre pour
            donner le vôtre.
          </p>
        )}

        <ul className="list">
          {reviews.map((review) => {
            const isEditing = editingId === review.id;
            const isDeleting = deletingId === review.id;

            return (
              <li key={review.id} className="card">
                <div className="card__cover" style={{ background: review.cover }} aria-label={`Couverture de ${review.bookTitle}`}>
                  {review.coverUrl ? <img src={review.coverUrl.startsWith("http") ? review.coverUrl : `${API}${review.coverUrl}`} alt={`Couverture de ${review.bookTitle}`} /> : <span>{review.bookTitle}</span>}
                </div>

                <div className="card__main">
                  <div className="card__head">
                    <h2>{review.bookTitle}</h2>
                    <p>{review.author}</p>
                  </div>

                  {isEditing ? (
                    <div className="form">
                      <StarPicker
                        value={draft.rating}
                        onChange={(rating) => setDraft({ ...draft, rating })}
                      />
                      <label htmlFor={`text-${review.id}`}>Votre avis (facultatif)</label>
                      <textarea
                        id={`text-${review.id}`}
                        rows={4}
                        value={draft.text}
                        onChange={(e) =>
                          setDraft({ ...draft, text: e.target.value })
                        }
                      />
                      {error && (
                        <p className="error" role="alert">
                          {error}
                        </p>
                      )}
                      <div className="actions">
                        <button
                          type="button"
                          className="btn btn--primary"
                          onClick={() => saveEdit(review.id)}
                        >
                          Enregistrer
                        </button>
                        <button type="button" className="btn" onClick={cancelEdit}>
                          Annuler
                        </button>
                      </div>
                    </div>
                  ) : (
                    <>
                      <StarDisplay value={review.rating} />
                      {review.text?.trim() && <p className="card__text">{review.text}</p>}
                      <p className="card__date">
                        Publié le{" "}
                        {new Date(review.date).toLocaleDateString("fr-FR")}
                      </p>
                      {review.contentUrl && <a className="review-content-link" href={review.contentUrl} target="_blank" rel="noreferrer">Consulter le livre numérique ↗</a>}

                      {isDeleting ? (
                        <div className="confirm" role="alertdialog">
                          <p>Supprimer cet avis ? Cette action est définitive.</p>
                          <div className="actions">
                            <button
                              type="button"
                              className="btn btn--danger"
                              onClick={() => deleteReview(review.id)}
                            >
                              Oui, supprimer
                            </button>
                            <button
                              type="button"
                              className="btn"
                              onClick={() => setDeletingId(null)}
                            >
                              Annuler
                            </button>
                          </div>
                        </div>
                      ) : (
                        <div className="actions">
                          <button
                            type="button"
                            className="btn btn--primary"
                            onClick={() => startEdit(review)}
                          >
                            Modifier
                          </button>
                          <button
                            type="button"
                            className="btn btn--outline-danger"
                            onClick={() => {
                              setEditingId(null);
                              setDeletingId(review.id);
                            }}
                          >
                            Supprimer
                          </button>
                        </div>
                      )}
                    </>
                  )}
                </div>
              </li>
            );
          })}
        </ul>
      </main>

      <Shelf />
    </div>
  );
}
