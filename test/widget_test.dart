import 'package:flutter_test/flutter_test.dart';
import 'package:speed_math_adventure/data/models/curriculum_models.dart';
import 'package:speed_math_adventure/data/models/progress_model.dart';
import 'package:speed_math_adventure/data/repositories/curriculum_repository.dart';
import 'package:speed_math_adventure/domain/step_builder.dart';
import 'package:speed_math_adventure/ui/core/app_themes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Loads curriculum.json and parses all 60 math trick JSON files cleanly', () async {
    final repo = CurriculumRepository();
    final curriculum = await repo.loadCurriculum();

    expect(curriculum.totalMethods, 60);
    expect(curriculum.methods.length, 60);
    expect(curriculum.grades.length, 5);
    expect(curriculum.operations.length, 4);

    for (final meta in curriculum.methods) {
      final detail = await repo.loadMethod(meta);
      expect(detail.id, meta.id);
      expect(detail.examples.isNotEmpty, isTrue);
      expect(detail.testYourself.isNotEmpty, isTrue);
    }
  });

  test('StepBuilder builds explicit Reference-10 ×10 step and Unit Fraction shortcut steps', () {
    const refMethod = MethodDetail(
      id: 'ch01-m1',
      gradeId: 'g3',
      gradeLabel: 'Grade 3',
      operation: 'multiply',
      operationLabel: 'Multiply',
      topic: 'Magic Circles',
      methodName: 'THE SPEED MATHEMATICS METHOD',
      subtitle: 'Below 10',
      difficulty: 1,
      badge: MethodBadge(icon: '🎯', name: 'Starter'),
      visualEngine: 'reference-circles',
      kidIntro: '',
      steps: [],
      examples: [],
      testYourself: [],
    );

    const exMul = ExerciseItem(
      id: 'ty-1',
      question: '8 × 6',
      answer: '48',
      hint: '',
      solutionSteps: [],
      targetSeconds: 7,
      acceptedAnswers: ['48'],
    );

    final mulSteps = StepBuilder.buildStepsForExercise(refMethod, exMul);
    expect(mulSteps.length, 4);
    expect(mulSteps[2].expected, '40'); // 4 × 10 = 40 explicit reference step!
    expect(mulSteps[3].expected, '48');

    const fracMethod = MethodDetail(
      id: 'frac-unit',
      gradeId: 'g4',
      gradeLabel: 'Grade 4',
      operation: 'add',
      operationLabel: 'Add',
      topic: 'Fractions',
      methodName: 'UNIT FRACTION SHORTCUT',
      subtitle: '1/a + 1/b',
      difficulty: 2,
      badge: MethodBadge(icon: '🦋', name: 'Fraction'),
      visualEngine: 'fraction-butterfly',
      kidIntro: '',
      steps: [],
      examples: [],
      testYourself: [],
    );

    const exFrac = ExerciseItem(
      id: 'ty-f',
      question: '1/4 + 1/5',
      answer: '9/20',
      hint: '',
      solutionSteps: [],
      targetSeconds: 8,
      acceptedAnswers: ['9/20'],
    );

    final fracSteps = StepBuilder.buildStepsForExercise(fracMethod, exFrac);
    expect(fracSteps.length, 3);
    expect(fracSteps[0].expected, '9');
    expect(fracSteps[1].expected, '20');
    expect(fracSteps[2].check('9/20'), isTrue);
  });

  test('ProgressModel round-trips JSON serialization cleanly', () {
    const model = ProgressModel(
      methodStars: {'ch01-m1': 3},
      dragCompleted: {'ch01-m1': true},
      bgTheme: 'space',
      buddyAvatar: 'fox',
      voicePersona: 'sparkle',
      customBgTop: 0xFFFED7AA,
      customBgBottom: 0xFFA7F3D0,
    );

    final restored = ProgressModel.fromJson(model.toJson());
    expect(restored.totalStars, 3);
    expect(restored.bgTheme, 'space');
    expect(restored.buddyAvatar, 'fox');
    expect(restored.voicePersona, 'sparkle');
    expect(restored.customBgTop, 0xFFFED7AA);
    expect(restored.customBgBottom, 0xFFA7F3D0);
  });

  test('toFriendlyTitle converts ALL CAPS method names to kid-friendly Title Case', () {
    expect(
      toFriendlyTitle('THE SPEED MATHEMATICS METHOD'),
      'The Speed Mathematics Method',
    );
    expect(
      toFriendlyTitle('USING 5 AS A REFERENCE NUMBER'),
      'Using 5 as a Reference Number',
    );
  });
}
