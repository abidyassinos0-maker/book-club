import { useEffect, useMemo, useState } from "react";
import Header from "./components/Header.jsx";
import BookCard from "./components/BookCard.jsx";
import BookCover from "./components/BookCover.jsx";
import EventsPages from "./pages/EventsPages.jsx";
import ProfilePage from "./pages/ProfilePage.jsx";
import AccountsPage from "./pages/AccountsPage.jsx";
import BookManagementPage from "./pages/BookManagementPage.jsx";
import BookValidationPage from "./pages/BookValidationPage.jsx";
import AuthPage from "./auth/AuthPage.jsx";
import MyReviews from "./MyReviews.jsx";
import GroupsPage from "./pages/GroupsPage.jsx";
import AdminBooksPage from "./pages/AdminBooksPage.jsx";
import GuestGate from "./auth/GuestGate.jsx";
import styles from "./App.module.css";
import ChristmasTheme from "./christmas-theme/ChristmasTheme.jsx";
import { API_URL, apiRequest } from "./data/api.js";
import { convertirLivre, utilisateurVersProfil } from "./data/mappers.js";
import BookDetailPage from "./pages/BookDetailPage.jsx";

const pageCopy = {
  books: {
    title: "Tous les livres",
    subtitle:
      "Découvrez les livres partagés par la communauté et ajoutez vos favoris.",
  },
  favorites: {
    title: "Mes favoris",
    subtitle: "Retrouvez tous les livres que vous avez mis de côté.",
  },
};

function App() {
  const [books, setBooks] = useState([]);
  const [pendingBooks, setPendingBooks] = useState([]);
  const [adminAccounts, setAdminAccounts] = useState([]);
  const [favoriteIds, setFavoriteIds] = useState(() => new Set());
  const [readingStatuses, setReadingStatuses] = useState({});
  const [eventBookIds, setEventBookIds] = useState(() => new Set());
  const [page, setPage] = useState("books");
  const [selectedBook, setSelectedBook] = useState(null);
  const [toast, setToast] = useState("");
  const [currentUser, setCurrentUser] = useState(null);
  const [guestPromptOpen, setGuestPromptOpen] = useState(false);
  const [bookQuery, setBookQuery] = useState("");
  const [theme, setTheme] = useState(() => {
    try { return localStorage.getItem("bookclub.theme") === "dark" ? "dark" : "light"; }
    catch { return "light"; }
  });

  function toggleTheme() {
    setTheme((current) => {
      const next = current === "dark" ? "light" : "dark";
      try { localStorage.setItem("bookclub.theme", next); } catch { /* Storage may be unavailable in private browsing. */ }
      return next;
    });
  }

  useEffect(() => {
    if (page !== "accounts" || currentUser?.role !== "ADMIN") return;
    apiRequest("/api/users").then((accounts) => setAdminAccounts(accounts.map((account) => ({
      id: account.id,
      firstName: account.prenom,
      lastName: account.nom,
      email: account.email,
      role: account.role === "Administrateur" ? "Administrateur" : "Lecteur",
      status: account.statut.toLocaleLowerCase("fr"),
    })))).catch((error) => setToast(`Impossible de charger les comptes : ${error.message}`));
  }, [page, currentUser]);

  useEffect(() => {
    const token = sessionStorage.getItem("bookclub.accessToken");
    if (!token) {
      chargerCatalogue();
      return;
    }
    fetch(`${API_URL}/api/users/me`, { headers: { Authorization: `Bearer ${token}` } })
      .then(async (response) => {
        if (!response.ok) throw new Error("Session expirée");
        return response.json();
      })
      .then(async (account) => {
        const user = utilisateurVersProfil(account);
        setCurrentUser(user);
        await chargerLivresConnectes(user, token);
      })
      .catch(() => {
        sessionStorage.removeItem("bookclub.accessToken");
        chargerCatalogue();
      });
  }, []);
  const publicBooks = books.filter((book) => (book.status ?? "VALIDE") === "VALIDE");
  const favorites = useMemo(
    () => books.filter((book) => (book.status ?? "VALIDE") === "VALIDE" && favoriteIds.has(book.id)),
    [books, favoriteIds],
  );

  function navigate(destination) {
    setSelectedBook(null);
    if (!currentUser && destination !== "books" && destination !== "auth") {
      setGuestPromptOpen(true);
      return;
    }
    if (["accounts", "validate-books", "manage-events", "admin-books"].includes(destination) && currentUser?.role !== "ADMIN") {
      setToast("Cette page est réservée à l’administrateur.");
      return;
    }
    if (["manage-books", "favorites"].includes(destination) && currentUser?.role === "ADMIN") {
      setToast("Cette fonctionnalité est réservée aux lecteurs.");
      return;
    }
    if (["books", "manage-books", "favorites", "my-reviews", "groups", "events", "manage-events", "profile", "accounts", "validate-books", "admin-books", "auth"].includes(destination))
      setPage(destination);
    else setToast("Cette page sera ajoutée dans une prochaine étape.");
  }

  async function toggleFavorite(id) {
    if (!currentUser) {
      setGuestPromptOpen(true);
      return;
    }
    if (currentUser.role !== "LECTEUR") {
      setToast("Les favoris sont réservés aux lecteurs.");
      return;
    }
    const current = books.find((book) => book.id === id);
    if (!current) return;
    const nextFavoriteState = !favoriteIds.has(id);
    try {
      await apiRequest(`/api/lecteurs/me/favoris/${id}`, {
        method: nextFavoriteState ? "POST" : "DELETE",
      });
      setFavoriteIds((ids) => {
        const next = new Set(ids);
        if (nextFavoriteState) next.add(id);
        else next.delete(id);
        return next;
      });
      setBooks((allBooks) => allBooks.map((book) => book.id === id
        ? { ...book, isFavorite: nextFavoriteState }
        : book));
      setToast(nextFavoriteState
        ? `« ${current.title} » a été ajouté à vos favoris.`
        : `« ${current.title} » a été retiré de vos favoris.`);
    } catch (error) {
      setToast(`Impossible de modifier ce favori : ${error.message}`);
    }
    window.setTimeout(() => setToast(""), 2800);
  }

  async function viewReaders(book) {
    if (!currentUser) {
      setGuestPromptOpen(true);
      return;
    }
    if (currentUser.role !== "LECTEUR") {
      setToast("Cette fonctionnalité est réservée aux lecteurs.");
      return;
    }
    try {
      const readers = book.isMine
        ? await apiRequest(`/api/lecteurs/me/livres/${book.id}/favoris/lecteurs`)
        : [];
      setSelectedBook({
        ...book,
        isEventRestricted: eventBookIds.has(book.id),
        readers: readers.map((reader) => ({
          name: `${reader.prenom} ${reader.nom}`.trim(),
          initials: `${reader.prenom?.[0] ?? ""}${reader.nom?.[0] ?? ""}`.toUpperCase(),
          date: reader.dateAjout ? new Date(reader.dateAjout).toLocaleDateString("fr-FR") : "Date inconnue",
          tone: "blue",
        })),
      });
      setPage("readers");
    } catch (error) {
      setToast(`Impossible de charger les lecteurs : ${error.message}`);
    }
  }

  async function ajouterLivre(draft) {
    await sauvegarderLivre("/api/lecteurs/me/livres", "POST", draft);
    await chargerLivresConnectes(currentUser);
  }

  async function modifierLivre(id, draft) {
    await sauvegarderLivre(`/api/lecteurs/me/livres/${id}`, "PUT", draft);
    await chargerLivresConnectes(currentUser);
  }

  async function sauvegarderLivre(path, method, draft) {
    const livre = {
      titre: draft.title,
      auteur: draft.author,
      description: draft.description,
      lienContenu: draft.contentUrl?.trim() || null,
    };
      if (!draft.coverFile && !draft.contentFile) return apiRequest(path, { method, body: JSON.stringify(livre) });
    const formData = new FormData();
    formData.append("livre", new Blob([JSON.stringify(livre)], { type: "application/json" }));
      if (draft.coverFile) formData.append("couverture", draft.coverFile);
      if (draft.contentFile) formData.append("contenuPdf", draft.contentFile);
    return apiRequest(path, { method, body: formData });
  }

  async function supprimerLivre(id) {
    await apiRequest(`/api/lecteurs/me/livres/${id}`, { method: "DELETE" });
    await chargerLivresConnectes(currentUser);
  }

  async function modifierStatutLecture(livreId, statut) {
    try {
      const resultat = await apiRequest(`/api/lecteurs/me/livres/${livreId}/statut-lecture`, {
        method: "PUT",
        body: JSON.stringify({ statut }),
      });
      setReadingStatuses((statuts) => ({ ...statuts, [resultat.livreId]: resultat.statut }));
      setToast("État de lecture enregistré.");
    } catch (error) {
      setToast(`Impossible d’enregistrer l’état de lecture : ${error.message}`);
      throw error;
    }
    window.setTimeout(() => setToast(""), 2800);
  }

  async function deciderLivre(id, status) {
    try {
      await apiRequest(`/api/admin/livres/${id}/${status === "VALIDE" ? "valider" : "refuser"}`, { method: "PATCH" });
      await chargerLivresConnectes(currentUser);
      setToast(status === "VALIDE" ? "Livre validé et publié au catalogue." : "Livre refusé.");
    } catch (error) {
      setToast(`La décision n’a pas pu être enregistrée : ${error.message}`);
    }
  }

  async function supprimerLivreAdmin(id) {
    try {
      await apiRequest(`/api/admin/livres/${id}`, { method: "DELETE" });
      setBooks((current) => current.filter((book) => book.id !== id));
      setPendingBooks((current) => current.filter((book) => book.id !== id));
      setToast("Livre supprimé du catalogue.");
    } catch (error) {
      setToast(`Impossible de supprimer le livre : ${error.message}`);
    }
    window.setTimeout(() => setToast(""), 3000);
  }

  async function basculerStatutCompte(id) {
    try {
      const account = await apiRequest(`/api/users/${id}/statut`, { method: "PATCH" });
      setAdminAccounts((all) => all.map((item) => item.id === id ? { ...item, status: account.statut.toLocaleLowerCase("fr") } : item));
    } catch (error) {
      setToast(`Impossible de modifier le compte : ${error.message}`);
      throw error;
    }
  }

  async function supprimerCompte(id) {
    try {
      await apiRequest(`/api/users/${id}`, { method: "DELETE" });
      setAdminAccounts((all) => all.filter((item) => item.id !== id));
    } catch (error) {
      setToast(`Impossible de supprimer le compte : ${error.message}`);
      throw error;
    }
  }

  async function chargerCatalogue() {
    try {
      const [data, events] = await Promise.all([
        apiRequest("/api/livres", {}, null),
        apiRequest("/api/evenements", {}, null).catch(() => []),
      ]);
      setBooks(data.map((book) => convertirLivre(book, false)));
      setEventBookIds(new Set(events.flatMap((event) => event.livreIds ?? [])));
    } catch (error) {
      setToast(`Impossible de charger le catalogue : ${error.message}`);
    }
  }

  async function chargerLivresConnectes(user, token) {
    if (!user) return chargerCatalogue();
    try {
      const [catalogue, events] = await Promise.all([
        apiRequest("/api/livres", {}, token),
        apiRequest("/api/evenements", {}, token).catch(() => []),
      ]);
      setEventBookIds(new Set(events.flatMap((event) => event.livreIds ?? [])));
      const catalogueMap = new Map(catalogue.map((book) => [book.livreId, convertirLivre(book, false)]));
      if (user.role === "LECTEUR") {
        const [mesLivres, favoris, statutsLecture] = await Promise.all([
          apiRequest("/api/lecteurs/me/livres", {}, token),
          apiRequest("/api/lecteurs/me/favoris", {}, token),
          apiRequest("/api/lecteurs/me/statuts-lecture", {}, token),
        ]);
        setReadingStatuses(Object.fromEntries(statutsLecture.map(({ livreId, statut }) => [livreId, statut])));
        const idsFavoris = new Set(favoris.map((favori) => favori.livreId));
        setFavoriteIds(idsFavoris);
        for (const [id, book] of catalogueMap) {
          catalogueMap.set(id, { ...book, isFavorite: idsFavoris.has(id) });
        }
        for (const favori of favoris) {
          if (!catalogueMap.has(favori.livreId)) {
            catalogueMap.set(favori.livreId, convertirLivre(favori, false));
          }
        }
        for (const book of mesLivres) {
          const existing = catalogueMap.get(book.id);
          catalogueMap.set(book.id, { ...convertirLivre(book, true, user), rating: existing?.rating ?? "—", reviewCount: existing?.reviewCount ?? 0, isFavorite: idsFavoris.has(book.id) });
        }
        setPendingBooks([]);
      } else if (user.role === "ADMIN") {
        setFavoriteIds(new Set());
        setReadingStatuses({});
        const enAttente = await apiRequest("/api/admin/livres/en-attente", {}, token);
        setPendingBooks(enAttente.map((book) => convertirLivre(book, false, null, "EN_ATTENTE")));
      }
      setBooks([...catalogueMap.values()]);
    } catch (error) {
      setToast(`Impossible de charger les livres : ${error.message}`);
    }
  }

  const isFavoritePage = page === "favorites";
  const isEventsPage = page === "events" || page === "manage-events";
  const isAccountPage = page === "accounts";
  const isBookManagementPage = page === "manage-books";
  const isValidationPage = page === "validate-books";
  const shownBooks = isFavoritePage ? favorites : publicBooks;
  const filteredBooks = shownBooks.filter((book) =>
    `${book.title} ${book.author} ${book.submittedBy ?? ""} ${book.description ?? ""}`
      .toLocaleLowerCase("fr")
      .includes(bookQuery.trim().toLocaleLowerCase("fr")),
  );
  const inProgressBooks = publicBooks.filter((book) => readingStatuses[book.id] === "EN_COURS");
  const dashboardBooks = (inProgressBooks.length ? inProgressBooks : publicBooks).slice(0, 4);
  const authorCount = new Set(publicBooks.map((book) => book.author?.trim()).filter(Boolean)).size;
  const featuredBook = publicBooks.find((book) => favoriteIds.has(book.id)) ?? publicBooks[0];
  const copy = pageCopy[page] || pageCopy.books;

  function authentifier(reponse) {
    sessionStorage.setItem("bookclub.accessToken", reponse.accessToken);
    setCurrentUser(utilisateurVersProfil(reponse.utilisateur));
    chargerLivresConnectes(utilisateurVersProfil(reponse.utilisateur), reponse.accessToken);
    setGuestPromptOpen(false);
    setPage("books");
    setToast(`Bienvenue, ${reponse.utilisateur.prenom} !`);
    window.setTimeout(() => setToast(""), 2800);
  }

  function deconnecter() {
    sessionStorage.removeItem("bookclub.accessToken");
    setCurrentUser(null);
    setPendingBooks([]);
    setFavoriteIds(new Set());
    setReadingStatuses({});
    chargerCatalogue();
    setPage("books");
    setToast("Vous êtes maintenant en mode visiteur.");
  }

  async function enregistrerProfil(form) {
    const profil = await apiRequest("/api/users/me", {
      method: "PUT",
      body: JSON.stringify({
        prenom: form.firstName,
        nom: form.lastName,
        email: form.email,
        adresse: form.address,
        ville: form.city,
        etat: form.state,
      }),
    });
    const user = utilisateurVersProfil(profil);
    setCurrentUser(user);
    return user;
  }

  if (page === "auth") {
    return (
      <div data-theme={theme} className={styles.themeRoot}>
        <ChristmasTheme>
          <AuthPage onAuthenticated={authentifier} onBackToCatalog={() => setPage("books")} theme={theme} onToggleTheme={toggleTheme} />
        </ChristmasTheme>
      </div>
    );
  }

  return (
    <div data-theme={theme} className={styles.themeRoot}>
      <ChristmasTheme>
      <div className={styles.appShell} data-holiday-root="app">
        <Header
          page={page}
          onNavigate={navigate}
          user={currentUser}
          isAdmin={currentUser?.role === "ADMIN"}
          onLogout={deconnecter}
          theme={theme}
          onToggleTheme={toggleTheme}
        />
      <main>
        {isBookManagementPage ? (
          <BookManagementPage
            books={books}
            eventBookIds={eventBookIds}
            readingStatuses={readingStatuses}
            onAdd={ajouterLivre}
            onEdit={modifierLivre}
            onDelete={supprimerLivre}
            onReadingStatusChange={modifierStatutLecture}
          />
        ) : isValidationPage ? (
          <BookValidationPage
            books={pendingBooks}
            onApprove={(id) => deciderLivre(id, "VALIDE")}
            onReject={(id) => deciderLivre(id, "REFUSE")}
          />
        ) : isEventsPage ? (
          <EventsPages
            mode={page === "manage-events" ? "admin" : "public"}
            onNavigate={navigate}
            books={publicBooks}
            onOpenBook={viewReaders}
          />
        ) : page === "profile" ? (
          <ProfilePage
            user={currentUser}
            onSave={enregistrerProfil}
            onCancel={() => setToast("")}
          />
        ) : page === "admin-books" ? (
          <AdminBooksPage books={[...books, ...pendingBooks]} onDelete={supprimerLivreAdmin} />
        ) : isAccountPage ? (
          <AccountsPage admin={currentUser} users={adminAccounts} onToggleStatus={basculerStatutCompte} onDelete={supprimerCompte} />
        ) : page === "groups" ? (
          <GroupsPage />
        ) : page === "my-reviews" ? (
          <MyReviews />
        ) : page === "readers" && selectedBook ? (
          <BookDetailPage book={selectedBook} currentUser={currentUser} onReviewChange={() => chargerLivresConnectes(currentUser)} onBack={() => navigate("books")} />
        ) : (
          <>
            <section className={styles.hero} data-holiday-hero="true">
              <div>
                <p className={styles.eyebrow}>
                  LA BIBLIOTHÈQUE DE LA COMMUNAUTÉ
                </p>
                <h1>{copy.title}</h1>
                <p>{currentUser ? copy.subtitle : "Parcourez le catalogue librement. Inscrivez-vous pour utiliser les autres fonctionnalités."}</p>
              </div>
              <span className={styles.heroCount}>
                {isFavoritePage
                  ? `${favorites.length} favoris`
                  : `${publicBooks.length} livres partagés`}
              </span>
              <div className={styles.heroMark} aria-hidden="true">
                ♧
              </div>
            </section>
            {isFavoritePage ? (
              <section className={styles.content}>
                {shownBooks.length ? (
                  <>
                  <label className={styles.searchBox}>
                    <span aria-hidden="true">⌕</span>
                    <input
                      type="search"
                      value={bookQuery}
                      onChange={(event) => setBookQuery(event.target.value)}
                      placeholder="Rechercher un titre, un auteur…"
                      aria-label="Rechercher dans les livres"
                    />
                    {bookQuery && <button type="button" onClick={() => setBookQuery("")} aria-label="Effacer la recherche">×</button>}
                  </label>
                  <div className={styles.bookList}>
                    {filteredBooks.map((book) => (
                      <BookCard
                        key={book.id}
                        book={book}
                        personalActionsDisabled={eventBookIds.has(book.id)}
                        favoriteView
                        onToggleFavorite={toggleFavorite}
                        onViewReaders={viewReaders}
                        readingStatus={readingStatuses[book.id]}
                        onReadingStatusChange={currentUser?.role === "LECTEUR" ? modifierStatutLecture : undefined}
                      />
                    ))}
                    {!filteredBooks.length && <div className={styles.searchEmpty}><span aria-hidden="true">⌕</span><strong>Aucun livre trouvé</strong><p>Essayez un autre titre ou nom d’auteur.</p></div>}
                  </div>
                  </>
                ) : (
                  <EmptyState onBrowse={() => navigate("books")} />
                )}
              </section>
            ) : (
              <section className={`${styles.content} ${styles.catalogLayout}`}>
                <div className={styles.catalog}>
                  <label className={`${styles.searchBox} ${styles.dashboardSearch}`}>
                    <span aria-hidden="true">⌕</span>
                    <input
                      type="search"
                      value={bookQuery}
                      onChange={(event) => setBookQuery(event.target.value)}
                      placeholder="Rechercher un titre, un auteur…"
                      aria-label="Rechercher dans les livres"
                    />
                    {bookQuery && <button type="button" onClick={() => setBookQuery("")} aria-label="Effacer la recherche">×</button>}
                  </label>
                  <div className={styles.quotePanel} data-holiday-panel="true">
                    <span className={styles.quoteLabel}>UNE PENSÉE DE LECTEUR</span>
                    <blockquote>« J’ai toujours imaginé que le Paradis serait une sorte de bibliothèque. »</blockquote>
                    <cite>— Jorge Luis Borges</cite>
                  </div>
                  {featuredBook && <article className={styles.featuredBook} data-holiday-panel="true">
                    <div className={styles.featuredCover}><BookCover book={featuredBook} large /></div>
                    <div className={styles.featuredInfo}>
                      <p className={styles.welcomeEyebrow}>LIVRE DE LA SEMAINE · BOOK CLUB</p>
                      <h2>{featuredBook.title}</h2>
                      <p className={styles.featuredAuthor}>Par {featuredBook.author}</p>
                      <p className={styles.featuredDescription}>{featuredBook.description || "Un livre partagé par la communauté Book Club. Ouvrez sa fiche pour découvrir les avis des lecteurs."}</p>
                      <div className={styles.featuredBottom}>
                        {!eventBookIds.has(featuredBook.id) && <span className={styles.featuredRating}>★ {featuredBook.rating} <small>· {featuredBook.reviewCount} avis</small></span>}
                        <button type="button" onClick={() => viewReaders(featuredBook)}>Découvrir le livre <span>→</span></button>
                      </div>
                    </div>
                  </article>}
                  <section className={styles.continueSection} aria-labelledby="continue-heading">
                    <div className={styles.sectionHeading}>
                      <div>
                        <h2 id="continue-heading">{inProgressBooks.length ? "Continuer la lecture" : "À découvrir"}</h2>
                        <p>{inProgressBooks.length ? "Reprenez les livres que vous lisez en ce moment" : "Quelques livres partagés par la communauté"}</p>
                      </div>
                      <span>{dashboardBooks.length} livres</span>
                    </div>
                    <div className={styles.dashboardBookGrid}>
                      {dashboardBooks.map((book) => (
                        <button className={styles.dashboardBook} type="button" key={book.id} onClick={() => viewReaders(book)}>
                          <BookCover book={book} />
                          <strong>{book.title}</strong>
                          <small>{book.author}</small>
                          {readingStatuses[book.id] === "EN_COURS" && <span className={styles.readingProgress}>En cours</span>}
                        </button>
                      ))}
                      {!dashboardBooks.length && <p className={styles.recentEmpty}>Les livres de la communauté apparaîtront ici.</p>}
                    </div>
                  </section>
                  <div className={styles.sectionHeading}>
                    <div>
                      <h2>La sélection de la communauté</h2>
                      <p>Des livres partagés par nos lecteurs</p>
                    </div>
                    <span>{publicBooks.length} livres</span>
                  </div>
                  <div className={styles.bookList}>
                    {filteredBooks.map((book) => (
                      <BookCard
                        key={book.id}
                        book={book}
                        personalActionsDisabled={eventBookIds.has(book.id)}
                        compact
                        onToggleFavorite={toggleFavorite}
                        onViewReaders={viewReaders}
                        readingStatus={readingStatuses[book.id]}
                        onReadingStatusChange={currentUser?.role === "LECTEUR" ? modifierStatutLecture : undefined}
                      />
                    ))}
                    {!filteredBooks.length && <div className={styles.searchEmpty}><span aria-hidden="true">⌕</span><strong>Aucun livre trouvé</strong><p>Essayez un autre titre ou nom d’auteur.</p></div>}
                  </div>
                  <div className={styles.libraryStats} aria-label="Statistiques de la bibliothèque">
                    <div><span className={styles.statIcon}>▤</span><strong>{publicBooks.length}</strong><small>Livres partagés</small></div>
                    <div><span className={styles.statIcon}>✎</span><strong>{authorCount}</strong><small>Auteurs</small></div>
                    <div><span className={styles.statIcon}>◷</span><strong>{inProgressBooks.length}</strong><small>En cours</small></div>
                  </div>
                </div>
                <aside className={styles.catalogAside}>
                  <div className={styles.asideFavorites} data-holiday-panel="true">
                    <span className={styles.asideIcon}>♡</span>
                    <p className={styles.welcomeEyebrow}>VOTRE COLLECTION</p>
                    <h2>Mes favoris</h2>
                    <p>Retrouvez ici les livres que vous souhaitez lire ou relire.</p>
                    <button onClick={() => navigate("favorites")}>Ouvrir mes favoris <span>→</span></button>
                    <span className={styles.favoriteCount}>{favorites.length} livre{favorites.length === 1 ? "" : "s"}</span>
                  </div>
                  <div className={styles.recentPanel} data-holiday-panel="true">
                    <div className={styles.recentHeading}><h3>Ajouts récents</h3><span>✦</span></div>
                    {publicBooks.slice(-3).reverse().map((book) => (
                      <button className={styles.recentBook} type="button" key={book.id} onClick={() => viewReaders(book)}>
                        <span className={`${styles.recentCover} ${styles[book.coverTone]}`}>{book.cover}</span>
                        <span><strong>{book.title}</strong><small>{book.author}</small></span>
                        <span className={styles.recentArrow}>↗</span>
                      </button>
                    ))}
                    {!publicBooks.length && <p className={styles.recentEmpty}>Les nouveaux livres apparaîtront ici.</p>}
                  </div>
                </aside>
              </section>
            )}
          </>
        )}
      </main>
      <Footer />
      {toast && (
        <div role="status" className={styles.toast}>
          <span>✓</span>
          {toast}
          <button aria-label="Fermer" onClick={() => setToast("")}>
            ×
          </button>
        </div>
      )}
      <GuestGate
        open={guestPromptOpen}
        onClose={() => setGuestPromptOpen(false)}
        onRegister={() => {
          setGuestPromptOpen(false);
          setPage("auth");
        }}
      />
      </div>
      </ChristmasTheme>
    </div>
  );
}

function EmptyState({ onBrowse }) {
  return (
    <div className={styles.emptyState}>
      <span>♡</span>
      <h2>Votre liste est encore vide</h2>
      <p>
        Parcourez les livres et ajoutez ceux que vous souhaitez retrouver ici.
      </p>
      <button onClick={onBrowse}>Découvrir les livres</button>
    </div>
  );
}

function Footer() {
  return (
    <footer className={styles.footer}>
      <div className={styles.bookshelf} aria-hidden="true">
        {Array.from({ length: 24 }, (_, i) => (
          <i
            key={i}
            style={{
              height: `${26 + ((i * 17) % 39)}px`,
              background: [
                "#153e78",
                "#d27d37",
                "#387467",
                "#812e52",
                "#4e70c0",
                "#dda34c",
              ][i % 6],
            }}
          />
        ))}
      </div>
      <span>Book Club · Share. Discuss. Discover.</span>
    </footer>
  );
}

export default App;
