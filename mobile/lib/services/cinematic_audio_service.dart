import 'package:audioplayers/audioplayers.dart';

class CinematicAudioService {
  final AudioPlayer _ambience = AudioPlayer();
  final AudioPlayer _effects = AudioPlayer();
  bool _muted = false;
  bool _disposed = false;

  bool get muted => _muted;

  Future<void> setMuted(bool muted) async {
    _muted = muted;
    if (muted) await stopIntro();
  }

  Future<void> startIntro() async {
    if (_muted || _disposed || _ambience.state == PlayerState.playing) return;
    try {
      await _ambience.setReleaseMode(ReleaseMode.loop);
      await _ambience.play(
        AssetSource('audio/library_ambience.wav'),
        volume: 0.16,
      );
    } catch (_) {
      // Audio is decorative; the intro remains usable if the platform is silent.
    }
  }

  Future<void> stopIntro() async {
    if (_disposed) return;
    try {
      await _ambience.stop();
    } catch (_) {
      // Stopping an already released player is harmless.
    }
  }

  Future<void> playLogoReveal() => _playEffect('audio/logo_shimmer.wav', 0.30);

  Future<void> playWelcomeTap() => _playEffect('audio/welcome_tap.wav', 0.22);

  Future<void> _playEffect(String source, double volume) async {
    if (_muted || _disposed) return;
    try {
      await _effects.stop();
      await _effects.play(AssetSource(source), volume: volume);
    } catch (_) {
      // Audio is decorative; the button action must never depend on playback.
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await Future.wait([_ambience.dispose(), _effects.dispose()]);
  }
}
