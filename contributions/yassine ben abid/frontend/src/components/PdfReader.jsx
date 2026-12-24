import { useEffect, useRef, useState } from "react";
import * as pdfjs from "pdfjs-dist";
import styles from "../App.module.css";

pdfjs.GlobalWorkerOptions.workerSrc = new URL("pdfjs-dist/build/pdf.worker.min.mjs", import.meta.url).toString();

export default function PdfReader({ title, src }) {
  const canvasRef = useRef(null);
  const viewportRef = useRef(null);
  const [document, setDocument] = useState(null);
  const [pageNumber, setPageNumber] = useState(1);
  const [scale, setScale] = useState(1);
  const [effectiveScale, setEffectiveScale] = useState(1);
  const [fitToPage, setFitToPage] = useState(true);
  const [viewportSize, setViewportSize] = useState({ width: 0, height: 0 });
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  const [rendered, setRendered] = useState(false);

  useEffect(() => {
    const viewport = viewportRef.current;
    if (!viewport) return undefined;
    const observer = new ResizeObserver(([entry]) => {
      setViewportSize({ width: entry.contentRect.width, height: entry.contentRect.height });
    });
    observer.observe(viewport);
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError("");
    setDocument(null);
    setRendered(false);
    setPageNumber(1);
    setFitToPage(true);
    const controller = new AbortController();
    fetch(src, { signal: controller.signal }).then((response) => {
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      return response.arrayBuffer();
    }).then((data) => pdfjs.getDocument({ data }).promise).then((pdf) => {
      if (active) {
        setDocument(pdf);
        setLoading(false);
      }
    }).catch((loadError) => {
      if (active && loadError.name !== "AbortError") {
        setError("Impossible de charger ce PDF. Vérifiez que le serveur est démarré, puis réessayez.");
        setLoading(false);
      }
    });
    return () => {
      active = false;
      controller.abort();
    };
  }, [src]);

  useEffect(() => {
    if (!document || !canvasRef.current || !viewportSize.width || !viewportSize.height) return undefined;
    let cancelled = false;
    let renderTask;
    setRendered(false);
    document.getPage(pageNumber).then((page) => {
      if (cancelled) return;
      const canvas = canvasRef.current;
      const context = canvas.getContext("2d");
      const pageAtOne = page.getViewport({ scale: 1 });
      const renderScale = fitToPage
        ? Math.min((viewportSize.width - 36) / pageAtOne.width, (viewportSize.height - 36) / pageAtOne.height)
        : scale;
      setEffectiveScale(renderScale);
      const viewport = page.getViewport({ scale: renderScale });
      const ratio = window.devicePixelRatio || 1;
      canvas.width = Math.floor(viewport.width * ratio);
      canvas.height = Math.floor(viewport.height * ratio);
      canvas.style.width = `${viewport.width}px`;
      canvas.style.height = `${viewport.height}px`;
      renderTask = page.render({ canvasContext: context, viewport, transform: ratio !== 1 ? [ratio, 0, 0, ratio, 0, 0] : null });
      return renderTask.promise.then(() => {
        if (!cancelled) setRendered(true);
      });
    }).catch((renderError) => {
      if (renderError?.name !== "RenderingCancelledException" && !cancelled) {
        setError("Cette page du PDF n’a pas pu être affichée.");
      }
    });
    return () => {
      cancelled = true;
      renderTask?.cancel();
    };
  }, [document, pageNumber, scale, fitToPage, viewportSize]);

  return (
    <div className={styles.pdfReader}>
      <div className={styles.pdfToolbar} aria-label="Commandes de lecture PDF">
        <div className={styles.pdfToolbarTitle}><span aria-hidden="true">▤</span><strong>{title}</strong></div>
        <div className={styles.pdfControls}>
          <button type="button" aria-label="Page précédente" disabled={!document || pageNumber <= 1} onClick={() => setPageNumber((page) => Math.max(1, page - 1))}>‹</button>
          <span className={styles.pdfPageCount}>{document ? `${pageNumber} / ${document.numPages}` : "— / —"}</span>
          <button type="button" aria-label="Page suivante" disabled={!document || pageNumber >= document.numPages} onClick={() => setPageNumber((page) => Math.min(document.numPages, page + 1))}>›</button>
          <span className={styles.pdfControlDivider} />
          <button type="button" aria-label="Réduire le zoom" disabled={!document || effectiveScale <= 0.5} onClick={() => { setFitToPage(false); setScale(+(Math.max(0.5, effectiveScale - 0.1).toFixed(1))); }}>−</button>
          <span className={styles.pdfZoom}>{Math.round(effectiveScale * 100)}%</span>
          <button type="button" aria-label="Augmenter le zoom" disabled={!document || effectiveScale >= 2} onClick={() => { setFitToPage(false); setScale(+(Math.min(2, effectiveScale + 0.1).toFixed(1))); }}>＋</button>
          <button type="button" className={`${styles.pdfFitButton} ${fitToPage ? styles.pdfFitButtonActive : ""}`} aria-pressed={fitToPage} onClick={() => setFitToPage(true)}>Ajuster la page</button>
        </div>
        <a className={styles.pdfDownload} href={src} download aria-label="Télécharger le PDF" title="Télécharger le PDF">↓</a>
      </div>
      <div className={styles.pdfPageViewport} ref={viewportRef}>
        {(loading || (document && !rendered && !error)) && <p className={styles.pdfStatus}>Préparation de votre lecture…</p>}
        {error && <p className={styles.pdfStatus} role="alert">{error}</p>}
        {document && <canvas ref={canvasRef} className={`${styles.pdfPage} ${rendered ? styles.pdfPageVisible : ""}`} aria-label={`${title}, page ${pageNumber}`} />}
      </div>
    </div>
  );
}
