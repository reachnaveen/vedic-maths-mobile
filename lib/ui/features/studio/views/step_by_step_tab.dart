import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../../domain/step_builder.dart';
import '../../../core/toy_button_3d.dart';
import '../../home/view_models/home_view_model.dart';

class StepByStepTab extends StatefulWidget {
  const StepByStepTab({
    super.key,
    required this.method,
    required this.homeViewModel,
    required this.onCelebrate,
  });

  final MethodDetail method;
  final HomeViewModel homeViewModel;
  final VoidCallback onCelebrate;

  @override
  State<StepByStepTab> createState() => _StepByStepTabState();
}

class _StepByStepTabState extends State<StepByStepTab> {
  int _exerciseIdx = 0;
  int _stepIdx = 0;
  final TextEditingController _answerCtrl = TextEditingController();
  bool _showHint = false;
  bool _exerciseDone = false;
  String? _errorMsg;
  final List<String> _completedLog = [];

  late List<GuidedMicroStep> _steps;

  ExerciseItem get _exercise => widget.method.testYourself[_exerciseIdx];

  @override
  void initState() {
    super.initState();
    _loadExercise(0);
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }

  void _loadExercise(int idx) {
    _exerciseIdx = idx;
    _stepIdx = 0;
    _showHint = false;
    _exerciseDone = false;
    _errorMsg = null;
    _completedLog.clear();
    _answerCtrl.clear();
    if (widget.method.testYourself.isNotEmpty) {
      _steps = StepBuilder.buildStepsForExercise(widget.method, _exercise);
    } else {
      _steps = const [];
    }
  }

  void _checkStep() {
    if (_steps.isEmpty) return;
    final current = _steps[_stepIdx];
    final input = _answerCtrl.text.trim();
    if (current.check(input)) {
      _completedLog.add('✓ ${current.prompt.replaceAll('?', current.expected)}');
      _answerCtrl.clear();
      _showHint = false;
      _errorMsg = null;
      if (_stepIdx + 1 < _steps.length) {
        setState(() => _stepIdx++);
        widget.homeViewModel.audioService.playStepJingle();
      } else {
        setState(() => _exerciseDone = true);
        widget.homeViewModel.audioService.playCelebration();
        widget.homeViewModel.recordStepSolved(widget.method.id);
        widget.onCelebrate();
      }
    } else {
      widget.homeViewModel.audioService.playWrong();
      setState(() => _errorMsg = 'Not quite — try again or tap 💡 Hint!');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.method.testYourself.isEmpty) {
      return const Center(child: Text('No practice exercises available yet.'));
    }

    final current = _steps[_stepIdx];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
      children: [
        // Problem switcher pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(widget.method.testYourself.length, (i) {
              final active = i == _exerciseIdx;
              return Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 10),
                child: GestureDetector(
                  onTap: () {
                    widget.homeViewModel.audioService.playClick();
                    setState(() => _loadExercise(i));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF7C3AED) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFC4B5FD), width: 2),
                    ),
                    child: Text(
                      'Q${i + 1}',
                      style: GoogleFonts.fredoka(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : const Color(0xFF4C1D95),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFC4B5FD), width: 3),
          ),
          child: Column(
            children: [
              Text(
                'Solve Step by Step',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _exercise.question,
                style: GoogleFonts.fredoka(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),

              // Completed micro-steps log
              if (_completedLog.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF6EE7B7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _completedLog
                        .map(
                          (line) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              line,
                              style: GoogleFonts.nunito(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF065F46),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),

              if (_exerciseDone) ...[
                const Text('🏆', style: TextStyle(fontSize: 52)),
                const SizedBox(height: 6),
                Text(
                  'Awesome! ${_exercise.question} = ${_exercise.answer}!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF059669),
                  ),
                ),
                const SizedBox(height: 14),
                ToyButton3D(
                  gradient: const [Color(0xFF10B981), Color(0xFF0EA5E9)],
                  shadowColor: const Color(0xFF0369A1),
                  onTap: () {
                    setState(() {
                      _loadExercise((_exerciseIdx + 1) % widget.method.testYourself.length);
                    });
                  },
                  child: Text(
                    'Next Problem 🚀',
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ] else ...[
                // Active micro-step prompt
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDDD6FE), width: 2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Step ${_stepIdx + 1}/${_steps.length}: ${current.prompt}',
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF7C3AED)),
                        onPressed: () => widget.homeViewModel.speechService.speak(current.voiceLine),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _answerCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.fredoka(fontSize: 24, fontWeight: FontWeight.w700),
                        onSubmitted: (_) => _checkStep(),
                        decoration: InputDecoration(
                          hintText: 'Type answer...',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 2),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ToyButton3D(
                      gradient: const [Color(0xFF10B981), Color(0xFF14B8A6)],
                      shadowColor: const Color(0xFF0F766E),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      onTap: _checkStep,
                      child: Text(
                        'Check ✓',
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                if (_errorMsg != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      _errorMsg!,
                      style: GoogleFonts.nunito(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFE11D48),
                      ),
                    ),
                  ),

                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () {
                    widget.homeViewModel.audioService.playPop();
                    setState(() => _showHint = !_showHint);
                  },
                  icon: const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFD97706)),
                  label: Text(
                    _showHint ? 'Hide Hint' : 'Need a Hint?',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFB45309),
                    ),
                  ),
                ),

                if (_showHint)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '💡 ${current.hint}',
                      style: GoogleFonts.nunito(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
