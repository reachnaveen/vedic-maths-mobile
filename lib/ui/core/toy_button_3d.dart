import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tactile 3D push-down Arcade/Toyland button with thick bottom lip,
/// glossy top shine, and safe non-overshooting shadow animation.
class ToyButton3D extends StatefulWidget {
  const ToyButton3D({
    super.key,
    required this.onTap,
    required this.child,
    this.gradient,
    this.backgroundColor,
    required this.shadowColor,
    this.borderRadius = 22,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
    this.depth = 5,
    this.borderColor,
    this.glowColor,
  });

  final VoidCallback? onTap;
  final Widget child;
  final List<Color>? gradient;
  final Color? backgroundColor;
  final Color shadowColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double depth;
  final Color? borderColor;
  final Color? glowColor;

  @override
  State<ToyButton3D> createState() => _ToyButton3DState();
}

class _ToyButton3DState extends State<ToyButton3D> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final offset = _pressed ? widget.depth - 1 : 0.0;
    final activeGlow = widget.glowColor ?? widget.shadowColor;

    return Semantics(
      button: true,
      enabled: !disabled,
      child: GestureDetector(
        onTapDown: disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: disabled
            ? null
            : (_) {
                setState(() => _pressed = false);
                widget.onTap?.call();
              },
        onTapCancel: () => setState(() => _pressed = false),
        child: Opacity(
          opacity: disabled ? 0.55 : 1.0,
          child: Padding(
            padding: EdgeInsets.only(bottom: widget.depth),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 3D solid base lip
                Positioned.fill(
                  top: widget.depth,
                  bottom: -widget.depth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.shadowColor,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      boxShadow: [
                        BoxShadow(
                          color: activeGlow.withValues(alpha: _pressed ? 0.15 : 0.42),
                          blurRadius: _pressed ? 4 : 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
                // Pressable glossy top face (Curves.easeOut avoids negative blurRadius overshoot)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 90),
                  curve: Curves.easeOut,
                  transform: Matrix4.translationValues(0, offset, 0),
                  decoration: BoxDecoration(
                    color: widget.gradient == null
                        ? (widget.backgroundColor ?? Colors.white)
                        : null,
                    gradient: widget.gradient != null
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: widget.gradient!,
                          )
                        : null,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: widget.borderColor != null
                        ? Border.all(color: widget.borderColor!, width: 2.2)
                        : Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.borderRadius - 1),
                    child: Stack(
                      children: [
                        // Subtle top arcade gloss sheen
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: 16,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.28),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: widget.padding,
                          child: widget.child,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
