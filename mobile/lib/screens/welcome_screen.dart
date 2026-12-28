import 'package:flutter/material.dart';

import '../services/cinematic_audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cinematic_backdrop.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    required this.audio,
    required this.soundEnabled,
    required this.onSoundChanged,
    required this.onStarted,
    super.key,
  });

  final CinematicAudioService audio;
  final bool soundEnabled;
  final ValueChanged<bool> onSoundChanged;
  final VoidCallback onStarted;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..forward();
  bool _starting = false;

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    await widget.audio.playWelcomeTap();
    await Future<void>.delayed(const Duration(milliseconds: 140));
    if (mounted) widget.onStarted();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: BookClubTheme.navy,
    body: CinematicBackdrop(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: CinematicSoundToggle(
                        soundEnabled: widget.soundEnabled,
                        onChanged: widget.onSoundChanged,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _entrance,
                        curve: Curves.easeOut,
                      ),
                      child: SlideTransition(
                        position:
                            Tween<Offset>(
                              begin: const Offset(0, 0.08),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: _entrance,
                                curve: Curves.easeOutCubic,
                              ),
                            ),
                        child: Column(
                          children: [
                            Container(
                              constraints: const BoxConstraints(maxWidth: 370),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: BookClubTheme.gold.withValues(
                                    alpha: 0.8,
                                  ),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: BookClubTheme.navy.withValues(
                                      alpha: 0.45,
                                    ),
                                    blurRadius: 28,
                                    offset: const Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: AspectRatio(
                                  aspectRatio: 1.48,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        'assets/images/magical_book.jpg',
                                        fit: BoxFit.cover,
                                      ),
                                      const DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color(0x2228766F),
                                              Color(0x5516324F),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 27),
                            const Text(
                              'BOOK CLUB',
                              style: TextStyle(
                                color: BookClubTheme.ivory,
                                fontFamily: 'serif',
                                fontSize: 29,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.5,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'Every book opens a new world.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFFFD889),
                                fontFamily: 'serif',
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Découvrez des livres, partagez vos avis et retrouvez votre communauté de lecteurs.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFE1EEE8),
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 26),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _starting ? null : _start,
                                icon: _starting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: BookClubTheme.navy,
                                        ),
                                      )
                                    : const Icon(Icons.menu_book_rounded),
                                label: const Text('GET STARTED'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: BookClubTheme.gold,
                                  foregroundColor: BookClubTheme.navy,
                                  minimumSize: const Size.fromHeight(56),
                                  textStyle: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.3,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  elevation: 8,
                                  shadowColor: BookClubTheme.gold.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'UNE HISTOIRE À DÉCOUVRIR',
                      style: TextStyle(
                        color: Color(0xCCDDE9E3),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.8,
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
  );
}
