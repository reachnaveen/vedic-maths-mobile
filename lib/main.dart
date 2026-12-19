import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data/repositories/curriculum_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'data/services/audio_jingle_service.dart';
import 'data/services/speech_service.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/home/views/adventure_map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const SpeedMathAdventureApp());
}

class SpeedMathAdventureApp extends StatefulWidget {
  const SpeedMathAdventureApp({super.key});

  @override
  State<SpeedMathAdventureApp> createState() => _SpeedMathAdventureAppState();
}

class _SpeedMathAdventureAppState extends State<SpeedMathAdventureApp> {
  late final HomeViewModel _homeViewModel;

  @override
  void initState() {
    super.initState();
    _homeViewModel = HomeViewModel(
      curriculumRepository: CurriculumRepository(),
      progressRepository: ProgressRepository(),
      speechService: SpeechService(),
      audioService: AudioJingleService(),
    )..initialize();
  }

  @override
  void dispose() {
    _homeViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF7C3AED),
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.nunitoTextTheme(),
    );

    return MaterialApp(
      title: 'Speed Math Adventure',
      debugShowCheckedModeBanner: false,
      theme: baseTheme,
      home: AdventureMapScreen(viewModel: _homeViewModel),
    );
  }
}
