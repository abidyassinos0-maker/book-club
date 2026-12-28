import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CinematicBackdrop extends StatefulWidget {
  const CinematicBackdrop({required this.child, super.key});

  final Widget child;

  @override
  State<CinematicBackdrop> createState() => _CinematicBackdropState();
}

class _CinematicBackdropState extends State<CinematicBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _particles = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _particles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/images/cinematic_library.jpg', fit: BoxFit.cover),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xD916324F), Color(0xB828766F), Color(0xE616324F)],
            stops: [0, 0.55, 1],
          ),
        ),
      ),
      IgnorePointer(
        child: CustomPaint(
          painter: _GoldenParticlePainter(_particles),
          child: const SizedBox.expand(),
        ),
      ),
      widget.child,
    ],
  );
}

class CinematicSoundToggle extends StatelessWidget {
  const CinematicSoundToggle({
    required this.soundEnabled,
    required this.onChanged,
    super.key,
  });

  final bool soundEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: soundEnabled ? 'Couper le son' : 'Activer le son',
    onPressed: () => onChanged(!soundEnabled),
    style: IconButton.styleFrom(
      backgroundColor: BookClubTheme.ivory.withValues(alpha: 0.16),
      foregroundColor: BookClubTheme.ivory,
      side: BorderSide(color: BookClubTheme.gold.withValues(alpha: 0.55)),
    ),
    icon: Icon(
      soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
    ),
  );
}

class _GoldenParticlePainter extends CustomPainter {
  _GoldenParticlePainter(Animation<double> animation)
    : animation = animation,
      super(repaint: animation);

  final Animation<double> animation;

  static final List<_Particle> _particles = List.generate(42, (index) {
    final random = math.Random(2026 + index * 17);
    return _Particle(
      x: random.nextDouble(),
      y: random.nextDouble(),
      radius: 0.8 + random.nextDouble() * 1.8,
      phase: random.nextDouble() * math.pi * 2,
      drift: 0.015 + random.nextDouble() * 0.035,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final time = animation.value;
    for (final particle in _particles) {
      final y = (particle.y - time * particle.drift) % 1.0;
      final pulse = (math.sin(time * math.pi * 2 + particle.phase) + 1) / 2;
      final alpha = 0.13 + pulse * 0.25;
      final paint = Paint()
        ..color = BookClubTheme.gold.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);
      canvas.drawCircle(
        Offset(size.width * particle.x, size.height * y),
        particle.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GoldenParticlePainter oldDelegate) => false;
}

class _Particle {
  const _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.drift,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final double drift;
}
