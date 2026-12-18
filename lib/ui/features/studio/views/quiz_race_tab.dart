import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../core/toy_button_3d.dart';
import '../../home/view_models/home_view_model.dart';

class QuizRaceTab extends StatefulWidget {
  const QuizRaceTab({
    super.key,
    required this.method,
    required this.homeViewModel,
    required this.onCelebrate,
  });

  final MethodDetail method;
  final HomeViewModel homeViewModel;
  final VoidCallback onCelebrate;

  @override
  State<QuizRaceTab> createState() => _QuizRaceTabState();
}

class _QuizRaceTabState extends State<QuizRaceTab> {
  int _qIdx = 0;
  int _correctCount = 0;
  int _elapsedSec = 0;
  bool _finished = false;
  bool _raceMode = false;
  String? _lastFeedback;
  bool? _lastCorrect;
  final TextEditingController _ctrl = TextEditingController();
  Timer? _timer;

  List<ExerciseItem> get _questions => widget.method.testYourself;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_finished) {
        setState(() => _elapsedSec++);
      }
    });
  }

  void _restart({bool? race}) {
    setState(() {
      if (race != null) _raceMode = race;
      _qIdx = 0;
      _correctCount = 0;
      _elapsedSec = 0;
      _finished = false;
      _lastFeedback = null;
      _lastCorrect = null;
      _ctrl.clear();
    });
    _startTimer();
  }

  void _submitAnswer() {
    if (_questions.isEmpty || _finished) return;
    final q = _questions[_qIdx];
    final ok = q.isCorrectAnswer(_ctrl.text);
    _ctrl.clear();

    if (ok) {
      _correctCount++;
      widget.homeViewModel.audioService.playStepJingle();
    } else {
      widget.homeViewModel.audioService.playWrong();
    }

    if (_qIdx + 1 < _questions.length) {
      setState(() {
        _lastCorrect = ok;
        _lastFeedback = ok
            ? '🌟 Spot on! ${q.question} = ${q.answer}!'
            : 'Almost! ${q.question} = ${q.answer}. ${q.hint}';
        _qIdx++;
      });
    } else {
      _timer?.cancel();
      final ratio = _correctCount / _questions.length;
      final stars = ratio >= 0.9 ? 3 : (ratio >= 0.6 ? 2 : (_correctCount > 0 ? 1 : 0));
      widget.homeViewModel.recordQuizComplete(widget.method.id, stars, _elapsedSec);
      if (stars >= 2) {
        widget.homeViewModel.audioService.playCelebration();
        widget.onCelebrate();
      }
      setState(() {
        _finished = true;
        _lastCorrect = ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const Center(child: Text('No quiz questions found for this trick.'));
    }

    if (_finished) {
      final ratio = _correctCount / _questions.length;
      final stars = ratio >= 0.9 ? 3 : (ratio >= 0.6 ? 2 : (_correctCount > 0 ? 1 : 0));
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFFCD34D), width: 3.5),
            ),
            child: Column(
              children: [
                Text(stars >= 2 ? '🏆' : '🌟', style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 8),
                Text(
                  stars == 3
                      ? 'Math Champion!'
                      : (stars == 2 ? 'Great Job!' : 'Good Practice!'),
                  style: GoogleFonts.fredoka(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (i) => Icon(
                      Icons.star_rounded,
                      size: 46,
                      color: i < stars ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Score: $_correctCount / ${_questions.length}  •  Time: ${_elapsedSec}s',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 20),
                ToyButton3D(
                  gradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  shadowColor: const Color(0xFF6D28D9),
                  onTap: () => _restart(),
                  child: Text(
                    'Play Again 🔄',
                    style: GoogleFonts.fredoka(
                      fontSize: 17,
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

    final q = _questions[_qIdx];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
      children: [
        // Mode switcher (Quiz vs Beat the Calculator)
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _restart(race: false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: !_raceMode ? const Color(0xFF0EA5E9) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF7DD3FC), width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '📝 Test Yourself',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: !_raceMode ? Colors.white : const Color(0xFF0369A1),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () => _restart(race: true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _raceMode ? const Color(0xFFF97316) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFFDBA74), width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '⚡ Beat Calculator',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _raceMode ? Colors.white : const Color(0xFFEA580C),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Quiz Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFFCD34D), width: 3),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${_qIdx + 1} / ${_questions.length}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '⏱️ ${_elapsedSec}s • ✅ $_correctCount',
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                q.question,
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _ctrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(fontSize: 28, fontWeight: FontWeight.w700),
                onSubmitted: (_) => _submitAnswer(),
                decoration: InputDecoration(
                  hintText: 'Your answer...',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ToyButton3D(
                gradient: const [Color(0xFF10B981), Color(0xFF0EA5E9)],
                shadowColor: const Color(0xFF0369A1),
                onTap: _submitAnswer,
                child: Center(
                  child: Text(
                    'Submit Answer ✨',
                    style: GoogleFonts.fredoka(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              if (_lastFeedback != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _lastCorrect == true
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _lastFeedback!,
                    style: GoogleFonts.nunito(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: _lastCorrect == true
                          ? const Color(0xFF166534)
                          : const Color(0xFF9F1239),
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
