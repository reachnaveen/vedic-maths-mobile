import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../core/app_themes.dart';
import '../../../core/toy_button_3d.dart';
import '../../home/view_models/home_view_model.dart';

class WatchMagicTab extends StatefulWidget {
  const WatchMagicTab({
    super.key,
    required this.method,
    required this.homeViewModel,
    this.onNextMode,
  });

  final MethodDetail method;
  final HomeViewModel homeViewModel;
  final VoidCallback? onNextMode;

  @override
  State<WatchMagicTab> createState() => _WatchMagicTabState();
}

class _WatchMagicTabState extends State<WatchMagicTab> {
  int _exampleIdx = 0;
  int _stepIdx = 0;
  bool _isPlaying = false;
  Timer? _timer;

  MethodExample get _example => widget.method.examples[_exampleIdx];
  List<String> get _walkthrough => _example.walkthrough.isNotEmpty
      ? _example.walkthrough
      : ['Watch how ${_example.problem} = ${_example.answer}!'];

  @override
  void initState() {
    super.initState();
    _speakCurrentStep();
  }

  @override
  void didUpdateWidget(covariant WatchMagicTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.method.id != widget.method.id ||
        oldWidget.method.examples.length != widget.method.examples.length) {
      _timer?.cancel();
      _isPlaying = false;
      _exampleIdx = 0;
      _stepIdx = 0;
      _speakCurrentStep();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.homeViewModel.speechService.stop();
    super.dispose();
  }

  void _speakCurrentStep() {
    if (widget.method.examples.isEmpty) return;
    if (!widget.homeViewModel.progress.voiceEnabled) return;
    widget.homeViewModel.speechService.speak(_walkthrough[_stepIdx]);
  }

  void _goToStep(int next) {
    final clamped = next.clamp(0, _walkthrough.length - 1);
    setState(() => _stepIdx = clamped);
    if (clamped == _walkthrough.length - 1) {
      widget.homeViewModel.audioService.playCelebration();
    } else {
      widget.homeViewModel.audioService.playStepJingle();
    }
    _speakCurrentStep();
  }

  void _togglePlay() {
    if (_isPlaying) {
      _timer?.cancel();
      setState(() => _isPlaying = false);
      return;
    }
    setState(() => _isPlaying = true);
    if (_stepIdx >= _walkthrough.length - 1) {
      _goToStep(0);
    } else {
      _speakCurrentStep();
    }
    final speed = widget.homeViewModel.progress.defaultSpeed;
    final delayMs = speed == 'slow' ? 4200 : (speed == 'fast' ? 2100 : 3100);
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: delayMs), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_stepIdx + 1 < _walkthrough.length) {
        _goToStep(_stepIdx + 1);
      } else {
        t.cancel();
        setState(() => _isPlaying = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.method.examples.isEmpty) {
      return const Center(child: Text('No examples available for this trick yet.'));
    }

    final voiceOn = widget.homeViewModel.progress.voiceEnabled;
    final buddy = getBuddyById(widget.homeViewModel.progress.buddyAvatar);
    final isLast = _stepIdx == _walkthrough.length - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
      children: [
        // Example selector pills
        if (widget.method.examples.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(widget.method.examples.length, (i) {
                final ex = widget.method.examples[i];
                final active = i == _exampleIdx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 10),
                  child: GestureDetector(
                    onTap: () {
                      _timer?.cancel();
                      widget.homeViewModel.audioService.playPop();
                      setState(() {
                        _isPlaying = false;
                        _exampleIdx = i;
                        _stepIdx = 0;
                      });
                      _speakCurrentStep();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: active
                            ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)])
                            : null,
                        color: active ? null : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: active ? Colors.white : const Color(0xFFCBD5E1),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        'Example ${i + 1}: ${ex.problem}',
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

        // ANIMATED MAGIC STAGE CARD
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF00D4FF), width: 3.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D4FF).withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              // Stage Header
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Step ${_stepIdx + 1} of ${_walkthrough.length}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF6D28D9),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      final next = !voiceOn;
                      widget.homeViewModel.updateProgress(
                        widget.homeViewModel.progress.copyWith(voiceEnabled: next),
                      );
                      if (next) {
                        widget.homeViewModel.speechService.speak(_walkthrough[_stepIdx]);
                      } else {
                        widget.homeViewModel.speechService.stop();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: voiceOn ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: voiceOn ? const Color(0xFF4ADE80) : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: Text(
                        voiceOn ? '🗣️ Voice ON' : '🔇 Voice OFF',
                        style: GoogleFonts.fredoka(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: voiceOn ? const Color(0xFF166534) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Tappable Step Progress Pips
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_walkthrough.length, (i) {
                  final active = i == _stepIdx;
                  final passed = i < _stepIdx;
                  return GestureDetector(
                    onTap: () {
                      _timer?.cancel();
                      setState(() => _isPlaying = false);
                      _goToStep(i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 26 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        gradient: active
                            ? const LinearGradient(
                                colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                              )
                            : null,
                        color: active
                            ? null
                            : (passed ? const Color(0xFF34D399) : const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),

              // Dynamic Visual Stage Renderer
              _buildVisualStage(),
              const SizedBox(height: 16),

              // Animated Speech Bubble Explanation (tap to re-read aloud!)
              GestureDetector(
                onTap: () {
                  widget.homeViewModel.speechService.speak(_walkthrough[_stepIdx]);
                },
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: Container(
                    key: ValueKey('$_exampleIdx-$_stepIdx'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isLast
                            ? const [Color(0xFFFEF3C7), Color(0xFFDCFCE7)]
                            : const [Color(0xFFF0F9FF), Color(0xFFF5F3FF)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isLast ? const Color(0xFFF59E0B) : const Color(0xFFBAE6FD),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isLast ? '🎉' : buddy.emoji, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _walkthrough[_stepIdx],
                                style: GoogleFonts.nunito(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '🔊 Tap bubble to hear ${buddy.name} again',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Playback Controls
              Row(
                children: [
                  ToyButton3D(
                    backgroundColor: const Color(0xFFF1F5F9),
                    shadowColor: const Color(0xFFCBD5E1),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    onTap: _stepIdx > 0 ? () => _goToStep(_stepIdx - 1) : null,
                    child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF334155)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ToyButton3D(
                      gradient: _isPlaying
                          ? const [Color(0xFFF97316), Color(0xFFEF4444)]
                          : const [Color(0xFF10B981), Color(0xFF0EA5E9)],
                      shadowColor: _isPlaying ? const Color(0xFFB91C1C) : const Color(0xFF0369A1),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onTap: _togglePlay,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _isPlaying
                                  ? 'Pause Magic'
                                  : (isLast ? 'Replay Magic' : 'Auto-Play'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.fredoka(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ToyButton3D(
                    gradient: const [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                    shadowColor: const Color(0xFF4338CA),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    onTap: _stepIdx + 1 < _walkthrough.length
                        ? () => _goToStep(_stepIdx + 1)
                        : null,
                    child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                  ),
                ],
              ),
              if (isLast && widget.onNextMode != null) ...[
                const SizedBox(height: 12),
                ToyButton3D(
                  gradient: const [Color(0xFFF59E0B), Color(0xFFEC4899)],
                  shadowColor: const Color(0xFFBE185D),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  onTap: widget.onNextMode,
                  child: Center(
                    child: Text(
                      '🧩 Try Drag & Build!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // How the Trick Works — Kid Recipe Steps
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFFDE68A), width: 2.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📖 Magic Recipe Steps',
                style: GoogleFonts.fredoka(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 10),
              ...widget.method.steps.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${s.stepNumber}',
                          style: GoogleFonts.fredoka(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              style: GoogleFonts.fredoka(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              s.description,
                              style: GoogleFonts.nunito(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF475569),
                              ),
                            ),
                            if (s.tip.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  '💡 ${s.tip}',
                                  style: GoogleFonts.nunito(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF7C3AED),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVisualStage() {
    final v = _example.visual;
    final engine = widget.method.visualEngine;

    // 1. REFERENCE CIRCLES STAGE (with explicit Reference Number × Ref subtotal!)
    if (engine == 'reference-circles' && v.containsKey('a') && v.containsKey('b') && v.containsKey('ref')) {
      final ref = v['ref'];
      final a = v['a'];
      final b = v['b'];
      final diffA = v['diffA'];
      final diffB = v['diffB'];
      final cross = v['crossResult'];
      final subtotal = v['subtotal'];
      final prod = v['circleProduct'];
      final showCircles = _stepIdx >= 1;
      final showCross = _stepIdx >= 2;
      final showSub = _stepIdx >= 3;
      final showFinal = _stepIdx >= _walkthrough.length - 1;

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Reference number pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: showSub ? const Color(0xFFFEF3C7) : const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: showSub ? const Color(0xFFF59E0B) : const Color(0xFF8B5CF6),
                    width: 2.5,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'REF',
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF6D28D9),
                      ),
                    ),
                    Text(
                      '($ref)',
                      style: GoogleFonts.fredoka(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5B21B6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              _NumberWithCircle(number: '$a', diff: '$diffA', showCircle: showCircles),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '×',
                  style: GoogleFonts.fredoka(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
              _NumberWithCircle(number: '$b', diff: '$diffB', showCircle: showCircles),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (showCross && cross != null)
                _FormulaBadge(
                  label: 'Crossways = $cross',
                  color: const Color(0xFFE0F2FE),
                  textColor: const Color(0xFF0369A1),
                ),
              if (showSub && subtotal != null)
                _FormulaBadge(
                  label: '$cross × $ref = $subtotal',
                  color: const Color(0xFFFEF3C7),
                  textColor: const Color(0xFFB45309),
                ),
              if (showFinal && prod != null)
                _FormulaBadge(
                  label: 'Circles = $prod → ${_example.answer} 🎉',
                  color: const Color(0xFFDCFCE7),
                  textColor: const Color(0xFF15803D),
                ),
            ],
          ),
        ],
      );
    }

    // 2. FRACTION BUTTERFLY / UNIT FRACTION SHORTCUT STAGE
    if (engine == 'fraction-butterfly' && v.containsKey('d1') && v.containsKey('d2')) {
      final n1 = v['n1'] ?? 1;
      final d1 = v['d1'];
      final n2 = v['n2'] ?? 1;
      final d2 = v['d2'];
      final op = (v['op'] ?? '+').toString();
      final isUnit = v['mode'] == 'unit-shortcut' || (n1 == 1 && n2 == 1);
      final showTop = _stepIdx >= 1;
      final showBottom = _stepIdx >= 2;
      final showAns = _stepIdx >= _walkthrough.length - 1;

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _FractionBlock(top: '$n1', bottom: '$d1', color: const Color(0xFF0EA5E9)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  op,
                  style: GoogleFonts.fredoka(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFEC4899),
                  ),
                ),
              ),
              _FractionBlock(top: '$n2', bottom: '$d2', color: const Color(0xFF8B5CF6)),
              if (showAns) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('=', style: GoogleFonts.fredoka(fontSize: 30, fontWeight: FontWeight.w700)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF34D399), Color(0xFF10B981)]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    _example.answer,
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (showTop)
                _FormulaBadge(
                  label: isUnit
                      ? 'TOP: $d1 $op $d2'
                      : 'TOP WINGS: ($n1×$d2) $op ($n2×$d1)',
                  color: const Color(0xFFFEF3C7),
                  textColor: const Color(0xFF92400E),
                ),
              if (showBottom)
                _FormulaBadge(
                  label: 'BOTTOM: $d1 × $d2',
                  color: const Color(0xFFEDE9FE),
                  textColor: const Color(0xFF5B21B6),
                ),
            ],
          ),
        ],
      );
    }

    // 3. UNIVERSAL ANIMATED TOY-BLOCK STAGE FOR ALL OTHER 60 TRICKS
    final showFinal = _stepIdx >= _walkthrough.length - 1;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  _example.problem,
                  style: GoogleFonts.fredoka(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              if (showFinal) ...[
                Text(
                  '  =  ',
                  style: GoogleFonts.fredoka(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFDE047),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE047),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _example.answer,
                    style: GoogleFonts.fredoka(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _walkthrough.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _stepIdx ? 24 : 9,
              height: 9,
              decoration: BoxDecoration(
                color: i <= _stepIdx ? const Color(0xFF10B981) : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NumberWithCircle extends StatelessWidget {
  const _NumberWithCircle({
    required this.number,
    required this.diff,
    required this.showCircle,
  });

  final String number;
  final String diff;
  final bool showCircle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF2563EB)]),
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: GoogleFonts.fredoka(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedScale(
          scale: showCircle ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.elasticOut,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF59E0B), width: 2.5),
            ),
            alignment: Alignment.center,
            child: Text(
              diff,
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFB45309),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FractionBlock extends StatelessWidget {
  const _FractionBlock({
    required this.top,
    required this.bottom,
    required this.color,
  });

  final String top;
  final String bottom;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2.5),
      ),
      child: Column(
        children: [
          Text(
            top,
            style: GoogleFonts.fredoka(fontSize: 22, fontWeight: FontWeight.w700, color: color),
          ),
          Container(
            width: 34,
            height: 3,
            margin: const EdgeInsets.symmetric(vertical: 3),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          ),
          Text(
            bottom,
            style: GoogleFonts.fredoka(fontSize: 22, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

class _FormulaBadge extends StatelessWidget {
  const _FormulaBadge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: GoogleFonts.fredoka(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
