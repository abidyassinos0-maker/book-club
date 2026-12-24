import { useState } from "react";

const books = [
  {
    id: 1,
    title: "Madame Bovary",
    author: "Yassine A.",
    submittedAt: "26 nov. 2026",
    description: "Le destin tragique d’Emma, une femme en quête d’idéal dans la province normande.",
    cover: { from: "#c4577a", to: "#6a1534" },
  },
  {
    id: 2,
    title: "Germinal",
    author: "Amine R.",
    submittedAt: "25 nov. 2026",
    description: "Un roman sur la condition des mineurs dans le nord de la France.",
    cover: { from: "#4a4f5a", to: "#1c1e24" },
  },
  {
    id: 3,
    title: "Le Rouge et le Noir",
    author: "Lina M.",
    submittedAt: "24 nov. 2026",
    description: "L’ascension sociale et les ambitions de Julien Sorel sous la Restauration.",
    cover: { from: "#141414", to: "#a31d1d" },
  },
];

const shelf = [
  [18, 62, "#162055"], [22, 84, "#c9742a"], [16, 80, "#173d33"], [26, 58, "#16665f"],
  [20, 56, "#6a1534"], [14, 60, "#1c1e24"], [24, 72, "#a31d1d"], [18, 76, "#3b5fc4"],
  [21, 68, "#789b78"], [15, 66, "#e0a85a"], [18, 62, "#8a6fb3"], [22, 84, "#105697"],
  [16, 80, "#162055"], [26, 58, "#c9742a"], [20, 56, "#173d33"], [14, 60, "#16665f"],
  [24, 72, "#6a1534"], [18, 76, "#1c1e24"], [21, 68, "#a31d1d"], [15, 66, "#3b5fc4"],
  [18, 62, "#789b78"], [22, 84, "#e0a85a"], [16, 80, "#8a6fb3"], [26, 58, "#105697"],
  [20, 56, "#162055"], [14, 60, "#c9742a"], [24, 72, "#173d33"], [18, 76, "#16665f"],
];

const Icon = ({ children }) => (
  <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor"
       strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    {children}
  </svg>
);

const CheckIcon = () => <Icon><polyline points="20 6 9 17 4 12" /></Icon>;
const XIcon = () => <Icon><line x1="18" y1="6" x2="6" y2="18" /><line x1="6" y1="6" x2="18" y2="18" /></Icon>;
const LogOutIcon = () => (
  <Icon>
    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
    <polyline points="16 17 21 12 16 7" />
    <line x1="21" y1="12" x2="9" y2="12" />
  </Icon>
);
const BookIcon = () => (
  <Icon>
    <path d="M2 4h6a4 4 0 0 1 4 4v12a3 3 0 0 0-3-3H2z" />
    <path d="M22 4h-6a4 4 0 0 0-4 4v12a3 3 0 0 1 3-3h7z" />
  </Icon>
);
const UsersIcon = () => (
  <Icon>
    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
    <circle cx="9" cy="7" r="4" />
    <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
    <path d="M16 3.13a4 4 0 0 1 0 7.75" />
  </Icon>
);
const CalendarIcon = () => (
  <Icon>
    <rect x="3" y="4" width="18" height="18" rx="2" />
    <line x1="16" y1="2" x2="16" y2="6" />
    <line x1="8" y1="2" x2="8" y2="6" />
    <line x1="3" y1="10" x2="21" y2="10" />
  </Icon>
);

const styles = `
  @import url("https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&family=Playfair+Display:wght@700&display=swap");

  *, *::before, *::after { box-sizing: border-box; }

  .bv {
    min-height: 100vh;
    display: flex;
    flex-direction: column;
    background: #fcfaf5;
    color: #1b2a41;
    font-family: "Inter", system-ui, sans-serif;
  }

  .bv-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 24px;
    padding: 18px 80px;
    background: #fff;
  }
  .bv-nav-left { display: flex; align-items: center; gap: 24px; }
  .bv-brand { display: flex; align-items: center; gap: 8px; text-decoration: none; }
  .bv-brand-mark {
    width: 32px;
    height: 32px;
    display: grid;
    place-items: center;
    border-radius: 9px;
    background: linear-gradient(180deg, #125796, #123669);
    color: #fff;
  }
  .bv-brand-name { font-size: 22px; font-weight: 700; }
  .bv-brand-book { color: #105697; }
  .bv-brand-club { color: #789b78; }

  .bv-links { display: flex; align-items: center; gap: 6px; }
  .bv-link {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 7px 12px;
    border-radius: 8px;
    color: #5f6b7a;
    font-size: 13px;
    text-decoration: none;
  }
  .bv-link[aria-current="page"] { background: #e8f0f9; color: #105697; font-weight: 600; }

  .bv-nav-right { display: flex; align-items: center; gap: 16px; }
  .bv-admin { color: #5f6b7a; font-size: 13px; }

  .bv-btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    padding: 8px 18px;
    border-radius: 10px;
    border: 1px solid transparent;
    font: 600 13px/1 "Inter", sans-serif;
    cursor: pointer;
    transition: opacity 0.15s ease;
  }
  .bv-btn:hover { opacity: 0.85; }
  .bv-btn--outline { background: #fff; border-color: #105697; color: #105697; }
  .bv-btn--reject { background: #fff; border-color: #b83c3c; color: #b83c3c; }
  .bv-btn--approve { background: #105697; color: #fff; }

  .bv-hero {
    position: relative;
    overflow: hidden;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 34px 80px;
    background: linear-gradient(90deg, #123569, #105697);
    color: #fff;
  }
  .bv-hero-titles { display: flex; flex-direction: column; gap: 6px; }
  .bv-hero h1 { margin: 0; font-size: 38px; font-weight: 700; }
  .bv-hero p { margin: 0; font-size: 15px; color: #dbe7f5; }
  .bv-count {
    padding: 4px 10px;
    border-radius: 99px;
    background: #fff;
    color: #123569;
    font-size: 12px;
    font-weight: 600;
  }

  .bv-list {
    display: flex;
    flex-direction: column;
    gap: 16px;
    padding: 40px 80px;
  }
  .bv-empty { margin: 40px 0; text-align: center; color: #5f6b7a; }

  .bv-card {
    display: flex;
    align-items: center;
    gap: 18px;
    padding: 18px 20px;
    border: 1px solid #ece8da;
    border-radius: 16px;
    background: #fff;
    box-shadow: 0 4px 16px rgba(18, 51, 102, 0.07);
  }

  .bv-cover {
    position: relative;
    flex-shrink: 0;
    width: 60px;
    height: 80px;
    display: flex;
    align-items: flex-end;
    justify-content: center;
    padding: 0 6px 8px;
    border-radius: 2px 4px 4px 2px;
    box-shadow: 1px 3px 5px rgba(0, 0, 0, 0.28);
    overflow: hidden;
  }
  .bv-cover::before {
    content: "";
    position: absolute;
    inset: 0 auto 0 0;
    width: 6px;
    background: rgba(0, 0, 0, 0.22);
  }
  .bv-cover-title {
    font-family: "Playfair Display", serif;
    font-size: 7px;
    font-weight: 700;
    line-height: 1.05;
    text-align: center;
    color: #fbf4e4;
  }

  .bv-info { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; }
  .bv-info h2 { margin: 0; font-size: 18px; font-weight: 700; color: #123569; }
  .bv-meta { margin: 0; font-size: 13px; color: #5f6b7a; }
  .bv-desc { margin: 0; font-size: 14px; }

  .bv-actions { display: flex; align-items: center; gap: 8px; flex-shrink: 0; }
  .bv-status {
    margin-right: 4px;
    padding: 4px 10px;
    border-radius: 99px;
    background: #fdf3e1;
    color: #9a6a1f;
    font-size: 12px;
    font-weight: 600;
  }

  .bv-shelf {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 14px;
    padding: 36px 0 32px;
  }
  .bv-books { display: flex; align-items: flex-end; gap: 3px; padding: 0 14px; }
  .bv-book {
    border-radius: 3px 3px 0 0;
    box-shadow: inset 0 9px 0 rgba(255, 255, 255, 0.3), inset 0 -9px 0 rgba(255, 255, 255, 0.3);
  }
  .bv-plank {
    width: 420px;
    height: 9px;
    border-radius: 3px;
    background: #c9b08a;
    box-shadow: 0 4px 8px rgba(77, 51, 26, 0.2);
  }
  .bv-tagline {
    margin: 0;
    color: #9ba3af;
    font-size: 12px;
    letter-spacing: 1px;
  }
`;

export default function BookValidationPage() {
  const [pending, setPending] = useState(books);

  const resolve = (id) => setPending((list) => list.filter((book) => book.id !== id));

  return (
    <>
      <style>{styles}</style>

      <div className="bv">
        <header className="bv-header">
          <div className="bv-nav-left">
            <a className="bv-brand" href="/">
              <span className="bv-brand-mark"><BookIcon /></span>
              <span className="bv-brand-name">
                <span className="bv-brand-book">Book</span>{" "}
                <span className="bv-brand-club">Club</span>
              </span>
            </a>

            <nav className="bv-links" aria-label="Navigation principale">
              <a className="bv-link" href="/validation" aria-current="page"><CheckIcon /> Livres à valider</a>
              <a className="bv-link" href="/comptes"><UsersIcon /> Comptes</a>
              <a className="bv-link" href="/evenements"><CalendarIcon /> Événements</a>
            </nav>
          </div>

          <div className="bv-nav-right">
            <span className="bv-admin">Administrateur · Yassine</span>
            <button className="bv-btn bv-btn--outline" type="button">
              <LogOutIcon /> Se déconnecter
            </button>
          </div>
        </header>

        <section className="bv-hero">
          <div className="bv-hero-titles">
            <h1>Livres à valider</h1>
            <p>Examinez les livres soumis par les lecteurs avant leur publication.</p>
          </div>
          <span className="bv-count">{pending.length} en attente</span>
        </section>

        <main className="bv-list">
          {pending.length === 0 ? (
            <p className="bv-empty">Aucun livre en attente.</p>
          ) : (
            pending.map((book) => (
              <article className="bv-card" key={book.id}>
                <div
                  className="bv-cover"
                  style={{ background: `linear-gradient(180deg, ${book.cover.from}, ${book.cover.to})` }}
                >
                  <span className="bv-cover-title">{book.title}</span>
                </div>

                <div className="bv-info">
                  <h2>{book.title}</h2>
                  <p className="bv-meta">Soumis par {book.author} · {book.submittedAt}</p>
                  <p className="bv-desc">{book.description}</p>
                </div>

                <div className="bv-actions">
                  <span className="bv-status">En attente</span>
                  <button className="bv-btn bv-btn--reject" type="button" onClick={() => resolve(book.id)}>
                    <XIcon /> Refuser
                  </button>
                  <button className="bv-btn bv-btn--approve" type="button" onClick={() => resolve(book.id)}>
                    <CheckIcon /> Valider
                  </button>
                </div>
              </article>
            ))
          )}
        </main>

        <footer className="bv-shelf">
          <div className="bv-books" aria-hidden="true">
            {shelf.map(([width, height, color], i) => (
              <span key={i} className="bv-book" style={{ width, height, background: color }} />
            ))}
          </div>
          <div className="bv-plank" aria-hidden="true" />
          <p className="bv-tagline">Book Club · Share. Discuss. Discover.</p>
        </footer>
      </div>
    </>
  );
}