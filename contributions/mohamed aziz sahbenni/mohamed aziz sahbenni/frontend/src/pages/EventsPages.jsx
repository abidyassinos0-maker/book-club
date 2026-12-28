import { useEffect, useState } from "react";
import styles from "./EventsPages.module.css";
import EventBookPicker from "../event-books/EventBookPicker.jsx";
import EventBookShelf from "../event-books/EventBookShelf.jsx";

const API_URL = import.meta.env.VITE_API_URL ?? "http://localhost:8080";

const EMPTY_EVENT = {
  title: "",
  date: "",
  time: "",
  endDate: "",
  endTime: "23:59",
  place: "",
  description: "",
  bookIds: [],
};

function formatEventDate(date) {
  if (!date) return "Date à préciser";
  return new Intl.DateTimeFormat("fr-FR", {
    day: "numeric",
    month: "long",
    year: "numeric",
  }).format(new Date(`${date}T00:00:00`));
}

function EventDate({ date }) {
  const value = date ? new Date(`${date.slice(0, 10)}T00:00:00`) : null;
  return (
    <div className={styles.dateChip} aria-label={formatEventDate(date)}>
      <span>{value ? new Intl.DateTimeFormat("fr-FR", { month: "short" }).format(value) : "—"}</span>
      <strong>{value ? value.getDate() : "?"}</strong>
    </div>
  );
}

export default function EventsPages({ mode, books = [], onOpenBook }) {
  const [events, setEvents] = useState([]);
  const [form, setForm] = useState(EMPTY_EVENT);
  const [editingId, setEditingId] = useState(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [deletingId, setDeletingId] = useState(null);
  const isAdmin = mode === "admin";
  const now = new Date();
  const upcomingEvents = events
    .filter((event) => new Date(event.endDate ? `${event.endDate}T${event.endTime || "23:59"}:00` : `${event.date}T${event.time || "23:59"}:00`) >= now)
    .sort((a, b) => a.date.localeCompare(b.date));
  const sortedEvents = [...events].sort((a, b) => a.date.localeCompare(b.date));
  const publishedBooks = books.filter((book) => book.status === "VALIDE");

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError("");
    requestApi(isAdmin ? "/api/admin/evenements" : "/api/evenements")
      .then((data) => {
        if (active) setEvents(data.map(eventFromApi));
      })
      .catch((requestError) => {
        if (active) setError(`Impossible de charger les événements : ${requestError.message}`);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => { active = false; };
  }, [isAdmin]);

  async function requestApi(path, options = {}) {
    const token = sessionStorage.getItem("bookclub.accessToken");
    const response = await fetch(`${API_URL}${path}`, {
      ...options,
      headers: {
        ...(options.body ? { "Content-Type": "application/json" } : {}),
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...options.headers,
      },
    });
    if (!response.ok) {
      let message = "La requête a échoué.";
      try {
        const payload = await response.json();
        message = payload.message ?? message;
      } catch { /* La réponse d'erreur ne contient pas toujours de JSON. */ }
      throw new Error(message);
    }
    if (response.status === 204) return null;
    return response.json();
  }

  function handleChange(event) {
    setForm((current) => ({ ...current, [event.target.name]: event.target.value }));
  }

  function resetForm() {
    setForm(EMPTY_EVENT);
    setEditingId(null);
    setError("");
  }

  async function handleSubmit(event) {
    event.preventDefault();
    if (!form.title.trim() || !form.date || !form.place.trim() || !form.description.trim()) {
      setError("Le titre, la date, le lieu et la description sont obligatoires.");
      return;
    }

    const requestBody = {
      titre: form.title.trim(),
      description: form.description.trim(),
      date: `${form.date}T${form.time || "00:00"}:00`,
      dateFin: `${form.endDate || form.date}T${form.endTime || "23:59"}:00`,
      lieu: form.place.trim(),
      livreIds: form.bookIds,
    };
    setSaving(true);
    setError("");
    try {
      const saved = editingId !== null
        ? await requestApi(`/api/admin/evenements/${editingId}`, { method: "PUT", body: JSON.stringify(requestBody) })
        : await requestApi("/api/admin/evenements", { method: "POST", body: JSON.stringify(requestBody) });
      const mappedEvent = eventFromApi(saved);
      setEvents((current) => editingId !== null
        ? current.map((item) => item.id === editingId ? mappedEvent : item)
        : [...current, mappedEvent]);
      resetForm();
    } catch (requestError) {
      setError(`Impossible d’enregistrer l’événement : ${requestError.message}`);
    } finally {
      setSaving(false);
    }
  }

  function handleEdit(event) {
    setForm({
      title: event.title,
      date: event.date,
      time: event.time,
      endDate: event.endDate,
      endTime: event.endTime,
      place: event.place,
      description: event.description,
      bookIds: event.bookIds,
    });
    setEditingId(event.id);
    setError("");
  }

  async function handleDelete(event) {
    if (!window.confirm(`Supprimer « ${event.title} » ?`)) return;
    setDeletingId(event.id);
    setError("");
    try {
      await requestApi(`/api/admin/evenements/${event.id}`, { method: "DELETE" });
      setEvents((current) => current.filter((item) => item.id !== event.id));
      if (editingId === event.id) resetForm();
    } catch (requestError) {
      setError(`Impossible de supprimer l’événement : ${requestError.message}`);
    } finally {
      setDeletingId(null);
    }
  }

  return (
    <div className={styles.eventsPage} data-holiday-root="events">
      <header className={styles.banner} data-holiday-hero="true">
        <div>
          <p className={styles.eyebrow}>BOOK CLUB · RENCONTRES</p>
          <h1>{isAdmin ? "Gestion des événements" : "Événements"}</h1>
          <p>
            {isAdmin
              ? "Créez, modifiez ou supprimez les événements de la communauté."
              : "Découvrez les rencontres organisées par la communauté Book Club."}
          </p>
        </div>
        <span className={styles.badge}>
          {isAdmin
            ? `${events.length} événement${events.length > 1 ? "s" : ""}`
            : `${upcomingEvents.length} événements à venir`}
        </span>
      </header>

      {isAdmin ? (
        <section className={`${styles.content} ${styles.adminLayout}`}>
          <section className={styles.panel} data-holiday-panel="true">
            <h2>{editingId !== null ? "Modifier l’événement" : "Créer un événement"}</h2>
            {error && <p className={styles.error} role="alert">{error}</p>}
            <form className={styles.form} onSubmit={handleSubmit}>
              <label>
                Titre (obligatoire)
                <input name="title" value={form.title} onChange={handleChange} placeholder="Titre de l’événement" required />
              </label>
              <div className={styles.row}>
                <label>
                  Date
                  <input name="date" type="date" value={form.date} onChange={handleChange} required />
                </label>
                <label>
                  Heure
                  <input name="time" type="time" value={form.time} onChange={handleChange} />
                </label>
              </div>
              <div className={styles.row}>
                <label>
                  Fin de disponibilité
                  <input name="endDate" type="date" min={form.date || undefined} value={form.endDate} onChange={handleChange} />
                </label>
                <label>
                  Heure de fin
                  <input name="endTime" type="time" value={form.endTime} onChange={handleChange} />
                </label>
              </div>
              <label>
                Lieu
                <input name="place" value={form.place} onChange={handleChange} placeholder="Lieu ou lien en ligne" required />
              </label>
              <label>
                Description
                <textarea name="description" rows="4" value={form.description} onChange={handleChange} placeholder="Décrivez l’événement" required />
              </label>
              <EventBookPicker books={publishedBooks} selectedIds={form.bookIds} onChange={(bookIds) => setForm((current) => ({ ...current, bookIds }))} />
              <button className={styles.primaryButton} type="submit" disabled={saving}>
                {saving ? "Enregistrement…" : editingId !== null ? "Enregistrer les modifications" : "Publier l’événement"}
              </button>
              {editingId !== null && (
                <button className={styles.secondaryButton} type="button" onClick={resetForm}>
                  Annuler la modification
                </button>
              )}
            </form>
          </section>

          <section className={styles.panel} data-holiday-panel="true" aria-label="Événements enregistrés">
            {loading ? <p className={styles.empty}>Chargement des événements…</p> : sortedEvents.length ? (
              <ul className={styles.adminList}>
                {sortedEvents.map((event) => (
                  <li className={styles.adminItem} key={event.id}>
                    <EventDate date={event.date} />
                    <div className={styles.eventInfo}>
                      <h3>{event.title}</h3>
                      <p>{event.time || "Heure à préciser"} · {event.place}{event.endDate ? ` · Livres proposés jusqu’au ${formatEventDate(event.endDate)}` : ""}</p>
                      {event.bookIds.length > 0 && <p>{event.bookIds.length} livre{event.bookIds.length === 1 ? "" : "s"} associé{event.bookIds.length === 1 ? "" : "s"}</p>}
                    </div>
                    <div className={styles.actions}>
                      <button className={styles.secondaryButton} type="button" onClick={() => handleEdit(event)}>Modifier</button>
                      <button className={styles.dangerButton} type="button" disabled={deletingId === event.id} onClick={() => handleDelete(event)}>
                        {deletingId === event.id ? "Suppression…" : "Supprimer"}
                      </button>
                    </div>
                  </li>
                ))}
              </ul>
            ) : <p className={styles.empty}>Aucun événement pour le moment.</p>}
          </section>
        </section>
      ) : (
        <section className={styles.content}>
          <div className={styles.publicHeading}>
            <div>
              <h2>Les prochaines rencontres</h2>
              <p>Des moments à partager autour des livres.</p>
            </div>
          </div>
          {loading ? <p className={styles.empty}>Chargement des événements…</p> : upcomingEvents.length ? (
            <div className={styles.eventGrid}>
              {upcomingEvents.map((event) => (
                <article className={styles.eventCard} key={event.id}>
                  <EventDate date={event.date} />
                  <div className={styles.eventInfo}>
                    <h3>{event.title}</h3>
                    <p className={styles.meta}>{formatEventDate(event.date)}{event.time ? ` · ${event.time}` : ""} · {event.place}{event.bookIds.length && event.endDate ? ` · Livres disponibles jusqu’au ${formatEventDate(event.endDate)}` : ""}</p>
                    <p>{event.description}</p>
                    <EventBookShelf books={event.books} onOpenBook={onOpenBook} />
                  </div>
                </article>
              ))}
            </div>
          ) : (
            <p className={styles.empty}>Aucun événement à venir pour le moment.</p>
          )}
        </section>
      )}
    </div>
  );
}

function eventFromApi(event) {
  const timestamp = event.date ?? "";
  const endTimestamp = event.dateFin ?? "";
  return {
    id: event.id,
    title: event.titre,
    description: event.description,
    date: timestamp.slice(0, 10),
    time: timestamp.slice(11, 16),
    endDate: endTimestamp.slice(0, 10),
    endTime: endTimestamp.slice(11, 16) || "23:59",
    place: event.lieu,
    bookIds: event.livreIds ?? [],
    books: (event.livres ?? []).map((book) => ({
      id: book.livreId,
      title: book.titre,
      author: book.auteur,
      description: book.description,
      coverUrl: book.couvertureUrl,
      contentUrl: book.lienContenu,
      pdfUrl: book.contenuPdfUrl,
      cover: book.titre?.slice(0, 2).toUpperCase() ?? "LI",
      coverTone: "teal",
      status: "VALIDE",
      isMine: false,
    })),
  };
}
