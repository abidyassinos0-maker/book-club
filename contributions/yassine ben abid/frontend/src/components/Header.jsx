import styles from "./Header.module.css";

const navItems = [
  { id: "books", label: "Livres", icon: "▣" },
  { id: "manage-books", label: "Mes livres", icon: "▤" },
  { id: "favorites", label: "Mes favoris", icon: "♡" },
  { id: "my-reviews", label: "Mes avis", icon: "★" },
  { id: "events", label: "Événements", icon: "▦" },
  { id: "groups", label: "Groupes", icon: "♧" },
  { id: "profile", label: "Profil", icon: "♙" },
];

export default function Header({ page, onNavigate, user, isAdmin = false, onLogout, theme = "light", onToggleTheme }) {
  const visibleNavItems = isAdmin
    ? [...navItems.filter((item) => !["manage-books", "favorites", "my-reviews", "groups"].includes(item.id)), { id: "manage-events", label: "Gérer les événements", icon: "✎" }, { id: "validate-books", label: "Livres à valider", icon: "✓" }, { id: "admin-books", label: "Gérer les livres", icon: "▤" }, { id: "accounts", label: "Comptes", icon: "♙" }]
    : navItems;

  return (
    <header className={styles.header}>
      <a
        className={styles.brand}
        href="#livres"
        onClick={(event) => {
          event.preventDefault();
          onNavigate("books");
        }}
        aria-label="Book Club, accueil"
      >
        <span className={styles.brandIcon}>▣</span>
        <span>
          Book <b>Club</b>
        </span>
      </a>
      <nav className={styles.nav} aria-label="Navigation principale">
        {visibleNavItems.map((item) => (
          <button
            key={item.id}
            className={`${styles.navItem} ${page === item.id ? styles.active : ""}`}
            onClick={() => onNavigate(item.id)}
          >
            <span aria-hidden="true">{item.icon}</span>
            {item.label}
          </button>
        ))}
      </nav>
      <div className={styles.account}>
        <button className={styles.themeToggle} type="button" onClick={onToggleTheme} aria-label={theme === "dark" ? "Activer le thème clair" : "Activer le thème sombre"} title={theme === "dark" ? "Thème clair" : "Thème sombre"}>
          <span aria-hidden="true">{theme === "dark" ? "☼" : "☾"}</span>
          <span className={styles.themeLabel}>{theme === "dark" ? "Clair" : "Sombre"}</span>
        </button>
        {user ? (
          <>
            <span>Bienvenue, {user.firstName}</span>
            <button className={styles.logout} onClick={onLogout}>Se déconnecter</button>
          </>
        ) : (
          <>
            <span>Mode visiteur</span>
            <button className={styles.logout} onClick={() => onNavigate("auth")}>S’inscrire / Se connecter</button>
          </>
        )}
      </div>
    </header>
  );
}
