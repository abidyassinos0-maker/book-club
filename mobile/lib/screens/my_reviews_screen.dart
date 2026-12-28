import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({required this.repository, super.key});

  final BookClubRepository repository;

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  List<BookReview> _reviews = const [];
  Map<int, String> _bookTitles = const {};
  bool _loading = true;
  String? _error;
  final Set<int> _busyIds = {};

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
      final reviewsFuture = widget.repository.myReviews();
      final booksFuture = widget.repository.catalogue();
      final myBooksFuture = widget.repository.myBooks();
      await Future.wait<Object?>([reviewsFuture, booksFuture, myBooksFuture]);
      final reviews = await reviewsFuture;
      final books = await booksFuture;
      final myBooks = await myBooksFuture;
      if (!mounted) return;
      setState(() {
        _reviews = reviews;
        _bookTitles = {
          for (final book in books) book.id: book.title,
          for (final book in myBooks) book.id: book.title,
        };
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit(BookReview review) async {
    var rating = review.rating.clamp(1, 5);
    final controller = TextEditingController(text: review.comment);
    final result = await showDialog<({int rating, String comment})>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Modifier mon avis'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Votre note'),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var value = 1; value <= 5; value++)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: '$value sur 5',
                      onPressed: () => setDialogState(() => rating = value),
                      icon: Icon(
                        value <= rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: BookClubTheme.gold,
                        size: 30,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: controller,
                maxLength: 1000,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Commentaire (facultatif)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, (
                rating: rating,
                comment: controller.text,
              )),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result == null) return;
    setState(() => _busyIds.add(review.id));
    try {
      await widget.repository.updateReview(
        reviewId: review.id,
        rating: result.rating,
        comment: result.comment,
      );
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busyIds.remove(review.id));
    }
  }

  Future<void> _delete(BookReview review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet avis ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busyIds.add(review.id));
    try {
      await widget.repository.deleteReview(review.id);
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busyIds.remove(review.id));
    }
  }

  String _date(DateTime? date) {
    if (date == null) return '';
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  Widget _stars(int rating) => Row(
    children: [
      for (var star = 1; star <= 5; star++)
        Icon(
          star <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
          color: BookClubTheme.gold,
          size: 21,
        ),
      const SizedBox(width: 5),
      Text(
        '$rating/5',
        style: const TextStyle(
          color: Color(0xFF65736F),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [BookClubTheme.navy, BookClubTheme.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'VOTRE CARNET DE LECTURE',
                style: TextStyle(
                  color: Color(0xFFFFD889),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Mes avis',
                style: TextStyle(
                  color: BookClubTheme.ivory,
                  fontFamily: 'serif',
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Vos notes, au même endroit.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(0xFFE1EEE8), fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!_loading && _error == null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EFEC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_outlined,
                  color: BookClubTheme.teal,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _reviews.isEmpty
                        ? 'Partagez votre première impression depuis la page d’un livre.'
                        : '${_reviews.length} ${_reviews.length == 1 ? 'avis publié' : 'avis publiés'} par vous',
                    style: const TextStyle(
                      color: BookClubTheme.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(top: 52),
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
        else if (_reviews.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    size: 38,
                    color: BookClubTheme.teal,
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Vous n’avez pas encore publié d’avis.',
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Quand vous partagerez une note, vous pourrez la modifier ici.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF65736F)),
                  ),
                ],
              ),
            ),
          )
        else
          for (final review in _reviews)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8EFEC),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: BookClubTheme.teal,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _bookTitles[review.bookId] ??
                                'Livre #${review.bookId}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontFamily: 'serif',
                                  color: BookClubTheme.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _stars(review.rating),
                    if (review.comment.trim().isNotEmpty) ...[
                      const SizedBox(height: 9),
                      Text(
                        review.comment,
                        style: const TextStyle(
                          color: Color(0xFF46534F),
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (review.createdAt != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Publié le ${_date(review.createdAt)}',
                        style: const TextStyle(
                          color: Color(0xFF7B8781),
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (_busyIds.contains(review.id))
                          const Padding(
                            padding: EdgeInsets.all(10),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        else ...[
                          TextButton.icon(
                            onPressed: () => _edit(review),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Modifier'),
                          ),
                          TextButton.icon(
                            onPressed: () => _delete(review),
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Supprimer'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    ),
  );
}
