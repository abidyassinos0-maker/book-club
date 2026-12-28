# Backend — Mohamed Aziz Sahbenni

Snapshots for BOOK-32 / US-14, BOOK-35 / US-18, and BOOK-38 / US-11.

- Events: `EvenementController`, `EvenementService`, `EvenementRepository`, `Evenement`, and `EvenementDto` implement public listing and administrator create/update/delete.
- Associated event books: `LivreRepository`, `Livre`, `StatutLivre`, and `LivreCatalogueDto` support event book selection and response data.
- Review changes: `AvisController`, `AvisService`, `AvisRepository`, `Avis`, `AvisDto`, and `AvisRequest` support reviewing, editing, and deleting personal reviews.
- Shared reader/account models and validation exception are included as dependencies.

The original package layout is preserved under `src/main/java/tn/isgb/bookclub`. These are snapshots, not a standalone Maven project; the running backend uses originals under `D:\BOOK club pro max`.
