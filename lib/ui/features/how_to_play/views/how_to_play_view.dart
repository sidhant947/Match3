import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:match3/ui/core/widgets/minimal_icon_button.dart';
import 'package:match3/ui/providers.dart';

class HowToPlayView extends ConsumerWidget {
  const HowToPlayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(activeThemeSkinProvider);

    const items = [
      (
        emoji: '🍎',
        title: 'Match 3 or More',
        description:
            'Swipe adjacent tiles horizontally or vertically to align 3 or more of the same kind.',
      ),
      (
        emoji: '↔️',
        title: 'Striped Tiles',
        description:
            'Match 4 in a row or column to create a striped tile that clears an entire line.',
      ),
      (
        emoji: '💣',
        title: 'Wrapped Bombs',
        description:
            'Match in a T or L shape to craft a wrapped tile that explodes in a 3x3 area.',
      ),
      (
        emoji: '⭐',
        title: 'Color Bomb',
        description:
            'Match 5 in a straight line. Swap it with any tile to clear all of that type.',
      ),
      (
        emoji: '💥',
        title: 'Special Combos',
        description:
            'Swap two specials together for amplified effects: Cross clear, 3-line blast, 5x5 explosion, or full board wipe.',
      ),
      (
        emoji: '📦',
        title: 'Obstacles',
        description:
            'Crates break from adjacent matches. Ice freezes tiles until matched. Frosted tiles clear when matched on top.',
      ),
      (
        emoji: '🎮',
        title: 'Game Modes',
        description:
            'Adventure (level goals), Time Attack (30s sprint), Zen (no limits), and Twist (rotate 2x2 clusters).',
      ),
      (
        emoji: '🌟',
        title: 'Earning Stars',
        description:
            'Level Goals (Score, Fruit Harvest, Specials, Combo Cascades, Clear Frost): Completing the goal guarantees 1 star. Earn 2 or 3 stars by reaching higher score milestones OR finishing early — 20%+ moves/time left for 2 stars, 40%+ left for 3 stars.\nTime Attack: Stars are awarded purely by final score.\nZen & Twist: Endless modes with no star ratings.',
      ),
    ];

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
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.border, width: 1),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: theme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description,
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
