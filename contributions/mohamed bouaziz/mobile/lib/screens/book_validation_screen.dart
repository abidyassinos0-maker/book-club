import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/book_cover.dart';

class BookValidationScreen extends StatefulWidget {
  const BookValidationScreen({required this.repository, super.key});

  final BookClubRepository repository;

  @override
  State<BookValidationScreen> createState() => _BookValidationScreenState();
}

class _BookValidationScreenState extends State<BookValidationScreen> {
  List<SubmittedBook> _books = const [];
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
      final books = await widget.repository.booksAwaitingValidation();
      if (mounted) setState(() => _books = books);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _act(SubmittedBook book, {required bool approve}) async {
    setState(() => _busy.add(book.id));
    try {
      if (approve) {
        await widget.repository.approveBook(book.id);
      } else {
        await widget.repository.rejectBook(book.id);
      }
      if (mounted) {
        setState(
          () => _books = _books
              .where((item) => item.id != book.id)
              .toList(growable: false),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              approve
                  ? 'Livre validé et publié dans le catalogue.'
                  : 'Livre refusé.',
            ),
          ),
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

  Future<void> _open(String? value) async {
    if (value == null) return;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir ce contenu.')),
        );
      }
    }
  }

  String _date(DateTime? value) {
    if (value == null) return 'Date non renseignée';
    final local = value.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: RefreshIndicator(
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
                  'À découvrir, puis valider.',
                  style: TextStyle(
                    color: BookClubTheme.ivory,
                    fontFamily: 'serif',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Examinez les propositions avant leur arrivée dans la bibliothèque.',
                  style: TextStyle(color: Color(0xFFE1EEE8)),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: BookClubTheme.ivory.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '${_books.length} en attente',
                    style: const TextStyle(
                      color: BookClubTheme.ivory,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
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
                padding: EdgeInsets.all(26),
                child: Column(
                  children: [
                    Icon(Icons.task_alt, size: 38, color: BookClubTheme.teal),
                    SizedBox(height: 9),
                    Text(
                      'Tout est à jour.',
                      style: TextStyle(
                        color: BookClubTheme.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Aucun livre n’attend votre validation.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF65736F)),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final book in _books)
              Card(
                margin: const EdgeInsets.only(bottom: 11),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BookCover(
                            url: book.coverUrl,
                            title: book.title,
                            width: 60,
                            height: 84,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontFamily: 'serif',
                                        color: BookClubTheme.navy,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'par ${book.author}',
                                  style: const TextStyle(
                                    color: Color(0xFF65736F),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Proposé par ${book.submittedBy.isEmpty ? 'un lecteur' : book.submittedBy}',
                                  style: const TextStyle(
                                    color: BookClubTheme.teal,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Soumis le ${_date(book.submittedAt)}',
                                  style: const TextStyle(
                                    color: Color(0xFF7B8781),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (book.description.isNotEmpty) ...[
                        const SizedBox(height: 11),
                        Text(
                          book.description,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF46534F),
                            height: 1.4,
                          ),
                        ),
                      ],
                      if (book.contentUrl != null || book.pdfUrl != null) ...[
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 4,
                          children: [
                            if (book.contentUrl != null)
                              TextButton.icon(
                                onPressed: () => _open(book.contentUrl),
                                icon: const Icon(Icons.open_in_new, size: 17),
                                label: const Text('Lien du livre'),
                              ),
                            if (book.pdfUrl != null)
                              TextButton.icon(
                                onPressed: () => _open(book.pdfUrl),
                                icon: const Icon(
                                  Icons.picture_as_pdf_outlined,
                                  size: 17,
                                ),
                                label: const Text('Examiner le PDF'),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy.contains(book.id)
                                  ? null
                                  : () => _act(book, approve: false),
                              icon: const Icon(Icons.close),
                              label: const Text('Refuser'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFB14B3F),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _busy.contains(book.id)
                                  ? null
                                  : () => _act(book, approve: true),
                              icon: const Icon(Icons.check),
                              label: const Text('Valider'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    ),
  );
}
