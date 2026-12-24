import { useState } from "react";
import styles from "./AuthPage.module.css";

const API_URL = import.meta.env.VITE_API_URL ?? "http://localhost:8080";
const EMPTY_READER = { prenom: "", nom: "", email: "", adresse: "", ville: "", etat: "", motDePasse: "", confirmation: "" };

async function submitAuth(path, body) {
  const response = await fetch(`${API_URL}/api/auth/${path}`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  const payload = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(payload.message ?? "La demande n’a pas pu aboutir.");
  return payload;
}

export default function AuthPage({ onAuthenticated, onBackToCatalog, theme = "light", onToggleTheme }) {
  const [reader, setReader] = useState(EMPTY_READER);
  const [credentials, setCredentials] = useState({ email: "", motDePasse: "" });
  const [registerError, setRegisterError] = useState("");
  const [loginError, setLoginError] = useState("");
  const [busy, setBusy] = useState("");
  const [notice, setNotice] = useState("");

  async function register(event) {
    event.preventDefault();
    setRegisterError("");
    setNotice("");
    if (reader.motDePasse !== reader.confirmation) {
      setRegisterError("Les mots de passe ne correspondent pas.");
      return;
    }
    setBusy("register");
    try {
      const { confirmation: _confirmation, ...request } = reader;
      const result = await submitAuth("register", request);
      onAuthenticated(result);
    } catch (error) {
      setRegisterError(error.message);
    } finally {
      setBusy("");
    }
  }

  async function login(event) {
    event.preventDefault();
    setLoginError("");
    setNotice("");
    setBusy("login");
    try {
      const result = await submitAuth("login", credentials);
      onAuthenticated(result);
    } catch (error) {
      setLoginError(error.message);
    } finally {
      setBusy("");
    }
  }

  function updateReader(event) {
    setReader((current) => ({ ...current, [event.target.name]: event.target.value }));
  }

  function updateCredentials(event) {
    setCredentials((current) => ({ ...current, [event.target.name]: event.target.value }));
  }

  return (
    <main className={styles.page} data-holiday-root="auth">
      <header className={styles.brandBar}>
        <a className={styles.brand} href="#catalogue" onClick={(event) => { event.preventDefault(); onBackToCatalog(); }}>
          <span>▣</span><b>Book Club</b><small>Share. Discuss. Discover.</small>
        </a>
        <div className={styles.brandActions}>
          <button className={styles.themeControl} type="button" onClick={onToggleTheme} aria-label={theme === "dark" ? "Activer le thème clair" : "Activer le thème sombre"}>
            {theme === "dark" ? "☼ Thème clair" : "☾ Thème sombre"}
          </button>
          <button className={styles.backLink} type="button" onClick={onBackToCatalog}>Voir le catalogue</button>
        </div>
      </header>

      <section className={styles.authWrap}>
        <div className={styles.intro}>
          <div className={styles.introCopy}>
            <p className={styles.eyebrow}>LA BIBLIOTHÈQUE DE LA COMMUNAUTÉ</p>
            <h1>Bienvenue sur Book Club</h1>
            <p>Créez votre compte ou connectez-vous pour partager vos livres avec la communauté.</p>
          </div>
          <aside className={styles.welcomeArt} aria-label="Illustration d’un livre ouvert">
            <span className={styles.artSparkle} aria-hidden="true">✦</span>
            <svg viewBox="0 0 220 150" role="img" aria-hidden="true">
              <ellipse cx="111" cy="129" rx="82" ry="10" fill="#dce7e5" />
              <path d="M32 42c24-8 48-4 74 10v62c-25-14-50-18-74-10z" fill="#fffdf7" stroke="#1d5d92" strokeWidth="4" strokeLinejoin="round" />
              <g className={styles.turningPage}>
                <path d="M106 52c28-14 52-18 82-10v62c-28-8-53-4-82 10z" fill="#f4efe2" stroke="#1d5d92" strokeWidth="4" strokeLinejoin="round" />
                <path d="M122 65c17-7 34-9 51-8M122 79c17-7 34-9 51-8M122 93c17-7 34-9 51-8" fill="none" stroke="#7cb5b5" strokeWidth="3" strokeLinecap="round" />
              </g>
              <path d="M106 52v62" stroke="#1d5d92" strokeWidth="4" />
              <path d="M48 59c16-3 31-1 46 6M48 73c16-3 31-1 46 6M48 87c16-3 31-1 46 6" fill="none" stroke="#7cb5b5" strokeWidth="3" strokeLinecap="round" />
              <path d="M101 111l5 12 5-12" fill="#d7994d" />
            </svg>
            <p>Ouvrez un nouveau chapitre.</p>
          </aside>
        </div>

        <div className={styles.columns}>
          <section className={styles.card} data-holiday-panel="true">
            <h2>Inscription</h2>
            <p className={styles.cardIntro}>Nouveau lecteur ? Remplissez le formulaire.</p>
            <form onSubmit={register}>
              <div className={styles.row}>
                <label>Prénom<input name="prenom" autoComplete="given-name" placeholder="Prénom" value={reader.prenom} onChange={updateReader} required maxLength={60} /></label>
                <label>Nom<input name="nom" autoComplete="family-name" placeholder="Nom" value={reader.nom} onChange={updateReader} required maxLength={60} /></label>
              </div>
              <label>Email<input name="email" type="email" autoComplete="email" placeholder="nom@exemple.com" value={reader.email} onChange={updateReader} required /></label>
              <label>Adresse<input name="adresse" autoComplete="street-address" placeholder="Adresse" value={reader.adresse} onChange={updateReader} /></label>
              <div className={styles.row}>
                <label>Ville<input name="ville" autoComplete="address-level2" placeholder="Ville" value={reader.ville} onChange={updateReader} /></label>
                <label>État<input name="etat" autoComplete="address-level1" placeholder="État" value={reader.etat} onChange={updateReader} /></label>
              </div>
              <div className={styles.row}>
                <label>Mot de passe<input name="motDePasse" type="password" autoComplete="new-password" minLength={8} placeholder="8 caractères minimum" value={reader.motDePasse} onChange={updateReader} required /></label>
                <label>Confirmer le mot de passe<input name="confirmation" type="password" autoComplete="new-password" minLength={8} placeholder="Confirmer" value={reader.confirmation} onChange={updateReader} required /></label>
              </div>
              <p className={styles.helper}>Prénom et nom : 2 caractères minimum · Email valide · Mots de passe identiques</p>
              {registerError && <p className={styles.error} role="alert">{registerError}</p>}
              {notice && <p className={styles.success} role="status">{notice}</p>}
              <button className={styles.primary} type="submit" disabled={busy !== ""}>{busy === "register" ? "Création…" : "♙  S’inscrire"}</button>
            </form>
          </section>

          <section className={styles.card} data-holiday-panel="true">
            <h2>Connexion</h2>
            <p className={styles.cardIntro}>Déjà inscrit ? Accédez à votre espace.</p>
            <form onSubmit={login}>
              <label>Email<input name="email" type="email" autoComplete="username" placeholder="nom@exemple.com" value={credentials.email} onChange={updateCredentials} required /></label>
              <label>Mot de passe<input name="motDePasse" type="password" autoComplete="current-password" placeholder="Mot de passe" value={credentials.motDePasse} onChange={updateCredentials} required /></label>
              {loginError && <p className={styles.error} role="alert">{loginError}</p>}
              <button className={styles.primary} type="submit" disabled={busy !== ""}>{busy === "login" ? "Connexion…" : "↪  Se connecter"}</button>
            </form>
            <p className={styles.cardFoot}>Le même formulaire est utilisé par les lecteurs et les administrateurs.</p>
            <button className={styles.catalogLink} type="button" onClick={onBackToCatalog}>Continuer comme visiteur · Voir le catalogue</button>
          </section>
        </div>
      </section>
      <footer className={styles.footer}>
        <div className={styles.bookshelf} aria-hidden="true">{Array.from({ length: 24 }, (_, index) => <i key={index} style={{ height: `${24 + ((index * 17) % 40)}px` }} />)}</div>
        <span>Book Club · Share. Discuss. Discover.</span>
      </footer>
    </main>
  );
}
