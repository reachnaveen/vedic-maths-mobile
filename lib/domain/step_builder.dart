import '../data/models/curriculum_models.dart';

class GuidedMicroStep {
  const GuidedMicroStep({
    required this.stepNumber,
    required this.prompt,
    required this.expected,
    required this.hint,
    required this.voiceLine,
    this.accepted = const [],
  });

  final int stepNumber;
  final String prompt;
  final String expected;
  final String hint;
  final String voiceLine;
  final List<String> accepted;

  bool check(String input) {
    final norm = _norm(input);
    if (norm.isEmpty) return false;
    if (_norm(expected) == norm) return true;
    for (final a in accepted) {
      if (_norm(a) == norm) return true;
    }
    return false;
  }

  static String _norm(String s) {
    return s.trim().toLowerCase().replaceAll(',', '').replaceAll(' ', '').replaceAll('−', '-');
  }
}

/// Builds interactive step-by-step micro-challenges for ANY exercise across all 60 methods.
class StepBuilder {
  static List<GuidedMicroStep> buildStepsForExercise(
    MethodDetail method,
    ExerciseItem exercise,
  ) {
    // Special high-clarity 3-step guide for Unit Fraction Shortcut (1/a + 1/b)
    final unitFracMatch = RegExp(
      r'^\s*1\s*/\s*(\d+)\s*([+\-−])\s*1\s*/\s*(\d+)\s*$',
    ).firstMatch(exercise.question);
    if (unitFracMatch != null && method.visualEngine == 'fraction-butterfly') {
      final a = int.parse(unitFracMatch.group(1)!);
      final isSub = unitFracMatch.group(2) != '+';
      final b = int.parse(unitFracMatch.group(3)!);
      final top = isSub ? (b - a).abs() : (a + b);
      final bottom = a * b;
      return [
        GuidedMicroStep(
          stepNumber: 1,
          prompt: isSub
              ? 'Top Shortcut: Subtract the two bottom numbers ($b − $a = ?)'
              : 'Top Shortcut: Add the two bottom numbers ($a + $b = ?)',
          expected: '$top',
          hint: isSub ? '$b minus $a equals $top!' : '$a plus $b equals $top!',
          voiceLine: isSub
              ? 'Step 1: For the top number, subtract $b minus $a.'
              : 'Step 1: For the top number, add the bottom numbers $a plus $b.',
        ),
        GuidedMicroStep(
          stepNumber: 2,
          prompt: 'Bottom Shortcut: Multiply the bottom numbers ($a × $b = ?)',
          expected: '$bottom',
          hint: '$a times $b equals $bottom!',
          voiceLine: 'Step 2: For the bottom number, multiply $a times $b.',
        ),
        GuidedMicroStep(
          stepNumber: 3,
          prompt: 'Write the final fraction answer (top / bottom):',
          expected: exercise.answer,
          accepted: ['$top/$bottom', ...exercise.acceptedAnswers],
          hint: 'Put $top on top and $bottom on the bottom: $top/$bottom!',
          voiceLine: 'Final step! Put $top over $bottom to write the answer!',
        ),
      ];
    }

    // Special 4-step Reference-Circles guide for small products below 10 (e.g., 8 × 6)
    final mulMatch = RegExp(r'^\s*(\d+)\s*[×x*]\s*(\d+)\s*$').firstMatch(exercise.question);
    if (mulMatch != null && method.visualEngine == 'reference-circles') {
      final a = int.parse(mulMatch.group(1)!);
      final b = int.parse(mulMatch.group(2)!);
      if (a >= 5 && a <= 9 && b >= 5 && b <= 9) {
        final dA = 10 - a;
        final dB = 10 - b;
        final cross = a - dB;
        final subtotal = cross * 10;
        final prod = dA * dB;
        final ans = subtotal + prod;
        return [
          GuidedMicroStep(
            stepNumber: 1,
            prompt: 'Circles below 10: How far below 10 is $a?',
            expected: '$dA',
            accepted: ['-$dA'],
            hint: '10 − $a = $dA!',
            voiceLine: 'Step 1: Using reference number 10, how far below 10 is $a?',
          ),
          GuidedMicroStep(
            stepNumber: 2,
            prompt: 'Subtract crossways: $a − $dB (or $b − $dA) = ?',
            expected: '$cross',
            hint: '$a minus $dB equals $cross!',
            voiceLine: 'Step 2: Subtract diagonally, $a minus $dB.',
          ),
          GuidedMicroStep(
            stepNumber: 3,
            prompt: 'Multiply by Reference Number (10): $cross × 10 = ?',
            expected: '$subtotal',
            hint: 'Stick a zero on $cross to get $subtotal!',
            voiceLine: 'Step 3: Multiply $cross by the reference number 10!',
          ),
          GuidedMicroStep(
            stepNumber: 4,
            prompt: 'Multiply circles ($dA × $dB = $prod) and add to $subtotal:',
            expected: '$ans',
            accepted: exercise.acceptedAnswers,
            hint: '$subtotal + $prod = $ans!',
            voiceLine: 'Final step! Multiply the circles $dA times $dB and add to $subtotal!',
          ),
        ];
      }
    }

    // General smart step extractor from solutionSteps for ALL 60 methods
    final steps = <GuidedMicroStep>[];
    final eqRegex = RegExp(r'=\s*([\-−]?[\d.,/]+(?:\s*R\s*\d+)?)');

    for (var i = 0; i < exercise.solutionSteps.length; i++) {
      final rawStep = exercise.solutionSteps[i].trim();
      final isLast = i == exercise.solutionSteps.length - 1;
      if (isLast) continue; // We always add the clean Final Answer step at the end

      final matches = eqRegex.allMatches(rawStep).toList();
      if (matches.isNotEmpty) {
        final lastMatch = matches.last;
        final targetVal = lastMatch.group(1)!.replaceAll(RegExp(r'\.$'), '').trim();
        final lhs = rawStep.substring(0, lastMatch.start).trim();
        if (lhs.isNotEmpty && targetVal.isNotEmpty && steps.length < 3) {
          steps.add(
            GuidedMicroStep(
              stepNumber: steps.length + 1,
              prompt: '$lhs = ?',
              expected: targetVal,
              hint: rawStep,
              voiceLine: 'Step ${steps.length + 1}: Solve $lhs',
            ),
          );
        }
      }
    }

    steps.add(
      GuidedMicroStep(
        stepNumber: steps.length + 1,
        prompt: 'Final Answer for ${exercise.question} =',
        expected: exercise.answer,
        accepted: exercise.acceptedAnswers,
        hint: exercise.hint.isNotEmpty ? exercise.hint : 'The answer is ${exercise.answer}!',
        voiceLine: 'Final step! Type your final answer for ${exercise.question}.',
      ),
    );

    return steps;
  }
}
