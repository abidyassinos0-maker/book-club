import 'package:flutter/material.dart';

import '../models/book_club_models.dart';

class ReadingStatusSelector extends StatelessWidget {
  const ReadingStatusSelector({
    required this.bookId,
    required this.value,
    required this.onChanged,
    this.busy = false,
    this.compact = false,
    super.key,
  });

  final int bookId;
  final ReadingStatus value;
  final ValueChanged<ReadingStatus> onChanged;
  final bool busy;
  final bool compact;

  ({Color background, Color foreground, Color dot}) get _colors =>
      switch (value) {
        ReadingStatus.aLire => (
          background: const Color(0xFFE8EDF0),
          foreground: const Color(0xFF53635E),
          dot: const Color(0xFF87959A),
        ),
        ReadingStatus.enCours => (
          background: const Color(0xFFE4F3E7),
          foreground: const Color(0xFF267747),
          dot: const Color(0xFF35A060),
        ),
        ReadingStatus.termine => (
          background: const Color(0xFFFBE8E6),
          foreground: const Color(0xFFB5413D),
          dot: const Color(0xFFD95650),
        ),
      };

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return DropdownButtonFormField<ReadingStatus>(
      key: ValueKey('reading-status-$bookId-${value.value}'),
      initialValue: value,
      isExpanded: true,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: colors.foreground),
      decoration: InputDecoration(
        labelText: compact ? null : 'État de lecture',
        isDense: true,
        filled: true,
        fillColor: colors.background,
        contentPadding: EdgeInsets.symmetric(
          horizontal: compact ? 11 : 12,
          vertical: compact ? 3 : 9,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: colors.dot.withValues(alpha: .22)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: colors.dot, width: 1.4),
        ),
      ),
      selectedItemBuilder: (context) => ReadingStatus.values
          .map((status) => _StatusLabel(status: status, compact: compact))
          .toList(growable: false),
      items: ReadingStatus.values
          .map(
            (status) => DropdownMenuItem(
              value: status,
              child: _StatusLabel(status: status, compact: compact),
            ),
          )
          .toList(growable: false),
      onChanged: busy
          ? null
          : (status) {
              if (status != null) onChanged(status);
            },
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status, required this.compact});

  final ReadingStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ReadingStatus.aLire => const Color(0xFF87959A),
      ReadingStatus.enCours => const Color(0xFF35A060),
      ReadingStatus.termine => const Color(0xFFD95650),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            status.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: switch (status) {
                ReadingStatus.aLire => const Color(0xFF53635E),
                ReadingStatus.enCours => const Color(0xFF267747),
                ReadingStatus.termine => const Color(0xFFB5413D),
              },
              fontWeight: FontWeight.w700,
              fontSize: compact ? 13 : null,
            ),
          ),
        ),
      ],
    );
  }
}
