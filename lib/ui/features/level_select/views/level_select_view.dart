import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:match3/ui/core/theme/app_theme_skin.dart';
import 'package:match3/ui/core/utils/haptic_service.dart';
import 'package:match3/ui/core/widgets/minimal_icon_button.dart';
import 'package:match3/ui/features/game/views/game_view.dart';
import 'package:match3/ui/providers.dart';

class LevelSelectView extends ConsumerStatefulWidget {
  const LevelSelectView({super.key});

  @override
  ConsumerState<LevelSelectView> createState() => _LevelSelectViewState();
}

class _LevelSelectViewState extends ConsumerState<LevelSelectView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    Future.microtask(() {
      ref.read(homeViewModelProvider.notifier).loadProgress();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeViewModelProvider);
    final highestCompleted = state.progress?.highestLevelCompleted ?? 0;
    final currentLevel = state.progress?.currentLevel ?? 1;
    final highestUnlocked = math.max(currentLevel, highestCompleted + 1);
    final totalLevelsToShow = highestUnlocked + 10;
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
                        'Levels',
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
              child: GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.0,
                ),
                itemCount: totalLevelsToShow,
                itemBuilder: (context, index) {
                  final levelNumber = index + 1;
                  final isCompleted = levelNumber <= highestCompleted;
                  final isCurrent = levelNumber == highestUnlocked;
                  final isLocked = levelNumber > highestUnlocked;

                  return _buildLevelCard(
                    context,
                    levelNumber: levelNumber,
                    isCompleted: isCompleted,
                    isCurrent: isCurrent,
                    isLocked: isLocked,
                    stars:
                        state.progress?.levelStars[levelNumber.toString()] ?? 0,
                    theme: theme,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(
    BuildContext context, {
    required int levelNumber,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLocked,
    required int stars,
    required AppThemeSkin theme,
  }) {
    final Color bgColor;
    final Color borderColor;
    final Widget content;

    if (isCurrent) {
      bgColor = theme.primaryAccent;
      borderColor = theme.primaryAccent;
      final fgColor = theme.primaryAccent.computeLuminance() > 0.5
          ? const Color(0xFF111113)
          : Colors.white;
      content = Text(
        '$levelNumber',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: fgColor,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    } else if (isCompleted) {
      bgColor = theme.surface;
      borderColor = theme.border;
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$levelNumber',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (idx) {
              final active = idx < stars;
              return Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active
                      ? theme.accent
                      : theme.textSecondary.withValues(alpha: 0.25),
                ),
              );
            }),
          ),
        ],
      );
    } else {
      bgColor = theme.surfaceSubtle;
      borderColor = theme.border;
      content = Icon(
        Icons.lock_outline_rounded,
        size: 16,
        color: theme.textSecondary.withValues(alpha: 0.45),
      );
    }

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isLocked
            ? null
            : () async {
                HapticService.lightImpact();
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameView(levelNumber: levelNumber),
                  ),
                );
                if (mounted) {
                  ref.read(homeViewModelProvider.notifier).loadProgress();
                }
              },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1),
          ),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}
