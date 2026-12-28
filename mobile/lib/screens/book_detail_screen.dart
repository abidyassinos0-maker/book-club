import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/book_cover.dart';
import 'book_reader_screen.dart';
import 'book_reviews_screen.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({
    required this.book,
    required this.repository,
    this.canReview = true,
    super.key,
  });

  final Book book;
  final BookClubRepository repository;
  final bool canReview;

  Future<void> _openLink(BuildContext context) async {
    final raw = book.contentUrl;
    if (raw == null || raw.trim().isEmpty) return;
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir ce lien.')),
        );
      }
    }
  }

  void _read(BuildContext context) {
    final pdfUrl = book.pdfUrl;
    if (pdfUrl == null || pdfUrl.isEmpty) return;
    Navigator.of(context)
        .push(_softRoute(BookReaderScreen(book: book, pdfUrl: pdfUrl)));
  }

  @override
  Widget build(BuildContext context) {
    final hasPdf = book.pdfUrl?.isNotEmpty == true;
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du livre')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [BookClubTheme.navy, BookClubTheme.teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'book-cover-${book.id}',
                  child: BookCover(
                    url: book.coverUrl,
                    title: book.title,
                    width: 92,
                    height: 132,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'UN LIVRE DE LA COMMUNAUTÉ',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Color(0xFFFFD889),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const _WinterSparkle(),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.title,
                        style: const TextStyle(
                          color: BookClubTheme.ivory,
                          fontFamily: 'serif',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'par ${book.author}',
                        style: const TextStyle(color: Color(0xFFE1EEE8)),
                      ),
                      if (book.ownerName != null) ...[
                        const SizedBox(height: 11),
                        _InfoPill(text: 'Partagé par ${book.ownerName}'),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'À propos de ce livre',
                    style: TextStyle(
                      color: BookClubTheme.navy,
                      fontFamily: 'serif',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.description.isEmpty
                        ? 'Aucune description disponible.'
                        : book.description,
                    style: const TextStyle(
                      color: Color(0xFF596762),
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (hasPdf)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _read(context),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Text('Lire dans Book Club'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    )
                  else if (book.contentUrl?.isNotEmpty == true)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _openLink(context),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Ouvrir le lien du livre'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    )
                  else
                    const _InfoPill(
                      text: 'Le contenu numérique n’est pas disponible pour ce livre.',
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8EFEC),
                child: Icon(Icons.rate_review_outlined),
              ),
              title: const Text(
                'Notes et avis',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Lire les impressions et noter ce livre'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                _softRoute(
                  BookReviewsScreen(
                    book: book,
                    repository: repository,
                    canReview: canReview,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xFFEEF3EA),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: BookClubTheme.teal,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _WinterSparkle extends StatefulWidget {
  const _WinterSparkle();

  @override
  State<_WinterSparkle> createState() => _WinterSparkleState();
}

class _WinterSparkleState extends State<_WinterSparkle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _twinkle,
    builder: (context, child) => Opacity(
      opacity: .48 + (_twinkle.value * .52),
      child: Transform.scale(scale: .88 + (_twinkle.value * .18), child: child),
    ),
    child: const Icon(
      Icons.auto_awesome_rounded,
      color: Color(0xFFFFD889),
      size: 17,
    ),
  );
}

Route<void> _softRoute(Widget page) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 300),
  reverseTransitionDuration: const Duration(milliseconds: 220),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, .035),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
  ),
);
