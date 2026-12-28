import 'package:flutter/material.dart';

import '../services/book_club_repository.dart';
import '../models/book_club_models.dart';
import 'group_detail_screen.dart';
import 'group_editor_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({required this.repository, super.key});

  final BookClubRepository repository;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _inviteCode = TextEditingController();
  List<ReadingGroup> _groups = [];
  bool _loading = true;
  bool _joiningByCode = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inviteCode.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groups = await widget.repository.groups();
      if (mounted) setState(() => _groups = groups);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openGroup(ReadingGroup group) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            GroupDetailScreen(repository: widget.repository, group: group),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _createGroup() async {
    final created = await Navigator.of(context).push<ReadingGroup>(
      MaterialPageRoute(
        builder: (_) => GroupEditorScreen(repository: widget.repository),
      ),
    );
    if (created != null) {
      await _load();
      if (mounted) _openGroup(created);
    }
  }

  Future<void> _joinByCode() async {
    final code = _inviteCode.text.trim();
    if (code.isEmpty) return;
    setState(() => _joiningByCode = true);
    try {
      final group = await widget.repository.joinByInvitationCode(code);
      _inviteCode.clear();
      await _load();
      if (mounted) _openGroup(group);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _joiningByCode = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    floatingActionButton: FloatingActionButton.extended(
      heroTag: null,
      onPressed: _createGroup,
      backgroundColor: const Color(0xFF28766F),
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Créer un groupe'),
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: const Color(0xFF16324F),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1616324F),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LIRE · ÉCHANGER · SE RETROUVER',
                  style: TextStyle(
                    color: Color(0xFFD4A454),
                    fontSize: 10,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Les histoires sont meilleures à plusieurs.',
                  style: TextStyle(
                    color: Color(0xFFFFFCF6),
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w700,
                    fontSize: 23,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Trouvez des lecteurs qui aiment les mêmes univers.',
                  style: TextStyle(color: Color(0xFFDDE9E5)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Vous avez un code privé ?',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inviteCode,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'Code d’invitation',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Rejoindre',
                        onPressed: _joiningByCode ? null : _joinByCode,
                        icon: _joiningByCode
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.arrow_forward),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Les groupes de lecture',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontFamily: 'serif',
              fontWeight: FontWeight.w700,
              color: const Color(0xFF16324F),
            ),
          ),
          const SizedBox(height: 10),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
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
          else if (_groups.isEmpty)
            const _NoGroups()
          else
            for (final group in _groups) ...[
              _GroupCard(group: group, onTap: () => _openGroup(group)),
              const SizedBox(height: 10),
            ],
        ],
      ),
    ),
  );
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.onTap});

  final ReadingGroup group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1ED),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.groups_2_outlined,
                color: Color(0xFF28766F),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: [
                      _Tag(label: group.category, accent: true),
                      _Tag(
                        label: group.isPrivate ? 'Privé' : 'Public',
                        icon: group.isPrivate
                            ? Icons.lock_outline
                            : Icons.public,
                      ),
                      if (group.isMember) const _Tag(label: 'Membre'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    group.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16324F),
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${group.memberCount} membre${group.memberCount == 1 ? '' : 's'} · ${group.organizer}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF65736F),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.chevron_right, color: Color(0xFF28766F)),
          ],
        ),
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, this.icon, this.accent = false});

  final String label;
  final IconData? icon;
  final bool accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      color: accent ? const Color(0xFFF5E8CB) : const Color(0xFFEAF1ED),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: const Color(0xFF28766F)),
          const SizedBox(width: 3),
        ],
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF345D55),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _NoGroups extends StatelessWidget {
  const _NoGroups();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const Icon(
            Icons.auto_stories_outlined,
            color: Color(0xFFD4A454),
            size: 40,
          ),
          const SizedBox(height: 10),
          const Text(
            'Soyez le premier à lancer une discussion.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Créez un groupe autour de votre prochain livre.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF65736F)),
          ),
        ],
      ),
    ),
  );
}
