/*
 *     Copyright (C) 2026 Valeri Gokadze
 *
 *     Musify is free software: you can redistribute it and/or modify
 *     it under the terms of the GNU General Public License as published by
 *     the Free Software Foundation, either version 3 of the License, or
 *     (at your option) any later version.
 */

import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class ErenBackground extends StatefulWidget {
  const ErenBackground({super.key, required this.child});

  final Widget child;

  @override
  State<ErenBackground> createState() => _ErenBackgroundState();
}

class _ErenBackgroundState extends State<ErenBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Ember> _embers;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    final rng = math.Random(42);
    _embers = List.generate(
      28,
      (_) => _Ember(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.2 + rng.nextDouble() * 2.4,
        speed: 0.25 + rng.nextDouble() * 0.65,
        drift: (rng.nextDouble() - 0.5) * 0.08,
        isPathsGold: rng.nextDouble() > 0.45,
        phase: rng.nextDouble() * math.pi * 2,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _ErenEmberPainter(
                  progress: _controller.value,
                  embers: _embers,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Ember {
  const _Ember({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.drift,
    required this.isPathsGold,
    required this.phase,
  });

  final double x;
  final double y;
  final double radius;
  final double speed;
  final double drift;
  final bool isPathsGold;
  final double phase;
}

class _ErenEmberPainter extends CustomPainter {
  const _ErenEmberPainter({
    required this.progress,
    required this.embers,
  });

  final double progress;
  final List<_Ember> embers;

  @override
  void paint(Canvas canvas, Size size) {
    for (final e in embers) {
      final dy = (e.y - progress * e.speed) % 1.0;
      final yPos = (dy < 0 ? dy + 1.0 : dy) * size.height;
      final sway = math.sin(progress * math.pi * 2 + e.phase) * 14;
      final xPos = ((e.x + e.drift * progress) % 1.0) * size.width + sway;

      final pulse = 0.55 + 0.45 * math.sin(progress * math.pi * 4 + e.phase);
      final color = e.isPathsGold
          ? const Color(0xFFD4AF37).withValues(alpha: 0.28 * pulse)
          : const Color(0xFFD84315).withValues(alpha: 0.30 * pulse);

      final paint = Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);

      canvas.drawCircle(Offset(xPos, yPos), e.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ErenEmberPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
