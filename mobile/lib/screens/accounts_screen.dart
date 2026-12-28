import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({
    required this.repository,
    required this.currentUser,
    super.key,
  });

  final BookClubRepository repository;
  final AuthUser currentUser;

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final _search = TextEditingController();
  List<ManagedAccount> _accounts = const [];
  bool _loading = true;
  String? _error;
  final Set<int> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final accounts = await widget.repository.accounts();
      if (mounted) setState(() => _accounts = accounts);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggle(ManagedAccount account) async {
    setState(() => _busy.add(account.id));
    try {
      final updated = await widget.repository.toggleAccountStatus(account.id);
      if (mounted) {
        setState(
          () => _accounts = _accounts
              .map((item) => item.id == updated.id ? updated : item)
              .toList(growable: false),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(account.id));
    }
  }

  Future<void> _delete(ManagedAccount account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce compte ?'),
        content: Text('Le compte de ${account.displayName} sera supprimé.'),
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
    setState(() => _busy.add(account.id));
    try {
      await widget.repository.deleteAccount(account.id);
      if (mounted) {
        setState(
          () => _accounts = _accounts
              .where((item) => item.id != account.id)
              .toList(growable: false),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(account.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final visible = _accounts
        .where(
          (account) =>
              query.isEmpty ||
              '${account.displayName} ${account.email} ${account.role}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList(growable: false);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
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
                  const Text(
                    'ESPACE ADMINISTRATEUR',
                    style: TextStyle(
                      color: Color(0xFFFFD889),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Les membres du club',
                    style: TextStyle(
                      color: BookClubTheme.ivory,
                      fontFamily: 'serif',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_accounts.length} compte${_accounts.length == 1 ? '' : 's'} · gérez leur accès',
                    style: const TextStyle(color: Color(0xFFE1EEE8)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher un membre ou un rôle',
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 45),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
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
            else if (visible.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(22),
                  child: Text(
                    'Aucun compte ne correspond à cette recherche.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              for (final account in visible)
                Card(
                  margin: const EdgeInsets.only(bottom: 9),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: BookClubTheme.teal.withValues(
                                alpha: .12,
                              ),
                              child: Text(
                                account.displayName.isEmpty
                                    ? '?'
                                    : account.displayName.characters.first
                                          .toUpperCase(),
                                style: const TextStyle(
                                  color: BookClubTheme.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    account.displayName,
                                    style: const TextStyle(
                                      color: BookClubTheme.navy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    account.email,
                                    style: const TextStyle(
                                      color: Color(0xFF65736F),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: account.status == 'actif'
                                    ? BookClubTheme.teal.withValues(alpha: .10)
                                    : const Color(0xFFB14B3F)
                                          .withValues(alpha: .10),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                account.status == 'actif'
                                    ? 'Actif'
                                    : 'Suspendu',
                                style: TextStyle(
                                  color: account.status == 'actif'
                                      ? BookClubTheme.teal
                                      : const Color(0xFFB14B3F),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              size: 16,
                              color: BookClubTheme.teal,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                account.role,
                                style: const TextStyle(
                                  color: Color(0xFF65736F),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (account.id == widget.currentUser.id)
                              const Text(
                                'Votre compte',
                                style: TextStyle(
                                  color: Color(0xFF7B8781),
                                  fontSize: 12,
                                ),
                              )
                            else if (_busy.contains(account.id))
                              const Padding(
                                padding: EdgeInsets.all(8),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            else ...[
                              TextButton(
                                onPressed: () => _toggle(account),
                                child: Text(
                                  account.status == 'actif'
                                      ? 'Suspendre'
                                      : 'Réactiver',
                                ),
                              ),
                              IconButton(
                                tooltip: 'Supprimer le compte',
                                onPressed: () => _delete(account),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Color(0xFFB14B3F),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
