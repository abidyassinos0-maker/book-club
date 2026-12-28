import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/book_club_repository.dart';
import '../models/book_club_models.dart';
import 'group_editor_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  const GroupDetailScreen({
    required this.repository,
    required this.group,
    super.key,
  });

  final BookClubRepository repository;
  final ReadingGroup group;

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  late ReadingGroup _group = widget.group;
  final _code = TextEditingController();
  final _message = TextEditingController();
  final _inviteEmail = TextEditingController();
  List<GroupMessage> _messages = [];
  List<GroupMember> _members = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _code.dispose();
    _message.dispose();
    _inviteEmail.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groups = await widget.repository.groups();
      final current = groups.where((item) => item.id == _group.id);
      if (current.isEmpty) {
        if (mounted) Navigator.pop(context, true);
        return;
      }
      final updated = current.first;
      List<GroupMessage> messages = [];
      List<GroupMember> members = [];
      if (updated.isMember) {
        final results = await Future.wait([
          widget.repository.messages(updated.id),
          widget.repository.members(updated.id),
        ]);
        messages = results[0] as List<GroupMessage>;
        members = results[1] as List<GroupMember>;
      }
      if (mounted) {
        setState(() {
          _group = updated;
          _messages = messages;
          _members = members;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _join() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final joined = await widget.repository.joinGroup(
        _group.id,
        code: _group.isPrivate ? _code.text : null,
      );
      _code.clear();
      if (mounted) setState(() => _group = joined);
      await _load();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendMessage() async {
    if (_message.text.trim().isEmpty) return;
    try {
      final sent = await widget.repository.sendMessage(
        _group.id,
        _message.text,
      );
      if (mounted) {
        setState(() => _messages = [..._messages, sent]);
        _message.clear();
      }
    } catch (error) {
      if (mounted) _showError(error.toString());
    }
  }

  Future<void> _editGroup() async {
    final updated = await Navigator.of(context).push<ReadingGroup>(
      MaterialPageRoute(
        builder: (_) => GroupEditorScreen(
          repository: widget.repository,
          initialGroup: _group,
        ),
      ),
    );
    if (updated != null) {
      setState(() => _group = updated);
      await _load();
    }
  }

  Future<void> _deleteGroup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce groupe ?'),
        content: const Text(
          'Le groupe et son historique de discussion seront supprimés.',
        ),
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
      await widget.repository.deleteGroup(_group.id);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) _showError(error.toString());
    }
  }

  Future<void> _leaveGroup() async {
    try {
      await widget.repository.leaveGroup(_group.id);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) _showError(error.toString());
    }
  }

  Future<void> _inviteMember() async {
    final email = _inviteEmail.text.trim();
    if (email.isEmpty) return;
    try {
      await widget.repository.inviteMember(_group.id, email);
      _inviteEmail.clear();
      await _load();
      if (mounted) _showError('Lecteur ajouté au groupe.');
    } catch (error) {
      if (mounted) _showError(error.toString());
    }
  }

  Future<void> _removeMember(GroupMember member) async {
    try {
      await widget.repository.removeMember(_group.id, member.readerId);
      await _load();
    } catch (error) {
      if (mounted) _showError(error.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Groupe de lecture'),
      actions: [
        if (_group.isOrganizer)
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') _editGroup();
              if (value == 'delete') _deleteGroup();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Modifier le groupe')),
              PopupMenuItem(
                value: 'delete',
                child: Text('Supprimer le groupe'),
              ),
            ],
          ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
              children: [
                _GroupIntro(group: _group),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFB13F3F)),
                  ),
                ],
                const SizedBox(height: 14),
                if (!_group.isMember)
                  _JoinPanel(
                    group: _group,
                    codeController: _code,
                    busy: _busy,
                    onJoin: _join,
                  )
                else ...[
                  _DiscussionCard(
                    messages: _messages,
                    controller: _message,
                    onSend: _sendMessage,
                  ),
                  const SizedBox(height: 14),
                  _MembersCard(
                    group: _group,
                    members: _members,
                    inviteController: _inviteEmail,
                    onInvite: _inviteMember,
                    onRemove: _removeMember,
                    onLeave: _leaveGroup,
                  ),
                ],
              ],
            ),
          ),
  );
}

class _GroupIntro extends StatelessWidget {
  const _GroupIntro({required this.group});

  final ReadingGroup group;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        colors: [Color(0xFF16324F), Color(0xFF28766F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 7,
          children: [
            _Pill(label: group.category),
            _Pill(label: group.isPrivate ? 'Privé' : 'Public'),
          ],
        ),
        const SizedBox(height: 11),
        Text(
          group.name,
          style: const TextStyle(
            fontFamily: 'serif',
            color: Color(0xFFFFFCF6),
            fontWeight: FontWeight.w700,
            fontSize: 25,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          group.description,
          style: const TextStyle(color: Color(0xFFE4EEE9), height: 1.4),
        ),
        const SizedBox(height: 12),
        Text(
          '${group.memberCount} membre${group.memberCount == 1 ? '' : 's'} · Organisé par ${group.organizer}',
          style: const TextStyle(color: Color(0xFFFFD889), fontSize: 12),
        ),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(color: Color(0xFFFFE2A8), fontSize: 11),
    ),
  );
}

class _JoinPanel extends StatelessWidget {
  const _JoinPanel({
    required this.group,
    required this.codeController,
    required this.busy,
    required this.onJoin,
  });

  final ReadingGroup group;
  final TextEditingController codeController;
  final bool busy;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rejoignez la conversation',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Les membres peuvent participer à la discussion et consulter la liste des lecteurs.',
          ),
          if (group.isPrivate) ...[
            const SizedBox(height: 13),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Code d’invitation',
                prefixIcon: Icon(Icons.key_outlined),
              ),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: busy ? null : onJoin,
            icon: busy
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.group_add_outlined),
            label: const Text('Rejoindre le groupe'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DiscussionCard extends StatelessWidget {
  const _DiscussionCard({
    required this.messages,
    required this.controller,
    required this.onSend,
  });

  final List<GroupMessage> messages;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.forum_outlined, color: Color(0xFF28766F)),
              SizedBox(width: 8),
              Text(
                'Discussion',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (messages.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'Pas encore de messages. Lancez la discussion !',
                style: TextStyle(color: Color(0xFF65736F)),
              ),
            )
          else
            for (final message in messages)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F3EB),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.author,
                        style: const TextStyle(
                          color: Color(0xFF28766F),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(message.content),
                      if (message.sentAt != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            message.sentAt!,
                            style: const TextStyle(
                              color: Color(0xFF858E88),
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  maxLength: 2000,
                  minLines: 1,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Écrivez un message…',
                    counterText: '',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              IconButton.filled(
                tooltip: 'Envoyer',
                onPressed: onSend,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _MembersCard extends StatelessWidget {
  const _MembersCard({
    required this.group,
    required this.members,
    required this.inviteController,
    required this.onInvite,
    required this.onRemove,
    required this.onLeave,
  });

  final ReadingGroup group;
  final List<GroupMember> members;
  final TextEditingController inviteController;
  final VoidCallback onInvite;
  final ValueChanged<GroupMember> onRemove;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Membres (${members.length})',
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (final member in members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFE8F1ED),
                child: Text(
                  member.name.isEmpty
                      ? 'L'
                      : member.name.characters.first.toUpperCase(),
                  style: const TextStyle(color: Color(0xFF28766F)),
                ),
              ),
              title: Text(member.name),
              subtitle: Text(
                member.role == 'ORGANISATEUR' ? 'Organisateur' : 'Membre',
              ),
              trailing: group.isOrganizer && member.role != 'ORGANISATEUR'
                  ? IconButton(
                      tooltip: 'Retirer du groupe',
                      onPressed: () => onRemove(member),
                      icon: const Icon(Icons.person_remove_outlined),
                    )
                  : null,
            ),
          if (group.isOrganizer) ...[
            const Divider(height: 18),
            const Text(
              'Inviter un lecteur',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inviteController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'lecteur@example.com',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Ajouter',
                  onPressed: onInvite,
                  icon: const Icon(Icons.person_add_alt_1),
                ),
              ],
            ),
            if (group.isPrivate && group.invitationCode != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4EBD7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.key_outlined, color: Color(0xFF9C6A1B)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SelectableText(
                        group.invitationCode!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copier le code',
                      onPressed: () => Clipboard.setData(
                        ClipboardData(text: group.invitationCode!),
                      ),
                      icon: const Icon(Icons.copy_outlined),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onLeave,
              icon: const Icon(Icons.logout),
              label: const Text('Quitter le groupe'),
            ),
          ],
        ],
      ),
    ),
  );
}
