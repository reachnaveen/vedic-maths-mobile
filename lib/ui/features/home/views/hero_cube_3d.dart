import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CubeFaceDef {
  const CubeFaceDef({
    required this.symbol,
    required this.label,
    required this.opId,
    required this.color,
    required this.normal,
  });

  final String symbol;
  final String label;
  final String opId;
  final Color color;
  final List<double> normal;
}

const List<CubeFaceDef> _kCubeFaces = [
  CubeFaceDef(symbol: '×', label: 'MULTIPLY', opId: 'multiply', color: Color(0xFFF59E0B), normal: [0, 0, 1]),
  CubeFaceDef(symbol: '+', label: 'ADD', opId: 'add', color: Color(0xFF10B981), normal: [1, 0, 0]),
  CubeFaceDef(symbol: '−', label: 'SUBTRACT', opId: 'subtract', color: Color(0xFFF43F5E), normal: [0, 0, -1]),
  CubeFaceDef(symbol: '÷', label: 'DIVIDE', opId: 'divide', color: Color(0xFF0EA5E9), normal: [-1, 0, 0]),
  CubeFaceDef(symbol: '10', label: 'SPEED', opId: 'multiply', color: Color(0xFF8B5CF6), normal: [0, -1, 0]),
  CubeFaceDef(symbol: '⭐', label: 'SURPRISE', opId: 'all', color: Color(0xFFEC4899), normal: [0, 1, 0]),
];

/// Interactive GPU-accelerated 3D Perspective Math Toy Cube.
/// Kids can drag-spin it in 3D or tap it for a parabolic 3D tumble roll!
class HeroCube3D extends StatefulWidget {
  const HeroCube3D({
    super.key,
    required this.onRollOperation,
    required this.onPlaySurprise,
  });

  final ValueChanged<String> onRollOperation;
  final ValueChanged<String> onPlaySurprise;

  @override
  State<HeroCube3D> createState() => _HeroCube3DState();
}

class _HeroCube3DState extends State<HeroCube3D> with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _rollController;

  double _rotX = -0.35;
  double _rotY = 0.45;
  double _startRotX = -0.35;
  double _startRotY = 0.45;
  double _targetRotX = -0.35;
  double _targetRotY = 0.45;

  CubeFaceDef? _lastRolled;
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _rollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    )..addListener(() {
        final t = Curves.easeOutBack.transform(_rollController.value.clamp(0.0, 1.0));
        setState(() {
          _rotX = _startRotX + (_targetRotX - _startRotX) * t;
          _rotY = _startRotY + (_targetRotY - _startRotY) * t;
        });
      });
  }

  @override
  void dispose() {
    _idleController.dispose();
    _rollController.dispose();
    super.dispose();
  }

  void _triggerRoll() {
    HapticFeedback.mediumImpact();
    final pickIdx = _rng.nextInt(4); // multiply, add, subtract, divide
    final picked = _kCubeFaces[pickIdx];
    _startRotX = _rotX;
    _startRotY = _rotY;

    // Spin a full 360° + align chosen face forward
    final targetAngles = switch (pickIdx) {
      0 => (-0.25, 0.20),
      1 => (-0.25, -math.pi / 2 + 0.2),
      2 => (-0.25, math.pi + 0.2),
      _ => (-0.25, math.pi / 2 + 0.2),
    };
    _targetRotX = targetAngles.$1 + math.pi * 2;
    _targetRotY = targetAngles.$2 + math.pi * 2;
    _lastRolled = picked;
    _rollController.forward(from: 0);
    widget.onRollOperation(picked.opId);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _rotY += details.delta.dx * 0.014;
              _rotX -= details.delta.dy * 0.014;
            });
          },
          onTap: _triggerRoll,
          child: AnimatedBuilder(
            animation: Listenable.merge([_idleController, _rollController]),
            builder: (context, _) {
              final bob = math.sin(_idleController.value * 2 * math.pi) * 6;
              final leap = _rollController.isAnimating
                  ? -math.sin(_rollController.value * math.pi) * 26
                  : 0.0;
              final driftY = _rollController.isAnimating
                  ? 0.0
                  : _idleController.value * 2 * math.pi;

              final rx = _rotX;
              final ry = _rotY + driftY;

              return SizedBox(
                width: 148,
                height: 148,
                child: Transform.translate(
                  offset: Offset(0, bob + leap),
                  child: CustomPaint(
                    painter: _Cube3DPainter(rotX: rx, rotY: ry),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        if (_lastRolled == null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFCD34D), width: 2),
            ),
            child: const Text(
              '🎲 Tap or Spin 3D Cube!',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
          )
        else
          GestureDetector(
            onTap: () => widget.onPlaySurprise(_lastRolled!.opId),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                '🚀 Play ${_lastRolled!.label} Trick!',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Cube3DPainter extends CustomPainter {
  _Cube3DPainter({required this.rotX, required this.rotY});

  final double rotX;
  final double rotY;

  static const double _half = 44.0;

  // 8 vertices of a cube centered at origin
  static const List<List<double>> _verts = [
    [-_half, -_half, _half],
    [_half, -_half, _half],
    [_half, _half, _half],
    [-_half, _half, _half],
    [-_half, -_half, -_half],
    [_half, -_half, -_half],
    [_half, _half, -_half],
    [-_half, _half, -_half],
  ];

  static const List<List<int>> _faceIndices = [
    [0, 1, 2, 3], // front (+z)
    [1, 5, 6, 2], // right (+x)
    [5, 4, 7, 6], // back (-z)
    [4, 0, 3, 7], // left (-x)
    [4, 5, 1, 0], // top (-y)
    [3, 2, 6, 7], // bottom (+y)
  ];

  List<double> _rotate(List<double> v) {
    final x = v[0];
    final y = v[1];
    final z = v[2];
    // Rotate around Y
    final cosY = math.cos(rotY);
    final sinY = math.sin(rotY);
    final x1 = x * cosY + z * sinY;
    final z1 = -x * sinY + z * cosY;
    // Rotate around X
    final cosX = math.cos(rotX);
    final sinX = math.sin(rotX);
    final y2 = y * cosX - z1 * sinX;
    final z2 = y * sinX + z1 * cosX;
    return [x1, y2, z2];
  }

  Offset _project(List<double> v, Size size) {
    const fov = 320.0;
    final scale = fov / (fov - v[2]);
    return Offset(size.width / 2 + v[0] * scale, size.height / 2 + v[1] * scale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Soft ground shadow under floating cube
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.88),
        width: 78,
        height: 16,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final rotated = _verts.map(_rotate).toList();

    // Sort faces painter's-algorithm style by average Z depth
    final order = List<int>.generate(6, (i) => i);
    order.sort((a, b) {
      final za = _faceIndices[a].fold<double>(0, (s, idx) => s + rotated[idx][2]) / 4;
      final zb = _faceIndices[b].fold<double>(0, (s, idx) => s + rotated[idx][2]) / 4;
      return za.compareTo(zb);
    });

    for (final fi in order) {
      final idxs = _faceIndices[fi];
      final p0 = _project(rotated[idxs[0]], size);
      final p1 = _project(rotated[idxs[1]], size);
      final p2 = _project(rotated[idxs[2]], size);
      final p3 = _project(rotated[idxs[3]], size);

      // Back-face cull using 2D signed area
      final cross = (p1.dx - p0.dx) * (p2.dy - p0.dy) - (p1.dy - p0.dy) * (p2.dx - p0.dx);
      if (cross <= 0) continue;

      final face = _kCubeFaces[fi];
      final path = Path()
        ..moveTo(p0.dx, p0.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();

      // Subtle lighting shade based on face center Z
      final avgZ = idxs.fold<double>(0, (s, idx) => s + rotated[idx][2]) / 4;
      final light = ((avgZ + _half) / (2 * _half)).clamp(0.45, 1.0);
      final shaded = Color.lerp(Colors.black, face.color, 0.55 + light * 0.45)!;

      canvas.drawPath(path, Paint()..color = shaded);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round,
      );

      // Draw crisp math symbol centered on face (clipped cleanly to face polygon)
      if (cross > 2000) {
        canvas.save();
        canvas.clipPath(path);
        final center = Offset(
          (p0.dx + p1.dx + p2.dx + p3.dx) / 4,
          (p0.dy + p1.dy + p2.dy + p3.dy) / 4,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: face.symbol,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2 + 4));

        final lbl = TextPainter(
          text: TextSpan(
            text: face.label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: Colors.white,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        lbl.paint(canvas, center + Offset(-lbl.width / 2, 13));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Cube3DPainter oldDelegate) =>
      oldDelegate.rotX != rotX || oldDelegate.rotY != rotY;
}
