import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speed_math_adventure/data/models/curriculum_models.dart';
import 'package:speed_math_adventure/data/models/progress_model.dart';
import 'package:speed_math_adventure/data/repositories/curriculum_repository.dart';
import 'package:speed_math_adventure/data/repositories/progress_repository.dart';
import 'package:speed_math_adventure/data/services/audio_jingle_service.dart';
import 'package:speed_math_adventure/data/services/speech_service.dart';
import 'package:speed_math_adventure/ui/features/home/view_models/home_view_model.dart';

class _NoOpSpeechService extends SpeechService {
  @override
  Future<void> speak(String text, {String? overridePersonaId}) async {}

  @override
  Future<void> previewPersona(String personaId) async {}

  @override
  Future<void> stop() async {}
}

class _SpyAudioService extends AudioJingleService {
  int clicks = 0;
  int pops = 0;
  int stepJingles = 0;
  int celebrations = 0;
  int wrongs = 0;

  @override
  Future<void> playClick() async => clicks++;

  @override
  Future<void> playPop() async => pops++;

  @override
  Future<void> playWrong() async => wrongs++;

  @override
  Future<void> playStepJingle({String? overrideStyle}) async => stepJingles++;

  @override
  Future<void> playCelebration({String? overrideStyle}) async => celebrations++;
}

class _FailingCurriculumRepository extends CurriculumRepository {
  @override
  Future<CurriculumData> loadCurriculum() async {
    throw Exception('Disk read failed');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ProgressRepository edge cases', () {
    test('returns default ProgressModel when storage is empty or contains corrupt JSON', () async {
      final repo = ProgressRepository();

      final emptyLoaded = await repo.load();
      expect(emptyLoaded.totalStars, 0);
      expect(emptyLoaded.bgTheme, 'meadow');

      SharedPreferences.setMockInitialValues({
        'speed_math_adventure_mobile_v1': '{not valid json!!!',
      });
      final recovered = await repo.load();
      expect(recovered.totalStars, 0);
      expect(recovered.buddyAvatar, 'owl');
    });

    test('persists and reloads full ProgressModel state', () async {
      final repo = ProgressRepository();
      const saved = ProgressModel(
        methodStars: {'ch01-m1': 3, 'ch02-m1': 2},
        dragCompleted: {'ch01-m1': true},
        stepCompleted: {'ch01-m1': true},
        bestTimes: {'ch01-m1': 14},
        bgTheme: 'candy',
        buddyAvatar: 'unicorn',
        voicePersona: 'robocalc',
        jingleStyle: 'arcade',
        customBgTop: 0xFF123456,
        customBgBottom: 0xFF654321,
        defaultSpeed: 'fast',
        lastMethodId: 'ch02-m1',
      );

      await repo.save(saved);
      final reloaded = await repo.load();

      expect(reloaded.totalStars, 5);
      expect(reloaded.dragCompleted['ch01-m1'], isTrue);
      expect(reloaded.stepCompleted['ch01-m1'], isTrue);
      expect(reloaded.bestTimes['ch01-m1'], 14);
      expect(reloaded.bgTheme, 'candy');
      expect(reloaded.buddyAvatar, 'unicorn');
      expect(reloaded.voicePersona, 'robocalc');
      expect(reloaded.jingleStyle, 'arcade');
      expect(reloaded.customBgTop, 0xFF123456);
      expect(reloaded.customBgBottom, 0xFF654321);
      expect(reloaded.defaultSpeed, 'fast');
      expect(reloaded.lastMethodId, 'ch02-m1');
    });
  });

  group('HomeViewModel state & edge conditions', () {
    test('handles initialization error gracefully without throwing', () async {
      final vm = HomeViewModel(
        curriculumRepository: _FailingCurriculumRepository(),
        progressRepository: ProgressRepository(),
        speechService: _NoOpSpeechService(),
        audioService: _SpyAudioService(),
      );

      expect(vm.continueMethod, isNull);
      await vm.initialize();

      expect(vm.isLoading, isFalse);
      expect(vm.curriculum, isNull);
      expect(vm.error, contains('Disk read failed'));
      expect(vm.filteredMethods, isEmpty);
      expect(vm.continueMethod, isNull);
    });

    test('filters methods by grade, operation, combined filters, and search edge cases', () async {
      final vm = HomeViewModel(
        curriculumRepository: CurriculumRepository(),
        progressRepository: ProgressRepository(),
        speechService: _NoOpSpeechService(),
        audioService: _SpyAudioService(),
      );
      await vm.initialize();

      expect(vm.filteredMethods.length, 60);

      // Operation filter
      vm.setSelectedOperation('divide');
      expect(vm.filteredMethods, isNotEmpty);
      expect(vm.filteredMethods.every((m) => m.operation == 'divide'), isTrue);

      // Combined operation + grade filter
      vm.setSelectedGrade('g3');
      expect(
        vm.filteredMethods.every((m) => m.operation == 'divide' && m.gradeId == 'g3'),
        isTrue,
      );

      // Search with leading/trailing spaces & mixed case
      vm.setSelectedOperation('all');
      vm.setSelectedGrade('all');
      vm.setSearchQuery('   FRACTION   ');
      expect(vm.filteredMethods, isNotEmpty);

      // Search with zero matches
      vm.setSearchQuery('zzzz-no-such-trick-999');
      expect(vm.filteredMethods, isEmpty);

      // Clearing search restores all 60
      vm.setSearchQuery('');
      expect(vm.filteredMethods.length, 60);
    });

    test('recordQuizComplete preserves high-water-mark stars and fastest bestTime', () async {
      final vm = HomeViewModel(
        curriculumRepository: CurriculumRepository(),
        progressRepository: ProgressRepository(),
        speechService: _NoOpSpeechService(),
        audioService: _SpyAudioService(),
      );
      await vm.initialize();

      await vm.recordQuizComplete('ch01-m1', 2, 30);
      expect(vm.progress.methodStars['ch01-m1'], 2);
      expect(vm.progress.bestTimes['ch01-m1'], 30);

      // Better stars + faster time -> updates both
      await vm.recordQuizComplete('ch01-m1', 3, 18);
      expect(vm.progress.methodStars['ch01-m1'], 3);
      expect(vm.progress.bestTimes['ch01-m1'], 18);

      // Lower stars + slower time -> keeps high-water-mark 3 stars and best 18s!
      await vm.recordQuizComplete('ch01-m1', 1, 45);
      expect(vm.progress.methodStars['ch01-m1'], 3);
      expect(vm.progress.bestTimes['ch01-m1'], 18);
    });

    test('toggleAudioAll handles partial states and plays jingle only when turning ON', () async {
      final audio = _SpyAudioService();
      final vm = HomeViewModel(
        curriculumRepository: CurriculumRepository(),
        progressRepository: ProgressRepository(),
        speechService: _NoOpSpeechService(),
        audioService: audio,
      );
      await vm.initialize();

      // Both ON -> turns both OFF (no jingle)
      await vm.toggleAudioAll();
      expect(vm.progress.soundEnabled, isFalse);
      expect(vm.progress.jinglesEnabled, isFalse);
      expect(audio.stepJingles, 0);

      // Both OFF -> turns both ON (plays step jingle)
      await vm.toggleAudioAll();
      expect(vm.progress.soundEnabled, isTrue);
      expect(vm.progress.jinglesEnabled, isTrue);
      expect(audio.stepJingles, 1);

      // Partial state (sound OFF, jingles ON) -> turns both OFF
      await vm.updateProgress(vm.progress.copyWith(soundEnabled: false, jinglesEnabled: true));
      await vm.toggleAudioAll();
      expect(vm.progress.soundEnabled, isFalse);
      expect(vm.progress.jinglesEnabled, isFalse);
    });

    test('resetQuestProgress clears stars/completions while preserving user theme, buddy & voice', () async {
      final vm = HomeViewModel(
        curriculumRepository: CurriculumRepository(),
        progressRepository: ProgressRepository(),
        speechService: _NoOpSpeechService(),
        audioService: _SpyAudioService(),
      );
      await vm.initialize();

      await vm.updateProgress(
        vm.progress.copyWith(
          bgTheme: 'space',
          buddyAvatar: 'robot',
          voicePersona: 'sparkle',
          jingleStyle: 'magic',
          defaultSpeed: 'slow',
        ),
      );
      await vm.recordQuizComplete('ch01-m1', 3, 15);
      await vm.recordDragSolved('ch01-m1');
      await vm.recordStepSolved('ch01-m1');

      await vm.resetQuestProgress();

      expect(vm.progress.totalStars, 0);
      expect(vm.progress.methodStars, isEmpty);
      expect(vm.progress.dragCompleted, isEmpty);
      expect(vm.progress.stepCompleted, isEmpty);
      expect(vm.progress.bestTimes, isEmpty);
      // Preserved user preferences
      expect(vm.progress.bgTheme, 'space');
      expect(vm.progress.buddyAvatar, 'robot');
      expect(vm.progress.voicePersona, 'sparkle');
      expect(vm.progress.jingleStyle, 'magic');
      expect(vm.progress.defaultSpeed, 'slow');
    });

    test('continueMethod falls back to first method when lastMethodId is unknown', () async {
      final vm = HomeViewModel(
        curriculumRepository: CurriculumRepository(),
        progressRepository: ProgressRepository(),
        speechService: _NoOpSpeechService(),
        audioService: _SpyAudioService(),
      );
      await vm.initialize();

      await vm.markLastMethod('non-existent-id-999');
      expect(vm.continueMethod?.id, vm.curriculum!.methods.first.id);
    });
  });
}
