import { useEffect, useState } from "react";
import styles from "./GroupsPage.module.css";
import handBookIllustration from "../assets/hand-book.svg";

const API = import.meta.env.VITE_API_URL ?? "http://localhost:8080";
const EMPTY = { nom: "", categorie: "", description: "", prive: false };
const CATEGORIES = ["Roman", "Fantasy", "Science-fiction", "Policier", "Classique", "Jeunesse", "Poésie", "BD & manga"];

export default function GroupsPage() {
  const [groups, setGroups] = useState([]);
  const [selected, setSelected] = useState(null);
  const [members, setMembers] = useState([]);
  const [messages, setMessages] = useState([]);
  const [form, setForm] = useState(EMPTY);
  const [categoryChoice, setCategoryChoice] = useState("");
  const [message, setMessage] = useState("");
  const [email, setEmail] = useState("");
  const [inviteCode, setInviteCode] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  async function request(path, options = {}) {
    const token = sessionStorage.getItem("bookclub.accessToken");
    const response = await fetch(`${API}${path}`, { ...options, headers: {
      ...(options.body ? { "Content-Type": "application/json" } : {}),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...options.headers,
    } });
    if (!response.ok) {
      const body = await response.json().catch(() => ({}));
      throw new Error(body.message ?? "La requête n’a pas abouti.");
    }
    return response.status === 204 ? null : response.json();
  }

  async function loadGroups() {
    try { setGroups(await request("/api/groupes")); setError(""); }
    catch (e) { setError(e.message); }
  }
  useEffect(() => { loadGroups(); }, []);
  useEffect(() => {
    if (!selected?.membre) return undefined;
    const timer = window.setInterval(() => {
      request(`/api/groupes/${selected.id}/messages`).then(setMessages).catch(() => {});
    }, 5000);
    return () => window.clearInterval(timer);
  }, [selected?.id, selected?.membre]);

  async function openGroup(group) {
    setSelected(group); setError("");
    if (group.organisateurCourant) setForm({ nom: group.nom, categorie: group.categorie, description: group.description, prive: group.prive });
    if (!group.membre) return;
    try {
      const [chat, people] = await Promise.all([
        request(`/api/groupes/${group.id}/messages`),
        request(`/api/groupes/${group.id}/membres`),
      ]);
      setMessages(chat); setMembers(people);
    } catch (e) { setError(e.message); }
  }
  async function refreshSelected() {
    const updated = (await request("/api/groupes")).find((g) => g.id === selected.id);
    setGroups(await request("/api/groupes"));
    if (updated) await openGroup(updated); else setSelected(null);
  }
  async function join(group) {
    const code = form.code?.trim();
    try { const joined = await request(`/api/groupes/${group.id}/rejoindre${code ? `?code=${encodeURIComponent(code)}` : ""}`, { method: "POST" }); await loadGroups(); await openGroup(joined); }
    catch (e) { setError(e.message); }
  }
  async function joinByInvite(event) {
    event.preventDefault();
    try { const joined = await request(`/api/groupes/invitation/${encodeURIComponent(inviteCode.trim())}`, { method: "POST" }); setInviteCode(""); await loadGroups(); await openGroup(joined); }
    catch (e) { setError(e.message); }
  }
  async function create(event) {
    event.preventDefault(); setBusy(true); setError("");
    try { const created = await request("/api/groupes", { method: "POST", body: JSON.stringify(form) }); setForm(EMPTY); setCategoryChoice(""); await loadGroups(); await openGroup(created); }
    catch (e) { setError(e.message); } finally { setBusy(false); }
  }
  async function sendMessage(event) {
    event.preventDefault(); if (!message.trim()) return;
    try { const sent = await request(`/api/groupes/${selected.id}/messages`, { method: "POST", body: JSON.stringify({ contenu: message }) }); setMessages((all) => [...all, sent]); setMessage(""); }
    catch (e) { setError(e.message); }
  }
  async function report(membreSignaleId) {
    const motif = window.prompt("Décrivez le problème ou le comportement à signaler (1000 caractères maximum).");
    if (!motif?.trim()) return;
    try { await request(`/api/groupes/${selected.id}/signalements`, { method: "POST", body: JSON.stringify({ motif, membreSignaleId }) }); setError("Signalement transmis."); }
    catch (e) { setError(e.message); }
  }
  async function invite(event) {
    event.preventDefault();
    try { await request(`/api/groupes/${selected.id}/invitations?email=${encodeURIComponent(email)}`, { method: "POST" }); setEmail(""); await refreshSelected(); setError("Lecteur ajouté au groupe."); }
    catch (e) { setError(e.message); }
  }
  async function removeMember(id) {
    try { await request(`/api/groupes/${selected.id}/membres/${id}`, { method: "DELETE" }); await refreshSelected(); }
    catch (e) { setError(e.message); }
  }
  async function updateGroup(event) {
    event.preventDefault();
    try { const saved = await request(`/api/groupes/${selected.id}`, { method: "PUT", body: JSON.stringify(form) }); await loadGroups(); await openGroup(saved); }
    catch (e) { setError(e.message); }
  }
  async function deleteGroup() {
    if (!window.confirm(`Supprimer « ${selected.nom} » et son historique de discussion ?`)) return;
    try { await request(`/api/groupes/${selected.id}`, { method: "DELETE" }); setSelected(null); await loadGroups(); }
    catch (e) { setError(e.message); }
  }

  return <main className={styles.page}>
    <header className={styles.hero}><div><p className={styles.kicker}>BOOK CLUB · COMMUNAUTÉ</p><h1>Groupes de lecture</h1><p>Rejoignez une communauté, échangez autour des livres et organisez vos discussions.</p></div><span className={styles.count}>{groups.length} groupe{groups.length === 1 ? "" : "s"}</span></header>
    {error && <p className={styles.notice} role="status">{error}</p>}
    {selected ? <section className={styles.detail}>
      <button className={styles.back} onClick={() => { setSelected(null); setError(""); }}>← Tous les groupes</button>
      <div className={styles.detailHead}><div><span className={styles.category}>{selected.categorie}</span><h2>{selected.nom}</h2><p>{selected.description}</p><small>{selected.prive ? "Groupe privé" : "Groupe public"} · {selected.nombreMembres} membres · Organisé par {selected.organisateur}</small></div>
        {selected.membre && <button className={styles.report} onClick={() => report(null)}>Signaler un problème</button>}</div>
      {selected.membre ? <div className={styles.workspace}>
        <section className={styles.chat}><h3>Discussion du groupe</h3><div className={styles.messages}>{messages.map((m) => <article key={m.id}><b>{m.auteur}</b><p>{m.contenu}</p><time>{new Date(m.dateEnvoi).toLocaleString("fr-FR")}</time></article>)}{messages.length === 0 && <p className={styles.muted}>Pas encore de messages. Lancez la discussion !</p>}</div><form className={styles.send} onSubmit={sendMessage}><input value={message} maxLength={2000} onChange={(e) => setMessage(e.target.value)} placeholder="Écrivez un message…"/><button>Envoyer</button></form></section>
        <aside className={styles.people}><h3>Membres</h3>{members.map((m) => <div className={styles.person} key={m.lecteurId}><span>{m.nom}</span><small>{m.role === "ORGANISATEUR" ? "Organisateur" : "Membre"}</small>{m.role !== "ORGANISATEUR" && <button onClick={() => report(m.lecteurId)}>Signaler</button>}{selected.organisateurCourant && m.role !== "ORGANISATEUR" && <button onClick={() => removeMember(m.lecteurId)}>Retirer</button>}</div>)}
          {selected.organisateurCourant && <><form className={styles.invite} onSubmit={invite}><label htmlFor="invite-email">Ajouter un membre par e-mail</label><input id="invite-email" type="email" required value={email} onChange={(e) => setEmail(e.target.value)} placeholder="lecteur@example.com"/><button>Ajouter</button></form>{selected.prive && <div className={styles.inviteCode}><b>Code d’invitation</b><code>{selected.codeInvitation}</code><button type="button" onClick={() => navigator.clipboard?.writeText(selected.codeInvitation)}>Copier le code</button></div>}<form className={styles.edit} onSubmit={updateGroup}><h3>Modifier le groupe</h3><input required maxLength={100} value={form.nom} onChange={(e) => setForm({ ...form, nom: e.target.value })} placeholder="Nom"/><input required maxLength={60} value={form.categorie} onChange={(e) => setForm({ ...form, categorie: e.target.value })} placeholder="Catégorie"/><textarea required maxLength={1000} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} placeholder="Description"/><label><input type="checkbox" checked={form.prive} onChange={(e) => setForm({ ...form, prive: e.target.checked })}/> Groupe privé</label><button>Enregistrer</button><button type="button" className={styles.delete} onClick={deleteGroup}>Supprimer le groupe</button></form></>}
          {!selected.organisateurCourant && <button className={styles.leave} onClick={async () => { try { await request(`/api/groupes/${selected.id}/membres/me`, { method: "DELETE" }); setSelected(null); await loadGroups(); } catch (e) { setError(e.message); } }}>Quitter le groupe</button>}
        </aside>
      </div> : <div className={styles.joinBox}><p>Rejoignez ce groupe pour accéder à la discussion et à ses membres.</p>{selected.prive && <input value={form.code ?? ""} onChange={(e) => setForm({ ...form, code: e.target.value })} placeholder="Code d’invitation"/>}<button onClick={() => join(selected)}>Rejoindre</button></div>}
    </section> : <div className={styles.layout}><section className={styles.list}>
      <div className={styles.groupWelcome}><div><p className={styles.kicker}>LIRE, ÉCHANGER, SE RETROUVER</p><h2>Les histoires sont meilleures à plusieurs.</h2><p>Rejoignez un groupe pour partager vos lectures et découvrir de nouveaux points de vue.</p></div><img src={handBookIllustration} alt="Une main tient un livre ouvert"/></div>
      <h2>Explorer les groupes</h2><form className={styles.joinByCode} onSubmit={joinByInvite}><label htmlFor="invite-code">Rejoindre un groupe privé avec un code</label><div><input id="invite-code" required value={inviteCode} onChange={(e) => setInviteCode(e.target.value)} placeholder="Coller le code d’invitation"/><button>Rejoindre</button></div></form>{groups.map((g) => <article className={styles.group} key={g.id}><div className={styles.groupIcon}>♧</div><div className={styles.groupInfo}><div className={styles.groupTop}><span className={styles.category}>{g.categorie}</span><small>{g.prive ? "Privé" : "Public"}</small></div><h3>{g.nom}</h3><p>{g.description}</p><small>{g.nombreMembres} membres · {g.organisateur}</small></div><button onClick={() => g.membre ? openGroup(g) : g.prive ? openGroup(g) : join(g)}>{g.membre ? "Ouvrir" : "Découvrir"}</button></article>)}{groups.length === 0 && <p className={styles.muted}>Aucun groupe accessible pour le moment.</p>}</section>
      <form className={styles.create} onSubmit={create}><p className={styles.kicker}>VOTRE COMMUNAUTÉ</p><h2>Créer un groupe</h2><label>Nom du groupe<input required maxLength={100} value={form.nom} onChange={(e) => setForm({ ...form, nom: e.target.value })} placeholder="Ex. Les lecteurs de polar"/></label><fieldset className={styles.categoryPicker}><legend>Catégorie</legend><div role="radiogroup" aria-label="Choisir une catégorie" className={styles.categoryChoices}>{CATEGORIES.map((category) => <label className={styles.categoryChoice} key={category}><input type="radio" name="group-category" value={category} checked={categoryChoice === category} onChange={() => { setCategoryChoice(category); setForm({ ...form, categorie: category }); }}/><span>{category}</span></label>)}<label className={styles.categoryChoice}><input type="radio" name="group-category" value="Autre" checked={categoryChoice === "Autre"} onChange={() => { setCategoryChoice("Autre"); setForm({ ...form, categorie: "" }); }}/><span>+ Autre</span></label></div>{categoryChoice === "Autre" && <input className={styles.customCategory} required maxLength={60} value={form.categorie} onChange={(e) => setForm({ ...form, categorie: e.target.value })} placeholder="Saisir une catégorie"/>}</fieldset><label>Description<textarea required maxLength={1000} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} placeholder="Présentez le groupe et ses lectures"/></label><label className={styles.checkbox}><input type="checkbox" checked={form.prive} onChange={(e) => setForm({ ...form, prive: e.target.checked })}/> Groupe privé, accessible par invitation</label><button disabled={busy}>{busy ? "Création…" : "Créer le groupe"}</button></form>
    </div>}
  </main>;
}
