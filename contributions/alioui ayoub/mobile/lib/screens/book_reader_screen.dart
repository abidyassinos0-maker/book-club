import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/book_club_models.dart';
import '../theme/app_theme.dart';

class BookReaderScreen extends StatefulWidget {
  const BookReaderScreen({required this.book, required this.pdfUrl, super.key});

  final Book book;
  final String pdfUrl;

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  static const _readerChannel = MethodChannel('book_club/pdf_reader');

  int _page = 0;
  int _pageCount = 0;
  bool _loading = true;
  bool _nightPage = false;
  Uint8List? _pageImage;
  String? _error;
  String? _localPdfPath;

  @override
  void initState() {
    super.initState();
    _openBook();
  }

  Future<void> _openBook() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (!Platform.isAndroid) {
        throw UnsupportedError(
          'La lecture PDF intégrée est disponible sur Android.',
        );
      }
      final response = await http
          .get(Uri.parse(widget.pdfUrl))
          .timeout(const Duration(minutes: 2));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Le PDF n’a pas pu être téléchargé (${response.statusCode}).',
        );
      }
      final tempDirectory = await Directory.systemTemp.createTemp('book-club-');
      final file = File(
        '${tempDirectory.path}${Platform.pathSeparator}book.pdf',
      );
      await file.writeAsBytes(response.bodyBytes, flush: true);
      _localPdfPath = file.path;
      final count = await _readerChannel.invokeMethod<int>(
        'openPdf',
        file.path,
      );
      if (count == null || count < 1) {
        throw Exception('Ce PDF ne contient aucune page.');
      }
      _pageCount = count;
      await _loadPage(0);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadPage(int page) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final width =
          (MediaQuery.sizeOf(context).width *
                  MediaQuery.devicePixelRatioOf(context))
              .round()
              .clamp(720, 1800);
      final bytes = await _readerChannel.invokeMethod<Uint8List>(
        'renderPage',
        <String, int>{'page': page, 'width': width},
      );
      if (bytes == null || bytes.isEmpty) {
        throw Exception('Impossible de dessiner cette page.');
      }
      if (mounted) {
        setState(() {
          _page = page;
          _pageImage = bytes;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _turnPage(int delta) async {
    final target = (_page + delta).clamp(0, _pageCount - 1);
    if (target != _page && !_loading) await _loadPage(target);
  }

  @override
  void dispose() {
    _readerChannel.invokeMethod<void>('closePdf').catchError((_) {});
    final path = _localPdfPath;
    if (path != null) {
      File(path).delete().catchError((_) => File(path));
      Directory(File(path).parent.path)
          .delete(recursive: true)
          .catchError((_) => Directory(File(path).parent.path));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.book.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      actions: [
        IconButton(
          tooltip: _nightPage
              ? 'Fond de lecture clair'
              : 'Fond de lecture sombre',
          onPressed: () => setState(() => _nightPage = !_nightPage),
          icon: Icon(
            _nightPage ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    ),
    body: Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(12, 2, 12, 10),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE6E0D5)),
          ),
          child: Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: BookClubTheme.teal),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  widget.book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: BookClubTheme.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Page précédente',
                visualDensity: VisualDensity.compact,
                onPressed: _page > 0 && !_loading ? () => _turnPage(-1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(
                '${_pageCount == 0 ? 0 : _page + 1} / ${_pageCount == 0 ? '—' : _pageCount}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                tooltip: 'Page suivante',
                visualDensity: VisualDensity.compact,
                onPressed: _pageCount > 0 && _page < _pageCount - 1 && !_loading
                    ? () => _turnPage(1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            width: double.infinity,
            color: _nightPage
                ? const Color(0xFF182321)
                : const Color(0xFFE8EEF1),
            child: _error != null
                ? _ReaderError(message: _error!, onRetry: _openBook)
                : _pageImage == null
                ? const _ReaderLoader()
                : Stack(
                    children: [
                      Positioned.fill(
                        child: InteractiveViewer(
                          minScale: 1,
                          maxScale: 4,
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: Image.memory(
                                _pageImage!,
                                key: ValueKey(_page),
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_loading)
                        const Positioned.fill(
                          child: ColoredBox(
                            color: Color(0x55000000),
                            child: Center(child: CircularProgressIndicator()),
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

class _ReaderLoader extends StatelessWidget {
  const _ReaderLoader();

  @override
  Widget build(BuildContext context) => const Center(
    child: Card(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Préparation de votre lecture…'),
          ],
        ),
      ),
    ),
  );
}

class _ReaderError extends StatelessWidget {
  const _ReaderError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Card(
      margin: const EdgeInsets.all(22),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.picture_as_pdf_outlined,
              size: 38,
              color: BookClubTheme.teal,
            ),
            const SizedBox(height: 10),
            const Text(
              'Le livre ne peut pas être chargé pour le moment.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF65736F), fontSize: 12),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    ),
  );
}
