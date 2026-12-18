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
    name: 'Sunny Meadow',
    emoji: '☀️',
    tagline: 'Bright blue sky, fluffy clouds & green hills',
    pageColors: [Color(0xFFE0F2FE), Color(0xFFFFFBF2), Color(0xFFDCFCE7)],
    heroColors: [Color(0xFFBAE6FD), Color(0xFFE0F2FE), Color(0xFFFEF9C3)],
    heroBorder: Color(0xFF7DD3FC),
    hillBack: Color(0xFF86EFAC),
    hillFront: Color(0xFF4ADE80),
    celestial: '☀️',
    floatingIcons: ['×', '+', '−', '÷', '10', '⭐', '☁️', '🌻'],
  ),
  WorldTheme(
    id: 'space',
    name: 'Outer Space',
    emoji: '🚀',
    tagline: 'Twinkling stars, planets & cosmic math adventure',
    pageColors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF312E81)],
    heroColors: [Color(0xFF172554), Color(0xFF312E81), Color(0xFF4C1D95)],
    heroBorder: Color(0xFF818CF8),
    hillBack: Color(0xFF4338CA),
    hillFront: Color(0xFF6366F1),
    celestial: '🪐',
    floatingIcons: ['🚀', '🪐', '✨', '🌙', '⭐', '×', '100', '☄️'],
    isDark: true,
    showStars: true,
  ),
  WorldTheme(
    id: 'ocean',
    name: 'Ocean Reef',
    emoji: '🐠',
    tagline: 'Splashy turquoise waves, bubbles & sea friends',
    pageColors: [Color(0xFFCFFAFE), Color(0xFFE0F2FE), Color(0xFFCCFBF1)],
    heroColors: [Color(0xFF67E8F9), Color(0xFFA5F3FC), Color(0xFF99F6E4)],
    heroBorder: Color(0xFF22D3EE),
    hillBack: Color(0xFF2DD4BF),
    hillFront: Color(0xFF14B8A6),
    celestial: '🐬',
    floatingIcons: ['🐠', '🫧', '🐙', '🐚', '⭐', '÷', '+', '🌊'],
  ),
  WorldTheme(
    id: 'candy',
    name: 'Candy Rainbow',
    emoji: '🦄',
    tagline: 'Cotton-candy pink, lavender & magic sparkles',
    pageColors: [Color(0xFFFCE7F3), Color(0xFFF3E8FF), Color(0xFFFEF3C7)],
    heroColors: [Color(0xFFFBCFE8), Color(0xFFE9D5FF), Color(0xFFFEF08A)],
    heroBorder: Color(0xFFF472B6),
    hillBack: Color(0xFFF9A8D4),
    hillFront: Color(0xFFC084FC),
    celestial: '🌈',
    floatingIcons: ['🦄', '🍭', '🌈', '💖', '✨', '×', '⭐', '🧁'],
  ),
  WorldTheme(
    id: 'jungle',
    name: 'Dino Jungle',
    emoji: '🦖',
    tagline: 'Leafy emerald treetops & friendly dinosaurs',
    pageColors: [Color(0xFFD1FAE5), Color(0xFFECFCCB), Color(0xFFFEF9C3)],
    heroColors: [Color(0xFF6EE7B7), Color(0xFFBEF264), Color(0xFFFEF08A)],
    heroBorder: Color(0xFF34D399),
    hillBack: Color(0xFF34D399),
    hillFront: Color(0xFF10B981),
    celestial: '🌴',
    floatingIcons: ['🦖', '🌿', '🦕', '🍌', '⭐', '+', '×', '🦜'],
  ),
  WorldTheme(
    id: 'custom',
    name: 'My Own Colors',
    emoji: '🎨',
    tagline: 'Paint your own custom 2-color sky!',
    pageColors: [Color(0xFFBAE6FD), Color(0xFFFFFFFF), Color(0xFFFBCFE8)],
    heroColors: [Color(0xFFBAE6FD), Color(0xFFFFFFFF), Color(0xFFFBCFE8)],
    heroBorder: Color(0xFFC084FC),
    hillBack: Color(0xFFA5B4FC),
    hillFront: Color(0xFF818CF8),
    celestial: '🎨',
    floatingIcons: ['🎨', '✨', '⭐', '×', '+', '−', '÷', '🌈'],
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
  CrayonPreset('Sky', 0xFFBAE6FD),
  CrayonPreset('Mint', 0xFFA7F3D0),
  CrayonPreset('Sunshine', 0xFFFEF08A),
  CrayonPreset('Peach', 0xFFFED7AA),
  CrayonPreset('Bubblegum', 0xFFFBCFE8),
  CrayonPreset('Lavender', 0xFFDDD6FE),
  CrayonPreset('Ocean', 0xFF67E8F9),
  CrayonPreset('Cream', 0xFFFFFBEB),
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
  BuddyAvatar(id: 'owl', name: 'Pip', emoji: '🦉', colors: [Color(0xFFF59E0B), Color(0xFFEA580C)]),
  BuddyAvatar(id: 'fox', name: 'Foxy', emoji: '🦊', colors: [Color(0xFFFB923C), Color(0xFFEF4444)]),
  BuddyAvatar(id: 'panda', name: 'Bamboo', emoji: '🐼', colors: [Color(0xFF10B981), Color(0xFF0D9488)]),
  BuddyAvatar(id: 'unicorn', name: 'Sparkle', emoji: '🦄', colors: [Color(0xFFEC4899), Color(0xFF9333EA)]),
  BuddyAvatar(id: 'dino', name: 'Rex', emoji: '🦖', colors: [Color(0xFF22C55E), Color(0xFF16A34A)]),
  BuddyAvatar(id: 'robot', name: 'Bolt', emoji: '🤖', colors: [Color(0xFF0EA5E9), Color(0xFF4F46E5)]),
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
    gradient: [Color(0xFFFBBF24), Color(0xFFF97316)],
    borderColor: Color(0xFFEA580C),
    softBg: Color(0xFFFFFBEB),
  ),
  'add': IslandStyle(
    operationId: 'add',
    islandName: 'Add Meadow',
    emoji: '➕',
    symbol: '+',
    gradient: [Color(0xFF34D399), Color(0xFF14B8A6)],
    borderColor: Color(0xFF0D9488),
    softBg: Color(0xFFECFDF5),
  ),
  'subtract': IslandStyle(
    operationId: 'subtract',
    islandName: 'Subtract Canyon',
    emoji: '➖',
    symbol: '−',
    gradient: [Color(0xFFFB7185), Color(0xFFEC4899)],
    borderColor: Color(0xFFDB2777),
    softBg: Color(0xFFFFF1F2),
  ),
  'divide': IslandStyle(
    operationId: 'divide',
    islandName: 'Divide Lagoon',
    emoji: '➗',
    symbol: '÷',
    gradient: [Color(0xFF38BDF8), Color(0xFF6366F1)],
    borderColor: Color(0xFF4F46E5),
    softBg: Color(0xFFF0F9FF),
  ),
};

List<Color> gradeGradient(String gradeId) {
  return switch (gradeId) {
    'g1-2' => const [Color(0xFF34D399), Color(0xFF14B8A6)],
    'g3' => const [Color(0xFFFBBF24), Color(0xFFF97316)],
    'g4' => const [Color(0xFF38BDF8), Color(0xFF2563EB)],
    'g5' => const [Color(0xFF8B5CF6), Color(0xFF9333EA)],
    'g6' => const [Color(0xFFF43F5E), Color(0xFFC026D3)],
    _ => const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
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
