import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speed_math_adventure/data/repositories/curriculum_repository.dart';
import 'package:speed_math_adventure/data/repositories/progress_repository.dart';
import 'package:speed_math_adventure/data/services/audio_jingle_service.dart';
import 'package:speed_math_adventure/data/services/speech_service.dart';
import 'package:speed_math_adventure/ui/features/home/view_models/home_view_model.dart';
import 'package:speed_math_adventure/ui/features/home/views/adventure_map_screen.dart';
import 'package:speed_math_adventure/ui/features/home/views/hero_cube_3d.dart';
import 'package:speed_math_adventure/ui/features/settings/views/settings_screen.dart';
import 'package:speed_math_adventure/ui/features/studio/views/method_studio_screen.dart';

class _SilentSpeechService extends SpeechService {
  final List<String> spokenLines = [];

  @override
  Future<void> speak(String text, {String? overridePersonaId}) async {
    spokenLines.add(text);
  }

  @override
  Future<void> previewPersona(String personaId) async {
    spokenLines.add('preview:$personaId');
  }

  @override
  Future<void> stop() async {}
}

class _SilentAudioService extends AudioJingleService {
  int stepJingles = 0;
  int celebrations = 0;
  int wrongs = 0;

  @override
  Future<void> playClick() async {}

  @override
  Future<void> playPop() async {}

  @override
  Future<void> playWrong() async {
    wrongs++;
  }

  @override
  Future<void> playStepJingle({String? overrideStyle}) async {
    stepJingles++;
  }

  @override
  Future<void> playCelebration({String? overrideStyle}) async {
    celebrations++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  Future<(HomeViewModel, _SilentSpeechService, _SilentAudioService)> buildReadyVm() async {
    final speech = _SilentSpeechService();
    final audio = _SilentAudioService();
    final vm = HomeViewModel(
      curriculumRepository: CurriculumRepository(),
      progressRepository: ProgressRepository(),
      speechService: speech,
      audioService: audio,
    );
    await vm.initialize();
    return (vm, speech, audio);
  }

  testWidgets('Adventure Map renders Hero, 3D Cube, 4 Math Islands, Trail/Cards toggle & Filters',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final (vm, _, audio) = await tester.runAsync(buildReadyVm)
        as (HomeViewModel, _SilentSpeechService, _SilentAudioService);

    await tester.pumpWidget(
      MaterialApp(home: AdventureMapScreen(viewModel: vm)),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Verify Hero & 3D Cube render
    expect(find.textContaining('Play, Spin & Master'), findsOneWidget);
    expect(find.byType(HeroCube3D), findsOneWidget);
    expect(find.text('🎲 Tap or Spin 3D Cube!'), findsOneWidget);
    expect(find.text('🎒 Star Backpack'), findsOneWidget);

    // Tap the 3D Math Cube -> triggers celebration + operation filter + surprise pill!
    await tester.tap(find.byType(HeroCube3D));
    await tester.pump(const Duration(milliseconds: 250));
    expect(audio.celebrations, greaterThanOrEqualTo(1));
    expect(find.textContaining('🚀 Play '), findsOneWidget);

    // Scroll down to verify the 4 Math Islands and toggle Trail -> Cards
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('🏝️ Pick a Math Island'), findsOneWidget);
    expect(find.text('Multiply Island'), findsOneWidget);
    expect(find.text('Add Meadow'), findsOneWidget);

    // Reset island filter to all, then toggle Trail <-> Cards
    vm.setSelectedOperation('all');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('🗺️ Trail'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('🧩 Cards'), findsOneWidget);

    // Switch back to Trail cleanly
    await tester.tap(find.text('🧩 Cards'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('🗺️ Trail'), findsOneWidget);
  });

  testWidgets('Method Studio: Watch Magic, Drag & Build, Step by Step, and Quiz & Race all work end-to-end',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final (vm, speech, audio) = await tester.runAsync(() async {
      final res = await buildReadyVm();
      final meta = res.$1.curriculum!.methods.firstWhere((m) => m.id == 'ch01-m1');
      await res.$1.curriculumRepository.loadMethod(meta);
      return res;
    }) as (HomeViewModel, _SilentSpeechService, _SilentAudioService);
    final speedMathMeta = vm.curriculum!.methods.firstWhere((m) => m.id == 'ch01-m1');

    await tester.pumpWidget(
      MaterialApp(
        home: MethodStudioScreen(methodMeta: speedMathMeta, homeViewModel: vm),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // --- TAB 1: WATCH MAGIC ---
    expect(find.text('The Speed Mathematics Method'), findsOneWidget);
    expect(find.text('Step 1 of 5'), findsOneWidget);
    expect(speech.spokenLines.isNotEmpty, isTrue);

    // Advance through all 5 steps (including explicit 4 × 10 = 40 step!)
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Step 5 of 5'), findsOneWidget);
    expect(find.text('4 × 10 = 40'), findsOneWidget);
    expect(find.textContaining('48 🎉'), findsAtLeastNWidgets(1));

    // --- TAB 2: DRAG & BUILD ---
    await tester.tap(find.text('🧩 Drag'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('8 × 6'), findsOneWidget);

    // Solve all 4 drag slots via tap-tile -> tap-slot interaction!
    final slotPairs = [
      ('-2', 'Circle under 8'),
      ('-4', 'Circle under 6'),
      ('40', 'Crossways × 10'),
      ('8', 'Multiply circles'),
    ];
    for (final (tile, slotLabel) in slotPairs) {
      await tester.tap(find.text(tile).last);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text(slotLabel));
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(vm.progress.dragCompleted['ch01-m1'], isTrue);
    expect(audio.celebrations, greaterThanOrEqualTo(1));

    // --- TAB 3: STEP BY STEP ---
    await tester.tap(find.text('🪜 Steps'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Solve Step by Step'), findsOneWidget);
    expect(find.text('9 × 9'), findsOneWidget);

    // Solve all 4 guided micro-steps for 9 × 9: diff(1), cross(8), ×10(80), final(81)
    for (final ans in ['1', '8', '80', '81']) {
      await tester.enterText(find.byType(TextField), ans);
      await tester.tap(find.text('Check ✓'));
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.textContaining('9 × 9 = 81'), findsOneWidget);
    expect(vm.progress.stepCompleted['ch01-m1'], isTrue);

    // --- TAB 4: QUIZ & RACE ---
    await tester.tap(find.text('🏆 Quiz'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Question 1 / 8'), findsOneWidget);

    final detail = await vm.curriculumRepository.loadMethod(speedMathMeta);
    for (final q in detail.testYourself) {
      await tester.enterText(find.byType(TextField), q.answer);
      await tester.tap(find.text('Submit Answer ✨'));
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('Math Champion!'), findsOneWidget);
    expect(vm.progress.methodStars['ch01-m1'], 3);
    expect(vm.progress.totalStars, 3);
  });

  testWidgets('Settings Screen switches Background Worlds, Custom Colors, Voices & Jingles',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final (vm, speech, _) = await tester.runAsync(buildReadyVm)
        as (HomeViewModel, _SilentSpeechService, _SilentAudioService);

    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(homeViewModel: vm)),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Switch to Outer Space
    await tester.tap(find.text('Outer Space'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(vm.progress.bgTheme, 'space');

    // Switch to My Own Colors -> verify Top Sky Color & Bottom Meadow Color pickers appear
    await tester.tap(find.text('My Own Colors'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(vm.progress.bgTheme, 'custom');
    expect(find.text('Top Sky Color'), findsOneWidget);
    expect(find.text('Bottom Meadow Color'), findsOneWidget);

    // Scroll to Voice Personas and pick Robo-Calc
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('Robo-Calc'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(vm.progress.voicePersona, 'robocalc');
    expect(speech.spokenLines.any((l) => l.contains('robocalc')), isTrue);

    // Scroll to Jingles and pick Magic Music Box
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('✨ Magic Music Box'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(vm.progress.jingleStyle, 'magic');
  });

  testWidgets('Unit Fraction Shortcut visual stage renders clear TOP & BOTTOM shortcut cards',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final (vm, _, _) = await tester.runAsync(() async {
      final res = await buildReadyVm();
      final meta = res.$1.curriculum!.methods.firstWhere(
        (m) => m.visualEngine == 'fraction-butterfly' && m.methodName.toUpperCase().contains('UNIT'),
        orElse: () => res.$1.curriculum!.methods.firstWhere((m) => m.visualEngine == 'fraction-butterfly'),
      );
      await res.$1.curriculumRepository.loadMethod(meta);
      return res;
    }) as (HomeViewModel, _SilentSpeechService, _SilentAudioService);
    final unitFracMeta = vm.curriculum!.methods.firstWhere(
      (m) => m.visualEngine == 'fraction-butterfly' && m.methodName.toUpperCase().contains('UNIT'),
      orElse: () => vm.curriculum!.methods.firstWhere((m) => m.visualEngine == 'fraction-butterfly'),
    );

    await tester.pumpWidget(
      MaterialApp(home: MethodStudioScreen(methodMeta: unitFracMeta, homeViewModel: vm)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Step forward twice to reveal TOP and BOTTOM cards
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.textContaining('TOP'), findsOneWidget);
    expect(find.textContaining('BOTTOM'), findsOneWidget);
  });

  testWidgets('KidMathKeypad solves Step-by-Step problem by tapping on-screen number keys',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final (vm, _, _) = await tester.runAsync(() async {
      final res = await buildReadyVm();
      final meta = res.$1.curriculum!.methods.firstWhere((m) => m.id == 'ch01-m1');
      await res.$1.curriculumRepository.loadMethod(meta);
      return res;
    }) as (HomeViewModel, _SilentSpeechService, _SilentAudioService);
    final speedMathMeta = vm.curriculum!.methods.firstWhere((m) => m.id == 'ch01-m1');

    await tester.pumpWidget(
      MaterialApp(home: MethodStudioScreen(methodMeta: speedMathMeta, homeViewModel: vm)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Jump to Steps tab and solve 9 × 9 using the on-screen KidMathKeypad!
    await tester.tap(find.text('🪜 Steps'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Step 1: 1, Step 2: 8, Step 3: 80, Step 4: 81
    for (final digits in [
      ['1'],
      ['8'],
      ['8', '0'],
      ['8', '1'],
    ]) {
      for (final d in digits) {
        await tester.tap(find.text(d).last);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('Go! 🚀'));
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.textContaining('9 × 9 = 81'), findsOneWidget);
    expect(vm.progress.stepCompleted['ch01-m1'], isTrue);
  });
}
