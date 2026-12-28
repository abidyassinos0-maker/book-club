import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_client.dart';
import '../models/book_club_models.dart';

class BookClubRepository {
  BookClubRepository(this._api);

  final ApiClient _api;

  Future<AuthUser> signIn(String email, String password) async {
    final result = await _api.post(
      '/api/auth/login',
      body: {'email': email.trim(), 'motDePasse': password},
    ) as Map<String, dynamic>;
    return _acceptAuthResult(result);
  }

  Future<AuthUser> registerReader({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String address = '',
    String city = '',
    String state = '',
  }) async {
    final result = await _api.post(
      '/api/auth/register',
      body: {
        'prenom': firstName.trim(),
        'nom': lastName.trim(),
        'email': email.trim(),
        'motDePasse': password,
        'adresse': address.trim(),
        'ville': city.trim(),
        'etat': state.trim(),
      },
    ) as Map<String, dynamic>;
    return _acceptAuthResult(result);
  }

  AuthUser _acceptAuthResult(Map<String, dynamic> result) {
    final token = result['accessToken']?.toString();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Le serveur n’a pas renvoyé de jeton de connexion.',
      );
    }
    _api.accessToken = token;
    return AuthUser.fromJson(result['utilisateur'] as Map<String, dynamic>);
  }

  void signOut() => _api.accessToken = null;

  Future<UserProfile> profile() async => UserProfile.fromJson(
    await _api.get('/api/users/me') as Map<String, dynamic>,
  );

  Future<UserProfile> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String address,
    required String city,
    required String state,
  }) async => UserProfile.fromJson(
    await _api.put(
      '/api/users/me',
      body: {
        'prenom': firstName.trim(),
        'nom': lastName.trim(),
        'email': email.trim(),
        'adresse': address.trim(),
        'ville': city.trim(),
        'etat': state.trim(),
      },
    ) as Map<String, dynamic>,
  );

  Future<List<ManagedAccount>> accounts() async =>
      _asList(await _api.get('/api/users'))
          .map(ManagedAccount.fromJson)
          .toList(growable: false);

  Future<ManagedAccount> toggleAccountStatus(int accountId) async =>
      ManagedAccount.fromJson(
        await _api.patch('/api/users/$accountId/statut')
            as Map<String, dynamic>,
      );

  Future<void> deleteAccount(int accountId) async {
    await _api.delete('/api/users/$accountId');
  }

  Future<List<SubmittedBook>> booksAwaitingValidation() async =>
      _asList(await _api.get('/api/admin/livres/en-attente'))
          .map((json) => SubmittedBook.fromJson(json, baseUrl: _api.baseUrl))
          .toList();

  Future<void> approveBook(int bookId) async {
    await _api.patch('/api/admin/livres/$bookId/valider');
  }

  Future<void> rejectBook(int bookId) async {
    await _api.patch('/api/admin/livres/$bookId/refuser');
  }

  Future<List<Book>> catalogue() async =>
      _asList(await _api.get('/api/livres'))
          .map((json) => Book.fromJson(json, baseUrl: _api.baseUrl))
          .toList(growable: false);

  Future<List<Book>> myBooks() async =>
      _asList(await _api.get('/api/lecteurs/me/livres'))
          .map((json) => Book.fromJson(json, baseUrl: _api.baseUrl))
          .toList(growable: false);

  Future<Map<int, ReadingStatus>> readingStatuses() async {
    final result = <int, ReadingStatus>{};
    for (final json in _asList(
      await _api.get('/api/lecteurs/me/statuts-lecture'),
    )) {
      final id = (json['livreId'] as num?)?.toInt();
      final status = ReadingStatus.fromValue(json['statut']?.toString());
      if (id != null && status != null) result[id] = status;
    }
    return result;
  }

  Future<void> createBook(BookDraft draft) =>
      _saveBook('/api/lecteurs/me/livres', 'POST', draft);

  Future<void> updateBook(int bookId, BookDraft draft) =>
      _saveBook('/api/lecteurs/me/livres/$bookId', 'PUT', draft);

  Future<void> _saveBook(String path, String method, BookDraft draft) async {
    if (draft.cover == null && draft.pdf == null) {
      if (method == 'POST') {
        await _api.post(path, body: draft.toJson());
      } else {
        await _api.put(path, body: draft.toJson());
      }
      return;
    }

    final request =
        http.MultipartRequest(method, Uri.parse('${_api.baseUrl}$path'))
          ..files.add(
            http.MultipartFile.fromString(
              'livre',
              jsonEncode(draft.toJson()),
              contentType: MediaType('application', 'json'),
            ),
          );
    if (draft.cover case final cover?) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'couverture',
          cover.bytes,
          filename: cover.name,
          contentType: MediaType('image', _imageSubtype(cover.name)),
        ),
      );
    }
    if (draft.pdf case final pdf?) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'contenuPdf',
          pdf.bytes,
          filename: pdf.name,
          contentType: MediaType('application', 'pdf'),
        ),
      );
    }
    await _api.sendMultipart(request);
  }

  String _imageSubtype(String name) {
    final extension = name.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'jpeg',
      'png' => 'png',
      'webp' => 'webp',
      _ => throw const ApiException('Format de couverture non pris en charge.'),
    };
  }

  Future<void> deleteBook(int bookId) async {
    await _api.delete('/api/lecteurs/me/livres/$bookId');
  }

  Future<void> deleteBookAsAdmin(int bookId) async {
    await _api.delete('/api/admin/livres/$bookId');
  }

  Future<void> setReadingStatus(int bookId, ReadingStatus status) async {
    await _api.put(
      '/api/lecteurs/me/livres/$bookId/statut-lecture',
      body: {'statut': status.value},
    );
  }

  Future<List<Book>> favorites() async =>
      _asList(await _api.get('/api/lecteurs/me/favoris'))
          .map((json) => Book.fromJson(json, baseUrl: _api.baseUrl))
          .toList(growable: false);

  Future<void> addFavorite(int bookId) async {
    await _api.post('/api/lecteurs/me/favoris/$bookId');
  }

  Future<void> removeFavorite(int bookId) async {
    await _api.delete('/api/lecteurs/me/favoris/$bookId');
  }

  Future<List<BookReview>> reviewsForBook(int bookId) async =>
      _asList(await _api.get('/api/livres/$bookId/avis'))
          .map(BookReview.fromJson)
          .toList(growable: false);

  Future<List<BookReview>> myReviews() async =>
      _asList(await _api.get('/api/lecteurs/me/avis'))
          .map(BookReview.fromJson)
          .toList(growable: false);

  Future<void> updateReview({
    required int reviewId,
    required int rating,
    required String comment,
  }) async {
    await _api.put(
      '/api/lecteurs/me/avis/$reviewId',
      body: {'note': rating, 'commentaire': comment.trim()},
    );
  }

  Future<void> deleteReview(int reviewId) async {
    await _api.delete('/api/lecteurs/me/avis/$reviewId');
  }

  Future<BookReview> publishReview({
    required int bookId,
    required int rating,
    required String comment,
  }) async => BookReview.fromJson(
    await _api.post(
      '/api/livres/$bookId/avis',
      body: {'note': rating, 'commentaire': comment.trim()},
    ) as Map<String, dynamic>,
  );

  Future<List<BookEvent>> events({bool includePastForAdmin = false}) async =>
      _asList(
            await _api.get(
              includePastForAdmin ? '/api/admin/evenements' : '/api/evenements',
            ),
          )
          .map((json) => BookEvent.fromJson(json, baseUrl: _api.baseUrl))
          .toList(growable: false);

  Future<void> saveEvent({
    BookEvent? event,
    required BookEventDraft draft,
  }) async {
    final body = {
      'titre': draft.title.trim(),
      'description': draft.description.trim(),
      'date': _localDateTime(draft.startsAt),
      'dateFin': _localDateTime(draft.endsAt),
      'lieu': draft.location.trim(),
      'livreIds': draft.bookIds.toList(growable: false),
    };
    if (event == null) {
      await _api.post('/api/admin/evenements', body: body);
    } else {
      await _api.put('/api/admin/evenements/${event.id}', body: body);
    }
  }

  Future<void> deleteEvent(int eventId) async {
    await _api.delete('/api/admin/evenements/$eventId');
  }

  String _localDateTime(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}T${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}:00';

  Future<List<FavoriteReader>> readersWhoFavorited(int bookId) async => _asList(
    await _api.get('/api/lecteurs/me/livres/$bookId/favoris/lecteurs'),
  ).map(FavoriteReader.fromJson).toList(growable: false);

  Future<List<ReadingGroup>> groups() async =>
      _asList(await _api.get('/api/groupes'))
          .map(ReadingGroup.fromJson)
          .toList(growable: false);

  Future<ReadingGroup> createGroup({
    required String name,
    required String category,
    required String description,
    required bool isPrivate,
  }) async => ReadingGroup.fromJson(
    await _api.post(
      '/api/groupes',
      body: _groupBody(name, category, description, isPrivate),
    ) as Map<String, dynamic>,
  );

  Future<ReadingGroup> updateGroup(
    int groupId, {
    required String name,
    required String category,
    required String description,
    required bool isPrivate,
  }) async => ReadingGroup.fromJson(
    await _api.put(
      '/api/groupes/$groupId',
      body: _groupBody(name, category, description, isPrivate),
    ) as Map<String, dynamic>,
  );

  Future<void> deleteGroup(int groupId) async {
    await _api.delete('/api/groupes/$groupId');
  }

  Future<ReadingGroup> joinGroup(int groupId, {String? code}) async =>
      ReadingGroup.fromJson(
        await _api.post(
          '/api/groupes/$groupId/rejoindre',
          query: code == null || code.trim().isEmpty
              ? null
              : {'code': code.trim()},
        ) as Map<String, dynamic>,
      );

  Future<ReadingGroup> joinByInvitationCode(String code) async =>
      ReadingGroup.fromJson(
        await _api.post(
          '/api/groupes/invitation/${Uri.encodeComponent(code.trim())}',
        ) as Map<String, dynamic>,
      );

  Future<List<GroupMessage>> messages(int groupId) async =>
      _asList(await _api.get('/api/groupes/$groupId/messages'))
          .map(GroupMessage.fromJson)
          .toList(growable: false);

  Future<GroupMessage> sendMessage(int groupId, String content) async =>
      GroupMessage.fromJson(
        await _api.post(
          '/api/groupes/$groupId/messages',
          body: {'contenu': content.trim()},
        ) as Map<String, dynamic>,
      );

  Future<List<GroupMember>> members(int groupId) async =>
      _asList(await _api.get('/api/groupes/$groupId/membres'))
          .map(GroupMember.fromJson)
          .toList(growable: false);

  Future<void> inviteMember(int groupId, String email) async {
    await _api.post(
      '/api/groupes/$groupId/invitations',
      query: {'email': email.trim()},
    );
  }

  Future<void> removeMember(int groupId, int readerId) async {
    await _api.delete('/api/groupes/$groupId/membres/$readerId');
  }

  Future<void> leaveGroup(int groupId) async {
    await _api.delete('/api/groupes/$groupId/membres/me');
  }

  Map<String, dynamic> _groupBody(
    String name,
    String category,
    String description,
    bool isPrivate,
  ) => {
    'nom': name.trim(),
    'categorie': category.trim(),
    'description': description.trim(),
    'prive': isPrivate,
  };

  List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().toList(growable: false);
  }
}
