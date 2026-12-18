import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../core/toy_button_3d.dart';
import '../../home/view_models/home_view_model.dart';

class DragBuildTab extends StatefulWidget {
  const DragBuildTab({
    super.key,
    required this.method,
    required this.homeViewModel,
    required this.onCelebrate,
  });

  final MethodDetail method;
  final HomeViewModel homeViewModel;
  final VoidCallback onCelebrate;

  @override
  State<DragBuildTab> createState() => _DragBuildTabState();
}

class _DragBuildTabState extends State<DragBuildTab> {
  int _exampleIdx = 0;
  final Map<String, String> _placed = {};
  String? _selectedTile; // Accessibility tap-to-place helper
  String? _feedback;
  bool _solved = false;

  List<MethodExample> get _examplesWithDrag =>
      widget.method.examples.where((e) => e.dragChallenge != null).toList();

  MethodExample get _activeExample => _examplesWithDrag[_exampleIdx];
  DragChallenge get _challenge => _activeExample.dragChallenge!;

  void _resetForExample(int idx) {
    setState(() {
      _exampleIdx = idx;
      _placed.clear();
      _selectedTile = null;
      _feedback = null;
      _solved = false;
    });
  }

  void _handleDrop(DragSlot slot, String tileValue) {
    if (_placed.containsKey(slot.id)) return;
    if (tileValue.trim() == slot.expected.trim()) {
      HapticFeedback.mediumImpact();
      setState(() {
        _placed[slot.id] = tileValue;
        _selectedTile = null;
        _feedback = '✨ Nice! "$tileValue" fits ${slot.label}!';
      });
      if (_placed.length == _challenge.slots.length) {
        setState(() {
          _solved = true;
          _feedback = '🎉 ${_challenge.celebration}';
        });
        widget.homeViewModel.audioService.playCelebration();
        widget.homeViewModel.recordDragSolved(widget.method.id);
        widget.onCelebrate();
      } else {
        widget.homeViewModel.audioService.playStepJingle();
      }
    } else {
      widget.homeViewModel.audioService.playWrong();
      setState(() {
        _feedback = '🤔 Almost! Hint for ${slot.label}: ${slot.zoneHint}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_examplesWithDrag.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Try Step-by-Step or Quiz for this trick!'),
        ),
      );
    }

    final placedValues = _placed.values.toList();
    final remainingTiles = <String>[];
    final usedCounts = <String, int>{};
    for (final v in placedValues) {
      usedCounts[v] = (usedCounts[v] ?? 0) + 1;
    }
    final seenCounts = <String, int>{};
    for (final t in _challenge.tiles) {
      final used = usedCounts[t] ?? 0;
      final seen = seenCounts[t] ?? 0;
      if (seen < used) {
        seenCounts[t] = seen + 1;
      } else {
        remainingTiles.add(t);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
      children: [
        if (_examplesWithDrag.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_examplesWithDrag.length, (i) {
                final ex = _examplesWithDrag[i];
                final active = i == _exampleIdx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 10),
                  child: GestureDetector(
                    onTap: () => _resetForExample(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: active
                            ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF0EA5E9)])
                            : null,
                        color: active ? null : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
                      ),
                      child: Text(
                        'Puzzle ${i + 1}: ${ex.problem}',
                        style: GoogleFonts.fredoka(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.white : const Color(0xFF334155),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

        // Puzzle Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF6EE7B7), width: 3),
          ),
          child: Column(
            children: [
              Text(
                _activeExample.problem,
                style: GoogleFonts.fredoka(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _challenge.instruction,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 16),

              // Drop Zones
              Wrap(
                spacing: 10,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: _challenge.slots.map((slot) {
                  final filledVal = _placed[slot.id];
                  return DragTarget<String>(
                    onAcceptWithDetails: (details) => _handleDrop(slot, details.data),
                    builder: (context, candidateData, _) {
                      final hovering = candidateData.isNotEmpty;
                      return GestureDetector(
                        onTap: () {
                          if (_selectedTile != null && filledVal == null) {
                            _handleDrop(slot, _selectedTile!);
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 145,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: filledVal != null
                                ? const Color(0xFFDCFCE7)
                                : hovering
                                    ? const Color(0xFFFEF3C7)
                                    : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: filledVal != null
                                  ? const Color(0xFF10B981)
                                  : hovering
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFF94A3B8),
                              width: 2.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                slot.label,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (filledVal != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    '✓ $filledVal',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              else
                                Text(
                                  slot.zoneHint,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Feedback Banner
              if (_feedback != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _solved ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _solved ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _feedback!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ),

              // Draggable Number Tiles Tray
              if (!_solved) ...[
                Text(
                  'Drag a block into a box (or tap a block, then tap a box):',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: remainingTiles.map((tile) {
                    final isSelected = _selectedTile == tile;
                    final chip = _TileChip(label: tile, highlighted: isSelected);
                    return Draggable<String>(
                      data: tile,
                      feedback: Material(
                        color: Colors.transparent,
                        child: Transform.scale(scale: 1.12, child: chip),
                      ),
                      childWhenDragging: Opacity(opacity: 0.3, child: chip),
                      child: GestureDetector(
                        onTap: () {
                          widget.homeViewModel.audioService.playClick();
                          setState(() => _selectedTile = isSelected ? null : tile);
                        },
                        child: chip,
                      ),
                    );
                  }).toList(),
                ),
              ] else
                ToyButton3D(
                  gradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  shadowColor: const Color(0xFF6D28D9),
                  onTap: () => _resetForExample((_exampleIdx + 1) % _examplesWithDrag.length),
                  child: Text(
                    _examplesWithDrag.length > 1 ? 'Play Next Puzzle 🚀' : 'Play Again 🔄',
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TileChip extends StatelessWidget {
  const _TileChip({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: highlighted
              ? const [Color(0xFF8B5CF6), Color(0xFFEC4899)]
              : const [Color(0xFFFBBF24), Color(0xFFF97316)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.fredoka(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
