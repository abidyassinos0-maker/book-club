import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({required this.repository, this.event, super.key});

  final BookClubRepository repository;
  final BookEvent? event;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.event?.title ?? '');
  late final _place = TextEditingController(text: widget.event?.location ?? '');
  late final _description = TextEditingController(
    text: widget.event?.description ?? '',
  );
  DateTime? _startsAt;
  DateTime? _endsAt;
  final Set<int> _bookIds = {};
  List<Book> _books = const [];
  bool _loadingBooks = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _startsAt = widget.event?.startsAt;
    _endsAt = widget.event?.endsAt;
    _bookIds.addAll(widget.event?.bookIds ?? const <int>[]);
    _loadBooks();
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    try {
      final books = await widget.repository.catalogue();
      if (mounted) setState(() => _books = books);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _loadingBooks = false);
    }
  }

  Future<DateTime?> _pickDateTime(DateTime? current) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: current == null
          ? const TimeOfDay(hour: 18, minute: 0)
          : TimeOfDay.fromDateTime(current),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String _displayDate(DateTime? value) {
    if (value == null) return 'Choisir la date et l’heure';
    return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year} à ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_startsAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisissez la date de début.')),
      );
      return;
    }
    final end = _endsAt ?? _startsAt!;
    if (end.isBefore(_startsAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La fin ne peut pas précéder le début.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.repository.saveEvent(
        event: widget.event,
        draft: BookEventDraft(
          title: _title.text,
          description: _description.text,
          startsAt: _startsAt!,
          endsAt: end,
          location: _place.text,
          bookIds: _bookIds,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Ce champ est obligatoire.' : null;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.event == null ? 'Créer un événement' : 'Modifier l’événement',
      ),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 180,
              decoration: const InputDecoration(labelText: 'Titre'),
              validator: _required,
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.calendar_month_outlined,
                      color: BookClubTheme.teal,
                    ),
                    title: const Text('Début'),
                    subtitle: Text(_displayDate(_startsAt)),
                    onTap: () async {
                      final picked = await _pickDateTime(_startsAt);
                      if (picked != null) setState(() => _startsAt = picked);
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(
                      Icons.event_available_outlined,
                      color: BookClubTheme.teal,
                    ),
                    title: const Text('Fin / disponibilité des livres'),
                    subtitle: Text(_displayDate(_endsAt)),
                    trailing: _endsAt == null
                        ? null
                        : IconButton(
                            tooltip: 'Effacer',
                            onPressed: () => setState(() => _endsAt = null),
                            icon: const Icon(Icons.close),
                          ),
                    onTap: () async {
                      final picked = await _pickDateTime(_endsAt ?? _startsAt);
                      if (picked != null) setState(() => _endsAt = picked);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _place,
              maxLength: 240,
              decoration: const InputDecoration(
                labelText: 'Lieu ou lien en ligne',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              validator: _required,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _description,
              maxLength: 2000,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: _required,
            ),
            const SizedBox(height: 18),
            Text(
              'Livres associés',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFamily: 'serif',
                color: BookClubTheme.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_bookIds.length} sélectionné${_bookIds.length == 1 ? '' : 's'}',
              style: const TextStyle(color: BookClubTheme.teal),
            ),
            const SizedBox(height: 8),
            if (_loadingBooks)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_books.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aucun livre disponible.'),
                ),
              )
            else
              for (final book in _books)
                Card(
                  margin: const EdgeInsets.only(bottom: 7),
                  child: CheckboxListTile(
                    value: _bookIds.contains(book.id),
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    activeColor: BookClubTheme.teal,
                    onChanged: (selected) => setState(
                      () => selected == true
                          ? _bookIds.add(book.id)
                          : _bookIds.remove(book.id),
                    ),
                  ),
                ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(
                _saving ? 'Enregistrement…' : 'Enregistrer l’événement',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
