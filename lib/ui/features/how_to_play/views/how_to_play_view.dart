import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:match3/ui/core/theme/app_theme_skin.dart';
import 'package:match3/ui/core/widgets/minimal_icon_button.dart';
import 'package:match3/ui/providers.dart';

class HowToPlayView extends ConsumerWidget {
  const HowToPlayView({super.key});

  static const _sections = [
    (
      title: 'BASICS',
      items: [
        (
          emoji: '🍎',
          title: 'Match 3 or More',
          description:
              'Swipe or tap two adjacent tiles to swap them and align 3 or more matching icons in a row or column.',
        ),
        (
          emoji: '⛓️',
          title: 'Cascades & Chain Reactions',
          description:
              'Cleared tiles drop new ones from above. Matches formed automatically count as combo cascades and trigger any specials caught in a blast.',
        ),
      ],
    ),
    (
      title: 'SPECIAL TILES & COMBOS',
      items: [
        (
          emoji: '↔️',
          title: 'Striped Tile (4 in a Line)',
          description:
              'Match 4 in a row or column to create a striped tile. Matching or blasting it clears its entire row or column.',
        ),
        (
          emoji: '💣',
          title: 'Wrapped Bomb (T or L Shape)',
          description:
              'Match intersecting horizontal and vertical lines to craft a wrapped bomb that explodes in a 3x3 area.',
        ),
        (
          emoji: '🍭',
          title: 'Color Bomb (5 in a Line)',
          description:
              'Match 5 in a straight line. Swap it with any tile to clear all tiles of that type, or hit it with a blast to clear a random type.',
        ),
        (
          emoji: '💥',
          title: 'Special Combos (Swap Two Specials)',
          description:
              '• Striped + Striped: Clears full row & column\n'
              '• Striped + Wrapped: Clears 3 rows & 3 columns\n'
              '• Wrapped + Wrapped: Huge 5x5 blast\n'
              '• Color Bomb + Striped/Wrapped: Fires that special at every matching icon\n'
              '• Color Bomb + Color Bomb: Clears the entire board',
        ),
      ],
    ),
    (
      title: 'ADVENTURE QUESTS',
      items: [
        (
          emoji: '⭐',
          title: 'Star Voyage / Apex Score',
          description:
              'Reach the target score before running out of moves. Apex Score is the harder Boss version on every 25th level.',
        ),
        (
          emoji: '🧺',
          title: 'Orchard Quest / Royal Harvest',
          description:
              'Collect the required number of the target icon. You get 7 extra moves on these levels.',
        ),
        (
          emoji: '✨',
          title: 'Spark Craft / Master Catalyst',
          description:
              'Create the target number of special tiles (Striped, Wrapped, or Color Bombs).',
        ),
        (
          emoji: '🔥',
          title: 'Chain Reaction / Cascade Storm',
          description:
              'Trigger combo cascades when falling tiles form follow-up matches.',
        ),
        (
          emoji: '🧊',
          title: 'Frost Breaker / Glacial Clash',
          description:
              'Clear all frosted background cells by matching or blasting tiles on top of them.',
        ),
        (
          emoji: '⏱️',
          title: 'Timed Challenges (Every 5th Level)',
          description:
              'Every 5th Adventure level gives 60 seconds instead of a move limit (can be disabled in Settings).',
        ),
      ],
    ),
    (
      title: 'OBSTACLES',
      items: [
        (
          emoji: '📦',
          title: 'Crates',
          description:
              'Wooden crates cannot be swapped and take 2 hits from adjacent matches to break.',
        ),
        (
          emoji: '❄️',
          title: 'Frozen Tiles',
          description:
              'Ice locks a tile in place so nothing can swap in or out of it. Match adjacent tiles to melt the ice.',
        ),
        (
          emoji: '🟦',
          title: 'Frosting (Jelly Cells)',
          description:
              'Highlighted cells underneath tiles clear whenever the tile on top is matched or blasted.',
        ),
      ],
    ),
    (
      title: 'GAME MODES & STARS',
      items: [
        (
          emoji: '🎮',
          title: 'Game Modes',
          description:
              '• Adventure: Progress through 5,000+ levels with quests & obstacles.\n'
              '• Time Attack: 30s sprint; combos & creating specials add bonus seconds.\n'
              '• Zen Mode: Endless relaxing play with no move or time limits.\n'
              '• Twist Mode: Tap or drag to rotate 2x2 tile clusters clockwise.',
        ),
        (
          emoji: '🌟',
          title: 'Earning Stars',
          description:
              '• Adventure: Completing the quest gives 1 star. Earn 2 or 3 stars via higher score targets OR finishing early (20%+ moves/time left for 2 stars, 40%+ for 3 stars).\n'
              '• Time Attack: Stars are based on your final score.\n'
              '• Zen & Twist: Endless modes with no star ratings.',
        ),
      ],
    ),
  ];

  Widget _sectionLabel(String title, AppThemeSkin theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 18, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: theme.textSecondary,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(activeThemeSkinProvider);

    return Scaffold(
      backgroundColor: theme.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  MinimalIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    theme: theme,
                    onTap: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'How to Play',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                children: [
                  for (final section in _sections) ...[
                    _sectionLabel(section.title, theme),
                    Container(
                      decoration: BoxDecoration(
                        color: theme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.border, width: 1),
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < section.items.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: theme.border,
                              ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    section.items[i].emoji,
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          section.items[i].title,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: theme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          section.items[i].description,
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1.45,
                                            color: theme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
