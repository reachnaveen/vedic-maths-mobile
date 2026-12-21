import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speed_math_adventure/data/models/curriculum_models.dart';
import 'package:speed_math_adventure/data/repositories/curriculum_repository.dart';
import 'package:speed_math_adventure/data/repositories/progress_repository.dart';
import 'package:speed_math_adventure/data/services/audio_jingle_service.dart';
import 'package:speed_math_adventure/data/services/speech_service.dart';
import 'package:speed_math_adventure/ui/core/kid_math_keypad.dart';
import 'package:speed_math_adventure/ui/core/toy_button_3d.dart';
import 'package:speed_math_adventure/ui/features/home/view_models/home_view_model.dart';
import 'package:speed_math_adventure/ui/features/home/views/adventure_map_screen.dart';
import 'package:speed_math_adventure/ui/features/settings/views/settings_screen.dart';
import 'package:speed_math_adventure/ui/features/studio/views/drag_build_tab.dart';
import 'package:speed_math_adventure/ui/features/studio/views/method_studio_screen.dart';
import 'package:speed_math_adventure/ui/features/studio/views/quiz_race_tab.dart';
import 'package:speed_math_adventure/ui/features/studio/views/step_by_step_tab.dart';
import 'package:speed_math_adventure/ui/features/studio/views/watch_magic_tab.dart';

class _SilentSpeech extends SpeechService {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text, {String? overridePersonaId}) async {
    spoken.add(text);
  }

  @override
  Future<void> previewPersona(String personaId) async {
    spoken.add('preview:$personaId');
  }

  @override
  Future<void> stop() async {}
}

class _SpyAudio extends AudioJingleService {
  int wrongs = 0;
  int celebrations = 0;
  int steps = 0;

  @override
  Future<void> playClick() async {}

  @override
  Future<void> playPop() async {}

  @override
  Future<void> playWrong() async => wrongs++;

  @override
  Future<void> playStepJingle({String? overrideStyle}) async => steps++;

  @override
  Future<void> playCelebration({String? overrideStyle}) async => celebrations++;
}

MethodDetail _customMethod({
  List<MethodExample> examples = const [],
  List<ExerciseItem> exercises = const [],
}) {
  return MethodDetail(
    id: 'edge-method',
    gradeId: 'g3',
    gradeLabel: 'Grade 3',
    operation: 'multiply',
    operationLabel: 'Multiply',
    topic: 'Edge Topic',
    methodName: 'EDGE CASE TRICK',
    subtitle: 'Testing',
    difficulty: 2,
    badge: const MethodBadge(icon: '🧪', name: 'Tester'),
    visualEngine: 'generic',
    kidIntro: 'Edge intro',
    steps: const [
      MethodStep(stepNumber: 1, title: 'Step One', description: 'Do magic', tip: 'Tip!'),
    ],
    examples: examples,
    testYourself: exercises,
  );
}

Future<(HomeViewModel, _SilentSpeech, _SpyAudio)> _buildVm() async {
  final speech = _SilentSpeech();
  final audio = _SpyAudio();
  final vm = HomeViewModel(
    curriculumRepository: CurriculumRepository(),
    progressRepository: ProgressRepository(),
    speechService: speech,
    audioService: audio,
  );
  await vm.initialize();
  return (vm, speech, audio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('ToyButton3D regression & interaction edge cases', () {
    testWidgets('press, mid-animation hold, release, cancel, and disabled state throw zero painting errors',
        (WidgetTester tester) async {
      var taps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ToyButton3D(
                    gradient: const [Color(0xFF00E676), Color(0xFF00B0FF)],
                    shadowColor: const Color(0xFF0284C7),
                    onTap: () => taps++,
                    child: const Text('Active Toy'),
                  ),
                  const SizedBox(height: 16),
                  const ToyButton3D(
                    backgroundColor: Colors.white,
                    shadowColor: Colors.grey,
                    onTap: null,
                    child: Text('Disabled Toy'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Press down and step through animation frames (regression for negative blurRadius)
      final center = tester.getCenter(find.text('Active Toy'));
      final gesture = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 25));
      await tester.pump(const Duration(milliseconds: 45));
      await tester.pump(const Duration(milliseconds: 60));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);

      // Tap cancel (drag away) should NOT invoke onTap
      final cancelGesture = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 30));
      await cancelGesture.cancel();
      await tester.pumpAndSettle();
      expect(taps, 1);

      // Disabled button ignores taps
      await tester.tap(find.text('Disabled Toy'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('KidMathKeypad edge cases', () {
    testWidgets('enforces 12-char max length, handles empty backspace, Clear, /, ., -, and Submit',
        (WidgetTester tester) async {
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);
      var submitted = 0;
      var keyTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KidMathKeypad(
              controller: ctrl,
              showFraction: true,
              onKeyTap: () => keyTaps++,
              onSubmit: () => submitted++,
            ),
          ),
        ),
      );

      // Backspace on empty does not throw
      await tester.tap(find.text('⌫'));
      await tester.pump();
      expect(ctrl.text, '');

      // Fraction key works alongside Clear
      expect(find.text('/'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);

      await tester.tap(find.text('9'));
      await tester.tap(find.text('/'));
      await tester.tap(find.text('2'));
      await tester.tap(find.text('0'));
      await tester.pump();
      expect(ctrl.text, '9/20');

      // Backspace deletes last char
      await tester.tap(find.text('⌫'));
      await tester.pump();
      expect(ctrl.text, '9/2');

      // Clear wipes entire text
      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(ctrl.text, '');

      // Max length cap of 12 characters
      for (var i = 0; i < 15; i++) {
        await tester.tap(find.text('7'));
      }
      await tester.pump();
      expect(ctrl.text.length, 12);

      // Submit triggers callback
      await tester.tap(find.text('Go! 🚀'));
      await tester.pump();
      expect(submitted, 1);
      expect(keyTaps, greaterThan(0));
    });

    testWidgets('renders decimal and minus keys when enabled', (WidgetTester tester) async {
      final decCtrl = TextEditingController();
      addTearDown(decCtrl.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KidMathKeypad(
              controller: decCtrl,
              showDecimal: true,
              onSubmit: () {},
            ),
          ),
        ),
      );
      await tester.tap(find.text('3'));
      await tester.tap(find.text('.'));
      await tester.tap(find.text('5'));
      await tester.pump();
      expect(decCtrl.text, '3.5');

      final negCtrl = TextEditingController();
      addTearDown(negCtrl.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KidMathKeypad(
              controller: negCtrl,
              showMinus: true,
              onSubmit: () {},
            ),
          ),
        ),
      );
      await tester.tap(find.text('-'));
      await tester.tap(find.text('4'));
      await tester.pump();
      expect(negCtrl.text, '-4');
    });
  });

  group('AdventureMapScreen edge cases & compact screen layout', () {
    testWidgets('empty search shows reset CTA, clear search button works, and modals switch buddy/world',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final (vm, _, _) = await tester.runAsync(_buildVm)
          as (HomeViewModel, _SilentSpeech, _SpyAudio);

      await tester.pumpWidget(MaterialApp(home: AdventureMapScreen(viewModel: vm)));
      await tester.pump(const Duration(milliseconds: 200));

      // Open Buddy Picker sheet & pick Rex (dino)
      await tester.tap(find.byTooltip('Pick your Math Buddy'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('🐾 Pick Your Math Buddy!'), findsOneWidget);
      await tester.tap(find.text('Rex'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(vm.progress.buddyAvatar, 'dino');

      // Open World Picker sheet & pick Candy Rainbow
      await tester.tap(find.byTooltip('Change World'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('🎨 Pick Your Background World!'), findsOneWidget);
      await tester.tap(find.text('Candy Rainbow'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(vm.progress.bgTheme, 'candy');

      // Scroll to search bar and enter a non-matching query
      await tester.drag(find.byType(ListView), const Offset(0, -650));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.enterText(find.byType(TextField), 'zzznomatch');
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('No tricks hiding here!'), findsOneWidget);

      // Tap "Show All Tricks ✨" to reset everything
      await tester.tap(find.text('Show All Tricks ✨'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(vm.searchQuery, '');
      expect(vm.filteredMethods.length, 60);
    });

    testWidgets('renders cleanly without RenderFlex overflow on narrow 320x640 compact phone',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final (vm, _, _) = await tester.runAsync(_buildVm)
          as (HomeViewModel, _SilentSpeech, _SpyAudio);

      await tester.pumpWidget(MaterialApp(home: AdventureMapScreen(viewModel: vm)));
      await tester.pump(const Duration(milliseconds: 250));

      // Scroll down through islands, search, and trail on 320px width
      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pump(const Duration(milliseconds: 200));

      // Also check MethodStudioScreen on 320x640 width
      final meta = vm.curriculum!.methods.first;
      await tester.runAsync(() => vm.curriculumRepository.loadMethod(meta));
      await tester.pumpWidget(
        MaterialApp(home: MethodStudioScreen(methodMeta: meta, homeViewModel: vm)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  });

  group('Learning Studio tabs edge conditions', () {
    testWidgets('WatchMagicTab handles empty examples and Auto-Play/Pause + clean dispose',
        (WidgetTester tester) async {
      final (vm, _, _) = await tester.runAsync(_buildVm)
          as (HomeViewModel, _SilentSpeech, _SpyAudio);

      // Empty examples fallback
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WatchMagicTab(method: _customMethod(examples: const []), homeViewModel: vm),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('No examples available'), findsOneWidget);

      // Auto-Play toggles to Pause Magic and cleans up timer on dispose
      final oneExMethod = _customMethod(
        examples: const [
          MethodExample(
            id: 'ex1',
            problem: '5 × 5',
            answer: '25',
            visual: {},
            walkthrough: ['Step A', 'Step B'],
          ),
        ],
      );
      var nextCalled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WatchMagicTab(
              method: oneExMethod,
              homeViewModel: vm,
              onNextMode: () => nextCalled = true,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Auto-Play'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Pause Magic'), findsOneWidget);

      await tester.tap(find.text('Pause Magic'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Auto-Play'), findsOneWidget);

      // Step to last step -> "🧩 Try Drag & Build!" appears and fires callback
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('🧩 Try Drag & Build!'), findsOneWidget);
      await tester.tap(find.text('🧩 Try Drag & Build!'));
      await tester.pump();
      expect(nextCalled, isTrue);
    });

    testWidgets('DragBuildTab handles no dragChallenge, wrong drops, tap cues, and reset',
        (WidgetTester tester) async {
      final (vm, _, audio) = await tester.runAsync(_buildVm)
          as (HomeViewModel, _SilentSpeech, _SpyAudio);

      // No dragChallenge fallback + nextMode button
      var nextModeCalled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DragBuildTab(
              method: _customMethod(examples: const []),
              homeViewModel: vm,
              onCelebrate: () {},
              onNextMode: () => nextModeCalled = true,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Go to Step-by-Step 🪜'), findsOneWidget);
      await tester.tap(find.text('Go to Step-by-Step 🪜'));
      expect(nextModeCalled, isTrue);

      // Wrong tile drop shows hint & increments audio.wrongs; right tile places & reset clears
      final dragMethod = _customMethod(
        examples: const [
          MethodExample(
            id: 'ex-d',
            problem: '2 + 3',
            answer: '5',
            visual: {},
            walkthrough: [],
            dragChallenge: DragChallenge(
              instruction: 'Build the sum!',
              slots: [
                DragSlot(id: 's1', label: 'First Box', expected: '2', zoneHint: 'Put 2'),
                DragSlot(id: 's2', label: 'Sum Box', expected: '5', zoneHint: 'Put 5'),
              ],
              tiles: ['2', '5', '9'],
              celebration: 'You built 5!',
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DragBuildTab(
              method: dragMethod,
              homeViewModel: vm,
              onCelebrate: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      // Tap wrong tile '9' -> shows "Tap here! 👇" on empty boxes
      await tester.tap(find.text('9'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Tap here! 👇'), findsNWidgets(2));

      // Tap 'First Box' with wrong tile -> plays wrong sound and shows hint
      await tester.tap(find.text('First Box'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(audio.wrongs, 1);
      expect(find.textContaining('Almost! Hint for First Box'), findsOneWidget);

      // Place valid tile '2' into 'First Box' -> shows 1 / 2 Placed & Reset button
      await tester.tap(find.text('2'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('First Box'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('🧩 1 / 2 Placed'), findsOneWidget);

      // Tap Reset button -> returns to 0 / 2 Placed
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('🧩 0 / 2 Placed'), findsOneWidget);
    });

    testWidgets('StepByStepTab handles empty exercises, wrong answer error, hint toggle, and error clear',
        (WidgetTester tester) async {
      final (vm, _, audio) = await tester.runAsync(_buildVm)
          as (HomeViewModel, _SilentSpeech, _SpyAudio);

      // Empty exercises fallback
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StepByStepTab(
              method: _customMethod(exercises: const []),
              homeViewModel: vm,
              onCelebrate: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('No practice exercises available'), findsOneWidget);

      // Exercise with wrong answer -> error banner -> keypad tap clears error -> hint toggles
      final stepMethod = _customMethod(
        exercises: const [
          ExerciseItem(
            id: 'q1',
            question: '6 × 7',
            answer: '42',
            hint: 'Think 42!',
            solutionSteps: [],
            targetSeconds: 8,
            acceptedAnswers: ['42'],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StepByStepTab(
              method: stepMethod,
              homeViewModel: vm,
              onCelebrate: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), '99');
      await tester.tap(find.text('Check ✓'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(audio.wrongs, 1);
      expect(find.textContaining('Almost! Try again'), findsOneWidget);

      // Tapping a keypad key clears the error banner
      await tester.tap(find.text('Clear'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Almost! Try again'), findsNothing);

      // Toggle Hint ON and OFF
      await tester.tap(find.text('Need a Hint?'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('💡 Think 42!'), findsOneWidget);
      expect(find.text('Hide Hint'), findsOneWidget);
      await tester.tap(find.text('Hide Hint'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('💡 Think 42!'), findsNothing);
    });

    testWidgets('QuizRaceTab handles empty questions, 0-star, 2-star, streak flames, and Beat Calculator mode',
        (WidgetTester tester) async {
      final (vm, _, _) = await tester.runAsync(_buildVm)
          as (HomeViewModel, _SilentSpeech, _SpyAudio);

      // Empty questions fallback
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizRaceTab(
              method: _customMethod(exercises: const []),
              homeViewModel: vm,
              onCelebrate: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('No quiz questions found'), findsOneWidget);

      final quizMethod = _customMethod(
        exercises: const [
          ExerciseItem(
            id: 'q1',
            question: '2 + 2',
            answer: '4',
            hint: 'Four',
            solutionSteps: [],
            targetSeconds: 5,
            acceptedAnswers: ['4'],
          ),
          ExerciseItem(
            id: 'q2',
            question: '3 + 3',
            answer: '6',
            hint: 'Six',
            solutionSteps: [],
            targetSeconds: 5,
            acceptedAnswers: ['6'],
          ),
          ExerciseItem(
            id: 'q3',
            question: '4 + 4',
            answer: '8',
            hint: 'Eight',
            solutionSteps: [],
            targetSeconds: 5,
            acceptedAnswers: ['8'],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizRaceTab(
              method: quizMethod,
              homeViewModel: vm,
              onCelebrate: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      // Switch to Beat Calculator mode -> shows target banner
      await tester.tap(find.text('⚡ Beat Calculator'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Beat Calculator Goal: 5s'), findsOneWidget);

      // Answer 2 right -> streak badge 🔥 2 appears, then 1 wrong -> 2/3 (67%) -> 2 stars "Great Job!"
      await tester.enterText(find.byType(TextField), '4');
      await tester.tap(find.text('Submit Answer ✨'));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(find.byType(TextField), '6');
      await tester.tap(find.text('Submit Answer ✨'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('🔥 2'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '999');
      await tester.tap(find.text('Submit Answer ✨'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Great Job!'), findsOneWidget);
      expect(vm.progress.methodStars['edge-method'], 2);

      // Play Again -> get all 3 wrong -> 0% -> "Good Practice!" (high-water-mark keeps 2 stars in VM)
      await tester.tap(find.text('Play Again 🔄'));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 3; i++) {
        await tester.enterText(find.byType(TextField), '0');
        await tester.tap(find.text('Submit Answer ✨'));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Good Practice!'), findsOneWidget);
      expect(vm.progress.methodStars['edge-method'], 2);
    });
  });

  group('SettingsScreen 2-step reset edge case', () {
    testWidgets('Cancel preserves stars; Confirm resets stars while keeping selected theme',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final (vm, _, _) = await tester.runAsync(_buildVm)
          as (HomeViewModel, _SilentSpeech, _SpyAudio);
      await tester.runAsync(() async {
        await vm.updateProgress(vm.progress.copyWith(bgTheme: 'space'));
        await vm.recordQuizComplete('ch01-m1', 3, 10);
      });

      await tester.pumpWidget(MaterialApp(home: SettingsScreen(homeViewModel: vm)));
      await tester.pump(const Duration(milliseconds: 200));

      // Scroll down to Quest Progress reset section
      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Reset All Stars & Progress'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Yes, Reset Stars'), findsOneWidget);

      // Cancel preserves stars
      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(vm.progress.totalStars, 3);

      // Confirm resets stars but preserves 'space' theme
      await tester.tap(find.text('Reset All Stars & Progress'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Yes, Reset Stars'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(vm.progress.totalStars, 0);
      expect(vm.progress.bgTheme, 'space');
    });
  });
}
