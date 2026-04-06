import 'dart:math';
import 'package:flutter/material.dart';

class _Particle {
  double x, y;
  double vx, vy;
  double r;
  double opacity;
  double dOpacity;
  Color color;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.r,
    required this.opacity,
    required this.dOpacity,
    required this.color,
  });
}

class ParticleField extends StatefulWidget {
  const ParticleField({super.key, this.particleCount = 60});

  final int particleCount;

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<ParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_Particle> _particles = [];
  final Random _random = Random();
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  void _initParticles(Size size) {
    if (_particles.isNotEmpty && _size == size) return;
    _size = size;
    _particles.clear();
    for (var i = 0; i < widget.particleCount; i++) {
      _particles.add(_createParticle(size));
    }
  }

  _Particle _createParticle(Size size) {
    return _Particle(
      x: _random.nextDouble() * size.width,
      y: _random.nextDouble() * size.height,
      vx: (_random.nextDouble() - 0.5) * 1.1,
      vy: (_random.nextDouble() - 0.5) * 1.1,
      r: 0.4 + _random.nextDouble() * 2.0,
      opacity: _random.nextDouble(),
      dOpacity: (0.005 + _random.nextDouble() * 0.013) *
          (_random.nextBool() ? 1 : -1),
      color: _random.nextBool() ? Colors.amber.shade300 : Colors.amber.shade600,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _initParticles(size);
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            _updateParticles(size);
            return CustomPaint(
              painter: _ParticlePainter(_particles),
              size: size,
            );
          },
        );
      },
    );
  }

  void _updateParticles(Size size) {
    for (final p in _particles) {
      p.x += p.vx;
      p.y += p.vy;

      if (p.x <= 0 || p.x >= size.width) p.vx = -p.vx;
      if (p.y <= 0 || p.y >= size.height) p.vy = -p.vy;

      p.opacity += p.dOpacity;
      if (p.opacity >= 1.0 || p.opacity <= 0.0) {
        p.dOpacity = -p.dOpacity;
        p.opacity = p.opacity.clamp(0.0, 1.0);
      }
    }
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;

  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()
        ..color = p.color.withOpacity(p.opacity * 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawCircle(Offset(p.x, p.y), p.r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
