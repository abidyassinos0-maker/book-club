import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';
import 'event_form_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({
    required this.repository,
    required this.isAdmin,
    super.key,
  });

  final BookClubRepository repository;
  final bool isAdmin;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<BookEvent> _events = const [];
  bool _loading = true;
  bool _managing = false;
  String? _error;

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
      final events = await widget.repository.events(
        includePastForAdmin: widget.isAdmin && _managing,
      );
      if (mounted) setState(() => _events = events);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([BookEvent? event]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            EventFormScreen(repository: widget.repository, event: event),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _delete(BookEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet événement ?'),
        content: Text('« ${event.title} » sera retiré de la liste.'),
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
    try {
      await widget.repository.deleteEvent(event.id);
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  String _date(DateTime? value) {
    if (value == null) return 'Date à confirmer';
    final local = value.toLocal();
    const months = [
      'janv.',
      'févr.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'déc.',
    ];
    return '${local.day} ${months[local.month - 1]} ${local.year} · ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: widget.isAdmin && _managing
        ? FloatingActionButton.extended(
            heroTag: null,
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
            label: const Text('Créer'),
          )
        : null,
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 96),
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
                Text(
                  _managing ? 'ESPACE ORGANISATEUR' : 'RENDEZ-VOUS DE LECTURE',
                  style: const TextStyle(
                    color: Color(0xFFFFD889),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _managing ? 'Les événements du club' : 'À lire ensemble.',
                  style: const TextStyle(
                    color: BookClubTheme.ivory,
                    fontFamily: 'serif',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _managing
                      ? 'Créez et mettez à jour les rendez-vous.'
                      : 'Rencontres, lectures et livres à découvrir.',
                  style: const TextStyle(color: Color(0xFFE1EEE8)),
                ),
              ],
            ),
          ),
          if (widget.isAdmin) ...[
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.event_available_outlined),
                  label: Text('À venir'),
                ),
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.edit_calendar_outlined),
                  label: Text('Gérer'),
                ),
              ],
              selected: {_managing},
              onSelectionChanged: (selection) {
                setState(() => _managing = selection.single);
                _load();
              },
            ),
          ],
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
          else if (_events.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.event_busy_outlined,
                      size: 38,
                      color: BookClubTheme.teal,
                    ),
                    const SizedBox(height: 9),
                    Text(
                      _managing
                          ? 'Aucun événement pour le moment.'
                          : 'Aucun événement à venir.',
                    ),
                    if (_managing)
                      TextButton.icon(
                        onPressed: () => _openForm(),
                        icon: const Icon(Icons.add),
                        label: const Text('Créer un événement'),
                      ),
                  ],
                ),
              ),
            )
          else
            for (final event in _events)
              Card(
                margin: const EdgeInsets.only(bottom: 11),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 48,
                            decoration: BoxDecoration(
                              color: BookClubTheme.teal.withValues(alpha: .10),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_outlined,
                              color: BookClubTheme.teal,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontFamily: 'serif',
                                        color: BookClubTheme.navy,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _date(event.startsAt),
                                  style: const TextStyle(
                                    color: BookClubTheme.teal,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (event.location.isNotEmpty)
                                  Text(
                                    event.location,
                                    style: const TextStyle(
                                      color: Color(0xFF65736F),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_managing)
                            PopupMenuButton<String>(
                              onSelected: (action) => action == 'edit'
                                  ? _openForm(event)
                                  : _delete(event),
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Modifier'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Supprimer'),
                                ),
                              ],
                            ),
                        ],
                      ),
                      if (event.description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          event.description,
                          style: const TextStyle(
                            color: Color(0xFF46534F),
                            height: 1.4,
                          ),
                        ),
                      ],
                      if (event.books.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Lectures associées',
                          style: TextStyle(
                            color: BookClubTheme.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        for (final book in event.books)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.menu_book_outlined,
                              color: BookClubTheme.teal,
                            ),
                            title: Text(book.title),
                            subtitle: Text(book.author),
                            trailing:
                                book.pdfUrl == null && book.contentUrl == null
                                ? null
                                : const Icon(
                                    Icons.open_in_new,
                                    color: BookClubTheme.teal,
                                  ),
                            onTap:
                                book.pdfUrl == null && book.contentUrl == null
                                ? null
                                : () async {
                                    final uri = Uri.tryParse(
                                      book.pdfUrl ?? book.contentUrl!,
                                    );
                                    if (uri == null ||
                                        !await launchUrl(
                                          uri,
                                          mode: LaunchMode.externalApplication,
                                        )) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Impossible d’ouvrir ce contenu.',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                          ),
                      ],
                    ],
                  ),
                ),
              ),
        ],
      ),
    ),
  );
}
