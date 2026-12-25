import { useEffect, useState } from "react";
import { readingStatuses } from "../readingStatus.js";
import "./BookManagementPage.css";

const EMPTY_BOOK = { title: "", author: "", description: "", contentUrl: "" };

function BookForm({ book, onCancel, onSave }) {
  const [draft, setDraft] = useState(book ?? EMPTY_BOOK);
  const [coverFile, setCoverFile] = useState(null);
  const [contentFile, setContentFile] = useState(null);
  const [coverPreview, setCoverPreview] = useState(book?.coverUrl ?? "");
  const [formError, setFormError] = useState("");

  useEffect(() => {
    if (!coverFile) return undefined;
    const url = URL.createObjectURL(coverFile);
    setCoverPreview(url);
    return () => URL.revokeObjectURL(url);
  }, [coverFile]);

  function submit(event) {
    event.preventDefault();
    if (formError) return;
    onSave({
      title: draft.title.trim(),
      author: draft.author.trim(),
      description: draft.description.trim(),
      contentUrl: draft.contentUrl.trim(),
      coverFile,
      contentFile,
    });
  }

  return (
    <div className="bm-modal-backdrop" role="presentation">
      <section className="bm-modal" aria-modal="true" aria-labelledby="book-form-title" role="dialog">
        <button className="bm-close" onClick={onCancel} type="button" aria-label="Fermer">×</button>
        <p className="bm-kicker">PARTAGE DE LECTURE</p>
        <h2 id="book-form-title">{book ? "Modifier votre livre" : "Ajouter un livre"}</h2>
        <p className="bm-modal-intro">
          {book
            ? "Après modification, le livre sera soumis à une nouvelle validation."
            : "Votre livre sera soumis à l’administrateur avant d’apparaître dans le catalogue."}
        </p>
        <form onSubmit={submit}>
          <label>
            Titre <span>(obligatoire)</span>
            <input autoFocus maxLength="200" name="title" onChange={(event) => setDraft({ ...draft, title: event.target.value })} placeholder="Titre du livre" required value={draft.title} />
          </label>
          <label>
            Auteur <span>(obligatoire)</span>
            <input maxLength="150" name="author" onChange={(event) => setDraft({ ...draft, author: event.target.value })} placeholder="Nom de l’auteur" required value={draft.author} />
          </label>
          <label>
            Description <span>(5 caractères minimum)</span>
            <textarea maxLength="2000" minLength="5" name="description" onChange={(event) => setDraft({ ...draft, description: event.target.value })} placeholder="Quelques mots sur ce livre…" required rows="4" value={draft.description} />
          </label>
          <p className="bm-field-help">{draft.description.trim().length}/5 caractères minimum</p>
          <label>
            Lien vers le livre numérique <span>(facultatif, URL http ou https)</span>
            <input type="url" maxLength="2048" name="contentUrl" onChange={(event) => setDraft({ ...draft, contentUrl: event.target.value })} placeholder="https://exemple.com/mon-livre" value={draft.contentUrl ?? ""} />
          </label>
          <label className="bm-upload-label">
            Contenu du livre à lire dans Book Club <span>(PDF · 50 Mo maximum)</span>
            <input
              type="file"
              accept="application/pdf,.pdf"
              onChange={(event) => {
                const selected = event.target.files?.[0] ?? null;
                setFormError("");
                if (selected && (!selected.name.toLowerCase().endsWith(".pdf") || selected.size > 50 * 1024 * 1024)) {
                  setFormError("Sélectionnez un fichier PDF de 50 Mo maximum.");
                  event.target.value = "";
                  setContentFile(null);
                  return;
                }
                setContentFile(selected);
              }}
            />
          </label>
          <p className="bm-rights-note">Partagez uniquement un contenu que vous êtes autorisé à diffuser.</p>
          {book?.pdfUrl && <p className="bm-existing-file">Un PDF est déjà associé. Sélectionnez un autre PDF pour le remplacer.</p>}
          {contentFile && <p className="bm-file-selected">PDF sélectionné : {contentFile.name}</p>}
          <label className="bm-upload-label">
            Image de couverture <span>(JPG, PNG ou WebP · 4 Mo maximum)</span>
            <input
              type="file"
              accept="image/jpeg,image/png,image/webp"
              onChange={(event) => {
                const selected = event.target.files?.[0] ?? null;
                setFormError("");
                if (selected && selected.size > 4 * 1024 * 1024) {
                  setFormError("L’image doit peser 4 Mo maximum.");
                  event.target.value = "";
                  setCoverFile(null);
                  setCoverPreview(book?.coverUrl ?? "");
                  return;
                }
                setCoverFile(selected);
                if (!selected) setCoverPreview(book?.coverUrl ?? "");
              }}
            />
          </label>
          {coverPreview && <img className="bm-cover-preview" src={coverPreview.startsWith("blob:") || coverPreview.startsWith("http") ? coverPreview : `${import.meta.env.VITE_API_URL ?? "http://localhost:8080"}${coverPreview}`} alt="Aperçu de la couverture" />}
          {formError && <p className="bm-form-error" role="alert">{formError}</p>}
          <div className="bm-modal-actions">
            <button className="bm-button bm-button--secondary" onClick={onCancel} type="button">Annuler</button>
            <button className="bm-button bm-button--primary" type="submit">{book ? "Enregistrer" : "Soumettre le livre"}</button>
          </div>
        </form>
      </section>
    </div>
  );
}

function BookCard({ book, onEdit, onDelete, readingStatus, onReadingStatusChange, personalActionsDisabled = false }) {
  const owner = book.isMine ? "vous" : book.submittedBy ?? book.author;
  const status = book.status ?? "VALIDE";

  return (
    <article className="bm-card">
      {book.coverUrl ? <img className="bm-cover bm-cover-image" src={book.coverUrl.startsWith("http") ? book.coverUrl : `${import.meta.env.VITE_API_URL ?? "http://localhost:8080"}${book.coverUrl}`} alt={`Couverture de ${book.title}`} /> : <div className="bm-cover" style={{ backgroundColor: book.color ?? "#3d5878" }}><span>{book.title}</span><small>{book.author}</small></div>}
      <div className="bm-card-content">
        <p className="bm-card-label">{book.isMine ? "VOTRE LIVRE" : `AJOUTÉ PAR ${owner.toUpperCase()}`}</p>
        <h3>{book.title}</h3>
        <p className="bm-author">{book.author}</p>
        {book.contentUrl && <a className="bm-content-link" href={book.contentUrl} target="_blank" rel="noreferrer">Ouvrir le livre numérique ↗</a>}
        {book.pdfUrl && <a className="bm-content-link" href={`${import.meta.env.VITE_API_URL ?? "http://localhost:8080"}${book.pdfUrl}`} target="_blank" rel="noreferrer">Lire le PDF ↗</a>}
        <p className="bm-description">{book.description}</p>
        {status === "VALIDE" && personalActionsDisabled && (
          <p className="bm-event-reserved">Lecture disponible uniquement depuis l’événement.</p>
        )}
        {status === "VALIDE" && !personalActionsDisabled && (
          <label className="bm-reading-status">
            État de lecture
            <select
              aria-label={`État de lecture pour ${book.title}`}
              value={readingStatus ?? "A_LIRE"}
              onChange={(event) => onReadingStatusChange(book.id, event.target.value)}
            >
              {readingStatuses.map(({ value, label }) => <option key={value} value={value}>{label}</option>)}
            </select>
          </label>
        )}
        <div className="bm-card-actions">
          {status === "EN_ATTENTE" ? (
            <span className="bm-pending">En attente de validation</span>
          ) : status === "REFUSE" ? (
            <span className="bm-rejected">Refusé · modifiez pour soumettre à nouveau</span>
          ) : (
            <span className="bm-community">{book.isMine ? "Publié dans le catalogue" : "Livre de la communauté"}</span>
          )}
          {book.isMine && (
            <span className="bm-card-buttons">
              <button className="bm-text-button" onClick={() => onEdit(book)} type="button">Modifier</button>
              <button className="bm-text-button bm-text-button--danger" onClick={() => onDelete(book)} type="button">Supprimer</button>
            </span>
          )}
        </div>
      </div>
    </article>
  );
}

export default function BookManagementPage({ books, readingStatuses, eventBookIds = new Set(), onAdd, onEdit, onDelete, onReadingStatusChange }) {
  const [view, setView] = useState("mine");
  const [bookToEdit, setBookToEdit] = useState(null);
  const [isAdding, setIsAdding] = useState(false);
  const [bookToDelete, setBookToDelete] = useState(null);
  const [notice, setNotice] = useState("");
  const shownBooks = view === "mine" ? books.filter((book) => book.isMine) : books;

  async function saveNewBook(draft) {
    try {
      await onAdd(draft);
      setIsAdding(false);
      setNotice("Livre soumis à la validation de l’administrateur.");
    } catch (error) {
      setNotice(`Échec de l’envoi : ${error.message}`);
    }
  }

  async function saveEditedBook(draft) {
    try {
      await onEdit(bookToEdit.id, draft);
      setBookToEdit(null);
      setNotice("Modifications enregistrées. Le livre sera validé à nouveau.");
    } catch (error) {
      setNotice(`Échec de la modification : ${error.message}`);
    }
  }

  async function removeBook() {
    try {
      await onDelete(bookToDelete.id);
      setBookToDelete(null);
      setNotice("Votre livre a été supprimé.");
    } catch (error) {
      setNotice(`Échec de la suppression : ${error.message}`);
    }
  }

  return (
    <div className="bm-page">
      <main className="bm-main">
        <p className="bm-breadcrumb">Book Club <span>/</span> {view === "all" ? "Tous les livres" : "Mes livres"}</p>
        <section className="bm-hero">
          <div>
            <p className="bm-kicker">VOTRE ESPACE PERSONNEL</p>
            <h1>{view === "all" ? "Tous les livres" : "Mes livres"}<em>.</em></h1>
            <p>Ajoutez des livres et gérez uniquement ceux que vous avez soumis.</p>
          </div>
          <div className="bm-hero-actions">
            <button className="bm-button bm-button--primary" onClick={() => setIsAdding(true)} type="button">＋ Ajouter un livre</button>
            <button className="bm-button bm-button--secondary" onClick={() => setView(view === "all" ? "mine" : "all")} type="button">
              {view === "all" ? "Gérer mes livres →" : "← Tous les livres"}
            </button>
          </div>
        </section>
        <section className="bm-stats" aria-label="Statistiques des livres">
          <div><strong>{shownBooks.length.toString().padStart(2, "0")}</strong><span>{view === "all" ? "livres" : "livres soumis par vous"}</span></div>
          {view === "mine" && <div><strong>{shownBooks.filter((book) => (book.status ?? "VALIDE") === "EN_ATTENTE").length.toString().padStart(2, "0")}</strong><span>en attente de validation</span></div>}
        </section>
        <section className="bm-grid" aria-label="Liste des livres">
          {shownBooks.length
            ? shownBooks.map((book) => (
              <BookCard
                book={book}
                personalActionsDisabled={eventBookIds.has(book.id)}
                key={book.id}
                onDelete={setBookToDelete}
                onEdit={setBookToEdit}
                readingStatus={readingStatuses?.[book.id]}
                onReadingStatusChange={async (id, status) => {
                  try {
                    await onReadingStatusChange(id, status);
                    setNotice("État de lecture enregistré.");
                  } catch (error) {
                    setNotice(`Impossible d’enregistrer l’état : ${error.message}`);
                  }
                }}
              />
            ))
            : <p className="bm-empty">Vous n’avez pas encore partagé de livre.</p>}
        </section>
      </main>
      {notice && <div className="bm-notice" role="status">✓ {notice}<button onClick={() => setNotice("")} type="button" aria-label="Fermer">×</button></div>}
      {isAdding && <BookForm onCancel={() => setIsAdding(false)} onSave={saveNewBook} />}
      {bookToEdit && <BookForm book={bookToEdit} onCancel={() => setBookToEdit(null)} onSave={saveEditedBook} />}
      {bookToDelete && (
        <div className="bm-modal-backdrop">
          <section className="bm-modal bm-confirm" aria-modal="true" aria-labelledby="delete-title" role="alertdialog">
            <p className="bm-delete-icon">!</p>
            <p className="bm-kicker">SUPPRESSION DÉFINITIVE</p>
            <h2 id="delete-title">Supprimer « {bookToDelete.title} » ?</h2>
            <p className="bm-modal-intro">Le livre et ses favoris seront supprimés.</p>
            <div className="bm-modal-actions">
              <button className="bm-button bm-button--secondary" onClick={() => setBookToDelete(null)} type="button">Annuler</button>
              <button className="bm-button bm-button--danger" onClick={removeBook} type="button">Oui, supprimer</button>
            </div>
          </section>
        </div>
      )}
    </div>
  );
}
