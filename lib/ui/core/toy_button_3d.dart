import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tactile 3D push-down Toyland button with thick bottom edge & spring compression.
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

  @override
  State<ToyButton3D> createState() => _ToyButton3DState();
}

class _ToyButton3DState extends State<ToyButton3D> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final offset = _pressed ? widget.depth - 1 : 0.0;

    return GestureDetector(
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
                  ),
                ),
              ),
              // Pressable top face
              AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                transform: Matrix4.translationValues(0, offset, 0),
                padding: widget.padding,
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
                      ? Border.all(color: widget.borderColor!, width: 2)
                      : null,
                ),
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
