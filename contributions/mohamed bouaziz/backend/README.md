# Backend — Mohamed Bouaziz

Snapshots for BOOK-34 / US-17 and BOOK-36 / US-09.

- Submitted-book validation: `LivreValidationController`, `LivreValidationService`, `LivreRepository`, `LivreSoumisDto`, and `StatutLivre`.
- Rating a book: `AvisController`, `AvisService`, `AvisRepository`, `Avis`, `AvisRequest`, and `AvisDto`.
- Shared book/account model files and `LivreGestionService` are included because the validation controller and services rely on them.

The original package layout is preserved under `src/main/java/tn/isgb/bookclub`. These are snapshots, not a standalone Maven project; the running backend uses originals under `D:\BOOK club pro max`.
