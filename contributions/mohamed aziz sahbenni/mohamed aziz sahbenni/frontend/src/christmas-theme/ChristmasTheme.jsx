import styles from "./ChristmasTheme.module.css";

function isHolidaySeason(date = new Date()) {
  const year = date.getFullYear();
  const start = new Date(year, 11, 22, 0, 0, 0, 0);
  const end = new Date(year + 1, 0, 2, 0, 0, 0, 0);
  const nextSeasonStart = new Date(year + 1, 11, 22, 0, 0, 0, 0);
  const nextSeasonEnd = new Date(year + 2, 0, 2, 0, 0, 0, 0);

  return (date >= start && date < end) || (date >= nextSeasonStart && date < nextSeasonEnd);
}

export default function ChristmasTheme({ children }) {
  if (!isHolidaySeason()) return children;

  return (
    <div className={styles.seasonalTheme} data-seasonal-theme="winter">
      <div className={styles.ribbon} role="status">
        <span className={styles.sparkle} aria-hidden="true">✦</span>
        <span><strong>Les fêtes chez Book Club</strong> · Célébrons la lecture ensemble jusqu’au 1er janvier</span>
        <span className={styles.sparkle} aria-hidden="true">✦</span>
      </div>
      {children}
    </div>
  );
}

