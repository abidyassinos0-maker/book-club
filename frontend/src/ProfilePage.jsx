import { useState } from "react";

// BOOK-28 · US-03 — Gérer son profil
// `user` comes from the backend: { id, firstName, lastName, email, address, city, state, role }
// `city` and `state` are pre-filled from the DB and are editable here, same as the other fields.
// onSave(formValues) is called with the edited fields — wire it to PUT /users/me (or similar).

const NAV_LINKS = [
  { label: "Livres", href: "#" },
  { label: "Mes favoris", href: "#" },
  { label: "Événements", href: "#" },
  { label: "Groupes", href: "#" },
  { label: "Profil", href: "#", active: true },
];

function initials(firstName, lastName) {
  return `${firstName?.[0] ?? ""}${lastName?.[0] ?? ""}`.toUpperCase();
}

const emptyForm = (user) => ({
  firstName: user.firstName ?? "",
  lastName: user.lastName ?? "",
  email: user.email ?? "",
  address: user.address ?? "",
  city: user.city ?? "",
  state: user.state ?? "",
});

export default function ProfilePage({ user, onSave, onCancel }) {
  const [form, setForm] = useState(emptyForm(user));

  const handleChange = (field) => (e) =>
    setForm((prev) => ({ ...prev, [field]: e.target.value }));

  const handleSubmit = (e) => {
    e.preventDefault();
    onSave?.(form);
  };

  const handleCancel = () => {
    setForm(emptyForm(user));
    onCancel?.();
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
          <span>Bienvenue, {user.firstName}</span>
          <button className="rounded-md border border-slate-300 px-3 py-1.5 font-medium text-slate-700 hover:bg-slate-50">
            Se déconnecter
          </button>
        </div>
      </header>

      <section className="bg-[#1e3a5f] px-8 py-10 text-white">
        <h1 className="text-3xl font-semibold">Mon profil</h1>
        <p className="mt-1 text-slate-200">Consultez et mettez à jour vos informations personnelles.</p>
      </section>

      <main className="mx-auto -mt-6 grid max-w-5xl grid-cols-1 gap-6 px-8 pb-16 md:grid-cols-[280px_1fr]">
        <aside className="flex flex-col items-center gap-3 rounded-xl border border-slate-200 bg-white p-8 text-center shadow-sm">
          <div className="flex h-20 w-20 items-center justify-center rounded-full bg-[#1e3a5f] text-2xl font-semibold text-white">
            {initials(user.firstName, user.lastName)}
          </div>
          <p className="text-lg font-semibold text-slate-800">
            {user.firstName} {user.lastName}
          </p>
          <p className="text-sm text-slate-500">{user.email}</p>
          <span className="mt-1 rounded-full bg-emerald-50 px-3 py-1 text-xs font-medium text-emerald-700">
            {user.role ?? "Lecteur"}
          </span>
        </aside>

        <form onSubmit={handleSubmit} className="rounded-xl border border-slate-200 bg-white p-8 shadow-sm">
          <h2 className="mb-6 text-base font-semibold text-[#1e3a5f]">Informations personnelles</h2>

          <div className="grid grid-cols-1 gap-5 sm:grid-cols-2">
            <Field label="Prénom" value={form.firstName} onChange={handleChange("firstName")} />
            <Field label="Nom" value={form.lastName} onChange={handleChange("lastName")} />
            <Field
              label="Email"
              type="email"
              value={form.email}
              onChange={handleChange("email")}
              className="sm:col-span-2"
            />
            <Field
              label="Adresse"
              value={form.address}
              onChange={handleChange("address")}
              className="sm:col-span-2"
            />
            <Field label="Ville" value={form.city} onChange={handleChange("city")} />
            <Field label="État" value={form.state} onChange={handleChange("state")} />
          </div>

          <div className="mt-8 flex justify-end gap-3">
            <button
              type="button"
              onClick={handleCancel}
              className="rounded-md border border-slate-300 px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50"
            >
              Annuler
            </button>
            <button
              type="submit"
              className="rounded-md bg-[#1e3a5f] px-4 py-2 text-sm font-medium text-white hover:bg-[#16304c]"
            >
              ✓ Enregistrer les modifications
            </button>
          </div>
        </form>
      </main>

      <footer className="pb-10 text-center text-xs text-slate-400">Book Club · Share. Discuss. Discover.</footer>
    </div>
  );
}

function Field({ label, value, onChange, type = "text", className = "" }) {
  return (
    <label className={`block text-sm ${className}`}>
      <span className="mb-1 block text-xs font-medium text-slate-500">{label}</span>
      <input
        type={type}
        value={value}
        onChange={onChange}
        className="w-full rounded-md border border-slate-300 px-3 py-2 text-sm text-slate-800 focus:border-[#1e3a5f] focus:outline-none focus:ring-1 focus:ring-[#1e3a5f]"
      />
    </label>
  );
}
