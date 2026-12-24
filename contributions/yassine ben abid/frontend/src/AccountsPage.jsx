import { useState } from "react";

// BOOK-33 · US-16 — Gérer les comptes utilisateurs (admin)
// `admin` = { firstName }. `users` = [{ id, firstName, lastName, email, role, status }],
// status is "actif" | "suspendu". onToggleStatus(id) / onDelete(id) are called after the
// optimistic local update — wire them to PATCH /users/{id}/statut and DELETE /users/{id}.

const NAV_LINKS = [
  { label: "Livres à valider", href: "#" },
  { label: "Comptes", href: "#", active: true },
  { label: "Événements", href: "#" },
];

const AVATAR_COLORS = ["bg-sky-700", "bg-amber-700", "bg-emerald-700", "bg-rose-700", "bg-violet-700"];

function initials(firstName, lastName) {
  return `${firstName?.[0] ?? ""}${lastName?.[0] ?? ""}`.toUpperCase();
}

export default function AccountsPage({ admin, users, onToggleStatus, onDelete }) {
  const [accounts, setAccounts] = useState(users);

  const toggleStatus = (id) => {
    setAccounts((prev) =>
      prev.map((u) => (u.id === id ? { ...u, status: u.status === "actif" ? "suspendu" : "actif" } : u))
    );
    onToggleStatus?.(id);
  };

  const remove = (id) => {
    setAccounts((prev) => prev.filter((u) => u.id !== id));
    onDelete?.(id);
  };

  return (
    <div className="min-h-screen bg-[#faf8f2]">
      <header className="flex items-center justify-between border-b border-slate-200 bg-white px-8 py-3">
        <div className="flex items-center gap-8">
          <a href="#" className="flex items-center gap-2 text-lg font-semibold">
            <span className="flex h-8 w-8 items-center justify-center rounded-md bg-[#1e3a5f] text-white">📖</span>
            <span className="text-[#1e3a5f]">Book</span>
            <span className="text-emerald-600">Club</span>
          </a>
          <nav className="flex items-center gap-6 text-sm text-slate-600">
            {NAV_LINKS.map((link) => (
              <a
                key={link.label}
                href={link.href}
                className={
                  link.active
                    ? "rounded-md bg-sky-50 px-3 py-1.5 font-medium text-[#1e3a5f]"
                    : "px-3 py-1.5 hover:text-[#1e3a5f]"
                }
              >
                {link.label}
              </a>
            ))}
          </nav>
        </div>
        <div className="flex items-center gap-4 text-sm text-slate-600">
          <span>Administrateur · {admin.firstName}</span>
          <button className="rounded-md border border-slate-300 px-3 py-1.5 font-medium text-slate-700 hover:bg-slate-50">
            Se déconnecter
          </button>
        </div>
      </header>

      <section className="relative bg-[#1e3a5f] px-8 py-10 text-white">
        <h1 className="text-3xl font-semibold">Gestion des comptes</h1>
        <p className="mt-1 text-slate-200">Consultez les comptes des membres et gérez leur accès.</p>
        <span className="absolute right-8 top-10 rounded-full bg-white/10 px-3 py-1 text-sm">
          {accounts.length} comptes
        </span>
      </section>

      <main className="mx-auto -mt-6 max-w-5xl px-8 pb-16">
        <div className="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
          <table className="w-full text-left text-sm">
            <thead>
              <tr className="border-b border-slate-200 text-xs uppercase tracking-wide text-slate-400">
                <th className="px-6 py-3 font-medium">Utilisateur</th>
                <th className="px-6 py-3 font-medium">Rôle</th>
                <th className="px-6 py-3 font-medium">Statut</th>
                <th className="px-6 py-3 font-medium">Actions</th>
              </tr>
            </thead>
            <tbody>
              {accounts.map((u, i) => (
                <tr key={u.id} className="border-b border-slate-100 last:border-0">
                  <td className="px-6 py-4">
                    <div className="flex items-center gap-3">
                      <span
                        className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-xs font-semibold text-white ${
                          AVATAR_COLORS[i % AVATAR_COLORS.length]
                        }`}
                      >
                        {initials(u.firstName, u.lastName)}
                      </span>
                      <div>
                        <div className="font-medium text-slate-800">
                          {u.firstName} {u.lastName}
                        </div>
                        <div className="text-xs text-slate-500">{u.email}</div>
                      </div>
                    </div>
                  </td>
                  <td className="px-6 py-4">
                    <span className="rounded-full bg-sky-50 px-3 py-1 text-xs font-medium text-sky-700">
                      {u.role}
                    </span>
                  </td>
                  <td className="px-6 py-4">
                    <span
                      className={
                        u.status === "actif"
                          ? "rounded-full bg-emerald-50 px-3 py-1 text-xs font-medium text-emerald-700"
                          : "rounded-full bg-rose-50 px-3 py-1 text-xs font-medium text-rose-700"
                      }
                    >
                      {u.status === "actif" ? "Actif" : "Suspendu"}
                    </span>
                  </td>
                  <td className="px-6 py-4">
                    <div className="flex gap-2">
                      <button
                        onClick={() => toggleStatus(u.id)}
                        className="rounded-md border border-sky-300 px-3 py-1.5 text-xs font-medium text-sky-700 hover:bg-sky-50"
                      >
                        {u.status === "actif" ? "Suspendre" : "Réactiver"}
                      </button>
                      <button
                        onClick={() => remove(u.id)}
                        className="rounded-md border border-rose-300 px-3 py-1.5 text-xs font-medium text-rose-700 hover:bg-rose-50"
                      >
                        Supprimer
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </main>

      <footer className="pb-10 text-center text-xs text-slate-400">Book Club · Share. Discuss. Discover.</footer>
    </div>
  );
}
