import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    this.url,
    this.title = '',
    this.width = 68,
    this.height = 96,
    super.key,
  });

  final String? url;
  final String title;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(9),
    child: SizedBox(
      width: width,
      height: height,
      child: url == null
          ? _fallback()
          : Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(),
            ),
    ),
  );

  Widget _fallback() => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF28766F), Color(0xFF16324F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          title.isEmpty ? 'BOOK\nCLUB' : title,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFFFFCF6),
            fontFamily: 'serif',
            fontWeight: FontWeight.w700,
            fontSize: 11,
            height: 1.2,
          ),
        ),
      ),
    ),
  );
}
