import 'package:flutter_test/flutter_test.dart';
import 'package:speed_math_adventure/data/models/curriculum_models.dart';
import 'package:speed_math_adventure/data/repositories/curriculum_repository.dart';
import 'package:speed_math_adventure/domain/step_builder.dart';

MethodDetail _dummyMethod({required String visualEngine}) {
  return MethodDetail(
    id: 'test-m',
    gradeId: 'g3',
    gradeLabel: 'Grade 3',
    operation: 'multiply',
    operationLabel: 'Multiply',
    topic: 'Topic',
    methodName: 'TEST METHOD',
    subtitle: 'Sub',
    difficulty: 1,
    badge: const MethodBadge(icon: '🎯', name: 'Test'),
    visualEngine: visualEngine,
    kidIntro: '',
    steps: const [],
    examples: const [],
    testYourself: const [],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GuidedMicroStep.check edge cases', () {
    const step = GuidedMicroStep(
      stepNumber: 1,
      prompt: 'Test?',
      expected: '-12',
      accepted: ['12', 'minus12'],
      hint: 'Hint',
      voiceLine: 'Voice',
    );

    test('rejects empty or whitespace-only inputs', () {
      expect(step.check(''), isFalse);
      expect(step.check('   '), isFalse);
    });

    test('normalizes unicode minus, commas, spaces, and case', () {
      expect(step.check('-12'), isTrue);
      expect(step.check('−12'), isTrue);
      expect(step.check('  − 12  '), isTrue);
      expect(step.check('12'), isTrue);
      expect(step.check('MINUS12'), isTrue);
      expect(step.check('13'), isFalse);
    });
  });

  group('StepBuilder specialized engines & boundary cases', () {
    test('Unit Fraction Shortcut handles addition, ASCII subtraction, unicode subtraction, and spaces', () {
      final fracMethod = _dummyMethod(visualEngine: 'fraction-butterfly');

      // Addition with extra whitespace
      const addEx = ExerciseItem(
        id: 'f1',
        question: '  1 / 3 + 1 / 5  ',
        answer: '8/15',
        hint: '',
        solutionSteps: [],
        targetSeconds: 8,
        acceptedAnswers: ['8/15'],
      );
      final addSteps = StepBuilder.buildStepsForExercise(fracMethod, addEx);
      expect(addSteps.length, 3);
      expect(addSteps[0].expected, '8');
      expect(addSteps[1].expected, '15');
      expect(addSteps[2].check('8/15'), isTrue);

      // Subtraction with unicode minus
      const subEx = ExerciseItem(
        id: 'f2',
        question: '1/3 − 1/7',
        answer: '4/21',
        hint: '',
        solutionSteps: [],
        targetSeconds: 8,
        acceptedAnswers: ['4/21'],
      );
      final subSteps = StepBuilder.buildStepsForExercise(fracMethod, subEx);
      expect(subSteps.length, 3);
      expect(subSteps[0].expected, '4');
      expect(subSteps[1].expected, '21');
      expect(subSteps[2].check('4/21'), isTrue);

      // Non-unit fraction (2/3 + 1/4) falls back to general extractor, NOT unit-fraction shortcut
      const nonUnitEx = ExerciseItem(
        id: 'f3',
        question: '2/3 + 1/4',
        answer: '11/12',
        hint: 'Butterfly!',
        solutionSteps: ['Cross multiply: 2×4 + 1×3 = 11', 'Final: 11/12'],
        targetSeconds: 10,
        acceptedAnswers: ['11/12'],
      );
      final nonUnitSteps = StepBuilder.buildStepsForExercise(fracMethod, nonUnitEx);
      expect(nonUnitSteps.length, 2);
      expect(nonUnitSteps[0].expected, '11');
      expect(nonUnitSteps[1].expected, '11/12');
    });

    test('Reference-Circles triggers for 5..9 boundary products and falls back outside 5..9', () {
      final refMethod = _dummyMethod(visualEngine: 'reference-circles');

      // Lower boundary: 5 × 5 using ASCII x
      const minEx = ExerciseItem(
        id: 'r1',
        question: '5 x 5',
        answer: '25',
        hint: '',
        solutionSteps: [],
        targetSeconds: 6,
        acceptedAnswers: ['25'],
      );
      final minSteps = StepBuilder.buildStepsForExercise(refMethod, minEx);
      expect(minSteps.length, 4);
      expect(minSteps[0].check('5'), isTrue);
      expect(minSteps[0].check('-5'), isTrue); // accepts signed circle diff
      expect(minSteps[1].expected, '0'); // 5 - 5 = 0
      expect(minSteps[2].expected, '0'); // 0 × 10 = 0
      expect(minSteps[3].expected, '25'); // 0 + 25 = 25

      // Upper boundary: 9 * 9 using *
      const maxEx = ExerciseItem(
        id: 'r2',
        question: '9 * 9',
        answer: '81',
        hint: '',
        solutionSteps: [],
        targetSeconds: 6,
        acceptedAnswers: ['81'],
      );
      final maxSteps = StepBuilder.buildStepsForExercise(refMethod, maxEx);
      expect(maxSteps.length, 4);
      expect(maxSteps[3].expected, '81');

      // Outside 5..9 (e.g., 98 × 97) uses general extractor, not below-10 reference
      const bigEx = ExerciseItem(
        id: 'r3',
        question: '98 × 97',
        answer: '9506',
        hint: 'Ref 100',
        solutionSteps: ['98 - 3 = 95', '95 × 100 = 9500', '9500 + 6 = 9506'],
        targetSeconds: 12,
        acceptedAnswers: ['9506'],
      );
      final bigSteps = StepBuilder.buildStepsForExercise(refMethod, bigEx);
      expect(bigSteps.length, 3); // 2 intermediate + 1 final
      expect(bigSteps[0].expected, '95');
      expect(bigSteps[1].expected, '9500');
      expect(bigSteps[2].expected, '9506');
    });

    test('General extractor handles empty steps, trailing periods, remainders, and >3 steps cap', () {
      final generic = _dummyMethod(visualEngine: 'generic');

      // Empty solutionSteps -> single final answer step with fallback hint
      const emptyEx = ExerciseItem(
        id: 'g1',
        question: '12 × 11',
        answer: '132',
        hint: '',
        solutionSteps: [],
        targetSeconds: 8,
        acceptedAnswers: ['132'],
      );
      final emptySteps = StepBuilder.buildStepsForExercise(generic, emptyEx);
      expect(emptySteps.length, 1);
      expect(emptySteps.first.expected, '132');
      expect(emptySteps.first.hint, contains('132'));

      // More than 3 intermediate equations -> capped at 3 intermediate + 1 final = 4 steps
      const longEx = ExerciseItem(
        id: 'g2',
        question: '25 ÷ 4',
        answer: '6 R 1',
        hint: 'Divide by 4',
        solutionSteps: [
          'First: 4 × 6 = 24.',
          'Second: 25 - 24 = 1.',
          'Third: quotient = 6 R 1.',
          'Fourth: extra = 99.',
          'Done: 6 R 1',
        ],
        targetSeconds: 10,
        acceptedAnswers: ['6 R 1'],
      );
      final longSteps = StepBuilder.buildStepsForExercise(generic, longEx);
      expect(longSteps.length, 4);
      expect(longSteps[0].expected, '24'); // trailing period stripped
      expect(longSteps[1].expected, '1');
      expect(longSteps[2].expected, '6 R 1');
      expect(longSteps[3].expected, '6 R 1');
    });
  });

  group('Exhaustive curriculum validation across all 60 methods', () {
    test('StepBuilder produces valid solvable micro-steps for every exercise in all 60 methods', () async {
      final repo = CurriculumRepository();
      final curriculum = await repo.loadCurriculum();
      var totalExercisesChecked = 0;

      for (final meta in curriculum.methods) {
        final detail = await repo.loadMethod(meta);
        for (final ex in detail.testYourself) {
          final steps = StepBuilder.buildStepsForExercise(detail, ex);
          expect(steps, isNotEmpty, reason: '${meta.id} / ${ex.id} produced no steps');
          for (final s in steps) {
            expect(s.prompt.trim(), isNotEmpty, reason: 'Empty prompt in ${meta.id}/${ex.id}');
            expect(s.expected.trim(), isNotEmpty, reason: 'Empty expected in ${meta.id}/${ex.id}');
            expect(s.hint.trim(), isNotEmpty, reason: 'Empty hint in ${meta.id}/${ex.id}');
            expect(s.voiceLine.trim(), isNotEmpty, reason: 'Empty voiceLine in ${meta.id}/${ex.id}');
          }
          expect(
            steps.last.check(ex.answer),
            isTrue,
            reason: 'Final step for ${meta.id}/${ex.id} did not accept "${ex.answer}"',
          );
          totalExercisesChecked++;
        }
      }

      expect(totalExercisesChecked, greaterThan(200));
    });
  });
}
