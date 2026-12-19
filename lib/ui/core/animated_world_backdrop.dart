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
      duration: const Duration(seconds: 14),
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
        // Full-screen electric multi-stop gradient background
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
        // GPU-accelerated neon aurora orbs, 4-point sparkles, and twinkling stars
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
                    accentGlow: theme.accentGlow,
                  ),
                );
              },
            ),
          ),
        ),
        // Drifting glowing theme emojis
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
                        final dy = math.sin(phase) * 16;
                        final dx = math.cos(phase * 0.7) * 10;
                        return Positioned(
                          left: baseX + dx,
                          top: baseY + dy,
                          child: Opacity(
                            opacity: theme.isDark ? 0.30 : 0.22,
                            child: Text(
                              icons[i],
                              style: const TextStyle(fontSize: 30),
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
    required this.accentGlow,
  });

  final double progress;
  final bool isDark;
  final bool showStars;
  final Color accentGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    // Vibrant neon aurora glow orbs
    final orb1 = Paint()
      ..color = accentGlow.withValues(alpha: isDark ? 0.28 : 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 56);
    final orb2 = Paint()
      ..color = const Color(0xFF00D4FF).withValues(alpha: isDark ? 0.24 : 0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 62);
    final orb3 = Paint()
      ..color = const Color(0xFFFDE047).withValues(alpha: isDark ? 0.18 : 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 52);

    canvas.drawCircle(
      Offset(size.width * 0.16 + math.sin(t) * 26, size.height * 0.14 + math.cos(t) * 18),
      110,
      orb1,
    );
    canvas.drawCircle(
      Offset(size.width * 0.86 + math.cos(t) * 24, size.height * 0.56 + math.sin(t) * 22),
      125,
      orb2,
    );
    canvas.drawCircle(
      Offset(size.width * 0.25 + math.cos(t * 0.8) * 20, size.height * 0.84 + math.sin(t) * 16),
      95,
      orb3,
    );

    if (showStars) {
      final starPaint = Paint()..style = PaintingStyle.fill;
      const sparkleColors = [
        Color(0xFFFFFFFF),
        Color(0xFFFEF08A),
        Color(0xFF67E8F9),
        Color(0xFFF9A8D4),
      ];

      for (var i = 0; i < 48; i++) {
        final sx = ((i * 73.17) % 100) / 100 * size.width;
        final sy = ((i * 41.83) % 100) / 100 * size.height;
        final twinkle = 0.25 + 0.75 * (0.5 + 0.5 * math.sin(t * 2 + i * 1.3));
        starPaint.color = sparkleColors[i % sparkleColors.length].withValues(alpha: twinkle);

        if (i % 6 == 0) {
          // 4-point neon sparkle diamond
          final r = 4.5 + 2.5 * twinkle;
          final path = Path()
            ..moveTo(sx, sy - r)
            ..lineTo(sx + r * 0.35, sy - r * 0.35)
            ..lineTo(sx + r, sy)
            ..lineTo(sx + r * 0.35, sy + r * 0.35)
            ..lineTo(sx, sy + r)
            ..lineTo(sx - r * 0.35, sy + r * 0.35)
            ..lineTo(sx - r, sy)
            ..lineTo(sx - r * 0.35, sy - r * 0.35)
            ..close();
          canvas.drawPath(path, starPaint);
        } else {
          final radius = (i % 3 == 0 ? 2.4 : 1.4);
          canvas.drawCircle(Offset(sx, sy), radius, starPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WorldCanvasPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.showStars != showStars ||
        oldDelegate.accentGlow != accentGlow;
  }
}
