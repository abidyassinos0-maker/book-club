import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/book_club_models.dart';
import 'screens/cinematic_intro_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/cinematic_audio_service.dart';
import 'services/book_club_repository.dart';
import 'theme/app_theme.dart';

class BookClubApp extends StatefulWidget {
  const BookClubApp({required this.repository, super.key});

  final BookClubRepository repository;

  @override
  State<BookClubApp> createState() => _BookClubAppState();
}

class _BookClubAppState extends State<BookClubApp> {
  AuthUser? _user;
  bool _darkMode = false;
  bool _soundEnabled = true;
  bool _launchReady = false;
  bool _showIntro = false;
  bool _showWelcome = false;
  bool _welcomeComplete = false;
  late final CinematicAudioService _audio = CinematicAudioService();
  static const _themePreferenceKey = 'bookClub.darkMode';
  static const _soundPreferenceKey = 'bookClub.cinematicSoundEnabled';
  static const _welcomePreferenceKey = 'bookClub.welcomeComplete';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final preferences = SharedPreferencesAsync();
    final savedTheme = await preferences.getBool(_themePreferenceKey);
    final savedSound = await preferences.getBool(_soundPreferenceKey);
    final welcomeComplete = await preferences.getBool(_welcomePreferenceKey);
    final soundEnabled = savedSound ?? true;
    await _audio.setMuted(!soundEnabled);
    if (!mounted) return;
    setState(() {
      _darkMode = savedTheme ?? false;
      _soundEnabled = soundEnabled;
      _welcomeComplete = welcomeComplete == true;
      // Replay the short cinematic intro whenever the app is opened.
      _showIntro = true;
      _launchReady = true;
    });
  }

  Future<void> _setDarkMode(bool enabled) async {
    setState(() => _darkMode = enabled);
    await SharedPreferencesAsync().setBool(_themePreferenceKey, enabled);
  }

  Future<void> _setSoundEnabled(bool enabled) async {
    setState(() => _soundEnabled = enabled);
    await SharedPreferencesAsync().setBool(_soundPreferenceKey, enabled);
    await _audio.setMuted(!enabled);
    if (enabled && _showIntro) await _audio.startIntro();
  }

  void _showWelcomeScreen() {
    setState(() {
      _showIntro = false;
      // The welcome screen is a first-launch step; returning users go to login.
      _showWelcome = !_welcomeComplete;
    });
  }

  Future<void> _enterLogin() async {
    await _audio.stopIntro();
    await SharedPreferencesAsync().setBool(_welcomePreferenceKey, true);
    if (!mounted) return;
    setState(() {
      _welcomeComplete = true;
      _showWelcome = false;
    });
  }

  void _signIn(AuthUser user) => setState(() => _user = user);

  void _signOut() {
    widget.repository.signOut();
    setState(() => _user = null);
  }

  void _updateUser(AuthUser user) => setState(() => _user = user);

  Widget _launchScreen() {
    if (!_launchReady) return const _LaunchLoadingScreen();
    if (_showIntro) {
      return CinematicIntroScreen(
        key: const ValueKey('cinematic-intro'),
        audio: _audio,
        soundEnabled: _soundEnabled,
        onSoundChanged: _setSoundEnabled,
        onFinished: _showWelcomeScreen,
      );
    }
    if (_showWelcome) {
      return WelcomeScreen(
        key: const ValueKey('cinematic-welcome'),
        audio: _audio,
        soundEnabled: _soundEnabled,
        onSoundChanged: _setSoundEnabled,
        onStarted: _enterLogin,
      );
    }
    return LoginScreen(
      key: const ValueKey('login-screen'),
      repository: widget.repository,
      onSignedIn: _signIn,
    );
  }

  @override
  void dispose() {
    unawaited(_audio.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Book Club',
    debugShowCheckedModeBanner: false,
    theme: BookClubTheme.light,
    darkTheme: BookClubTheme.dark,
    themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
    themeAnimationDuration: const Duration(milliseconds: 320),
    themeAnimationCurve: Curves.easeInOutCubic,
    home: AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: _user == null
          ? _launchScreen()
          : HomeShell(
              key: const ValueKey('book-club-home'),
              repository: widget.repository,
              user: _user!,
              isDarkMode: _darkMode,
              onDarkModeChanged: _setDarkMode,
              onSignOut: _signOut,
              onUserUpdated: _updateUser,
            ),
    ),
  );
}

class _LaunchLoadingScreen extends StatelessWidget {
  const _LaunchLoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: BookClubTheme.navy,
    body: Center(child: CircularProgressIndicator(color: BookClubTheme.gold)),
  );
}
