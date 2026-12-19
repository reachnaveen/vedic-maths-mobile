import 'package:flutter/material.dart';

class WorldTheme {
  const WorldTheme({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.pageColors,
    required this.heroColors,
    required this.heroBorder,
    required this.accentGlow,
    required this.hillBack,
    required this.hillFront,
    required this.celestial,
    required this.floatingIcons,
    this.isDark = false,
    this.showStars = false,
  });

  final String id;
  final String name;
  final String emoji;
  final String tagline;
  final List<Color> pageColors;
  final List<Color> heroColors;
  final Color heroBorder;
  final Color accentGlow;
  final Color hillBack;
  final Color hillFront;
  final String celestial;
  final List<String> floatingIcons;
  final bool isDark;
  final bool showStars;
}

const List<WorldTheme> kWorldThemes = [
  WorldTheme(
    id: 'meadow',
    name: 'Neon Arcade',
    emoji: '⚡',
    tagline: 'Electric galaxy, glowing neon & cosmic math party!',
    pageColors: [Color(0xFF1A0536), Color(0xFF3B0764), Color(0xFF0E1A4D)],
    heroColors: [Color(0xFF7C3AED), Color(0xFFEC4899), Color(0xFFFF6D00)],
    heroBorder: Color(0xFFFDE047),
    accentGlow: Color(0xFFEC4899),
    hillBack: Color(0xFF9333EA),
    hillFront: Color(0xFFEC4899),
    celestial: '⚡',
    floatingIcons: ['⚡', '🚀', '🌟', '💎', '🔥', '×', '✨', '🎯'],
    isDark: true,
    showStars: true,
  ),
  WorldTheme(
    id: 'space',
    name: 'Outer Space',
    emoji: '🚀',
    tagline: 'Twinkling stars, neon planets & cosmic adventure',
    pageColors: [Color(0xFF070B24), Color(0xFF172554), Color(0xFF311068)],
    heroColors: [Color(0xFF0284C7), Color(0xFF4F46E5), Color(0xFF9333EA)],
    heroBorder: Color(0xFF38BDF8),
    accentGlow: Color(0xFF38BDF8),
    hillBack: Color(0xFF4338CA),
    hillFront: Color(0xFF06B6D4),
    celestial: '🪐',
    floatingIcons: ['🚀', '🪐', '✨', '🌙', '⭐', '×', '100', '☄️'],
    isDark: true,
    showStars: true,
  ),
  WorldTheme(
    id: 'ocean',
    name: 'Ocean Reef',
    emoji: '🐠',
    tagline: 'Electric turquoise waves, glowing bubbles & sea friends',
    pageColors: [Color(0xFF0891B2), Color(0xFF06B6D4), Color(0xFF10B981)],
    heroColors: [Color(0xFF0284C7), Color(0xFF06B6D4), Color(0xFF2DD4BF)],
    heroBorder: Color(0xFFFEF08A),
    accentGlow: Color(0xFF22D3EE),
    hillBack: Color(0xFF2DD4BF),
    hillFront: Color(0xFF14B8A6),
    celestial: '🐬',
    floatingIcons: ['🐠', '🫧', '🐙', '🐚', '⭐', '÷', '+', '🌊'],
    isDark: true,
    showStars: true,
  ),
  WorldTheme(
    id: 'candy',
    name: 'Candy Rainbow',
    emoji: '🦄',
    tagline: 'Vibrant cotton-candy pink, neon violet & sparkles',
    pageColors: [Color(0xFFFF66B2), Color(0xFFA855F7), Color(0xFFFFB703)],
    heroColors: [Color(0xFFEC4899), Color(0xFF8B5CF6), Color(0xFFF59E0B)],
    heroBorder: Color(0xFFFEF08A),
    accentGlow: Color(0xFFF472B6),
    hillBack: Color(0xFFF9A8D4),
    hillFront: Color(0xFFC084FC),
    celestial: '🌈',
    floatingIcons: ['🦄', '🍭', '🌈', '💖', '✨', '×', '⭐', '🧁'],
    isDark: true,
    showStars: true,
  ),
  WorldTheme(
    id: 'jungle',
    name: 'Dino Jungle',
    emoji: '🦖',
    tagline: 'Neon emerald jungle, golden sunbeams & friendly dinos',
    pageColors: [Color(0xFF065F46), Color(0xFF059669), Color(0xFF10B981)],
    heroColors: [Color(0xFF10B981), Color(0xFF84CC16), Color(0xFFF59E0B)],
    heroBorder: Color(0xFFFEF08A),
    accentGlow: Color(0xFF34D399),
    hillBack: Color(0xFF34D399),
    hillFront: Color(0xFF10B981),
    celestial: '🌴',
    floatingIcons: ['🦖', '🌿', '🦕', '🍌', '⭐', '+', '×', '🦜'],
    isDark: true,
    showStars: true,
  ),
  WorldTheme(
    id: 'custom',
    name: 'My Own Colors',
    emoji: '🎨',
    tagline: 'Paint your own custom 2-color neon sky!',
    pageColors: [Color(0xFF7C3AED), Color(0xFFEC4899), Color(0xFF06B6D4)],
    heroColors: [Color(0xFF7C3AED), Color(0xFFEC4899), Color(0xFF06B6D4)],
    heroBorder: Color(0xFFFEF08A),
    accentGlow: Color(0xFFC084FC),
    hillBack: Color(0xFFA5B4FC),
    hillFront: Color(0xFF818CF8),
    celestial: '🎨',
    floatingIcons: ['🎨', '✨', '⭐', '×', '+', '−', '÷', '🌈'],
    showStars: true,
  ),
];

WorldTheme getWorldThemeById(String id) {
  return kWorldThemes.firstWhere(
    (t) => t.id == id,
    orElse: () => kWorldThemes.first,
  );
}

class CrayonPreset {
  const CrayonPreset(this.name, this.colorValue);
  final String name;
  final int colorValue;
}

const List<CrayonPreset> kCrayonPresets = [
  CrayonPreset('Sky', 0xFF38BDF8),
  CrayonPreset('Mint', 0xFF34D399),
  CrayonPreset('Sunshine', 0xFFFDE047),
  CrayonPreset('Peach', 0xFFFB923C),
  CrayonPreset('Bubblegum', 0xFFF472B6),
  CrayonPreset('Lavender', 0xFFA78BFA),
  CrayonPreset('Ocean', 0xFF22D3EE),
  CrayonPreset('Berry', 0xFFE879F9),
];

class BuddyAvatar {
  const BuddyAvatar({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colors,
  });

  final String id;
  final String name;
  final String emoji;
  final List<Color> colors;
}

const List<BuddyAvatar> kBuddyAvatars = [
  BuddyAvatar(id: 'owl', name: 'Pip', emoji: '🦉', colors: [Color(0xFFFDE047), Color(0xFFFF6D00)]),
  BuddyAvatar(id: 'fox', name: 'Foxy', emoji: '🦊', colors: [Color(0xFFFB923C), Color(0xFFFF2E63)]),
  BuddyAvatar(id: 'panda', name: 'Bamboo', emoji: '🐼', colors: [Color(0xFF00F5A0), Color(0xFF00D9F5)]),
  BuddyAvatar(id: 'unicorn', name: 'Sparkle', emoji: '🦄', colors: [Color(0xFFFF2E93), Color(0xFF7C3AED)]),
  BuddyAvatar(id: 'dino', name: 'Rex', emoji: '🦖', colors: [Color(0xFF4ADE80), Color(0xFF059669)]),
  BuddyAvatar(id: 'robot', name: 'Bolt', emoji: '🤖', colors: [Color(0xFF38BDF8), Color(0xFF6366F1)]),
];

BuddyAvatar getBuddyById(String id) {
  return kBuddyAvatars.firstWhere((b) => b.id == id, orElse: () => kBuddyAvatars.first);
}

class IslandStyle {
  const IslandStyle({
    required this.operationId,
    required this.islandName,
    required this.emoji,
    required this.symbol,
    required this.gradient,
    required this.borderColor,
    required this.softBg,
  });

  final String operationId;
  final String islandName;
  final String emoji;
  final String symbol;
  final List<Color> gradient;
  final Color borderColor;
  final Color softBg;
}

const Map<String, IslandStyle> kIslandStyles = {
  'multiply': IslandStyle(
    operationId: 'multiply',
    islandName: 'Multiply Island',
    emoji: '✖️',
    symbol: '×',
    gradient: [Color(0xFFFFD60A), Color(0xFFFF6D00)],
    borderColor: Color(0xFFC2410C),
    softBg: Color(0xFFFFFBEB),
  ),
  'add': IslandStyle(
    operationId: 'add',
    islandName: 'Add Meadow',
    emoji: '➕',
    symbol: '+',
    gradient: [Color(0xFF00E676), Color(0xFF00BFA5)],
    borderColor: Color(0xFF047857),
    softBg: Color(0xFFECFDF5),
  ),
  'subtract': IslandStyle(
    operationId: 'subtract',
    islandName: 'Subtract Canyon',
    emoji: '➖',
    symbol: '−',
    gradient: [Color(0xFFFF2E93), Color(0xFFFF5E62)],
    borderColor: Color(0xFFBE123C),
    softBg: Color(0xFFFFF1F2),
  ),
  'divide': IslandStyle(
    operationId: 'divide',
    islandName: 'Divide Lagoon',
    emoji: '➗',
    symbol: '÷',
    gradient: [Color(0xFF00D4FF), Color(0xFF7C3AED)],
    borderColor: Color(0xFF4C1D95),
    softBg: Color(0xFFF0F9FF),
  ),
};

List<Color> gradeGradient(String gradeId) {
  return switch (gradeId) {
    'g1-2' => const [Color(0xFF00E676), Color(0xFF00B0FF)],
    'g3' => const [Color(0xFFFFD60A), Color(0xFFFF5722)],
    'g4' => const [Color(0xFF00D4FF), Color(0xFF6366F1)],
    'g5' => const [Color(0xFFA855F7), Color(0xFFFF2E93)],
    'g6' => const [Color(0xFFFF2E63), Color(0xFFFF9F1C)],
    _ => const [Color(0xFF7C3AED), Color(0xFFEC4899)],
  };
}

String toFriendlyTitle(String raw) {
  final smallWords = {'a', 'an', 'and', 'as', 'at', 'by', 'for', 'from', 'in', 'of', 'on', 'or', 'the', 'to', 'with'};
  final words = raw.trim().split(RegExp(r'\s+'));
  final out = <String>[];
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    if (w.isEmpty) continue;
    final lower = w.toLowerCase();
    if (i > 0 && smallWords.contains(lower)) {
      out.add(lower);
    } else if (RegExp(r'^[0-9×÷+\-/()%]+$').hasMatch(w)) {
      out.add(w);
    } else {
      out.add('${lower[0].toUpperCase()}${lower.substring(1)}');
    }
  }
  return out.join(' ');
}
