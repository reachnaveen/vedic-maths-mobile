import 'package:flutter_test/flutter_test.dart';
import 'package:speed_math_adventure/data/models/curriculum_models.dart';
import 'package:speed_math_adventure/data/models/progress_model.dart';
import 'package:speed_math_adventure/ui/core/app_themes.dart';

void main() {
  group('ExerciseItem.isCorrectAnswer & JSON parsing edge cases', () {
    test('normalizes whitespace, commas, case, and unicode minus', () {
      const item = ExerciseItem(
        id: 'e1',
        question: '1000 × 2',
        answer: '2000',
        hint: 'Add zeros',
        solutionSteps: [],
        targetSeconds: 8,
        acceptedAnswers: ['2000', '2,000'],
      );

      expect(item.isCorrectAnswer('2000'), isTrue);
      expect(item.isCorrectAnswer('  2,000  '), isTrue);
      expect(item.isCorrectAnswer('2 000'), isTrue);
      expect(item.isCorrectAnswer(''), isFalse);
      expect(item.isCorrectAnswer('   '), isFalse);
      expect(item.isCorrectAnswer('1999'), isFalse);
    });

    test('matches unicode minus and negative ASCII hyphen interchangeably', () {
      const negItem = ExerciseItem(
        id: 'e2',
        question: '6 - 10',
        answer: '-4',
        hint: '',
        solutionSteps: [],
        targetSeconds: 5,
        acceptedAnswers: ['-4'],
      );

      expect(negItem.isCorrectAnswer('-4'), isTrue);
      expect(negItem.isCorrectAnswer('−4'), isTrue);
      expect(negItem.isCorrectAnswer(' − 4 '), isTrue);
      expect(negItem.isCorrectAnswer('4'), isFalse);
    });

    test('matches case-insensitive remainder answers and alternate forms', () {
      const remItem = ExerciseItem(
        id: 'e3',
        question: '25 ÷ 4',
        answer: '6 R 1',
        hint: '',
        solutionSteps: [],
        targetSeconds: 10,
        acceptedAnswers: ['6 R 1', '6.25'],
      );

      expect(remItem.isCorrectAnswer('6 r 1'), isTrue);
      expect(remItem.isCorrectAnswer('6R1'), isTrue);
      expect(remItem.isCorrectAnswer('6.25'), isTrue);
      expect(remItem.isCorrectAnswer('6 R 2'), isFalse);
    });

    test('handles missing and null fields cleanly in fromJson factories', () {
      final ex = ExerciseItem.fromJson({'answer': '42'});
      expect(ex.id, '');
      expect(ex.targetSeconds, 10);
      expect(ex.acceptedAnswers, ['42']);
      expect(ex.isCorrectAnswer('42'), isTrue);

      final emptyEx = ExerciseItem.fromJson({});
      expect(emptyEx.acceptedAnswers, isEmpty);
      expect(emptyEx.isCorrectAnswer(''), isFalse);

      final badge = MethodBadge.fromJson(null);
      expect(badge.icon, '✨');
      expect(badge.name, 'Math Star');

      final meta = MethodMeta.fromJson({});
      expect(meta.operation, 'multiply');
      expect(meta.difficulty, 1);
      expect(meta.visualEngine, 'generic');

      final curr = CurriculumData.fromJson({});
      expect(curr.title, 'Speed Math Adventure');
      expect(curr.methods, isEmpty);
      expect(curr.totalMethods, 0);

      final detail = MethodDetail.fromJson({});
      expect(detail.steps, isEmpty);
      expect(detail.examples, isEmpty);
      expect(detail.testYourself, isEmpty);

      final example = MethodExample.fromJson({});
      expect(example.dragChallenge, isNull);
      expect(example.walkthrough, isEmpty);
    });
  });

  group('ProgressModel edge cases', () {
    test('totalStars and completedCount ignore 0-star entries', () {
      const p = ProgressModel(
        methodStars: {'m1': 3, 'm2': 0, 'm3': 2, 'm4': 0},
      );
      expect(p.totalStars, 5);
      expect(p.completedCount, 2);
    });

    test('fromJson({}) uses safe defaults and handles numeric doubles', () {
      final defaults = ProgressModel.fromJson({});
      expect(defaults.soundEnabled, isTrue);
      expect(defaults.jinglesEnabled, isTrue);
      expect(defaults.voiceEnabled, isTrue);
      expect(defaults.bgTheme, 'meadow');
      expect(defaults.buddyAvatar, 'owl');
      expect(defaults.lastMethodId, 'ch01-m1');

      final parsed = ProgressModel.fromJson({
        'methodStars': {'m1': 3.0},
        'bestTimes': {'m1': 12.0},
        'soundEnabled': false,
        'jinglesEnabled': false,
        'voiceEnabled': false,
        'customBgTop': 0xFF112233.toDouble(),
      });
      expect(parsed.methodStars['m1'], 3);
      expect(parsed.bestTimes['m1'], 12);
      expect(parsed.soundEnabled, isFalse);
      expect(parsed.jinglesEnabled, isFalse);
      expect(parsed.voiceEnabled, isFalse);
      expect(parsed.customBgTop, 0xFF112233);
    });

    test('copyWith updates only requested fields', () {
      const original = ProgressModel(
        bgTheme: 'space',
        buddyAvatar: 'fox',
        voicePersona: 'sparkle',
      );
      final updated = original.copyWith(buddyAvatar: 'dino');
      expect(updated.bgTheme, 'space');
      expect(updated.buddyAvatar, 'dino');
      expect(updated.voicePersona, 'sparkle');
    });
  });

  group('Theme helpers & toFriendlyTitle edge cases', () {
    test('getWorldThemeById and getBuddyById fall back safely on unknown IDs', () {
      expect(getWorldThemeById('unknown-world').id, kWorldThemes.first.id);
      expect(getWorldThemeById('').id, kWorldThemes.first.id);
      expect(getWorldThemeById('space').id, 'space');

      expect(getBuddyById('unknown-buddy').id, kBuddyAvatars.first.id);
      expect(getBuddyById('').id, kBuddyAvatars.first.id);
      expect(getBuddyById('dino').name, 'Rex');
    });

    test('gradeGradient returns valid 2-color gradients for all grades and unknown fallback', () {
      for (final g in ['g1-2', 'g3', 'g4', 'g5', 'g6', 'unknown']) {
        expect(gradeGradient(g).length, 2);
      }
    });

    test('toFriendlyTitle handles empty strings, extra spaces, math tokens, and small words', () {
      expect(toFriendlyTitle(''), '');
      expect(toFriendlyTitle('   '), '');
      expect(toFriendlyTitle('  MULTIPLY   BY   11  '), 'Multiply by 11');
      expect(toFriendlyTitle('THE ART OF ×11'), 'The Art of ×11');
      expect(toFriendlyTitle('1/2 + 1/3'), '1/2 + 1/3');
      expect(toFriendlyTitle('OF THE MAGIC'), 'Of the Magic');
    });
  });
}
