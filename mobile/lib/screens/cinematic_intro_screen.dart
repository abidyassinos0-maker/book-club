import 'dart:async';

import 'package:flutter/material.dart';

import '../services/cinematic_audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cinematic_backdrop.dart';

class CinematicIntroScreen extends StatefulWidget {
  const CinematicIntroScreen({
    required this.audio,
    required this.soundEnabled,
    required this.onSoundChanged,
    required this.onFinished,
    super.key,
  });

  final CinematicAudioService audio;
  final bool soundEnabled;
  final ValueChanged<bool> onSoundChanged;
  final VoidCallback onFinished;

  @override
  State<CinematicIntroScreen> createState() => _CinematicIntroScreenState();
}

class _CinematicIntroScreenState extends State<CinematicIntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3900),
  );
  late final Animation<double> _logoOpacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.20, 0.62, curve: Curves.easeOut),
  );
  late final Animation<double> _logoScale = Tween<double>(begin: 0.84, end: 1)
      .animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.16, 0.66, curve: Curves.easeOutBack),
        ),
      );
  late final Animation<double> _taglineOpacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.57, 0.88, curve: Curves.easeOut),
  );
  Timer? _logoTimer;
  bool _finished = false;
  bool _reducedMotionHandled = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
    _controller.forward();
    unawaited(widget.audio.startIntro());
    _logoTimer = Timer(
      const Duration(milliseconds: 1150),
      () => unawaited(widget.audio.playLogoReveal()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_reducedMotionHandled && MediaQuery.disableAnimationsOf(context)) {
      _reducedMotionHandled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _logoTimer?.cancel();
    _controller.stop();
    unawaited(widget.audio.stopIntro());
    widget.onFinished();
  }

  @override
  void dispose() {
    _logoTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: BookClubTheme.navy,
    body: CinematicBackdrop(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CinematicSoundToggle(
                    soundEnabled: widget.soundEnabled,
                    onChanged: widget.onSoundChanged,
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: BookClubTheme.ivory,
                    ),
                    child: const Text('Passer'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) => Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: child,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: BookClubTheme.ivory,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: BookClubTheme.gold,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: BookClubTheme.gold.withValues(
                                  alpha: 0.32,
                                ),
                                blurRadius: 34,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_stories_rounded,
                            color: BookClubTheme.navy,
                            size: 46,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'BOOK CLUB',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: BookClubTheme.ivory,
                            fontFamily: 'serif',
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 3.5,
                            shadows: [
                              Shadow(color: BookClubTheme.gold, blurRadius: 18),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        FadeTransition(
                          opacity: _taglineOpacity,
                          child: const Text(
                            'Every book opens a new world.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFFFD889),
                              fontSize: 16,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 26),
              child: Text(
                'UNE HISTOIRE À DÉCOUVRIR',
                style: TextStyle(
                  color: Color(0xCCDDE9E3),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.2,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
