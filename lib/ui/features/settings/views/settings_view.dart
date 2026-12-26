import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:match3/domain/models/user_progress.dart';
import 'package:match3/ui/core/theme/app_theme_skin.dart';
import 'package:match3/ui/core/utils/haptic_service.dart';
import 'package:match3/ui/core/widgets/minimal_icon_button.dart';
import 'package:match3/ui/features/settings/widgets/custom_emoji_picker.dart';
import 'package:match3/ui/providers.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $uri');
    }
  }

  void _showCustomEmojiPickerSheet(
    BuildContext context,
    WidgetRef ref,
    List<String> currentCustom,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomEmojiPickerSheet(
        initialEmojis: currentCustom,
        onSave: (newEmojis) {
          ref.read(progressRepositoryProvider).setCustomEmojis(newEmojis);
        },
      ),
    );
  }

  void _showSingleEmojiPickerSheet(
    BuildContext context,
    String title,
    String currentEmoji,
    ValueChanged<String> onSave,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SingleEmojiPickerSheet(
        title: title,
        initialEmoji: currentEmoji,
        onSave: onSave,
      ),
    );
  }

  Widget _sectionLabel(String title, AppThemeSkin theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 20, bottom: 8),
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

  Widget _groupCard({
    required AppThemeSkin theme,
    required List<Widget> children,
  }) {
    final items = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(Divider(height: 1, thickness: 1, color: theme.border));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.border, width: 1),
      ),
      child: Column(children: items),
    );
  }

  Widget _themeOption({
    required WidgetRef ref,
    required String id,
    required String label,
    required bool isSelected,
    required AppThemeSkin theme,
  }) {
    final activeTextColor = theme.primaryAccent.computeLuminance() > 0.5
        ? const Color(0xFF111113)
        : Colors.white;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticService.lightImpact();
          ref.read(progressRepositoryProvider).setThemeId(id);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? theme.primaryAccent : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? activeTextColor : theme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _emojiPresetRow({
    required String title,
    required List<String> emojis,
    required bool isSelected,
    required AppThemeSkin theme,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: () {
        HapticService.lightImpact();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  if (emojis.isNotEmpty && emojis.first.startsWith('assets/'))
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final path in emojis.take(6))
                          Padding(
                            padding: const EdgeInsets.only(right: 5),
                            child: Image.asset(
                              path,
                              width: 20,
                              height: 20,
                              fit: BoxFit.contain,
                            ),
                          ),
                      ],
                    )
                  else
                    Text(
                      emojis.take(6).join(' '),
                      style: const TextStyle(fontSize: 17),
                    ),
                ],
              ),
            ),
            ?trailing,
            const SizedBox(width: 8),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 19,
              color: isSelected
                  ? theme.accent
                  : theme.textSecondary.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specialPieceRow({
    required String title,
    required String subtitle,
    required String emoji,
    required AppThemeSkin theme,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap == null
          ? null
          : () {
              HapticService.lightImpact();
              onTap();
            },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.surfaceSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.border, width: 1),
              ),
              child: emoji.startsWith('assets/')
                  ? Image.asset(emoji, width: 22, height: 22, fit: BoxFit.contain)
                  : Text(emoji, style: const TextStyle(fontSize: 18)),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: theme.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _toggleRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required AppThemeSkin theme,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch.adaptive(
            value: value,
            activeTrackColor: theme.accent,
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _linkRow({
    required String title,
    required IconData icon,
    required AppThemeSkin theme,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 18, color: theme.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: theme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressRepo = ref.watch(progressRepositoryProvider);
    final progress = progressRepo.cachedProgress;
    final theme = ref.watch(activeThemeSkinProvider);
    final currentPreset = progress.emojiPreset;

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
                        'Settings',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  _sectionLabel('APPEARANCE', theme),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        _themeOption(
                          ref: ref,
                          id: 'dark',
                          label: 'DARK',
                          isSelected: progress.themeId == 'dark',
                          theme: theme,
                        ),
                        _themeOption(
                          ref: ref,
                          id: 'light',
                          label: 'LIGHT',
                          isSelected: progress.themeId == 'light',
                          theme: theme,
                        ),
                        _themeOption(
                          ref: ref,
                          id: 'system',
                          label: 'SYSTEM',
                          isSelected: progress.themeId == 'system',
                          theme: theme,
                        ),
                      ],
                    ),
                  ),
                  _sectionLabel('TILES', theme),
                  _groupCard(
                    theme: theme,
                    children: [
                      _emojiPresetRow(
                        title: 'Fruits',
                        emojis: UserProgress.presetMap['fruits']!,
                        isSelected: currentPreset == 'fruits',
                        theme: theme,
                        onTap: () => progressRepo.setEmojiPreset('fruits'),
                      ),
                      _emojiPresetRow(
                        title: 'Animals',
                        emojis: UserProgress.presetMap['animals']!,
                        isSelected: currentPreset == 'animals',
                        theme: theme,
                        onTap: () => progressRepo.setEmojiPreset('animals'),
                      ),
                      _emojiPresetRow(
                        title: 'Faces',
                        emojis: UserProgress.presetMap['faces']!,
                        isSelected: currentPreset == 'faces',
                        theme: theme,
                        onTap: () => progressRepo.setEmojiPreset('faces'),
                      ),
                      _emojiPresetRow(
                        title: 'Symbols',
                        emojis: UserProgress.presetMap['symbols']!,
                        isSelected: currentPreset == 'symbols',
                        theme: theme,
                        onTap: () => progressRepo.setEmojiPreset('symbols'),
                      ),
                      _emojiPresetRow(
                        title: 'Custom',
                        emojis: progress.customEmojis,
                        isSelected: currentPreset == 'custom',
                        theme: theme,
                        onTap: () => progressRepo.setEmojiPreset('custom'),
                        trailing: TextButton(
                          onPressed: () => _showCustomEmojiPickerSheet(
                            context,
                            ref,
                            progress.customEmojis,
                          ),
                          child: Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  _sectionLabel('IMAGE PACKS', theme),
                  _groupCard(
                    theme: theme,
                    children: [
                      for (final entry in UserProgress.imagePackMeta.entries)
                        _emojiPresetRow(
                          title: entry.value.label,
                          emojis: UserProgress.presetMap[entry.key]!,
                          isSelected: currentPreset == entry.key,
                          theme: theme,
                          onTap: () => progressRepo.setEmojiPreset(entry.key),
                        ),
                    ],
                  ),
                  _sectionLabel('SPECIAL PIECES', theme),
                  _groupCard(
                    theme: theme,
                    children: [
                      _specialPieceRow(
                        title: 'Crate Tile',
                        subtitle: progress.isImagePack
                            ? 'Included with selected image pack'
                            : 'Obstacle tile appearance',
                        emoji: progress.activeCrate,
                        theme: theme,
                        onTap: progress.isImagePack
                            ? null
                            : () => _showSingleEmojiPickerSheet(
                                  context,
                                  'Crate Tile',
                                  progress.crateEmoji,
                                  progressRepo.setCrateEmoji,
                                ),
                      ),
                      _specialPieceRow(
                        title: 'Color Bomb',
                        subtitle: progress.isImagePack
                            ? 'Included with selected image pack'
                            : '5-match special piece appearance',
                        emoji: progress.activeColorBomb,
                        theme: theme,
                        onTap: progress.isImagePack
                            ? null
                            : () => _showSingleEmojiPickerSheet(
                                  context,
                                  'Color Bomb',
                                  progress.colorBombEmoji,
                                  progressRepo.setColorBombEmoji,
                                ),
                      ),
                    ],
                  ),
                  _sectionLabel('PREFERENCES', theme),
                  _groupCard(
                    theme: theme,
                    children: [
                      _toggleRow(
                        title: 'Show Hints',
                        subtitle: 'Highlight valid moves after inactivity',
                        value: progress.hintsEnabled,
                        onChanged: (val) {
                          HapticService.lightImpact();
                          progressRepo.setHintsEnabled(val);
                        },
                        theme: theme,
                      ),
                      _toggleRow(
                        title: 'Sound Effects',
                        subtitle: 'Play match and combo sounds',
                        value: progress.audioEnabled,
                        onChanged: (val) {
                          HapticService.lightImpact();
                          progressRepo.setAudioEnabled(val);
                        },
                        theme: theme,
                      ),
                      _toggleRow(
                        title: 'Haptic Feedback',
                        subtitle: 'Vibrate on taps, swaps and matches',
                        value: progress.hapticsEnabled,
                        onChanged: (val) {
                          if (val) HapticService.lightImpact();
                          progressRepo.setHapticsEnabled(val);
                        },
                        theme: theme,
                      ),
                      _toggleRow(
                        title: 'Twist Limiter',
                        subtitle: 'Revert twist if no match is formed',
                        value: progress.twistLimiterEnabled,
                        onChanged: (val) {
                          if (val) HapticService.lightImpact();
                          progressRepo.setTwistLimiterEnabled(val);
                        },
                        theme: theme,
                      ),
                      _toggleRow(
                        title: 'Disable Timed Challenges',
                        subtitle: 'Remove 60s timer from every 5th level',
                        value: progress.disableTimedChallenges,
                        onChanged: (val) {
                          if (val) HapticService.lightImpact();
                          progressRepo.setDisableTimedChallenges(val);
                        },
                        theme: theme,
                      ),
                      _toggleRow(
                        title: 'ENABLE SKIP LEVEL BUTTON',
                        subtitle: 'Show skip button on level fail',
                        value: progress.skipLevelEnabled,
                        onChanged: (val) {
                          if (val) HapticService.lightImpact();
                          progressRepo.setSkipLevelEnabled(val);
                        },
                        theme: theme,
                      ),
                      _toggleRow(
                        title: 'More Tile Variety',
                        subtitle: '7–10 random icons in Zen & Time Attack',
                        value: progress.randomModeVarietyEnabled,
                        onChanged: (val) {
                          if (val) HapticService.lightImpact();
                          progressRepo.setRandomModeVarietyEnabled(val);
                        },
                        theme: theme,
                      ),
                    ],
                  ),
                  _sectionLabel('ABOUT', theme),
                  _groupCard(
                    theme: theme,
                    children: [
                      _linkRow(
                        title: 'Source on GitHub',
                        icon: Icons.code_rounded,
                        theme: theme,
                        onTap: () =>
                            _launchUrl('https://github.com/sidhant947/Match3'),
                      ),
                      _linkRow(
                        title: 'Image Packs by @duarteframos',
                        icon: Icons.palette_outlined,
                        theme: theme,
                        onTap: () =>
                            _launchUrl('https://github.com/duarteframos'),
                      ),
                      _linkRow(
                        title: 'Support on Ko-fi',
                        icon: Icons.favorite_outline_rounded,
                        theme: theme,
                        onTap: () => _launchUrl('https://ko-fi.com/sidhant947'),
                      ),
                    ],
                  ),
                ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
