export function utilisateurVersProfil(utilisateur) {
  return {
    id: utilisateur.id,
    firstName: utilisateur.prenom,
    lastName: utilisateur.nom,
    email: utilisateur.email,
    address: utilisateur.adresse ?? "",
    city: utilisateur.ville ?? "",
    state: utilisateur.etat ?? "",
    role: utilisateur.role === "ADMIN" || utilisateur.role === "Administrateur"
      ? "ADMIN"
      : "LECTEUR",
  };
}

export function convertirLivre(livre, isMine, user, statusOverride) {
  const title = livre.titre;
  const author = livre.auteur;
  const coverTone = ["blue", "gold", "sage", "teal"][Number(livre.id ?? livre.livreId) % 4];
  const coverColor = { blue: "#315fae", gold: "#bd793d", sage: "#47765d", teal: "#17848a" }[coverTone];
  const status = statusOverride ?? livre.statut ?? "VALIDE";
  const submitter = livre.lecteurPrenom
    ? `${livre.lecteurPrenom} ${livre.lecteurNom ?? ""}`.trim()
    : user ? `${user.firstName} ${user.lastName}`.trim() : author;

  return {
    id: livre.id ?? livre.livreId,
    title,
    author,
    description: livre.description,
    submittedBy: submitter,
    submittedAt: livre.dateSoumission ? new Date(livre.dateSoumission).toLocaleDateString("fr-FR") : "Date non renseignée",
    status,
    isMine,
    isFavorite: false,
    cover: title?.slice(0, 2).toUpperCase() ?? "LI",
    coverUrl: livre.couvertureUrl ?? null,
    contentUrl: livre.lienContenu ?? null,
    pdfUrl: livre.contenuPdfUrl ?? null,
    coverTone,
    color: coverColor,
    rating: Number(livre.noteMoyenne ?? 0) > 0 ? Number(livre.noteMoyenne).toLocaleString("fr-FR", { maximumFractionDigits: 1 }) : "—",
    reviewCount: Number(livre.nombreAvis ?? 0),
    readers: [],
    coverGradient: { from: "#78566d", to: "#3d2942" },
  };
}
