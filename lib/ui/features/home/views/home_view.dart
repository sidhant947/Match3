import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:match3/domain/models/gem.dart';
import 'package:match3/ui/core/theme/app_theme_skin.dart';
import 'package:match3/ui/core/utils/haptic_service.dart';
import 'package:match3/ui/core/widgets/custom_gem_painter.dart';
import 'package:match3/ui/core/widgets/minimal_icon_button.dart';
import 'package:match3/ui/core/widgets/tangible_button.dart';
import 'package:match3/ui/features/game/views/game_view.dart';
import 'package:match3/ui/features/how_to_play/views/how_to_play_view.dart';
import 'package:match3/ui/features/level_select/views/level_select_view.dart';
import 'package:match3/ui/features/settings/views/settings_view.dart';
import 'package:match3/ui/providers.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  Timer? _gemTimer;
  int _gemIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(homeViewModelProvider.notifier).loadProgress(),
    );

    _gemTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        setState(() {
          _gemIndex = (_gemIndex + 1) % GemType.values.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _gemTimer?.cancel();
    super.dispose();
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $uri');
    }
  }

  Future<void> _openRoute(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (mounted) {
      ref.read(homeViewModelProvider.notifier).loadProgress();
    }
  }

  Widget _heroTile({
    required int offset,
    required AppThemeSkin theme,
    required List<String>? emojiSet,
  }) {
    final idx = (_gemIndex + offset) % GemType.values.length;
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.border, width: 1),
      ),
      child: GemWidget(
        gemType: GemType.values[idx],
        emoji: (emojiSet != null && emojiSet.isNotEmpty)
            ? emojiSet[idx % emojiSet.length]
            : null,
      ),
    );
  }

  Widget _footerLink({
    required IconData icon,
    required String label,
    required AppThemeSkin theme,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        HapticService.lightImpact();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: theme.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeViewModelProvider);
    final theme = ref.watch(activeThemeSkinProvider);
    final currentLevel = state.progress?.currentLevel ?? 1;
    final emojiSet = state.progress?.activeEmojiSet;

    return Scaffold(
      backgroundColor: theme.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MinimalIconButton(
                    icon: Icons.star_rounded,
                    iconColor: const Color(0xFFFFD13B),
                    theme: theme,
                    tooltip: 'GitHub',
                    onTap: () =>
                        _launchUrl('https://github.com/sidhant947/Match3'),
                  ),
                  if (state.progress != null)
                    Text(
                      'LEVEL $currentLevel',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.textSecondary,
                        letterSpacing: 1.2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  MinimalIconButton(
                    icon: Icons.favorite_rounded,
                    iconColor: const Color(0xFFFF4D4D),
                    theme: theme,
                    tooltip: 'Ko-fi',
                    onTap: () => _launchUrl('https://ko-fi.com/sidhant947'),
                  ),
                ],
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _heroTile(offset: 0, theme: theme, emojiSet: emojiSet),
                  const SizedBox(width: 10),
                  _heroTile(offset: 1, theme: theme, emojiSet: emojiSet),
                  const SizedBox(width: 10),
                  _heroTile(offset: 2, theme: theme, emojiSet: emojiSet),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Match 3',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const Spacer(flex: 4),
              TangibleButton(
                text: 'Play',
                onPressed: state.isLoading
                    ? null
                    : () => _openRoute(GameView(levelNumber: currentLevel)),
              ),
              const SizedBox(height: 10),
              TangibleButton(
                text: 'Levels',
                isSecondary: true,
                onPressed: () => _openRoute(const LevelSelectView()),
              ),
              const SizedBox(height: 10),
              TangibleButton(
                text: 'Time Attack',
                icon: Icons.timer_outlined,
                isSecondary: true,
                onPressed: () => _openRoute(
                  const GameView(levelNumber: 1, isTimeAttack: true),
                ),
              ),
              const SizedBox(height: 10),
              TangibleButton(
                text: 'Zen Mode',
                icon: Icons.spa_outlined,
                isSecondary: true,
                onPressed: () => _openRoute(
                  const GameView(levelNumber: 1, isZenMode: true),
                ),
              ),
              const SizedBox(height: 10),
              TangibleButton(
                text: 'Twist Mode',
                icon: Icons.rotate_right_rounded,
                isSecondary: true,
                onPressed: () => _openRoute(
                  const GameView(levelNumber: 1, isTwistMode: true),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _footerLink(
                    icon: Icons.help_outline_rounded,
                    label: 'How to Play',
                    theme: theme,
                    onTap: () => _openRoute(const HowToPlayView()),
                  ),
                  Container(
                    width: 3,
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: theme.textSecondary.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                    ),
                  ),
                  _footerLink(
                    icon: Icons.tune_rounded,
                    label: 'Settings',
                    theme: theme,
                    onTap: () => _openRoute(const SettingsView()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
