import 'package:flutter/material.dart';

import '../services/book_club_repository.dart';
import '../models/book_club_models.dart';

class GroupEditorScreen extends StatefulWidget {
  const GroupEditorScreen({
    required this.repository,
    this.initialGroup,
    super.key,
  });

  final BookClubRepository repository;
  final ReadingGroup? initialGroup;

  @override
  State<GroupEditorScreen> createState() => _GroupEditorScreenState();
}

class _GroupEditorScreenState extends State<GroupEditorScreen> {
  static const _categories = [
    'Roman',
    'Fantasy',
    'Science-fiction',
    'Policier',
    'Classique',
    'Jeunesse',
    'Poésie',
    'BD & manga',
  ];

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialGroup?.name);
  late final _description = TextEditingController(
    text: widget.initialGroup?.description,
  );
  late String _category = widget.initialGroup?.category ?? _categories.first;
  late bool _private = widget.initialGroup?.isPrivate ?? false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final existing = widget.initialGroup;
      final saved = existing == null
          ? await widget.repository.createGroup(
              name: _name.text,
              category: _category,
              description: _description.text,
              isPrivate: _private,
            )
          : await widget.repository.updateGroup(
              existing.id,
              name: _name.text,
              category: _category,
              description: _description.text,
              isPrivate: _private,
            );
      if (mounted) Navigator.pop(context, saved);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.initialGroup == null ? 'Créer un groupe' : 'Modifier le groupe',
      ),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const Text(
              'Un espace accueillant pour lire et échanger ensemble.',
              style: TextStyle(color: Color(0xFF65736F)),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _name,
              maxLength: 100,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nom du groupe',
                hintText: 'Ex. Les lecteurs de polar',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Le nom est obligatoire.'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: _categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              minLines: 4,
              maxLines: 6,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
                hintText: 'Présentez le groupe et ses lectures…',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'La description est obligatoire.'
                  : null,
            ),
            const SizedBox(height: 6),
            Card(
              child: SwitchListTile.adaptive(
                value: _private,
                onChanged: (value) => setState(() => _private = value),
                secondary: Icon(
                  _private ? Icons.lock_outline : Icons.public,
                  color: const Color(0xFF28766F),
                ),
                title: const Text('Groupe privé'),
                subtitle: Text(
                  _private
                      ? 'Les lecteurs rejoignent avec un code d’invitation.'
                      : 'Les lecteurs peuvent rejoindre directement.',
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: Color(0xFFB13F3F))),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(_busy ? 'Enregistrement…' : 'Enregistrer'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
