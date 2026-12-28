import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import 'book_cover.dart';
import 'reading_status_selector.dart';

class ManagedBookCard extends StatelessWidget {
  const ManagedBookCard({
    required this.book,
    this.readingStatus,
    this.onReadingStatusChanged,
    this.onEdit,
    this.onDelete,
    this.onViewDetails,
    this.busy = false,
    super.key,
  });

  final Book book;
  final ReadingStatus? readingStatus;
  final ValueChanged<ReadingStatus>? onReadingStatusChanged;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onViewDetails;
  final bool busy;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(url: book.coverUrl, title: book.title),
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
                    if (book.description.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        book.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF596762),
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 9),
                    _ValidationBadge(status: book.validationStatus),
                  ],
                ),
              ),
            ],
          ),
          if (onReadingStatusChanged != null) ...[
            const SizedBox(height: 12),
            ReadingStatusSelector(
              bookId: book.id,
              value: readingStatus ?? ReadingStatus.aLire,
              busy: busy,
              onChanged: onReadingStatusChanged!,
            ),
          ],
          if (onEdit != null || onDelete != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                if (onEdit != null)
                  TextButton.icon(
                    onPressed: busy ? null : onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Modifier'),
                  ),
                if (onDelete != null)
                  TextButton.icon(
                    onPressed: busy ? null : onDelete,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Supprimer'),
                  ),
              ],
            ),
          ],
          if (onViewDetails != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onViewDetails,
                icon: const Icon(Icons.auto_stories_outlined, size: 18),
                label: const Text('Plus de détails'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _ValidationBadge extends StatelessWidget {
  const _ValidationBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'EN_ATTENTE' => ('En attente', const Color(0xFF9A6A1F)),
      'REFUSE' => ('Refusé', const Color(0xFFB14B3F)),
      _ => ('Publié', const Color(0xFF28776F)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
