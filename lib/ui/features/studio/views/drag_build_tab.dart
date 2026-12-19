import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../core/app_themes.dart';
import '../../../core/toy_button_3d.dart';
import '../../home/view_models/home_view_model.dart';

class DragBuildTab extends StatefulWidget {
  const DragBuildTab({
    super.key,
    required this.method,
    required this.homeViewModel,
    required this.onCelebrate,
    this.onNextMode,
  });

  final MethodDetail method;
  final HomeViewModel homeViewModel;
  final VoidCallback onCelebrate;
  final VoidCallback? onNextMode;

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
    final buddy = getBuddyById(widget.homeViewModel.progress.buddyAvatar);
    if (tileValue.trim() == slot.expected.trim()) {
      HapticFeedback.mediumImpact();
      setState(() {
        _placed[slot.id] = tileValue;
        _selectedTile = null;
        _feedback = '${buddy.emoji} Nice! "$tileValue" fits ${slot.label}!';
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
        _feedback = '${buddy.emoji} Almost! Hint for ${slot.label}: ${slot.zoneHint}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_examplesWithDrag.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFBAE6FD), width: 2.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🪜', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text(
                  'Try Step-by-Step or Quiz for this trick!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                if (widget.onNextMode != null) ...[
                  const SizedBox(height: 14),
                  ToyButton3D(
                    gradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                    shadowColor: const Color(0xFF6D28D9),
                    onTap: widget.onNextMode,
                    child: Text(
                      'Go to Step-by-Step 🪜',
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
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
                        border: Border.all(
                          color: active ? Colors.white : const Color(0xFFCBD5E1),
                          width: 2,
                        ),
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
            border: Border.all(color: const Color(0xFF00E676), width: 3.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E676).withValues(alpha: 0.32),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              // Progress Header + Reset button
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF6EE7B7)),
                    ),
                    child: Text(
                      '🧩 ${_placed.length} / ${_challenge.slots.length} Placed',
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF047857),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_placed.isNotEmpty)
                    IconButton(
                      tooltip: 'Reset Puzzle',
                      onPressed: () {
                        widget.homeViewModel.audioService.playClick();
                        _resetForExample(_exampleIdx);
                      },
                      icon: const Icon(Icons.refresh_rounded, color: Color(0xFF64748B)),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _activeExample.problem,
                style: GoogleFonts.fredoka(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _challenge.instruction,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 14.5,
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
                  final readyForTap = _selectedTile != null && filledVal == null;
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
                          width: 150,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: filledVal != null
                                ? const Color(0xFFDCFCE7)
                                : hovering
                                    ? const Color(0xFFFEF3C7)
                                    : readyForTap
                                        ? const Color(0xFFF5F3FF)
                                        : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: filledVal != null
                                  ? const Color(0xFF10B981)
                                  : hovering
                                      ? const Color(0xFFF59E0B)
                                      : readyForTap
                                          ? const Color(0xFF8B5CF6)
                                          : const Color(0xFF94A3B8),
                              width: readyForTap || hovering ? 3 : 2.2,
                            ),
                            boxShadow: readyForTap
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                slot.label,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF334155),
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (filledVal != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                                    ),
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
                                  readyForTap ? 'Tap here! 👇' : slot.zoneHint,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: readyForTap
                                        ? const Color(0xFF7C3AED)
                                        : const Color(0xFF94A3B8),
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
                  _selectedTile != null
                      ? '✨ Selected "$_selectedTile" — now tap a glowing box above!'
                      : 'Drag a block into a box (or tap a block, then tap a box):',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _selectedTile != null
                        ? const Color(0xFF7C3AED)
                        : const Color(0xFF64748B),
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
                          HapticFeedback.selectionClick();
                          widget.homeViewModel.audioService.playClick();
                          setState(() => _selectedTile = isSelected ? null : tile);
                        },
                        child: chip,
                      ),
                    );
                  }).toList(),
                ),
              ] else ...[
                ToyButton3D(
                  gradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  shadowColor: const Color(0xFF6D28D9),
                  onTap: () => _resetForExample((_exampleIdx + 1) % _examplesWithDrag.length),
                  child: Center(
                    child: Text(
                      _examplesWithDrag.length > 1 ? 'Play Next Puzzle 🚀' : 'Play Again 🔄',
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (widget.onNextMode != null) ...[
                  const SizedBox(height: 10),
                  ToyButton3D(
                    gradient: const [Color(0xFF10B981), Color(0xFF0EA5E9)],
                    shadowColor: const Color(0xFF0369A1),
                    onTap: widget.onNextMode,
                    child: Center(
                      child: Text(
                        '🪜 Try Step-by-Step Next!',
                        style: GoogleFonts.fredoka(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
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
    return AnimatedScale(
      scale: highlighted ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 140),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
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
              color: (highlighted ? const Color(0xFF7C3AED) : const Color(0xFFEA580C))
                  .withValues(alpha: 0.3),
              blurRadius: 7,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          style: GoogleFonts.fredoka(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
