import { useState } from "react";
import "./BookManagementPage.css";
import GuestGate from "./auth/GuestGate";

const initialBooks = [
  {
    id: 1,
    title: "Les Misérables",
    author: "Victor Hugo",
    description: "Une grande fresque sociale et humaine dans la France du XIXe siècle.",
    owner: "vous",
    favorite: true,
    color: "#3d5878",
  },
  {
    id: 2,
    title: "Le Petit Prince",
    author: "Antoine de Saint-Exupéry",
    description: "Un conte poétique sur l’amitié, l’enfance et ce qui compte vraiment.",
    owner: "Salma B.",
    favorite: false,
    color: "#bd8752",
  },
  {
    id: 3,
    title: "L’Étranger",
    author: "Albert Camus",
    description: "Un roman sur l’absurde et l’indifférence, devenu un classique.",
    owner: "Karim T.",
    favorite: false,
    color: "#66765e",
  },
];

const emptyBook = { title: "", author: "", description: "" };

function BookForm({ book, onCancel, onSave }) {
  const [draft, setDraft] = useState(book ?? emptyBook);

  function updateDraft(event) {
    setDraft({ ...draft, [event.target.name]: event.target.value });
  }

  function submit(event) {
    event.preventDefault();
    onSave({
      ...draft,
      title: draft.title.trim(),
      author: draft.author.trim(),
      description: draft.description.trim(),
    });
  }

  const isEditing = Boolean(book);

  return (
    <div className="bm-modal-backdrop" role="presentation">
      <section className="bm-modal" aria-modal="true" aria-labelledby="book-form-title" role="dialog">
        <button className="bm-close" onClick={onCancel} type="button" aria-label="Fermer">×</button>
        <p className="bm-kicker">PARTAGE DE LECTURE</p>
        <h2 id="book-form-title">{isEditing ? "Modifier votre livre" : "Ajouter un livre"}</h2>
        <p className="bm-modal-intro">
          {isEditing
            ? "Mettez à jour les informations de votre publication."
            : "Partagez un livre avec la communauté. Il sera automatiquement ajouté à vos favoris."}
        </p>

        <form onSubmit={submit}>
          <label>
            Titre <span>(obligatoire)</span>
            <input autoFocus name="title" onChange={updateDraft} placeholder="Titre du livre" required value={draft.title} />
          </label>
          <label>
            Auteur <span>(facultatif)</span>
            <input name="author" onChange={updateDraft} placeholder="Nom de l’auteur" value={draft.author} />
          </label>
          <label>
            Description <span>(5 caractères minimum)</span>
            <textarea minLength="5" name="description" onChange={updateDraft} placeholder="Quelques mots sur ce livre…" required rows="4" value={draft.description} />
          </label>
          <p className="bm-field-help">{draft.description.trim().length}/5 caractères minimum</p>
          <div className="bm-modal-actions">
            <button className="bm-button bm-button--secondary" onClick={onCancel} type="button">Annuler</button>
            <button className="bm-button bm-button--primary" type="submit">
              {isEditing ? "Enregistrer" : "Ajouter le livre"}
            </button>
          </div>
        </form>
      </section>
    </div>
  );
}

function BookCard({ book, onEdit, onDelete }) {
  return (
    <article className="bm-card">
      <div className="bm-cover" style={{ backgroundColor: book.color }}>
        <span>{book.title}</span>
        <small>{book.author || "Book Club"}</small>
      </div>
      <div className="bm-card-content">
        <p className="bm-card-label">{book.owner === "vous" ? "VOTRE LIVRE" : `AJOUTÉ PAR ${book.owner.toUpperCase()}`}</p>
        <h3>{book.title}</h3>
        {book.author && <p className="bm-author">{book.author}</p>}
        <p className="bm-description">{book.description}</p>
        {book.owner === "vous" ? (
          <div className="bm-card-actions">
            <span className="bm-favorite">♥ Dans vos favoris</span>
            <span className="bm-card-buttons">
              <button className="bm-text-button" onClick={() => onEdit(book)} type="button">Modifier</button>
              <button className="bm-text-button bm-text-button--danger" onClick={() => onDelete(book)} type="button">Supprimer</button>
            </span>
          </div>
        ) : (
          <span className="bm-community">Livre partagé avec la communauté</span>
        )}
      </div>
    </article>
  );
}

export default function BookManagementPage({ user, onSignIn, onSignOut }) {
  const [books, setBooks] = useState(initialBooks);
  const [view, setView] = useState("all");
  const [bookToEdit, setBookToEdit] = useState(null);
  const [isAdding, setIsAdding] = useState(false);
  const [bookToDelete, setBookToDelete] = useState(null);
  const [notice, setNotice] = useState("");
  const [showGuestGate, setShowGuestGate] = useState(false);
  const isAuthenticated = Boolean(user);

  function requireReader(action) {
    if (!isAuthenticated) {
      setShowGuestGate(true);
      return;
    }
    action();
  }

  const shownBooks = view === "mine" ? books.filter((book) => book.owner === "vous") : books;

  function saveNewBook(draft) {
    setBooks([
      { ...draft, id: Date.now(), owner: "vous", favorite: true, color: "#78566d" },
      ...books,
    ]);
    setIsAdding(false);
    setNotice("Livre ajouté à la communauté et à vos favoris.");
  }

  function saveEditedBook(draft) {
    setBooks(books.map((book) => (book.id === bookToEdit.id ? { ...book, ...draft } : book)));
    setBookToEdit(null);
    setNotice("Votre livre a bien été modifié.");
  }

  function removeBook() {
    setBooks(books.filter((book) => book.id !== bookToDelete.id));
    setBookToDelete(null);
    setNotice("Votre livre a été supprimé.");
  }

  return (
    <div className="bm-page">
      <header className="bm-header">
        <a className="bm-brand" href="#/books"><span>▣</span> Book Club</a>
        <nav aria-label="Navigation principale">
          <button className="bm-nav-link bm-nav-link--active" onClick={() => setView("all")} type="button">Livres</button>
          <button className="bm-nav-link" onClick={() => requireReader(() => setNotice("La gestion des favoris sera disponible dans une prochaine étape."))} type="button">Mes favoris</button>
          <button className="bm-nav-link" type="button">Événements</button>
          <button className="bm-nav-link" type="button">Groupes</button>
          <button className="bm-nav-link" type="button">Profil</button>
        </nav>
        <div className="bm-user">
          {isAuthenticated ? <><span>{`${user.prenom?.[0] ?? ""}${user.nom?.[0] ?? ""}`}</span><p>Bienvenue, <strong>{user.prenom}</strong></p><button className="bm-nav-link" onClick={onSignOut} type="button">Se déconnecter</button></> : <button className="bm-button bm-button--secondary" onClick={onSignIn} type="button">Se connecter</button>}
        </div>
      </header>

      <main className="bm-main">
        <p className="bm-breadcrumb">Book Club <span>/</span> {view === "all" ? "Tous les livres" : "Mes livres partagés"}</p>
        <section className="bm-hero">
          <div>
            <p className="bm-kicker">{view === "all" ? "LA BIBLIOTHÈQUE DE LA COMMUNAUTÉ" : "VOTRE ESPACE PERSONNEL"}</p>
            <h1>{view === "all" ? "Tous les livres" : "Mes livres partagés"}<em>.</em></h1>
            <p>{view === "all" ? "Découvrez les livres partagés par la communauté." : "Modifiez ou supprimez uniquement les livres que vous avez ajoutés."}</p>
          </div>
          <div className="bm-hero-actions">
            <button className="bm-button bm-button--primary" onClick={() => requireReader(() => setIsAdding(true))} type="button">＋ Ajouter un livre</button>
            <button className="bm-button bm-button--secondary" onClick={() => requireReader(() => setView(view === "all" ? "mine" : "all"))} type="button">
              {view === "all" ? "Gérer mes livres →" : "← Tous les livres"}
            </button>
          </div>
        </section>

        <section className="bm-stats" aria-label="Statistiques des livres">
          <div><strong>{shownBooks.length.toString().padStart(2, "0")}</strong><span>{view === "all" ? "livres partagés" : "livres publiés par vous"}</span></div>
          {view === "all" && <div><strong>{books.filter((book) => book.favorite).length.toString().padStart(2, "0")}</strong><span>dans vos favoris</span></div>}
        </section>

        <section className="bm-grid" aria-label="Liste des livres">
          {shownBooks.length ? shownBooks.map((book) => <BookCard book={book} key={book.id} onDelete={(item) => requireReader(() => setBookToDelete(item))} onEdit={(item) => requireReader(() => setBookToEdit(item))} />) : <p className="bm-empty">Vous n’avez pas encore partagé de livre.</p>}
        </section>
      </main>

      <footer className="bm-footer"><strong>Book Club</strong><span>Share. Discuss. Discover.</span></footer>

      {notice && <div className="bm-notice" role="status">✓ {notice}<button onClick={() => setNotice("")} type="button">×</button></div>}
      <GuestGate open={showGuestGate} onClose={() => setShowGuestGate(false)} onRegister={onSignIn} />
      {isAdding && <BookForm onCancel={() => setIsAdding(false)} onSave={saveNewBook} />}
      {bookToEdit && <BookForm book={bookToEdit} onCancel={() => setBookToEdit(null)} onSave={saveEditedBook} />}
      {bookToDelete && (
        <div className="bm-modal-backdrop">
          <section className="bm-modal bm-confirm" aria-modal="true" aria-labelledby="delete-title" role="alertdialog">
            <p className="bm-delete-icon">!</p>
            <p className="bm-kicker">SUPPRESSION DÉFINITIVE</p>
            <h2 id="delete-title">Supprimer « {bookToDelete.title} » ?</h2>
            <p className="bm-modal-intro">Cette action retirera le livre de la liste et des favoris des lecteurs.</p>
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
