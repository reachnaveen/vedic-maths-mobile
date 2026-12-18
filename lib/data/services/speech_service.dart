import 'package:flutter_tts/flutter_tts.dart';

class VoicePersona {
  const VoicePersona({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.pitch,
    required this.rate,
    required this.sampleLine,
  });

  final String id;
  final String name;
  final String emoji;
  final String tagline;
  final double pitch;
  final double rate;
  final String sampleLine;
}

const List<VoicePersona> kVoicePersonas = [
  VoicePersona(
    id: 'pip',
    name: 'Pip the Owl',
    emoji: '🦉',
    tagline: 'Warm, cheerful & encouraging buddy voice',
    pitch: 1.15,
    rate: 0.48,
    sampleLine: 'Hoot hoot! Let us unlock super fast math tricks together!',
  ),
  VoicePersona(
    id: 'robocalc',
    name: 'Robo-Calc',
    emoji: '🤖',
    tagline: 'Crisp, speedy robot math sidekick',
    pitch: 0.80,
    rate: 0.54,
    sampleLine: 'Beep boop! Turbo speed calculation systems ready!',
  ),
  VoicePersona(
    id: 'sparkle',
    name: 'Professor Sparkle',
    emoji: '🧚',
    tagline: 'Playful, bright storytelling wizard',
    pitch: 1.32,
    rate: 0.46,
    sampleLine: 'Abracadabra! Watch how easily these numbers dance into place!',
  ),
];

VoicePersona getVoicePersonaById(String id) {
  return kVoicePersonas.firstWhere(
    (p) => p.id == id,
    orElse: () => kVoicePersonas.first,
  );
}

class SpeechService {
  SpeechService();

  FlutterTts? _tts;
  FlutterTts get _engine => _tts ??= FlutterTts();
  bool _enabled = true;
  String _personaId = 'pip';

  void configure({required bool enabled, required String personaId}) {
    _enabled = enabled;
    _personaId = personaId;
  }

  Future<void> speak(String text, {String? overridePersonaId}) async {
    if (!_enabled && overridePersonaId == null) return;
    final clean = _sanitizeForSpeech(text);
    if (clean.isEmpty) return;

    final persona = getVoicePersonaById(overridePersonaId ?? _personaId);
    try {
      await _engine.stop();
      await _engine.setLanguage('en-US');
      await _engine.setPitch(persona.pitch);
      await _engine.setSpeechRate(persona.rate);
      await _engine.speak(clean);
    } catch (_) {
      // Gracefully ignore when TTS engine is unavailable (e.g., widget tests).
    }
  }

  Future<void> previewPersona(String personaId) async {
    final persona = getVoicePersonaById(personaId);
    await speak(persona.sampleLine, overridePersonaId: personaId);
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {
      // Ignore on unsupported platforms.
    }
  }

  String _sanitizeForSpeech(String raw) {
    return raw
        .replaceAll('×', ' times ')
        .replaceAll('÷', ' divided by ')
        .replaceAll('−', ' minus ')
        .replaceAll('=', ' equals ')
        .replaceAll('→', ', then ')
        .replaceAll(RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
