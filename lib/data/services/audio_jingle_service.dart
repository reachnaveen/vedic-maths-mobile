import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class JingleStyleInfo {
  const JingleStyleInfo({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
  });

  final String id;
  final String name;
  final String emoji;
  final String tagline;
}

const List<JingleStyleInfo> kJingleStyles = [
  JingleStyleInfo(
    id: 'adventure',
    name: 'Sunny Marimba',
    emoji: '🪘',
    tagline: 'Warm wooden xylophone notes',
  ),
  JingleStyleInfo(
    id: 'magic',
    name: 'Magic Music Box',
    emoji: '✨',
    tagline: 'Sparkly storybook bell chimes',
  ),
  JingleStyleInfo(
    id: 'arcade',
    name: 'Turbo Arcade',
    emoji: '🕹️',
    tagline: 'Playful retro game power-ups',
  ),
];

/// Event-only sound & jingle service (no continuous background music!).
/// Synthesizes crisp 16-bit PCM WAV chimes directly in memory.
class AudioJingleService {
  AudioJingleService();

  AudioPlayer? _player;
  AudioPlayer get _engine => _player ??= AudioPlayer();
  bool _soundEnabled = true;
  bool _jinglesEnabled = true;
  String _style = 'adventure';

  final Map<String, Uint8List> _wavCache = {};

  void configure({
    required bool soundEnabled,
    required bool jinglesEnabled,
    required String style,
  }) {
    _soundEnabled = soundEnabled;
    _jinglesEnabled = jinglesEnabled;
    _style = style;
  }

  Future<void> playClick() async {
    HapticFeedback.selectionClick();
    if (!_soundEnabled) return;
    await _playCached('click', const [660.0], 0.055, 'sine', 0.25);
  }

  Future<void> playPop() async {
    HapticFeedback.lightImpact();
    if (!_soundEnabled) return;
    await _playCached('pop', const [523.25, 783.99], 0.06, 'sine', 0.28);
  }

  Future<void> playWrong() async {
    HapticFeedback.heavyImpact();
    if (!_soundEnabled) return;
    await _playCached('wrong', const [310.0, 230.0], 0.11, 'triangle', 0.28);
  }

  Future<void> playStepJingle({String? overrideStyle}) async {
    HapticFeedback.lightImpact();
    if (!_jinglesEnabled && overrideStyle == null) return;
    final s = overrideStyle ?? _style;
    final notes = switch (s) {
      'magic' => const [659.25, 880.0, 1174.66],
      'arcade' => const [523.25, 659.25, 783.99],
      _ => const [523.25, 659.25, 783.99],
    };
    final wave = s == 'arcade' ? 'square' : (s == 'magic' ? 'sine' : 'triangle');
    await _playCached('step_$s', notes, 0.09, wave, 0.26);
  }

  Future<void> playCelebration({String? overrideStyle}) async {
    HapticFeedback.mediumImpact();
    if (!_jinglesEnabled && overrideStyle == null) return;
    final s = overrideStyle ?? _style;
    final notes = switch (s) {
      'magic' => const [523.25, 659.25, 783.99, 1046.50, 1318.51],
      'arcade' => const [523.25, 659.25, 783.99, 1046.50],
      _ => const [523.25, 659.25, 783.99, 1046.50],
    };
    final wave = s == 'arcade' ? 'square' : (s == 'magic' ? 'sine' : 'triangle');
    await _playCached('win_$s', notes, 0.11, wave, 0.30);
  }

  Future<void> _playCached(
    String key,
    List<double> freqs,
    double noteSeconds,
    String wave,
    double volume,
  ) async {
    try {
      final bytes = _wavCache.putIfAbsent(
        key,
        () => _synthesizeWav(freqs, noteSeconds, wave, volume),
      );
      await _engine.stop();
      await _engine.play(BytesSource(bytes));
    } catch (_) {
      // Ignore audio errors in tests or muted emulators.
    }
  }

  Uint8List _synthesizeWav(
    List<double> freqs,
    double noteSeconds,
    String wave,
    double volume,
  ) {
    const sampleRate = 22050;
    final samplesPerNote = (sampleRate * noteSeconds).round();
    final totalSamples = samplesPerNote * freqs.length;
    final dataBytes = totalSamples * 2;
    final buffer = ByteData(44 + dataBytes);

    // RIFF header
    void writeAscii(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    buffer.setUint32(4, 36 + dataBytes, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    buffer.setUint32(40, dataBytes, Endian.little);

    var sampleIdx = 0;
    for (final freq in freqs) {
      for (var i = 0; i < samplesPerNote; i++) {
        final t = i / sampleRate;
        final env = math.min(1.0, i / 120.0) * math.exp(-3.6 * (i / samplesPerNote));
        final phase = 2.0 * math.pi * freq * t;
        double sample;
        if (wave == 'square') {
          sample = math.sin(phase) >= 0 ? 0.55 : -0.55;
        } else if (wave == 'triangle') {
          sample = (2.0 / math.pi) * math.asin(math.sin(phase));
        } else {
          sample = math.sin(phase);
        }
        final pcm = (sample * env * volume * 32767).round().clamp(-32768, 32767);
        buffer.setInt16(44 + sampleIdx * 2, pcm, Endian.little);
        sampleIdx++;
      }
    }
    return buffer.buffer.asUint8List();
  }
}
