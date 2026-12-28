import 'package:flutter/material.dart';

import '../services/book_club_repository.dart';
import '../models/book_club_models.dart';
import '../widgets/book_card.dart';
import 'book_form_screen.dart';
import 'book_reviews_screen.dart';
import 'book_detail_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({
    required this.repository,
    this.canReview = true,
    super.key,
  });

  final BookClubRepository repository;
  final bool canReview;

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();
  List<Book> _books = [];
  Set<int> _favoriteIds = {};
  Map<int, ReadingStatus> _readingStatuses = {};
  final Set<int> _busyIds = {};
  final Set<int> _statusBusyIds = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final booksFuture = widget.repository.catalogue();
      final favoritesFuture = widget.repository.favorites();
      final statusesFuture = widget.repository.readingStatuses();
      await Future.wait<Object?>([
        booksFuture,
        favoritesFuture,
        statusesFuture,
      ]);
      final books = await booksFuture;
      final favorites = await favoritesFuture;
      final statuses = await statusesFuture;
      if (!mounted) return;
      setState(() {
        _books = books;
        _favoriteIds = favorites.map<int>((book) => book.id).toSet();
        _readingStatuses = statuses;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _setReadingStatus(Book book, ReadingStatus status) async {
    if (_statusBusyIds.contains(book.id)) return;
    setState(() => _statusBusyIds.add(book.id));
    try {
      await widget.repository.setReadingStatus(book.id, status);
      if (mounted) setState(() => _readingStatuses[book.id] = status);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _statusBusyIds.remove(book.id));
    }
  }

  Future<void> _toggleFavorite(Book book) async {
    if (_busyIds.contains(book.id)) return;
    final wasFavorite = _favoriteIds.contains(book.id);
    setState(() {
      _busyIds.add(book.id);
      if (wasFavorite) {
        _favoriteIds.remove(book.id);
      } else {
        _favoriteIds.add(book.id);
      }
    });
    try {
      if (wasFavorite) {
        await widget.repository.removeFavorite(book.id);
      } else {
        await widget.repository.addFavorite(book.id);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (wasFavorite) {
          _favoriteIds.add(book.id);
        } else {
          _favoriteIds.remove(book.id);
        }
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busyIds.remove(book.id));
    }
  }

  Future<void> _addBook() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BookFormScreen(repository: widget.repository),
      ),
    );
    if (saved != true || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Livre soumis à validation.')));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final visible = _books
        .where((book) {
          return query.isEmpty ||
              book.title.toLowerCase().contains(query) ||
              book.author.toLowerCase().contains(query);
        })
        .toList(growable: false);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF16324F), Color(0xFF28766F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'LA BIBLIOTHÈQUE DE LA COMMUNAUTÉ',
                  style: TextStyle(
                    color: Color(0xFFFFD889),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Une histoire à découvrir.',
                  style: TextStyle(
                    fontFamily: 'serif',
                    color: Color(0xFFFFFCF6),
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_books.length} livre${_books.length == 1 ? '' : 's'} partagé${_books.length == 1 ? '' : 's'} par les lecteurs',
                  style: const TextStyle(color: Color(0xFFE1EEE8)),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _addBook,
                  icon: const Icon(Icons.add, size: 19),
                  label: const Text('Ajouter un livre'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFFCF6),
                    side: const BorderSide(color: Color(0x99FFFFF6)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Rechercher un titre ou un auteur',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 55),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            _ErrorNotice(message: _error!, onRetry: _load)
          else if (visible.isEmpty)
            const _EmptyNotice(
              icon: Icons.auto_stories_outlined,
              title: 'Aucun livre trouvé',
              message: 'Essayez un autre titre ou auteur.',
            )
          else ...[
            Text(
              'À parcourir',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'serif',
                fontWeight: FontWeight.w700,
                color: const Color(0xFF16324F),
              ),
            ),
            const SizedBox(height: 10),
            for (final book in visible) ...[
              BookCard(
                book: book,
                isFavorite: _favoriteIds.contains(book.id),
                onFavorite: () => _toggleFavorite(book),
                readingStatus: _readingStatuses[book.id],
                onReadingStatusChanged: book.validationStatus == 'VALIDE'
                    ? (status) => _setReadingStatus(book, status)
                    : null,
                statusBusy: _statusBusyIds.contains(book.id),
                onViewReviews: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BookReviewsScreen(
                      book: book,
                      repository: widget.repository,
                      canReview: widget.canReview,
                    ),
                  ),
                ),
                onViewDetails: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BookDetailScreen(
                      book: book,
                      repository: widget.repository,
                      canReview: widget.canReview,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: Color(0xFF28766F),
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    ),
  );
}

class _EmptyNotice extends StatelessWidget {
  const _EmptyNotice({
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
          Icon(icon, color: const Color(0xFF28766F), size: 34),
          const SizedBox(height: 10),
          Text(
            title,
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
