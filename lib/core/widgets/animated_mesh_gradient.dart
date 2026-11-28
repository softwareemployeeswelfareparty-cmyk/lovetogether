import 'dart:math';
import 'package:flutter/material.dart';
import '../../config/theme_tokens.dart';

class AnimatedMeshGradientBackground extends StatefulWidget {
  final Widget child;
  final PairType pairType;
  final bool reduceMotion;

  const AnimatedMeshGradientBackground({
    super.key,
    required this.child,
    required this.pairType,
    this.reduceMotion = false,
  });

  @override
  State<AnimatedMeshGradientBackground> createState() => _AnimatedMeshGradientBackgroundState();
}

class _AnimatedMeshGradientBackgroundState extends State<AnimatedMeshGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final Random _rand = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    if (!widget.reduceMotion) {
      _controller.repeat();
      // Cap at 8 lightweight particles to maintain buttery smooth 60fps on mid-range Android devices
      for (int i = 0; i < 8; i++) {
        _particles.add(_Particle(
          x: _rand.nextDouble(),
          y: _rand.nextDouble(),
          size: _rand.nextDouble() * 14 + 8,
          speed: _rand.nextDouble() * 0.15 + 0.05,
          opacity: _rand.nextDouble() * 0.35 + 0.1,
          rotation: _rand.nextDouble() * 2 * pi,
        ));
      }
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedMeshGradientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion != oldWidget.reduceMotion) {
      if (widget.reduceMotion) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.pairType);

    return Stack(
      children: [
        // 1. Dynamic Gradient base
        AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          decoration: BoxDecoration(
            gradient: tokens.backgroundGradient,
          ),
        ),

        // 2. Subtle ambient light orbs
        Positioned(
          top: -80,
          left: -60,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.primary.withOpacity(0.18),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          right: -80,
          child: Container(
            width: 380,
            height: 380,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.secondary.withOpacity(0.14),
            ),
          ),
        ),

        // 3. Floating Hearts / Stars Particles (Capped & 60fps optimized)
        if (!widget.reduceMotion)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                size: Size.infinite,
                painter: _ParticlePainter(
                  particles: _particles,
                  progress: _controller.value,
                  pairType: widget.pairType,
                  color: tokens.accent,
                ),
              );
            },
          ),

        // 4. Content
        widget.child,
      ],
    );
  }
}

class _Particle {
  double x;
  double y;
  double size;
  double speed;
  double opacity;
  double rotation;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.rotation,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final PairType pairType;
  final Color color;

  _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.pairType,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final isLove = pairType == PairType.love;

    for (final p in particles) {
      // Y ascends over time
      final currentY = (p.y - progress * p.speed) % 1.0;
      final px = p.x * size.width + sin(progress * 2 * pi + p.x * 10) * 12;
      final py = currentY * size.height;

      final paint = Paint()
        ..color = color.withOpacity(p.opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rotation + progress * pi);

      if (pairType == PairType.love) {
        // Draw Heart
        _drawHeart(canvas, p.size, paint);
      } else if (pairType == PairType.crush) {
        // Draw Sparkle
        _drawSparkle(canvas, p.size, paint);
      } else {
        // Draw 4-point Star
        _drawStar(canvas, p.size, paint);
      }
      canvas.restore();
    }
  }

  void _drawSparkle(Canvas canvas, double s, Paint paint) {
    canvas.drawCircle(Offset.zero, s * 0.3, paint);
    final p2 = Paint()
      ..color = paint.color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(-s * 0.6, 0), Offset(s * 0.6, 0), p2);
    canvas.drawLine(Offset(0, -s * 0.6), Offset(0, s * 0.6), p2);
  }

  void _drawHeart(Canvas canvas, double s, Paint paint) {
    final path = Path();
    final width = s;
    final height = s;
    path.moveTo(0, height * 0.3);
    path.cubicTo(-width * 0.5, -height * 0.2, -width, height * 0.4, 0, height);
    path.cubicTo(width, height * 0.4, width * 0.5, -height * 0.2, 0, height * 0.3);
    canvas.drawPath(path, paint);
  }

  void _drawStar(Canvas canvas, double s, Paint paint) {
    final path = Path();
    final rOuter = s * 0.7;
    final rInner = s * 0.22;
    for (int i = 0; i < 4; i++) {
      final aOuter = i * pi / 2;
      final aInner = aOuter + pi / 4;
      if (i == 0) {
        path.moveTo(cos(aOuter) * rOuter, sin(aOuter) * rOuter);
      } else {
        path.lineTo(cos(aOuter) * rOuter, sin(aOuter) * rOuter);
      }
      path.lineTo(cos(aInner) * rInner, sin(aInner) * rInner);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
