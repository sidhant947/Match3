import 'package:flutter/foundation.dart';

@immutable
class UserProgress {
  const UserProgress({
    this.currentLevel = 1,
    this.highestLevelCompleted = 0,
    this.levelStars = const {},
    this.hintsEnabled = true,
    this.hapticsEnabled = true,
    this.audioEnabled = true,
    this.emojiPreset = 'fruits',
    this.customEmojis = const ['🍎', '🫐', '🍐', '🍋', '🍇', '🍊', '🍒', '🍉', '🍍', '🍓'],
    this.themeId = 'dark',
    this.twistLimiterEnabled = false,
    this.crateEmoji = '📦',
    this.colorBombEmoji = '🍭',
    this.disableTimedChallenges = false,
    this.skipLevelEnabled = false,
    this.randomModeVarietyEnabled = false,
  });

  final int currentLevel;
  final int highestLevelCompleted;
  final Map<String, int> levelStars;
  final bool hintsEnabled;
  final bool hapticsEnabled;
  final bool audioEnabled;
  final String emojiPreset;
  final List<String> customEmojis;
  final String themeId;
  final bool twistLimiterEnabled;
  final String crateEmoji;
  final String colorBombEmoji;
  final bool disableTimedChallenges;
  final bool skipLevelEnabled;
  final bool randomModeVarietyEnabled;

  static const Map<String, List<String>> presetMap = {
    'fruits': ['🍎', '🫐', '🍐', '🍋', '🍇', '🍊', '🍒', '🍉', '🍍', '🍓'],
    'animals': ['🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼', '🐨', '🐯'],
    'faces': ['😀', '😎', '🥳', '🤩', '🤡', '👽', '🤖', '👻', '🎃', '💩'],
    'symbols': ['❤️', '⭐', '🔥', '💎', '🍀', '⚡', '🎵', '☀️', '🌙', '🎯'],
    'clover_earth': [
      'assets/packs/Clover_Earth_128/Clover_Earth_Circle.webp',
      'assets/packs/Clover_Earth_128/Clover_Earth_Clover.webp',
      'assets/packs/Clover_Earth_128/Clover_Earth_DropLeft.webp',
      'assets/packs/Clover_Earth_128/Clover_Earth_DropRight.webp',
      'assets/packs/Clover_Earth_128/Clover_Earth_SeedLeft.webp',
      'assets/packs/Clover_Earth_128/Clover_Earth_SeedRight.webp',
    ],
    'clover_rainbow': [
      'assets/packs/Clover_Rainbow_128/Clover_Rainbow_Circle.webp',
      'assets/packs/Clover_Rainbow_128/Clover_Rainbow_Clover.webp',
      'assets/packs/Clover_Rainbow_128/Clover_Rainbow_DropLeft.webp',
      'assets/packs/Clover_Rainbow_128/Clover_Rainbow_DropRight.webp',
      'assets/packs/Clover_Rainbow_128/Clover_Rainbow_SeedLeft.webp',
      'assets/packs/Clover_Rainbow_128/Clover_Rainbow_SeedRight.webp',
    ],
    'clover_winter': [
      'assets/packs/Clover_Winter_128/Clover_Winter_Circle.webp',
      'assets/packs/Clover_Winter_128/Clover_Winter_Clover.webp',
      'assets/packs/Clover_Winter_128/Clover_Winter_DropLeft.webp',
      'assets/packs/Clover_Winter_128/Clover_Winter_DropRight.webp',
      'assets/packs/Clover_Winter_128/Clover_Winter_SeedLeft.webp',
      'assets/packs/Clover_Winter_128/Clover_Winter_SeedRight.webp',
    ],
    'minimal_solid_earth': [
      'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_Circle.webp',
      'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_Cross.webp',
      'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_Hexagon.webp',
      'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_Losenge.webp',
      'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_Square.webp',
      'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_Triangle.webp',
    ],
    'minimal_solid_rainbow': [
      'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_Circle.webp',
      'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_Cross.webp',
      'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_Hexagon.webp',
      'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_Losenge.webp',
      'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_Square.webp',
      'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_Triangle.webp',
    ],
    'minimal_solid_winter': [
      'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_Circle.webp',
      'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_Cross.webp',
      'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_Hexagon.webp',
      'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_Losenge.webp',
      'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_Square.webp',
      'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_Triangle.webp',
    ],
    'outline_earth': [
      'assets/packs/Outline_Earth_128/Outline_Earth_Circle.webp',
      'assets/packs/Outline_Earth_128/Outline_Earth_Cross.webp',
      'assets/packs/Outline_Earth_128/Outline_Earth_Hexagon.webp',
      'assets/packs/Outline_Earth_128/Outline_Earth_Losenge.webp',
      'assets/packs/Outline_Earth_128/Outline_Earth_Square.webp',
      'assets/packs/Outline_Earth_128/Outline_Earth_Triangle.webp',
    ],
    'outline_rainbow': [
      'assets/packs/Outline_Rainbow_128/Outline_Rainbow_Circle.webp',
      'assets/packs/Outline_Rainbow_128/Outline_Rainbow_Cross.webp',
      'assets/packs/Outline_Rainbow_128/Outline_Rainbow_Hexagon.webp',
      'assets/packs/Outline_Rainbow_128/Outline_Rainbow_Losenge.webp',
      'assets/packs/Outline_Rainbow_128/Outline_Rainbow_Square.webp',
      'assets/packs/Outline_Rainbow_128/Outline_Rainbow_Triangle.webp',
    ],
    'outline_winter': [
      'assets/packs/Outline_Winter_128/Outline_Winter_Circle.webp',
      'assets/packs/Outline_Winter_128/Outline_Winter_Cross.webp',
      'assets/packs/Outline_Winter_128/Outline_Winter_Hexagon.webp',
      'assets/packs/Outline_Winter_128/Outline_Winter_Losenge.webp',
      'assets/packs/Outline_Winter_128/Outline_Winter_Square.webp',
      'assets/packs/Outline_Winter_128/Outline_Winter_Triangle.webp',
    ],
    'pirix_earth': [
      'assets/packs/Pirix_Earth_128/Pirix_Earth_Circle.webp',
      'assets/packs/Pirix_Earth_128/Pirix_Earth_Cross.webp',
      'assets/packs/Pirix_Earth_128/Pirix_Earth_Hexagon.webp',
      'assets/packs/Pirix_Earth_128/Pirix_Earth_Pentagon.webp',
      'assets/packs/Pirix_Earth_128/Pirix_Earth_Square.webp',
      'assets/packs/Pirix_Earth_128/Pirix_Earth_Tristar.webp',
    ],
    'pirix_rainbow': [
      'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_Circle.webp',
      'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_Cross.webp',
      'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_Hexagon.webp',
      'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_Pentagon.webp',
      'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_Square.webp',
      'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_Tristar.webp',
    ],
    'pirix_winter': [
      'assets/packs/Pirix_Winter_128/Pirix_Winter_Circle.webp',
      'assets/packs/Pirix_Winter_128/Pirix_Winter_Cross.webp',
      'assets/packs/Pirix_Winter_128/Pirix_Winter_Hexagon.webp',
      'assets/packs/Pirix_Winter_128/Pirix_Winter_Pentagon.webp',
      'assets/packs/Pirix_Winter_128/Pirix_Winter_Square.webp',
      'assets/packs/Pirix_Winter_128/Pirix_Winter_Tristar.webp',
    ],
  };

  static const Map<String, ({String label, String crate, String colorBomb})> imagePackMeta = {
    'clover_earth': (
      label: 'Clover (Earth)',
      crate: 'assets/packs/Clover_Earth_128/Clover_Earth_Crate.webp',
      colorBomb: 'assets/packs/Clover_Earth_128/Clover_Earth_ColorBomb.webp',
    ),
    'clover_rainbow': (
      label: 'Clover (Rainbow)',
      crate: 'assets/packs/Clover_Rainbow_128/Clover_Rainbow_Crate.webp',
      colorBomb: 'assets/packs/Clover_Rainbow_128/Clover_Rainbow_ColorBomb.webp',
    ),
    'clover_winter': (
      label: 'Clover (Winter)',
      crate: 'assets/packs/Clover_Winter_128/Clover_Winter_Crate.webp',
      colorBomb: 'assets/packs/Clover_Winter_128/Clover_Winter_ColorBomb.webp',
    ),
    'minimal_solid_earth': (
      label: 'Minimal Solid (Earth)',
      crate: 'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_Crate.webp',
      colorBomb: 'assets/packs/MinimalSolid_Earth_128/MinimalSolid_Earth_ColorBomb.webp',
    ),
    'minimal_solid_rainbow': (
      label: 'Minimal Solid (Rainbow)',
      crate: 'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_Crate.webp',
      colorBomb: 'assets/packs/MinimalSolid_Rainbow_128/MinimalSolid_Rainbow_ColorBomb.webp',
    ),
    'minimal_solid_winter': (
      label: 'Minimal Solid (Winter)',
      crate: 'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_Crate.webp',
      colorBomb: 'assets/packs/MinimalSolid_Winter_128/MinimalSolid_Winter_ColorBomb.webp',
    ),
    'outline_earth': (
      label: 'Outline (Earth)',
      crate: 'assets/packs/Outline_Earth_128/Outline_Earth_Crate.webp',
      colorBomb: 'assets/packs/Outline_Earth_128/Outline_Earth_ColorBomb.webp',
    ),
    'outline_rainbow': (
      label: 'Outline (Rainbow)',
      crate: 'assets/packs/Outline_Rainbow_128/Outline_Rainbow_Crate.webp',
      colorBomb: 'assets/packs/Outline_Rainbow_128/Outline_Rainbow_ColorBomb.webp',
    ),
    'outline_winter': (
      label: 'Outline (Winter)',
      crate: 'assets/packs/Outline_Winter_128/Outline_Winter_Crate.webp',
      colorBomb: 'assets/packs/Outline_Winter_128/Outline_Winter_ColorBomb.webp',
    ),
    'pirix_earth': (
      label: 'Pirix (Earth)',
      crate: 'assets/packs/Pirix_Earth_128/Pirix_Earth_Crate.webp',
      colorBomb: 'assets/packs/Pirix_Earth_128/Pirix_Earth_ColorBomb.webp',
    ),
    'pirix_rainbow': (
      label: 'Pirix (Rainbow)',
      crate: 'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_Crate.webp',
      colorBomb: 'assets/packs/Pirix_Rainbow_128/Pirix_Rainbow_ColorBomb.webp',
    ),
    'pirix_winter': (
      label: 'Pirix (Winter)',
      crate: 'assets/packs/Pirix_Winter_128/Pirix_Winter_Crate.webp',
      colorBomb: 'assets/packs/Pirix_Winter_128/Pirix_Winter_ColorBomb.webp',
    ),
  };

  bool get isImagePack => imagePackMeta.containsKey(emojiPreset);
  String get activeCrate => imagePackMeta[emojiPreset]?.crate ?? crateEmoji;
  String get activeColorBomb => imagePackMeta[emojiPreset]?.colorBomb ?? colorBombEmoji;

  List<String> get activeEmojiSet {
    if (emojiPreset == 'custom' && customEmojis.isNotEmpty) {
      return customEmojis;
    }
    return presetMap[emojiPreset] ?? presetMap['fruits']!;
  }

  UserProgress copyWith({
    int? currentLevel,
    int? highestLevelCompleted,
    Map<String, int>? levelStars,
    bool? hintsEnabled,
    bool? hapticsEnabled,
    bool? audioEnabled,
    String? emojiPreset,
    List<String>? customEmojis,
    String? themeId,
    bool? twistLimiterEnabled,
    String? crateEmoji,
    String? colorBombEmoji,
    bool? disableTimedChallenges,
    bool? skipLevelEnabled,
    bool? randomModeVarietyEnabled,
  }) {
    return UserProgress(
      currentLevel: currentLevel ?? this.currentLevel,
      highestLevelCompleted: highestLevelCompleted ?? this.highestLevelCompleted,
      levelStars: levelStars ?? this.levelStars,
      hintsEnabled: hintsEnabled ?? this.hintsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      audioEnabled: audioEnabled ?? this.audioEnabled,
      emojiPreset: emojiPreset ?? this.emojiPreset,
      customEmojis: customEmojis ?? this.customEmojis,
      themeId: themeId ?? this.themeId,
      twistLimiterEnabled: twistLimiterEnabled ?? this.twistLimiterEnabled,
      crateEmoji: crateEmoji ?? this.crateEmoji,
      colorBombEmoji: colorBombEmoji ?? this.colorBombEmoji,
      disableTimedChallenges: disableTimedChallenges ?? this.disableTimedChallenges,
      skipLevelEnabled: skipLevelEnabled ?? this.skipLevelEnabled,
      randomModeVarietyEnabled: randomModeVarietyEnabled ?? this.randomModeVarietyEnabled,
    );
  }

  UserProgress incrementLevel() {
    return copyWith(
      currentLevel: currentLevel + 1,
      highestLevelCompleted: highestLevelCompleted + 1,
    );
  }

  UserProgress completeLevel(int level, int stars) {
    final updatedStars = Map<String, int>.from(levelStars);
    final currentStars = updatedStars[level.toString()] ?? 0;
    if (stars > currentStars) {
      updatedStars[level.toString()] = stars;
    }
    return copyWith(
      currentLevel: level >= currentLevel ? level + 1 : currentLevel,
      highestLevelCompleted: level > highestLevelCompleted ? level : highestLevelCompleted,
      levelStars: updatedStars,
    );
  }

  UserProgress skipLevel(int level) {
    return copyWith(
      currentLevel: level >= currentLevel ? level + 1 : currentLevel,
      highestLevelCompleted: level > highestLevelCompleted ? level : highestLevelCompleted,
    );
  }
}
