import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bright, rainbow-arcade tactile on-screen math number pad for kids.
/// Avoids awkward system keyboards covering the math problem and adds direct
/// fraction (`/`) and decimal (`.`) keys for young learners.
class KidMathKeypad extends StatelessWidget {
  const KidMathKeypad({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.onKeyTap,
    this.showFraction = false,
    this.showDecimal = false,
    this.showMinus = false,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback? onKeyTap;
  final bool showFraction;
  final bool showDecimal;
  final bool showMinus;

  void _append(String char) {
    HapticFeedback.selectionClick();
    onKeyTap?.call();
    final text = controller.text;
    if (text.length >= 12) return;
    controller.text = '$text$char';
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
  }

  void _backspace() {
    HapticFeedback.lightImpact();
    onKeyTap?.call();
    final text = controller.text;
    if (text.isEmpty) return;
    controller.text = text.substring(0, text.length - 1);
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
  }

  void _clear() {
    HapticFeedback.mediumImpact();
    onKeyTap?.call();
    controller.clear();
  }

  static const _row1Gradients = [
    [Color(0xFF38BDF8), Color(0xFF0284C7)],
    [Color(0xFF818CF8), Color(0xFF4F46E5)],
    [Color(0xFFA855F7), Color(0xFF7C3AED)],
    [Color(0xFFF472B6), Color(0xFFDB2777)],
    [Color(0xFFFB923C), Color(0xFFEA580C)],
  ];

  static const _row1Shadows = [
    Color(0xFF0369A1),
    Color(0xFF3730A3),
    Color(0xFF5B21B6),
    Color(0xFF9D174D),
    Color(0xFFC2410C),
  ];

  static const _row2Gradients = [
    [Color(0xFF2DD4BF), Color(0xFF0D9488)],
    [Color(0xFF34D399), Color(0xFF059669)],
    [Color(0xFFFBBF24), Color(0xFFD97706)],
    [Color(0xFFFB7185), Color(0xFFE11D48)],
    [Color(0xFF60A5FA), Color(0xFF2563EB)],
  ];

  static const _row2Shadows = [
    Color(0xFF115E59),
    Color(0xFF065F46),
    Color(0xFFB45309),
    Color(0xFF9F1239),
    Color(0xFF1D4ED8),
  ];

  @override
  Widget build(BuildContext context) {
    final extraKey = showFraction
        ? '/'
        : showDecimal
            ? '.'
            : showMinus
                ? '-'
                : 'C';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E1065), Color(0xFF1E1B4B)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFA855F7), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildNumberRow(['1', '2', '3', '4', '5'], _row1Gradients, _row1Shadows),
          const SizedBox(height: 8),
          _buildNumberRow(['6', '7', '8', '9', '0'], _row2Gradients, _row2Shadows),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _KeypadTile(
                  label: extraKey == 'C' ? 'Clear' : extraKey,
                  gradient: const [Color(0xFFFDE047), Color(0xFFF59E0B)],
                  shadow: const Color(0xFFB45309),
                  textColor: const Color(0xFF451A03),
                  fontSize: extraKey == 'C' ? 14 : 20,
                  onTap: extraKey == 'C' ? _clear : () => _append(extraKey),
                ),
              ),
              if (extraKey != 'C') ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _KeypadTile(
                    label: 'Clear',
                    gradient: const [Color(0xFFCBD5E1), Color(0xFF94A3B8)],
                    shadow: const Color(0xFF475569),
                    textColor: const Color(0xFF0F172A),
                    fontSize: 14,
                    onTap: _clear,
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: _KeypadTile(
                  label: '⌫',
                  gradient: const [Color(0xFFFF2E93), Color(0xFFE11D48)],
                  shadow: const Color(0xFF9F1239),
                  textColor: Colors.white,
                  fontSize: 19,
                  onTap: _backspace,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _KeypadTile(
                  label: 'Go! 🚀',
                  gradient: const [Color(0xFF00E676), Color(0xFF00BFA5)],
                  shadow: const Color(0xFF047857),
                  textColor: Colors.white,
                  fontSize: 16.5,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    onSubmit();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberRow(
    List<String> keys,
    List<List<Color>> gradients,
    List<Color> shadows,
  ) {
    return Row(
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          Expanded(
            child: _KeypadTile(
              label: keys[i],
              gradient: gradients[i],
              shadow: shadows[i],
              textColor: Colors.white,
              fontSize: 21,
              onTap: () => _append(keys[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _KeypadTile extends StatefulWidget {
  const _KeypadTile({
    required this.label,
    required this.gradient,
    required this.shadow,
    required this.textColor,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final List<Color> gradient;
  final Color shadow;
  final Color textColor;
  final double fontSize;
  final VoidCallback onTap;

  @override
  State<_KeypadTile> createState() => _KeypadTileState();
}

class _KeypadTileState extends State<_KeypadTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    const depth = 4.0;
    final offset = _down ? depth - 0.5 : 0.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _down = false),
      child: Padding(
        padding: const EdgeInsets.only(bottom: depth),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              top: depth,
              bottom: -depth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.shadow,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 70),
              curve: Curves.easeOut,
              height: 45,
              transform: Matrix4.translationValues(0, offset, 0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.gradient,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Text(
                widget.label,
                style: GoogleFonts.fredoka(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w700,
                  color: widget.textColor,
                  shadows: widget.textColor == Colors.white
                      ? const [
                          Shadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1.5)),
                        ]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
