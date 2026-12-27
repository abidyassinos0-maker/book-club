import { useEffect, useState } from "react";
import styles from "./UserPages.module.css";

const COLORS = ["#1761a0", "#b76a22", "#387467", "#9a4264", "#624f9d"];

export default function AccountsPage({ admin, users = [], onToggleStatus, onDelete }) {
  const [accounts, setAccounts] = useState(users);

  useEffect(() => setAccounts(users), [users]);

  async function toggleStatus(id) {
    try {
      await onToggleStatus?.(id);
      setAccounts((current) => current.map((account) => account.id === id
        ? { ...account, status: account.status === "actif" ? "suspendu" : "actif" }
        : account));
    } catch { /* Keep the displayed state when the API rejects the change. */ }
  }

  async function remove(account) {
    if (!window.confirm(`Supprimer le compte de ${account.firstName} ${account.lastName} ?`)) return;
    try {
      await onDelete?.(account.id);
      setAccounts((current) => current.filter((item) => item.id !== account.id));
    } catch { /* Keep the row visible when deletion fails. */ }
  }

  return (
    <div className={styles.page}>
      <header className={styles.banner}>
        <h1>Gestion des comptes</h1>
        <p>Consultez les comptes des membres et gérez leur accès.</p>
        <span className={styles.bannerBadge}>{accounts.length} comptes</span>
      </header>
      <section className={styles.content}>
        <section className={styles.panel}>
          {accounts.length ? (
            <div className={styles.tableWrap}>
              <table className={styles.table}>
                <thead><tr><th>Utilisateur</th><th>Rôle</th><th>Statut</th><th>Actions</th></tr></thead>
                <tbody>
                  {accounts.map((account, index) => {
                    const initials = `${account.firstName?.[0] ?? ""}${account.lastName?.[0] ?? ""}`.toUpperCase();
                    return (
                      <tr key={account.id}>
                        <td><div className={styles.userCell}>
                          <span className={styles.smallAvatar} style={{ backgroundColor: COLORS[index % COLORS.length] }}>{initials}</span>
                          <span><strong>{account.firstName} {account.lastName}</strong><small>{account.email}</small></span>
                        </div></td>
                        <td>{account.role}</td>
                        <td><span className={account.status === "actif" ? styles.activeStatus : styles.suspendedStatus}>{account.status === "actif" ? "Actif" : "Suspendu"}</span></td>
                        <td><div className={styles.tableActions}>
                          <button className={styles.secondaryButton} type="button" onClick={() => toggleStatus(account.id)}>{account.status === "actif" ? "Suspendre" : "Réactiver"}</button>
                          <button className={styles.dangerButton} type="button" onClick={() => remove(account)}>Supprimer</button>
                        </div></td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          ) : <p className={styles.empty}>Aucun compte à afficher.</p>}
          <p className={styles.adminLabel}>Connecté en tant qu’administrateur : {admin?.firstName ?? "Administrateur"}</p>
        </section>
      </section>
    </div>
  );
}
