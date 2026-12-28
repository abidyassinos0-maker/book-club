import 'dart:typed_data';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;

  String get displayName => '$firstName $lastName'.trim();

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: (json['id'] as num?)?.toInt() ?? 0,
    firstName: json['prenom']?.toString() ?? '',
    lastName: json['nom']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    role: json['role']?.toString() ?? 'LECTEUR',
  );
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.role,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String address;
  final String city;
  final String state;
  final String role;

  String get displayName => '$firstName $lastName'.trim();

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: (json['id'] as num?)?.toInt() ?? 0,
    firstName: json['prenom']?.toString() ?? '',
    lastName: json['nom']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    address: json['adresse']?.toString() ?? '',
    city: json['ville']?.toString() ?? '',
    state: json['etat']?.toString() ?? '',
    role: json['role']?.toString() ?? '',
  );
}

class ManagedAccount {
  const ManagedAccount({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.status,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String status;

  String get displayName => '$firstName $lastName'.trim();

  factory ManagedAccount.fromJson(Map<String, dynamic> json) => ManagedAccount(
    id: (json['id'] as num?)?.toInt() ?? 0,
    firstName: json['prenom']?.toString() ?? '',
    lastName: json['nom']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    role: json['role']?.toString() ?? 'Lecteur',
    status: json['statut']?.toString().toLowerCase() ?? 'actif',
  );
}

class SubmittedBook {
  const SubmittedBook({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.coverUrl,
    required this.contentUrl,
    required this.pdfUrl,
    required this.submittedBy,
    required this.submittedAt,
  });

  final int id;
  final String title;
  final String author;
  final String description;
  final String? coverUrl;
  final String? contentUrl;
  final String? pdfUrl;
  final String submittedBy;
  final DateTime? submittedAt;

  factory SubmittedBook.fromJson(Map<String, dynamic> json, {String? baseUrl}) {
    final submitter =
        '${json['lecteurPrenom'] ?? ''} ${json['lecteurNom'] ?? ''}'.trim();
    return SubmittedBook(
      id: (json['livreId'] as num?)?.toInt() ?? 0,
      title: json['titre']?.toString() ?? '',
      author: json['auteur']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      coverUrl: _resolveUrl(json['couvertureUrl'], baseUrl),
      contentUrl: _resolveUrl(json['lienContenu'], baseUrl),
      pdfUrl: _resolveUrl(json['contenuPdfUrl'], baseUrl),
      submittedBy: submitter,
      submittedAt: DateTime.tryParse(json['dateSoumission']?.toString() ?? ''),
    );
  }
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.description = '',
    this.coverUrl,
    this.ownerName,
    this.validationStatus = 'VALIDE',
    this.contentUrl,
    this.pdfUrl,
  });

  final int id;
  final String title;
  final String author;
  final String description;
  final String? coverUrl;
  final String? ownerName;
  final String validationStatus;
  final String? contentUrl;
  final String? pdfUrl;

  factory Book.fromJson(Map<String, dynamic> json, {String? baseUrl}) {
    final firstName = json['lecteurPrenom']?.toString() ?? '';
    final lastName = json['lecteurNom']?.toString() ?? '';
    final owner = '$firstName $lastName'.trim();
    return Book(
      id: ((json['livreId'] ?? json['id']) as num).toInt(),
      title: json['titre']?.toString() ?? 'Livre sans titre',
      author: json['auteur']?.toString() ?? 'Auteur inconnu',
      description: json['description']?.toString() ?? '',
      coverUrl: _resolveUrl(json['couvertureUrl'], baseUrl),
      contentUrl: _resolveUrl(json['lienContenu'], baseUrl),
      pdfUrl: _resolveUrl(json['contenuPdfUrl'], baseUrl),
      ownerName: owner.isEmpty ? null : owner,
      validationStatus: json['statut']?.toString() ?? 'VALIDE',
    );
  }
}

enum ReadingStatus {
  aLire('A_LIRE', 'À lire'),
  enCours('EN_COURS', 'En cours'),
  termine('TERMINE', 'Terminé');

  const ReadingStatus(this.value, this.label);

  final String value;
  final String label;

  static ReadingStatus? fromValue(String? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return null;
  }
}

class BookAttachment {
  const BookAttachment(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

class BookDraft {
  const BookDraft({
    required this.title,
    required this.author,
    required this.description,
    this.contentUrl,
    this.cover,
    this.pdf,
  });

  final String title;
  final String author;
  final String description;
  final String? contentUrl;
  final BookAttachment? cover;
  final BookAttachment? pdf;

  Map<String, dynamic> toJson() => {
    'titre': title.trim(),
    'auteur': author.trim(),
    'description': description.trim(),
    'lienContenu': contentUrl?.trim().isEmpty == false
        ? contentUrl!.trim()
        : null,
  };
}

class BookReview {
  const BookReview({
    required this.id,
    required this.bookId,
    required this.readerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final int id;
  final int bookId;
  final String readerName;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  factory BookReview.fromJson(Map<String, dynamic> json) {
    final firstName = json['lecteurPrenom']?.toString() ?? '';
    final lastName = json['lecteurNom']?.toString() ?? '';
    return BookReview(
      id: (json['avisId'] as num?)?.toInt() ?? 0,
      bookId: (json['livreId'] as num?)?.toInt() ?? 0,
      readerName: '$firstName $lastName'.trim(),
      rating: (json['note'] as num?)?.toInt() ?? 0,
      comment: json['commentaire']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['dateCreation']?.toString() ?? ''),
    );
  }
}

class BookEvent {
  const BookEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startsAt,
    required this.endsAt,
    required this.location,
    required this.bookIds,
    required this.books,
  });

  final int id;
  final String title;
  final String description;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String location;
  final List<int> bookIds;
  final List<Book> books;

  factory BookEvent.fromJson(Map<String, dynamic> json, {String? baseUrl}) {
    final rawBooks = json['livres'];
    final books = rawBooks is List
        ? rawBooks
              .whereType<Map<String, dynamic>>()
              .map((book) => Book.fromJson(book, baseUrl: baseUrl))
              .toList(growable: false)
        : const <Book>[];
    final rawIds = json['livreIds'];
    final ids = rawIds is List
        ? rawIds
              .whereType<num>()
              .map((id) => id.toInt())
              .toList(growable: false)
        : books.map((book) => book.id).toList(growable: false);
    return BookEvent(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['titre']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      startsAt: DateTime.tryParse(json['date']?.toString() ?? ''),
      endsAt: DateTime.tryParse(json['dateFin']?.toString() ?? ''),
      location: json['lieu']?.toString() ?? '',
      bookIds: ids,
      books: books,
    );
  }
}

class BookEventDraft {
  const BookEventDraft({
    required this.title,
    required this.description,
    required this.startsAt,
    required this.endsAt,
    required this.location,
    required this.bookIds,
  });

  final String title;
  final String description;
  final DateTime startsAt;
  final DateTime endsAt;
  final String location;
  final Set<int> bookIds;
}

class FavoriteReader {
  const FavoriteReader({
    required this.readerId,
    required this.firstName,
    required this.lastName,
    this.addedAt,
  });

  final int readerId;
  final String firstName;
  final String lastName;
  final String? addedAt;

  String get displayName => '$firstName $lastName'.trim();

  factory FavoriteReader.fromJson(Map<String, dynamic> json) => FavoriteReader(
    readerId: (json['lecteurId'] as num).toInt(),
    firstName: json['prenom']?.toString() ?? '',
    lastName: json['nom']?.toString() ?? '',
    addedAt: json['dateAjout']?.toString(),
  );
}

class ReadingGroup {
  const ReadingGroup({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.isPrivate,
    required this.memberCount,
    required this.organizer,
    required this.isMember,
    required this.isOrganizer,
    this.invitationCode,
  });

  final int id;
  final String name;
  final String category;
  final String description;
  final bool isPrivate;
  final int memberCount;
  final String organizer;
  final bool isMember;
  final bool isOrganizer;
  final String? invitationCode;

  factory ReadingGroup.fromJson(Map<String, dynamic> json) => ReadingGroup(
    id: (json['id'] as num).toInt(),
    name: json['nom']?.toString() ?? '',
    category: json['categorie']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    isPrivate: json['prive'] == true,
    memberCount: (json['nombreMembres'] as num?)?.toInt() ?? 0,
    organizer: json['organisateur']?.toString() ?? '',
    isMember: json['membre'] == true,
    isOrganizer: json['organisateurCourant'] == true,
    invitationCode: _optionalString(json['codeInvitation']),
  );
}

class GroupMessage {
  const GroupMessage({
    required this.id,
    required this.author,
    required this.content,
    this.sentAt,
  });

  final int id;
  final String author;
  final String content;
  final String? sentAt;

  factory GroupMessage.fromJson(Map<String, dynamic> json) => GroupMessage(
    id: (json['id'] as num).toInt(),
    author: json['auteur']?.toString() ?? '',
    content: json['contenu']?.toString() ?? '',
    sentAt: json['dateEnvoi']?.toString(),
  );
}

class GroupMember {
  const GroupMember({
    required this.readerId,
    required this.name,
    required this.role,
  });

  final int readerId;
  final String name;
  final String role;

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
    readerId: (json['lecteurId'] as num).toInt(),
    name: json['nom']?.toString() ?? '',
    role: json['role']?.toString() ?? 'MEMBRE',
  );
}

String? _optionalString(dynamic value) {
  final result = value?.toString().trim();
  return result == null || result.isEmpty ? null : result;
}

String? _resolveUrl(dynamic value, String? baseUrl) {
  final raw = _optionalString(value);
  if (raw == null || baseUrl == null || baseUrl.isEmpty) return raw;
  final parsed = Uri.tryParse(raw);
  if (parsed != null && parsed.hasScheme) return raw;
  return Uri.parse(baseUrl).resolve(raw).toString();
}
