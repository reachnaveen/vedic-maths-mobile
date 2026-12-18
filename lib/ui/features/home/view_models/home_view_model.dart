import 'package:flutter/foundation.dart';
import '../../../../data/models/curriculum_models.dart';
import '../../../../data/models/progress_model.dart';
import '../../../../data/repositories/curriculum_repository.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/audio_jingle_service.dart';
import '../../../../data/services/speech_service.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required CurriculumRepository curriculumRepository,
    required ProgressRepository progressRepository,
    required SpeechService speechService,
    required AudioJingleService audioService,
  })  : _curriculumRepo = curriculumRepository,
        _progressRepo = progressRepository,
        _speechService = speechService,
        _audioService = audioService;

  final CurriculumRepository _curriculumRepo;
  final ProgressRepository _progressRepo;
  final SpeechService _speechService;
  final AudioJingleService _audioService;

  CurriculumData? _curriculum;
  CurriculumData? get curriculum => _curriculum;

  ProgressModel _progress = const ProgressModel();
  ProgressModel get progress => _progress;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String _selectedGrade = 'all';
  String get selectedGrade => _selectedGrade;

  String _selectedOperation = 'all';
  String get selectedOperation => _selectedOperation;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  bool _isTrailView = true;
  bool get isTrailView => _isTrailView;

  int _confettiBurst = 0;
  int get confettiBurst => _confettiBurst;

  SpeechService get speechService => _speechService;
  AudioJingleService get audioService => _audioService;
  CurriculumRepository get curriculumRepository => _curriculumRepo;

  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _curriculumRepo.loadCurriculum(),
        _progressRepo.load(),
      ]);
      _curriculum = results[0] as CurriculumData;
      _progress = results[1] as ProgressModel;
      _syncServices();
    } catch (e) {
      _error = 'Could not load math tricks: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _syncServices() {
    _speechService.configure(
      enabled: _progress.voiceEnabled,
      personaId: _progress.voicePersona,
    );
    _audioService.configure(
      soundEnabled: _progress.soundEnabled,
      jinglesEnabled: _progress.jinglesEnabled,
      style: _progress.jingleStyle,
    );
  }

  Future<void> updateProgress(ProgressModel next) async {
    _progress = next;
    _syncServices();
    notifyListeners();
    await _progressRepo.save(next);
  }

  void setSelectedGrade(String gradeId) {
    _audioService.playClick();
    _selectedGrade = gradeId;
    notifyListeners();
  }

  void setSelectedOperation(String opId) {
    _audioService.playPop();
    _selectedOperation = opId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setTrailView(bool trail) {
    _audioService.playClick();
    _isTrailView = trail;
    notifyListeners();
  }

  void triggerConfetti() {
    _confettiBurst++;
    notifyListeners();
  }

  Future<void> toggleAudioAll() async {
    final currentlyOn = _progress.soundEnabled || _progress.jinglesEnabled;
    final next = !currentlyOn;
    await updateProgress(
      _progress.copyWith(soundEnabled: next, jinglesEnabled: next),
    );
    if (next) {
      await _audioService.playStepJingle();
    }
  }

  Future<void> markLastMethod(String methodId) async {
    await updateProgress(_progress.copyWith(lastMethodId: methodId));
  }

  Future<void> recordDragSolved(String methodId) async {
    final map = Map<String, bool>.from(_progress.dragCompleted)..[methodId] = true;
    await updateProgress(_progress.copyWith(dragCompleted: map));
  }

  Future<void> recordStepSolved(String methodId) async {
    final map = Map<String, bool>.from(_progress.stepCompleted)..[methodId] = true;
    await updateProgress(_progress.copyWith(stepCompleted: map));
  }

  Future<void> recordQuizComplete(String methodId, int stars, int totalSec) async {
    final starsMap = Map<String, int>.from(_progress.methodStars);
    final prevStars = starsMap[methodId] ?? 0;
    starsMap[methodId] = stars > prevStars ? stars : prevStars;

    final timesMap = Map<String, int>.from(_progress.bestTimes);
    final prevBest = timesMap[methodId];
    if (prevBest == null || totalSec < prevBest) {
      timesMap[methodId] = totalSec;
    }

    await updateProgress(
      _progress.copyWith(methodStars: starsMap, bestTimes: timesMap),
    );
  }

  Future<void> resetQuestProgress() async {
    await updateProgress(
      ProgressModel(
        soundEnabled: _progress.soundEnabled,
        jinglesEnabled: _progress.jinglesEnabled,
        jingleStyle: _progress.jingleStyle,
        voiceEnabled: _progress.voiceEnabled,
        voicePersona: _progress.voicePersona,
        buddyAvatar: _progress.buddyAvatar,
        bgTheme: _progress.bgTheme,
        customBgTop: _progress.customBgTop,
        customBgBottom: _progress.customBgBottom,
        defaultSpeed: _progress.defaultSpeed,
      ),
    );
  }

  List<MethodMeta> get filteredMethods {
    final all = _curriculum?.methods ?? const [];
    final q = _searchQuery.trim().toLowerCase();
    return all.where((m) {
      if (_selectedGrade != 'all' && m.gradeId != _selectedGrade) return false;
      if (_selectedOperation != 'all' && m.operation != _selectedOperation) return false;
      if (q.isEmpty) return true;
      return m.methodName.toLowerCase().contains(q) ||
          m.subtitle.toLowerCase().contains(q) ||
          m.topic.toLowerCase().contains(q) ||
          m.gradeLabel.toLowerCase().contains(q) ||
          m.operationLabel.toLowerCase().contains(q);
    }).toList();
  }

  MethodMeta? get continueMethod {
    final all = _curriculum?.methods ?? const [];
    if (all.isEmpty) return null;
    return all.firstWhere(
      (m) => m.id == _progress.lastMethodId,
      orElse: () => all.first,
    );
  }
}
