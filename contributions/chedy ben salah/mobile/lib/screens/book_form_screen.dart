import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';

class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key, required this.repository, this.book});

  final BookClubRepository repository;
  final Book? book;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.book?.title ?? '');
  late final _author = TextEditingController(text: widget.book?.author ?? '');
  late final _description = TextEditingController(
    text: widget.book?.description ?? '',
  );
  late final _link = TextEditingController(text: widget.book?.contentUrl ?? '');
  BookAttachment? _cover;
  BookAttachment? _pdf;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _description.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool cover}) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: cover ? ['jpg', 'jpeg', 'png', 'webp'] : ['pdf'],
      );
      if (files.isEmpty) return;
      final file = files.single;
      final limit = cover ? 4 * 1024 * 1024 : 50 * 1024 * 1024;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty || bytes.lengthInBytes > limit) {
        throw Exception(
          cover
              ? 'Choisis une image de 4 Mo maximum.'
              : 'Choisis un PDF de 50 Mo maximum.',
        );
      }
      final attachment = BookAttachment(file.name, bytes);
      if (!mounted) return;
      setState(() {
        if (cover) {
          _cover = attachment;
        } else {
          _pdf = attachment;
        }
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final draft = BookDraft(
      title: _title.text,
      author: _author.text,
      description: _description.text,
      contentUrl: _link.text,
      cover: _cover,
      pdf: _pdf,
    );
    try {
      if (widget.book == null) {
        await widget.repository.createBook(draft);
      } else {
        await widget.repository.updateBook(widget.book!.id, draft);
      }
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

  String? _required(String? value, {int min = 1}) =>
      (value ?? '').trim().length < min
      ? 'Saisis au moins $min caractère(s).'
      : null;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.book == null ? 'Ajouter un livre' : 'Modifier le livre',
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Le livre sera soumis à validation.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _title,
                maxLength: 200,
                decoration: const InputDecoration(labelText: 'Titre'),
                validator: _required,
              ),
              TextFormField(
                controller: _author,
                maxLength: 150,
                decoration: const InputDecoration(labelText: 'Auteur'),
                validator: _required,
              ),
              TextFormField(
                controller: _description,
                maxLength: 2000,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => _required(value, min: 5),
              ),
              TextFormField(
                controller: _link,
                maxLength: 2048,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Lien de contenu (facultatif)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final uri = Uri.tryParse(value.trim());
                  return uri == null ||
                          !['http', 'https'].contains(uri.scheme) ||
                          uri.host.isEmpty
                      ? 'Saisis une URL http ou https valide.'
                      : null;
                },
              ),
              OutlinedButton.icon(
                onPressed: _saving ? null : () => _pick(cover: true),
                icon: const Icon(Icons.image_outlined),
                label: Text(
                  _cover?.name ??
                      (widget.book?.coverUrl == null
                          ? 'Choisir une couverture'
                          : 'Couverture actuelle · remplacer'),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _saving ? null : () => _pick(cover: false),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(
                  _pdf?.name ??
                      (widget.book?.pdfUrl == null
                          ? 'Choisir un PDF'
                          : 'PDF actuel · remplacer'),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.book == null
                            ? 'Soumettre le livre'
                            : 'Enregistrer',
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
