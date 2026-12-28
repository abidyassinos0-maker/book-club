import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import 'book_cover.dart';
import 'reading_status_selector.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    required this.book,
    this.isFavorite = false,
    this.onFavorite,
    this.readingStatus,
    this.onReadingStatusChanged,
    this.onViewReviews,
    this.onViewDetails,
    this.statusBusy = false,
    this.trailing,
    super.key,
  });

  final Book book;
  final bool isFavorite;
  final VoidCallback? onFavorite;
  final ReadingStatus? readingStatus;
  final ValueChanged<ReadingStatus>? onReadingStatusChanged;
  final VoidCallback? onViewReviews;
  final VoidCallback? onViewDetails;
  final bool statusBusy;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'book-cover-${book.id}',
            child: BookCover(url: book.coverUrl, title: book.title),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    color: Color(0xFF16324F),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  book.author,
                  style: const TextStyle(color: Color(0xFF65736F)),
                ),
                if (book.ownerName != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    'Partagé par ${book.ownerName}',
                    style: const TextStyle(
                      color: Color(0xFF28766F),
                      fontSize: 12,
                    ),
                  ),
                ],
                if (book.description.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    book.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF596762),
                      fontSize: 12,
                    ),
                  ),
                ],
                if (onReadingStatusChanged != null) ...[
                  const SizedBox(height: 8),
                  ReadingStatusSelector(
                    bookId: book.id,
                    value: readingStatus ?? ReadingStatus.aLire,
                    compact: true,
                    busy: statusBusy,
                    onChanged: onReadingStatusChanged!,
                  ),
                ],
                if (onViewReviews != null) ...[
                  const SizedBox(height: 5),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onViewReviews,
                      icon: const Icon(Icons.rate_review_outlined, size: 17),
                      label: const Text('Notes et avis'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ],
                if (onViewDetails != null) ...[
                  const SizedBox(height: 2),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onViewDetails,
                      icon: const Icon(Icons.auto_stories_outlined, size: 17),
                      label: const Text('Plus de détails'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onFavorite != null)
            IconButton(
              tooltip: isFavorite
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
              onPressed: onFavorite,
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite
                    ? const Color(0xFFB64D4B)
                    : const Color(0xFF28766F),
              ),
            ),
          ?trailing,
        ],
      ),
    ),
  );
}
