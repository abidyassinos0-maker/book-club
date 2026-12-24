import styles from "./GuestGate.module.css";

/** Explains why a visitor action needs an account, without leaving the catalogue. */
export default function GuestGate({ open, onClose, onRegister }) {
  if (!open) return null;

  return (
    <div className={styles.backdrop} onMouseDown={(event) => {
      if (event.target === event.currentTarget) onClose();
    }}>
      <section className={styles.dialog} role="dialog" aria-modal="true" aria-labelledby="guest-gate-title">
        <button className={styles.close} type="button" onClick={onClose} aria-label="Fermer">×</button>
        <span className={styles.icon} aria-hidden="true">▣</span>
        <p className={styles.eyebrow}>BOOK CLUB</p>
        <h2 id="guest-gate-title">Rejoignez la communauté</h2>
        <p>Inscrivez-vous pour utiliser cette fonctionnalité. Vous pourrez ensuite gérer vos livres et vos favoris.</p>
        <div className={styles.actions}>
          <button className={styles.primary} type="button" onClick={onRegister}>S’inscrire / Se connecter</button>
          <button className={styles.secondary} type="button" onClick={onClose}>Retourner au catalogue</button>
        </div>
      </section>
    </div>
  );
}
