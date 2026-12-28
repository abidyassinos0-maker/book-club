import 'package:flutter/material.dart';

import '../services/book_club_repository.dart';
import '../models/book_club_models.dart';
import '../widgets/book_card.dart';
import 'book_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({required this.repository, super.key});

  final BookClubRepository repository;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  int _view = 0;
  List<Book> _favorites = [];
  List<Book> _myBooks = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final values = await Future.wait([
        widget.repository.favorites(),
        widget.repository.myBooks(),
      ]);
      if (!mounted) return;
      setState(() {
        _favorites = values[0];
        _myBooks = values[1];
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _removeFavorite(Book book) async {
    try {
      await widget.repository.removeFavorite(book.id);
      if (mounted) {
        setState(() => _favorites.removeWhere((item) => item.id == book.id));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _showReaders(Book book) async {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ReadersSheet(
        book: book,
        loadReaders: () => widget.repository.readersWhoFavorited(book.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
      children: [
        const Text(
          'Gardez près de vous les livres qui vous ont marqué.',
          style: TextStyle(color: Color(0xFF65736F), fontSize: 14),
        ),
        const SizedBox(height: 15),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Mes favoris')),
            ButtonSegment(value: 1, label: Text('Mes livres')),
          ],
          selected: {_view},
          onSelectionChanged: (selection) =>
              setState(() => _view = selection.first),
        ),
        const SizedBox(height: 14),
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(top: 50),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          _InlineNotice(message: _error!, onRetry: _load)
        else if (_view == 0)
          _favorites.isEmpty
              ? const _CollectionEmpty(
                  icon: Icons.favorite_border,
                  title: 'Votre collection commence ici',
                  message:
                      'Ajoutez un livre aux favoris depuis la bibliothèque.',
                )
              : Column(
                  children: [
                    for (final book in _favorites) ...[
                      BookCard(
                        book: book,
                        isFavorite: true,
                        onFavorite: () => _removeFavorite(book),
                        onViewDetails: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BookDetailScreen(
                              book: book,
                              repository: widget.repository,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                )
        else
          _myBooks.isEmpty
              ? const _CollectionEmpty(
                  icon: Icons.library_books_outlined,
                  title: 'Pas encore de livres partagés',
                  message: 'Les lecteurs qui ajoutent vos livres aux favoris apparaîtront ici.',
                )
              : Column(
                  children: [
                    for (final book in _myBooks) ...[
                      BookCard(
                        book: book,
                        onViewDetails: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BookDetailScreen(
                              book: book,
                              repository: widget.repository,
                            ),
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Voir les lecteurs intéressés',
                          onPressed: () => _showReaders(book),
                          icon: const Icon(
                            Icons.people_alt_outlined,
                            color: Color(0xFF28766F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
      ],
    ),
  );
}

class _ReadersSheet extends StatefulWidget {
  const _ReadersSheet({required this.book, required this.loadReaders});

  final Book book;
  final Future<List<FavoriteReader>> Function() loadReaders;

  @override
  State<_ReadersSheet> createState() => _ReadersSheetState();
}

class _ReadersSheetState extends State<_ReadersSheet> {
  late final Future<List<FavoriteReader>> _readers = widget.loadReaders();

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lecteurs intéressés',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontFamily: 'serif', fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              widget.book.title,
              style: const TextStyle(color: Color(0xFF65736F)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<FavoriteReader>>(
                future: _readers,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final readers = snapshot.data ?? const [];
                  if (readers.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aucun lecteur ne l’a encore ajouté aux favoris.',
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: readers.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final reader = readers[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE8F1ED),
                          child: Text(
                            reader.firstName.isEmpty
                                ? 'L'
                                : reader.firstName.characters.first
                                      .toUpperCase(),
                            style: const TextStyle(color: Color(0xFF28766F)),
                          ),
                        ),
                        title: Text(reader.displayName),
                        subtitle: reader.addedAt == null
                            ? null
                            : Text('Ajouté le ${reader.addedAt}'),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CollectionEmpty extends StatelessWidget {
  const _CollectionEmpty({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFD4A454), size: 38),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF65736F)),
          ),
        ],
      ),
    ),
  );
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    ),
  );
}
