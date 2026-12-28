import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../widgets/book_cover.dart';

class BookReviewsScreen extends StatefulWidget {
  const BookReviewsScreen({
    required this.book,
    required this.repository,
    this.canReview = true,
    super.key,
  });

  final Book book;
  final BookClubRepository repository;
  final bool canReview;

  @override
  State<BookReviewsScreen> createState() => _BookReviewsScreenState();
}

class _BookReviewsScreenState extends State<BookReviewsScreen> {
  List<BookReview> _reviews = const [];
  bool _loading = true;
  String? _error;
  String? _reviewError;
  BookReview? _myReview;
  int _selectedRating = 0;
  bool _publishing = false;
  final _comment = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reviewsFuture = widget.repository.reviewsForBook(widget.book.id);
      final mineFuture = widget.canReview
          ? widget.repository.myReviews()
          : Future.value(const <BookReview>[]);
      await Future.wait<Object?>([reviewsFuture, mineFuture]);
      final reviews = await reviewsFuture;
      final mine = await mineFuture;
      final myReview = mine
          .where((review) => review.bookId == widget.book.id)
          .firstOrNull;
      if (!mounted) return;
      setState(() {
        _reviews = reviews;
        _myReview = myReview;
        _selectedRating = myReview?.rating ?? 0;
        _comment.text = myReview?.comment ?? '';
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _publish() async {
    if (_selectedRating == 0 || _publishing || _myReview != null) return;
    setState(() {
      _publishing = true;
      _reviewError = null;
    });
    try {
      await widget.repository.publishReview(
        bookId: widget.book.id,
        rating: _selectedRating,
        comment: _comment.text,
      );
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Votre avis a été publié.')),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _reviewError = error.toString());
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  double get _average => _reviews.isEmpty
      ? 0
      : _reviews.fold<int>(0, (sum, review) => sum + review.rating) /
            _reviews.length;

  String _date(DateTime? date) {
    if (date == null) return '';
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  Widget _reviewComposer() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EFEC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.rate_review_outlined,
                  color: Color(0xFF28766F),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _myReview == null
                          ? 'Votre avis'
                          : 'Votre avis est publié',
                      style: const TextStyle(
                        color: Color(0xFF16324F),
                        fontFamily: 'serif',
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      _myReview == null
                          ? 'Une note et quelques mots aideront les lecteurs.'
                          : 'Vous pouvez le modifier depuis Mes avis.',
                      style: const TextStyle(
                        color: Color(0xFF65736F),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Votre note',
            style: TextStyle(
              color: Color(0xFF53635E),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 2,
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  tooltip: '$star sur 5',
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(5),
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                  onPressed: _myReview != null || _publishing
                      ? null
                      : () => setState(() => _selectedRating = star),
                  icon: Icon(
                    star <= _selectedRating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFD4A454),
                    size: 29,
                  ),
                ),
            ],
          ),
          TextField(
            controller: _comment,
            enabled: _myReview == null && !_publishing,
            maxLength: 1000,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Votre commentaire (facultatif)',
              hintText: 'Qu’avez-vous pensé de ce livre ?',
              alignLabelWithHint: true,
            ),
          ),
          if (_reviewError != null) ...[
            const SizedBox(height: 8),
            Text(
              _reviewError!,
              style: const TextStyle(color: Color(0xFFB13F3F)),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed:
                  _myReview != null || _selectedRating == 0 || _publishing
                  ? null
                  : _publish,
              icon: _publishing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _myReview == null
                          ? Icons.send_rounded
                          : Icons.check_rounded,
                    ),
              label: Text(
                _myReview != null
                    ? 'Avis déjà publié'
                    : _publishing
                    ? 'Publication…'
                    : 'Publier mon avis',
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notes et avis')),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF16324F), Color(0xFF28766F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                BookCover(
                  url: widget.book.coverUrl,
                  title: widget.book.title,
                  width: 58,
                  height: 82,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFFCF6),
                          fontFamily: 'serif',
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE1EEE8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _loading
                            ? 'Chargement des avis…'
                            : _reviews.isEmpty
                            ? 'Pas encore de note'
                            : '${_average.toStringAsFixed(1).replaceAll('.', ',')} / 5  ·  ${_reviews.length} avis',
                        style: const TextStyle(
                          color: Color(0xFFFFD889),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (widget.canReview && !_loading) ...[
            const SizedBox(height: 13),
            _reviewComposer(),
          ],
          const SizedBox(height: 19),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ce qu’en pensent les lecteurs',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF16324F),
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!_loading && _reviews.isNotEmpty)
                Text(
                  '${_reviews.length}',
                  style: const TextStyle(
                    color: Color(0xFF65736F),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (_error != null)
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
          else if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_reviews.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                child: Column(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 34,
                      color: Color(0xFF28766F),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Aucun avis pour le moment.',
                      style: TextStyle(
                        color: Color(0xFF16324F),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Soyez le premier à partager votre lecture.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF65736F)),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final review in _reviews)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: const Color(0xFFE1EEE8),
                              child: Text(
                                review.readerName.isEmpty
                                    ? 'L'
                                    : review.readerName.characters.first
                                          .toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF16324F),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                review.readerName.isEmpty
                                    ? 'Lecteur Book Club'
                                    : review.readerName,
                                style: const TextStyle(
                                  color: Color(0xFF16324F),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              _date(review.createdAt),
                              style: const TextStyle(
                                color: Color(0xFF7B8781),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (var star = 1; star <= 5; star++)
                              Icon(
                                star <= review.rating
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: const Color(0xFFD4A454),
                                size: 19,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              '${review.rating}/5',
                              style: const TextStyle(
                                color: Color(0xFF65736F),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        if (review.comment.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            review.comment,
                            style: const TextStyle(
                              color: Color(0xFF46534F),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    ),
  );
}
