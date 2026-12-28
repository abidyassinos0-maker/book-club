import 'package:flutter/material.dart';

import '../models/book_club_models.dart';
import '../services/book_club_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/cinematic_backdrop.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.repository,
    required this.onSignedIn,
    super.key,
  });

  final BookClubRepository repository;
  final ValueChanged<AuthUser> onSignedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  bool _registerMode = false;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  String? _error;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = _registerMode
          ? await widget.repository.registerReader(
              firstName: _firstName.text,
              lastName: _lastName.text,
              email: _email.text,
              password: _password.text,
              address: _address.text,
              city: _city.text,
              state: _state.text,
            )
          : await widget.repository.signIn(_email.text, _password.text);
      if (mounted) widget.onSignedIn(user);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _requiredName(String? value, String label) =>
      (value ?? '').trim().length < 2
      ? 'Saisissez votre $label (2 caractères minimum).'
      : null;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: BookClubTheme.navy,
    body: CinematicBackdrop(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: BookClubTheme.ivory.withValues(alpha: 0.97),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: BookClubTheme.gold.withValues(alpha: 0.68),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: BookClubTheme.navy.withValues(alpha: 0.38),
                      blurRadius: 30,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF16324F),
                          borderRadius: BorderRadius.circular(23),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Color(0xFFFFFCF6),
                          size: 35,
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        'Votre bibliothèque\nvous attend.',
                        style: TextStyle(
                          color: Color(0xFF16324F),
                          fontFamily: 'serif',
                          fontSize: 32,
                          height: 1.12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _registerMode
                            ? 'Créez votre compte et rejoignez la communauté.'
                            : 'Connectez-vous à votre communauté de lecteurs.',
                        style: const TextStyle(
                          color: Color(0xFF65736F),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9E7DF),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            _ModeButton(
                              label: 'Connexion',
                              selected: !_registerMode,
                              onPressed: () => setState(() {
                                _registerMode = false;
                                _error = null;
                              }),
                            ),
                            _ModeButton(
                              label: 'Inscription',
                              selected: _registerMode,
                              onPressed: () => setState(() {
                                _registerMode = true;
                                _error = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_registerMode) ...[
                        TextFormField(
                          controller: _firstName,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 60,
                          autofillHints: const [AutofillHints.givenName],
                          decoration: const InputDecoration(
                            labelText: 'Prénom',
                            prefixIcon: Icon(Icons.person_outline),
                            counterText: '',
                          ),
                          validator: (value) => _requiredName(value, 'prénom'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _lastName,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 60,
                          autofillHints: const [AutofillHints.familyName],
                          decoration: const InputDecoration(
                            labelText: 'Nom',
                            prefixIcon: Icon(Icons.badge_outlined),
                            counterText: '',
                          ),
                          validator: (value) => _requiredName(value, 'nom'),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Adresse e-mail',
                          prefixIcon: Icon(Icons.alternate_email),
                        ),
                        validator: (value) =>
                            value == null ||
                                !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                    .hasMatch(value.trim())
                            ? 'Saisissez une adresse e-mail valide.'
                            : null,
                      ),
                      if (_registerMode) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _address,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Adresse (facultatif)',
                            prefixIcon: Icon(Icons.home_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _city,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Ville',
                                  prefixIcon: Icon(
                                    Icons.location_city_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _state,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'État / région',
                                  prefixIcon: Icon(Icons.map_outlined),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscurePassword,
                        autofillHints: [
                          _registerMode
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        decoration: InputDecoration(
                          labelText: 'Mot de passe',
                          helperText: _registerMode
                              ? '8 caractères minimum'
                              : null,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword ? 'Afficher' : 'Masquer',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: (value) =>
                            value == null ||
                                value.length < (_registerMode ? 8 : 1)
                            ? _registerMode
                                  ? 'Le mot de passe doit contenir au moins 8 caractères.'
                                  : 'Saisissez votre mot de passe.'
                            : null,
                      ),
                      if (_registerMode) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmation,
                          obscureText: _obscureConfirmation,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration: InputDecoration(
                            labelText: 'Confirmer le mot de passe',
                            prefixIcon: const Icon(Icons.lock_reset_outlined),
                            suffixIcon: IconButton(
                              tooltip: _obscureConfirmation
                                  ? 'Afficher'
                                  : 'Masquer',
                              onPressed: () => setState(
                                () => _obscureConfirmation =
                                    !_obscureConfirmation,
                              ),
                              icon: Icon(
                                _obscureConfirmation
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                          validator: (value) => value != _password.text
                              ? 'Les mots de passe ne correspondent pas.'
                              : null,
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _error!,
                          style: const TextStyle(color: Color(0xFFB13F3F)),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _busy ? null : _submit,
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _registerMode
                                    ? Icons.person_add_alt_1_rounded
                                    : Icons.arrow_forward_rounded,
                              ),
                        label: Text(
                          _busy
                              ? (_registerMode ? 'Création…' : 'Connexion…')
                              : (_registerMode
                                    ? 'Créer mon compte'
                                    : 'Se connecter'),
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: const Color(0xFF28766F),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Votre compte fonctionne aussi sur le site Book Club.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF7B8781),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Expanded(
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: selected
            ? const Color(0xFF16324F)
            : const Color(0xFF65736F),
        backgroundColor: selected
            ? const Color(0xFFFFFCF6)
            : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        padding: const EdgeInsets.symmetric(vertical: 11),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    ),
  );
}
