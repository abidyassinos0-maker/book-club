import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/book_cover.dart';

class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({required this.repository, super.key});

  final BookClubRepository repository;

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  List<Book> _books = const [];
  bool _loading = true;
  String? _error;
  final Set<int> _busy = {};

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
      final books = await widget.repository.catalogue();
      if (mounted) setState(() => _books = books);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce livre ?'),
        content: Text('« ${book.title} » sera retiré du catalogue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy.add(book.id));
    try {
      await widget.repository.deleteBookAsAdmin(book.id);
      if (mounted) {
        setState(
          () => _books = _books
              .where((item) => item.id != book.id)
              .toList(growable: false),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Livre supprimé du catalogue.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(book.id));
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [BookClubTheme.navy, BookClubTheme.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ESPACE ADMINISTRATEUR',
                style: TextStyle(
                  color: Color(0xFFFFD889),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gérer les livres',
                style: TextStyle(
                  color: BookClubTheme.ivory,
                  fontFamily: 'serif',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Consultez le catalogue publié et retirez un ouvrage si nécessaire.',
                style: TextStyle(color: Color(0xFFE1EEE8)),
              ),
              const SizedBox(height: 12),
              Text(
                '${_books.length} livre${_books.length == 1 ? '' : 's'} publié${_books.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: BookClubTheme.ivory,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(top: 45),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  TextButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          )
        else if (_books.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aucun livre publié dans le catalogue.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          for (final book in _books)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BookCover(url: book.coverUrl, title: book.title),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: BookClubTheme.navy,
                              fontFamily: 'serif',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('par ${book.author}'),
                          if (book.ownerName?.isNotEmpty == true) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Proposé par ${book.ownerName}',
                              style: const TextStyle(
                                color: BookClubTheme.teal,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Supprimer du catalogue',
                      onPressed: _busy.contains(book.id)
                          ? null
                          : () => _delete(book),
                      icon: _busy.contains(book.id)
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.delete_outline,
                              color: Color(0xFFB64D4B),
                            ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    ),
  );
}
