import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../widgets/managed_book_card.dart';
import 'book_form_screen.dart';
import 'book_detail_screen.dart';

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({required this.repository, super.key});

  final BookClubRepository repository;

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  List<Book> _books = [];
  Map<int, ReadingStatus> _statuses = {};
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        widget.repository.myBooks(),
        widget.repository.readingStatuses(),
      ]);
      if (mounted) {
        setState(() {
          _books = results[0];
          _statuses = results[1];
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit([Book? book]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            BookFormScreen(repository: widget.repository, book: book),
      ),
    );
    if (saved == true && mounted) {
      final text = book == null
          ? 'Livre soumis à validation.'
          : 'Livre modifié et soumis à validation.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      await _load();
    }
  }

  Future<void> _delete(Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer le livre ?'),
        content: Text('Confirmer la suppression de « ${book.title} » ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _change(
      () => widget.repository.deleteBook(book.id),
      'Livre supprimé.',
    );
  }

  Future<void> _setStatus(Book book, ReadingStatus status) async {
    await _change(
      () => widget.repository.setReadingStatus(book.id, status),
      'État de lecture enregistré.',
      afterSuccess: () => _statuses[book.id] = status,
    );
  }

  Future<void> _change(
    Future<void> Function() action,
    String success, {
    VoidCallback? afterSuccess,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) {
        afterSuccess?.call();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(success)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      await _load();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      heroTag: null,
      onPressed: _busy ? null : () => _edit(),
      backgroundColor: const Color(0xFF28766F),
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Ajouter un livre'),
    ),
    body: SafeArea(
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
                physics: const AlwaysScrollableScrollPhysics(),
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
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VOTRE COLLECTION',
                          style: TextStyle(
                            color: Color(0xFFFFD889),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Mes livres',
                          style: TextStyle(
                            color: Color(0xFFFFFCF6),
                            fontFamily: 'serif',
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Gérez vos publications et votre lecture.',
                          style: TextStyle(color: Color(0xFFE1EEE8)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_books.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(22),
                        child: Column(
                          children: [
                            Icon(
                              Icons.auto_stories_outlined,
                              size: 36,
                              color: Color(0xFF28766F),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Vous n’avez pas encore ajouté de livre.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    for (final book in _books)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: ManagedBookCard(
                          book: book,
                          readingStatus: _statuses[book.id],
                          onReadingStatusChanged:
                              book.validationStatus == 'VALIDE'
                              ? (status) => _setStatus(book, status)
                              : null,
                          onEdit: () => _edit(book),
                          onDelete: () => _delete(book),
                          onViewDetails: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(
                                book: book,
                                repository: widget.repository,
                              ),
                            ),
                          ),
                          busy: _busy,
                        ),
                      ),
                ],
              ),
            ),
    ),
  );
}
