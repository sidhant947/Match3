import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:match3/ui/core/theme/app_theme_skin.dart';
import 'package:match3/ui/core/utils/haptic_service.dart';
import 'package:match3/ui/core/widgets/tangible_button.dart';
import 'package:match3/ui/providers.dart';

class CustomEmojiPickerSheet extends ConsumerStatefulWidget {
  final List<String> initialEmojis;
  final ValueChanged<List<String>> onSave;

  const CustomEmojiPickerSheet({
    super.key,
    required this.initialEmojis,
    required this.onSave,
  });

  @override
  ConsumerState<CustomEmojiPickerSheet> createState() =>
      _CustomEmojiPickerSheetState();
}

class _CustomEmojiPickerSheetState extends ConsumerState<CustomEmojiPickerSheet>
    with SingleTickerProviderStateMixin {
  late List<String> _slots;
  int _selectedSlot = 0;
  late TabController _tabController;
  final TextEditingController _directInputController = TextEditingController();

  static const List<String> _defaultFruits = [
    '🍎',
    '🫐',
    '🍐',
    '🍋',
    '🍇',
    '🍊',
    '🍒',
    '🍉',
    '🍍',
    '🍓',
  ];

  static const Map<String, List<String>> _categories = {
    'Food': [
      '🍎',
      '🫐',
      '🍐',
      '🍋',
      '🍇',
      '🍊',
      '🍒',
      '🍉',
      '🍍',
      '🍓',
      '🍑',
      '🥭',
      '🍌',
      '🍏',
      '🍈',
      '🥝',
      '🥑',
      '🍆',
      '🥕',
      '🌽',
      '🌶️',
      '🥒',
      '🥦',
      '🍄',
      '🥜',
      '🌰',
      '🍞',
      '🥐',
      '🥖',
      '🥨',
      '🧁',
      '🍰',
      '🎂',
      '🍩',
      '🍪',
      '🍫',
      '🍬',
      '🍭',
      '🍮',
      '🍯',
      '🍿',
      '🧃',
      '🥤',
      '🍺',
      '🍻',
      '🍷',
      '🥂',
      '🍹',
      '🍕',
      '🍔',
      '🍟',
      '🌭',
      '🍿',
      '🥓',
      '🍳',
      '🧇',
    ],
    'Animals': [
      '🐶',
      '🐱',
      '🐭',
      '🐹',
      '🐰',
      '🦊',
      '🐻',
      '🐼',
      '🐨',
      '🐯',
      '🦁',
      '🐮',
      '🐷',
      '🐸',
      '🐵',
      '🐔',
      '🐧',
      '🐦',
      '🐣',
      '🦆',
      '🦅',
      '🦉',
      '🦇',
      '🐺',
      '🐗',
      '🐴',
      '🦄',
      '🐝',
      '🐛',
      '🦋',
      '🐌',
      '🐞',
      '🐜',
      '🕷️',
      '🦂',
      '🐍',
      '🦎',
      '🦖',
      '🦕',
      '🐙',
      '🦑',
      '🦐',
      '🦞',
      '🦀',
      '🐡',
      '🐠',
      '🐟',
      '🐬',
      '🐳',
      '🦈',
      '🐊',
      '🦍',
      '🐘',
      '🦏',
      '🐪',
      '🦒',
    ],
    'Faces': [
      '😀',
      '😃',
      '😄',
      '😁',
      '😆',
      '😅',
      '😂',
      '🤣',
      '😊',
      '😇',
      '🙂',
      '🙃',
      '😉',
      '😌',
      '😍',
      '🥰',
      '😘',
      '😗',
      '😙',
      '😚',
      '😋',
      '😛',
      '😝',
      '😜',
      '🤪',
      '🤨',
      '🧐',
      '🤓',
      '😎',
      '🤩',
      '🥳',
      '😏',
      '😒',
      '😞',
      '😔',
      '😟',
      '😕',
      '🙁',
      '😣',
      '😖',
      '😫',
      '😩',
      '🥺',
      '😢',
      '😭',
      '😤',
      '😠',
      '😡',
      '🤬',
      '🤯',
      '😳',
      '🥵',
      '🥶',
      '😱',
      '😨',
      '😰',
      '🤡',
      '💩',
      '👻',
      '💀',
      '👽',
      '👾',
      '🤖',
      '🎃',
    ],
    'Magic': [
      '❤️',
      '🧡',
      '💛',
      '💚',
      '💙',
      '💜',
      '🖤',
      '🤍',
      '🤎',
      '💔',
      '❣️',
      '💕',
      '💞',
      '💓',
      '💗',
      '💖',
      '💘',
      '💝',
      '⭐',
      '🌟',
      '✨',
      '⚡',
      '💥',
      '🔥',
      '🌪️',
      '🌈',
      '☀️',
      '🌙',
      '💫',
      '💎',
      '🔮',
      '🧿',
      '🍀',
      '🍁',
      '🍄',
      '🎯',
      '🎨',
      '🎭',
      '🎤',
      '🎧',
      '🎷',
      '🎸',
      '🎹',
      '🎺',
      '🎻',
      '🎲',
      '♟️',
      '🎮',
      '🎰',
      '🧩',
    ],
    'Arcade': [
      '🏆',
      '👑',
      '🎖️',
      '🥇',
      '🥈',
      '🥉',
      '⚽',
      '🏀',
      '🏈',
      '⚾',
      '🥎',
      '🎾',
      '🏐',
      '🏉',
      '🥏',
      '🎱',
      '🏓',
      '🏸',
      '🥊',
      '🥋',
      '🛹',
      '🚗',
      '🚀',
      '🛸',
      '⛵',
      '⚓',
      '💣',
      '🧨',
      '🗡️',
      '⚔️',
      '🛡️',
      '🔑',
      '🗝️',
      '💡',
      '⏰',
      '📱',
      '💻',
      '🔔',
      '🧲',
    ],
  };

  @override
  void initState() {
    super.initState();
    _slots = List<String>.from(widget.initialEmojis);
    while (_slots.length < 8) {
      _slots.add(_defaultFruits[_slots.length % _defaultFruits.length]);
    }
    if (_slots.length > 10) {
      _slots = _slots.sublist(0, 10);
    }
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _directInputController.dispose();
    super.dispose();
  }

  void _selectEmoji(String emoji) {
    HapticService.selectionClick();
    setState(() {
      _slots[_selectedSlot] = emoji;
      if (_selectedSlot < _slots.length - 1) {
        _selectedSlot++;
      }
    });
  }

  void _applyDirectInput() {
    final text = _directInputController.text.trim();
    if (text.isNotEmpty) {
      final chars = text.characters.where((c) => c.trim().isNotEmpty).toList();
      if (chars.isNotEmpty) {
        _selectEmoji(chars.first);
        _directInputController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(activeThemeSkinProvider);
    return _EmojiPickerShell(
      theme: theme,
      title: 'Custom Palette',
      headerTrailing: TextButton(
        onPressed: () {
          HapticService.lightImpact();
          setState(() {
            _slots = List<String>.from(_defaultFruits);
            _selectedSlot = 0;
          });
        },
        child: Text(
          'Reset',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.accent,
          ),
        ),
      ),
      topContent: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Slot ${_selectedSlot + 1} of ${_slots.length}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_slots.length, (index) {
                final isSelected = index == _selectedSlot;
                return GestureDetector(
                  onTap: () {
                    HapticService.selectionClick();
                    setState(() {
                      _selectedSlot = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.accent.withValues(alpha: 0.14)
                          : theme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? theme.accent : theme.border,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _slots[index],
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      directInputController: _directInputController,
      onApplyDirectInput: _applyDirectInput,
      tabController: _tabController,
      categories: _categories,
      onSelectEmoji: _selectEmoji,
      saveButtonText: 'Save Palette',
      onSave: () {
        widget.onSave(_slots);
        Navigator.pop(context);
      },
    );
  }
}

class SingleEmojiPickerSheet extends ConsumerStatefulWidget {
  final String title;
  final String initialEmoji;
  final ValueChanged<String> onSave;

  const SingleEmojiPickerSheet({
    super.key,
    required this.title,
    required this.initialEmoji,
    required this.onSave,
  });

  @override
  ConsumerState<SingleEmojiPickerSheet> createState() =>
      _SingleEmojiPickerSheetState();
}

class _SingleEmojiPickerSheetState extends ConsumerState<SingleEmojiPickerSheet>
    with SingleTickerProviderStateMixin {
  late String _selectedEmoji;
  late TabController _tabController;
  final TextEditingController _directInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedEmoji = widget.initialEmoji;
    _tabController = TabController(
      length: _CustomEmojiPickerSheetState._categories.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _directInputController.dispose();
    super.dispose();
  }

  void _selectEmoji(String emoji) {
    HapticService.selectionClick();
    setState(() {
      _selectedEmoji = emoji;
    });
  }

  void _applyDirectInput() {
    final text = _directInputController.text.trim();
    if (text.isNotEmpty) {
      final chars = text.characters.where((c) => c.trim().isNotEmpty).toList();
      if (chars.isNotEmpty) {
        _selectEmoji(chars.first);
        _directInputController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(activeThemeSkinProvider);
    return _EmojiPickerShell(
      theme: theme,
      title: widget.title,
      headerTrailing: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.accent, width: 1.5),
        ),
        child: Text(
          _selectedEmoji,
          style: const TextStyle(fontSize: 22),
        ),
      ),
      directInputController: _directInputController,
      onApplyDirectInput: _applyDirectInput,
      tabController: _tabController,
      categories: _CustomEmojiPickerSheetState._categories,
      selectedEmoji: _selectedEmoji,
      onSelectEmoji: _selectEmoji,
      saveButtonText: 'Save Emoji',
      onSave: () {
        widget.onSave(_selectedEmoji);
        Navigator.pop(context);
      },
    );
  }
}

class _EmojiPickerShell extends StatelessWidget {
  final AppThemeSkin theme;
  final String title;
  final Widget headerTrailing;
  final Widget? topContent;
  final TextEditingController directInputController;
  final VoidCallback onApplyDirectInput;
  final TabController tabController;
  final Map<String, List<String>> categories;
  final String? selectedEmoji;
  final ValueChanged<String> onSelectEmoji;
  final String saveButtonText;
  final VoidCallback onSave;

  const _EmojiPickerShell({
    required this.theme,
    required this.title,
    required this.headerTrailing,
    this.topContent,
    required this.directInputController,
    required this.onApplyDirectInput,
    required this.tabController,
    required this.categories,
    this.selectedEmoji,
    required this.onSelectEmoji,
    required this.saveButtonText,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.82;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: sheetHeight,
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(
            top: BorderSide(color: theme.border, width: 1),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                  headerTrailing,
                ],
              ),
            ),
            if (topContent != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: topContent!,
              ),
              const SizedBox(height: 10),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        controller: directInputController,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Type or paste emoji...',
                          hintStyle: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 13,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 0,
                          ),
                          filled: true,
                          fillColor: theme.surfaceSubtle,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: theme.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: theme.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: theme.accent),
                          ),
                        ),
                        onSubmitted: (_) => onApplyDirectInput(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 64,
                    child: TangibleButton(
                      text: 'Set',
                      isSecondary: true,
                      height: 40,
                      fontSize: 13,
                      onPressed: onApplyDirectInput,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TabBar(
              controller: tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: theme.border,
              indicatorColor: theme.accent,
              labelColor: theme.textPrimary,
              unselectedLabelColor: theme.textSecondary,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              tabs: categories.keys.map((cat) => Tab(text: cat)).toList(),
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: categories.values.map((emojiList) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 52,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemCount: emojiList.length,
                    itemBuilder: (context, idx) {
                      final emoji = emojiList[idx];
                      final isSelected = emoji == selectedEmoji;
                      return Material(
                        color: isSelected
                            ? theme.accent.withValues(alpha: 0.14)
                            : theme.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: () => onSelectEmoji(emoji),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? theme.accent : theme.border,
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: TangibleButton(
                  text: saveButtonText,
                  onPressed: onSave,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
