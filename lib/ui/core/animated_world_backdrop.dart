import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_themes.dart';

class AnimatedWorldBackdrop extends StatefulWidget {
  const AnimatedWorldBackdrop({
    super.key,
    required this.themeId,
    required this.customBgTop,
    required this.customBgBottom,
    required this.child,
  });

  final String themeId;
  final int customBgTop;
  final int customBgBottom;
  final Widget child;

  @override
  State<AnimatedWorldBackdrop> createState() => _AnimatedWorldBackdropState();
}

class _AnimatedWorldBackdropState extends State<AnimatedWorldBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = getWorldThemeById(widget.themeId);
    final colors = theme.id == 'custom'
        ? [
            Color(widget.customBgTop),
            Color.lerp(Color(widget.customBgTop), Color(widget.customBgBottom), 0.5)!,
            Color(widget.customBgBottom),
          ]
        : theme.pageColors;

    return Stack(
      children: [
        // Full-screen smooth gradient background
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
            ),
          ),
        ),
        // GPU-accelerated CustomPainter for twinkling stars & floating bubbles/orbs
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _WorldCanvasPainter(
                    progress: _controller.value,
                    isDark: theme.isDark,
                    showStars: theme.showStars,
                  ),
                );
              },
            ),
          ),
        ),
        // Subtle drifting theme emojis
        Positioned.fill(
          child: IgnorePointer(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final icons = theme.floatingIcons;
                    return Stack(
                      children: List.generate(icons.length, (i) {
                        final phase = (_controller.value * 2 * math.pi) + (i * 0.9);
                        final baseX = ((i * 0.19 + 0.06) % 0.88) * constraints.maxWidth;
                        final baseY = ((i * 0.23 + 0.08) % 0.85) * constraints.maxHeight;
                        final dy = math.sin(phase) * 14;
                        final dx = math.cos(phase * 0.7) * 8;
                        return Positioned(
                          left: baseX + dx,
                          top: baseY + dy,
                          child: Opacity(
                            opacity: theme.isDark ? 0.26 : 0.18,
                            child: Text(
                              icons[i],
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                );
              },
            ),
          ),
        ),
        // Foreground screen content
        widget.child,
      ],
    );
  }
}

class _WorldCanvasPainter extends CustomPainter {
  _WorldCanvasPainter({
    required this.progress,
    required this.isDark,
    required this.showStars,
  });

  final double progress;
  final bool isDark;
  final bool showStars;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    // Soft glowing background bokeh orbs
    final orbPaint1 = Paint()
      ..color = (isDark ? const Color(0xFF6366F1) : const Color(0xFFFFFFFF))
          .withValues(alpha: isDark ? 0.14 : 0.32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 48);

    canvas.drawCircle(
      Offset(size.width * 0.18 + math.sin(t) * 20, size.height * 0.16 + math.cos(t) * 14),
      95,
      orbPaint1,
    );
    canvas.drawCircle(
      Offset(size.width * 0.84 + math.cos(t) * 18, size.height * 0.72 + math.sin(t) * 16),
      115,
      orbPaint1,
    );

    if (showStars) {
      final starPaint = Paint()..color = Colors.white;
      for (var i = 0; i < 42; i++) {
        final sx = ((i * 73.17) % 100) / 100 * size.width;
        final sy = ((i * 41.83) % 100) / 100 * size.height;
        final twinkle = 0.25 + 0.75 * (0.5 + 0.5 * math.sin(t * 2 + i * 1.3));
        final radius = (i % 3 == 0 ? 2.2 : 1.3);
        starPaint.color = Colors.white.withValues(alpha: twinkle);
        canvas.drawCircle(Offset(sx, sy), radius, starPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WorldCanvasPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.showStars != showStars;
  }
}
