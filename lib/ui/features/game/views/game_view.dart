import 'dart:math';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:match3/domain/models/game_state_model.dart';
import 'package:match3/domain/models/level_generator.dart';
import 'package:match3/domain/models/level_goal.dart';
import 'package:match3/ui/core/theme/app_theme_skin.dart';
import 'package:match3/ui/core/widgets/minimal_icon_button.dart';
import 'package:match3/ui/core/widgets/tangible_button.dart';
import 'package:match3/ui/features/game/view_models/game_view_model.dart';
import 'package:match3/ui/features/game/widgets/match3_game.dart';
import 'package:match3/ui/providers.dart';

class GameView extends ConsumerStatefulWidget {
  const GameView({
    super.key,
    required this.levelNumber,
    this.isZenMode = false,
    this.isTimeAttack = false,
    this.isTwistMode = false,
  });

  final int levelNumber;
  final bool isZenMode;
  final bool isTimeAttack;
  final bool isTwistMode;

  @override
  ConsumerState<GameView> createState() => _GameViewState();
}

class _GameViewState extends ConsumerState<GameView> {
  late GameViewModel _viewModel;
  late Match3Game _game;
  Offset? _pointerStartPos;
  bool _hasSwiped = false;

  @override
  void initState() {
    super.initState();
    final progressRepo = ref.read(progressRepositoryProvider);
    _viewModel = GameViewModel(progressRepository: progressRepo);
    _viewModel.initGame(
      level: widget.levelNumber,
      isZenMode: widget.isZenMode,
      isTimeAttack: widget.isTimeAttack,
      isTwistMode: widget.isTwistMode,
    );
    _game = Match3Game(viewModel: _viewModel);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  String _modeTitle(GameStateModel state) {
    if (widget.isZenMode) return 'Zen Mode';
    if (widget.isTwistMode) return 'Twist Mode';
    if (widget.isTimeAttack) return 'Time Attack';
    if (state.levelConfig?.isTimed ?? false) {
      return 'Challenge ${state.levelNumber}';
    }
    return 'Level ${state.levelNumber}';
  }

  Widget _buildHeader(GameStateModel state, AppThemeSkin theme) {
    return Row(
      children: [
        MinimalIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          theme: theme,
          onTap: _confirmLeave,
        ),
        Expanded(
          child: Center(
            child: Text(
              _modeTitle(state),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
          ),
        ),
        MinimalIconButton(
          icon: Icons.refresh_rounded,
          theme: theme,
          onTap: () => _viewModel.initGame(
            level: state.levelNumber,
            isZenMode: widget.isZenMode,
            isTimeAttack: widget.isTimeAttack,
            isTwistMode: widget.isTwistMode,
          ),
        ),
      ],
    );
  }

  Widget _buildModeHudVertical(GameStateModel state, AppThemeSkin theme) {
    if (!widget.isZenMode && !widget.isTimeAttack && !widget.isTwistMode) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildGoalCell(state: state, theme: theme),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildStatCell(
                  title: 'SCORE',
                  value: '${state.score}',
                  color: theme.textPrimary,
                  theme: theme,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMovesOrTimeCell(state: state, theme: theme),
              ),
            ],
          ),
        ],
      );
    }
    if (widget.isTimeAttack) {
      return Row(
        children: [
          Expanded(
            child: _buildStatCell(
              title: 'SCORE',
              value: '${state.score}',
              color: theme.textPrimary,
              theme: theme,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildStatCell(
              title: 'TIME LEFT',
              value: '${state.timeLeft}s',
              color: state.timeLeft <= 10 ? theme.danger : theme.textPrimary,
              theme: theme,
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: _buildStatCell(
            title: 'SCORE',
            value: '${state.score}',
            color: theme.textPrimary,
            theme: theme,
          ),
        ),
      ],
    );
  }

  Widget _buildSquareHud(GameStateModel state, AppThemeSkin theme) {
    if (!widget.isZenMode && !widget.isTimeAttack && !widget.isTwistMode) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 1,
              child: _buildStatCell(
                title: 'SCORE',
                value: '${state.score}',
                color: theme.textPrimary,
                theme: theme,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: _buildGoalCell(state: state, theme: theme),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: _buildMovesOrTimeCell(state: state, theme: theme),
            ),
          ],
        ),
      );
    }
    return _buildModeHudVertical(state, theme);
  }

  Widget _buildBoardArea({
    required GameStateModel state,
    required AppThemeSkin theme,
    required bool showComboBanner,
    required bool showBottomTwistButton,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twistHeight = showBottomTwistButton ? 58.0 : 0.0;
        final bannerHeight = showComboBanner ? 28.0 : 0.0;
        final hintHeight = state.goal.description.isNotEmpty ? 28.0 : 0.0;
        final maxBoardHeight =
            constraints.maxHeight - twistHeight - bannerHeight - hintHeight - 8.0;
        final maxBoardWidth = constraints.maxWidth - 16.0;
        final boardDimension = max(0.0, min(maxBoardWidth, maxBoardHeight));

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showComboBanner)
              SizedBox(
                height: bannerHeight,
                child: Center(
                  child: IgnorePointer(
                    child: _ComboBannerWidget(
                      comboCount: state.comboCount,
                      theme: theme,
                    ),
                  ),
                ),
              ),
            SizedBox(
              width: boardDimension,
              height: boardDimension,
              child: Listener(
                onPointerDown: (event) {
                  _pointerStartPos = event.localPosition;
                  _hasSwiped = false;
                },
                onPointerMove: (event) {
                  if (_pointerStartPos == null) return;
                  final delta = event.localPosition - _pointerStartPos!;
                  if (widget.isTwistMode) {
                    if (delta.distance > 10) {
                      _hasSwiped = true;
                      _game.handleTwistDrag(event.localPosition);
                    }
                  } else {
                    if (!_hasSwiped && delta.distance > 20) {
                      _hasSwiped = true;
                      _game.handleSwipeAt(
                        _pointerStartPos!,
                        event.localPosition,
                      );
                    }
                  }
                },
                onPointerUp: (event) {
                  if (!_hasSwiped && _pointerStartPos != null) {
                    _game.handleTapAt(_pointerStartPos!);
                  }
                  _pointerStartPos = null;
                },
                child: GameWidget(game: _game),
              ),
            ),
            if (hintHeight > 0)
              SizedBox(
                height: hintHeight,
                width: boardDimension,
                child: Center(
                  child: Text(
                    state.goal.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: theme.textSecondary,
                    ),
                  ),
                ),
              ),
            if (showBottomTwistButton) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: min(boardDimension, 320.0),
                child: TangibleButton(
                  text: 'Twist',
                  icon: Icons.rotate_right_rounded,
                  height: 46,
                  onPressed: _game.twistCurrent,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(activeThemeSkinProvider);
    _game.themeSkin = theme;
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.aspectRatio >= 1.20;
    final isSquare = !isLandscape && size.aspectRatio >= 0.75;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmLeave();
        }
      },
      child: Scaffold(
        backgroundColor: theme.canvas,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final state = _viewModel.state;
              final isWin = state.goal.isCompleted;

              return Stack(
                children: [
                  if (isLandscape)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: (size.width * 0.30).clamp(220.0, 290.0),
                            child: Center(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildHeader(state, theme),
                                    const SizedBox(height: 16),
                                    _buildModeHudVertical(state, theme),
                                    if (widget.isTwistMode) ...[
                                      const SizedBox(height: 12),
                                      TangibleButton(
                                        text: 'Twist',
                                        icon: Icons.rotate_right_rounded,
                                        height: 46,
                                        onPressed: _game.twistCurrent,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildBoardArea(
                              state: state,
                              theme: theme,
                              showComboBanner: false,
                              showBottomTwistButton: false,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: _buildHeader(state, theme),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isSquare ? double.infinity : 520,
                            ),
                            child: isSquare
                                ? _buildSquareHud(state, theme)
                                : _buildModeHudVertical(state, theme),
                          ),
                        ),
                        Expanded(
                          child: _buildBoardArea(
                            state: state,
                            theme: theme,
                            showComboBanner: !isSquare,
                            showBottomTwistButton: widget.isTwistMode,
                          ),
                        ),
                      ],
                    ),
                  if (state.isShuffling)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.45),
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: theme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: theme.border, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shuffle_rounded,
                                color: theme.accent,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'No moves left — shuffling',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: theme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (state.isGameOver &&
                      !widget.isZenMode &&
                      !widget.isTwistMode)
                    _buildOverlay(
                      title: widget.isTimeAttack
                          ? "Time's Up"
                          : (isWin
                                ? 'Level Complete'
                                : ((state.levelConfig?.isTimed ?? false)
                                      ? "Time's Up"
                                      : 'Out of Moves')),
                      message: widget.isTimeAttack
                          ? 'Great run! Try to beat your score.'
                          : (isWin
                                ? 'Target reached.'
                                : ((state.levelConfig?.isTimed ?? false)
                                      ? 'Time ran out. Give it another shot.'
                                      : 'No moves remaining. Try again.')),
                      score: state.score,
                      starsEarned: state.starsEarned,
                      isWin: widget.isTimeAttack ? true : isWin,
                      currentLevel: state.levelNumber,
                      theme: theme,
                      skipLevelEnabled: _viewModel
                          .progressRepository
                          .cachedProgress
                          .skipLevelEnabled,
                    ),
                  if (state.isGameOver &&
                      !widget.isZenMode &&
                      !widget.isTwistMode &&
                      isWin)
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: _ConfettiCelebrationWidget(),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLeave() async {
    if (!mounted) return;
    final theme = ref.read(activeThemeSkinProvider);

    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.border, width: 1),
        ),
        title: Text(
          'Leave game?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: theme.textPrimary,
          ),
        ),
        content: Text(
          'Progress in this level will be lost.',
          style: TextStyle(fontSize: 14, color: theme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Resume',
              style: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Leave',
              style: TextStyle(
                color: theme.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldLeave == true && mounted) {
      Navigator.pop(context);
    }
  }

  Widget _buildStatCell({
    required String title,
    required String value,
    required Color color,
    required AppThemeSkin theme,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovesOrTimeCell({
    required GameStateModel state,
    required AppThemeSkin theme,
  }) {
    return (state.levelConfig?.isTimed ?? false)
        ? _buildStatCell(
            title: 'TIME',
            value: '${state.timeLeft}s',
            color: state.timeLeft <= 10 ? theme.danger : theme.textPrimary,
            theme: theme,
          )
        : _buildStatCell(
            title: 'MOVES',
            value: '${state.movesLeft}',
            color: state.movesLeft <= 5 ? theme.danger : theme.textPrimary,
            theme: theme,
          );
  }

  Widget _buildGoalCell({
    required GameStateModel state,
    required AppThemeSkin theme,
  }) {
    final projectedStars = state.levelConfig == null
        ? 0
        : _viewModel.calculateStars(state.score, isWin: true);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border, width: 1),
      ),
      child: Row(
        children: [
          if (state.goal.targetFruitEmoji != null) ...[
            if (state.goal.targetFruitEmoji!.startsWith('assets/'))
              Image.asset(
                state.goal.targetFruitEmoji!,
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              )
            else
              Text(
                state.goal.targetFruitEmoji!,
                style: const TextStyle(fontSize: 18),
              ),
            const SizedBox(width: 8),
          ] else if (state.goal.type == LevelGoalType.createSpecials) ...[
            Icon(Icons.auto_awesome_rounded, color: theme.accent, size: 18),
            const SizedBox(width: 8),
          ] else if (state.goal.type == LevelGoalType.comboMaster) ...[
            Icon(Icons.flash_on_rounded, color: theme.accent, size: 18),
            const SizedBox(width: 8),
          ] else if (state.goal.type == LevelGoalType.clearJelly) ...[
            const Icon(
              Icons.ac_unit_rounded,
              color: Color(0xFF64D2FF),
              size: 18,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        state.goal.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ...List.generate(3, (index) {
                      final earned = index < projectedStars;
                      return Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: earned
                            ? theme.accent
                            : theme.textSecondary.withValues(alpha: 0.25),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: state.goal.progress,
                    minHeight: 4,
                    backgroundColor: theme.surfaceSubtle,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      state.goal.isCompleted ? theme.success : theme.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${state.goal.currentValue}/${state.goal.targetValue}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: state.goal.isCompleted ? theme.success : theme.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay({
    required String title,
    required String message,
    required int score,
    required int starsEarned,
    required bool isWin,
    required int currentLevel,
    required AppThemeSkin theme,
    required bool skipLevelEnabled,
  }) {
    final config = _viewModel.state.levelConfig;
    final reward = config?.reward;
    final hasSpecialReward =
        isWin && reward != null && reward.type != MilestoneRewardType.none;

    return Container(
      color: Colors.black.withValues(alpha: 0.45),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isWin ? theme.border : theme.danger.withValues(alpha: 0.6),
                width: 1,
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isWin) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final earned = index < starsEarned;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.star_rounded,
                            size: 28,
                            color: earned
                                ? theme.accent
                                : theme.textSecondary.withValues(alpha: 0.25),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 10),
                  ] else ...[
                    Icon(
                      Icons.close_rounded,
                      size: 30,
                      color: theme.danger,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: theme.textSecondary),
                  ),
                  if (hasSpecialReward) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: theme.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.border, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            reward.iconEmoji,
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reward.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: theme.textPrimary,
                                ),
                              ),
                              Text(
                                reward.description,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: theme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.surfaceSubtle,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.border, width: 1),
                    ),
                    child: Text(
                      'Score: $score',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (widget.isTimeAttack)
                    TangibleButton(
                      text: 'Play Again',
                      height: 44,
                      onPressed: () {
                        _viewModel.initGame(level: 1, isTimeAttack: true);
                      },
                    )
                  else if (isWin)
                    TangibleButton(
                      text: 'Next Level',
                      height: 44,
                      onPressed: () {
                        _viewModel.initGame(level: currentLevel + 1);
                      },
                    )
                  else ...[
                    TangibleButton(
                      text: 'TRY AGAIN',
                      height: 44,
                      onPressed: () {
                        _viewModel.initGame(level: currentLevel);
                      },
                    ),
                    if (skipLevelEnabled) ...[
                      const SizedBox(height: 8),
                      TangibleButton(
                        text: 'SKIP LEVEL',
                        height: 44,
                        onPressed: _viewModel.skipLevel,
                      ),
                    ],
                  ],
                  const SizedBox(height: 8),
                  TangibleButton(
                    text: 'Home',
                    isSecondary: true,
                    height: 44,
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),
                  const SizedBox(height: 8),
                  TangibleButton(
                    text: 'Buy Me a Coffee',
                    isSecondary: true,
                    height: 44,
                    onPressed: () {
                      final uri = Uri.parse('https://ko-fi.com/sidhant947');
                      launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      ).catchError((_) => false);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ComboBannerWidget extends StatefulWidget {
  final int comboCount;
  final AppThemeSkin theme;

  const _ComboBannerWidget({
    required this.comboCount,
    required this.theme,
  });

  @override
  State<_ComboBannerWidget> createState() => _ComboBannerWidgetState();
}

class _ComboBannerWidgetState extends State<_ComboBannerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  String _text = '';

  static const _phrases = [
    'Nice',
    'Great',
    'Sweet',
    'Brilliant',
    'Unstoppable',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.85, end: 1.05)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 70),
    ]).animate(_controller);

    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_controller);

    if (widget.comboCount > 1) {
      _trigger(widget.comboCount);
    }
  }

  @override
  void didUpdateWidget(covariant _ComboBannerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.comboCount > oldWidget.comboCount && widget.comboCount > 1) {
      _trigger(widget.comboCount);
    }
  }

  void _trigger(int combo) {
    _text = '${_phrases[min(combo - 2, _phrases.length - 1)]} · ${combo}x';
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.isDismissed || _text.isEmpty) {
          return const SizedBox.shrink();
        }
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Text(
              _text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: widget.theme.accent,
                letterSpacing: 0.4,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ConfettiCelebrationWidget extends StatefulWidget {
  const _ConfettiCelebrationWidget();

  @override
  State<_ConfettiCelebrationWidget> createState() =>
      _ConfettiCelebrationWidgetState();
}

class _ConfettiParticle {
  final double x;
  final double y;
  final double vx;
  final double vy;
  final double rotation;
  final double rotationSpeed;
  final double size;
  final Color color;
  final int shape;
  final double swaySpeed;
  final double swayAmount;

  const _ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.rotation,
    required this.rotationSpeed,
    required this.size,
    required this.color,
    required this.shape,
    required this.swaySpeed,
    required this.swayAmount,
  });
}

class _ConfettiCelebrationWidgetState extends State<_ConfettiCelebrationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;
  static const _colors = [
    Color(0xFFFF6B4A),
    Color(0xFF4ECCA3),
    Color(0xFF64D2FF),
    Color(0xFFFFD13B),
    Color(0xFFF4F4F5),
  ];

  @override
  void initState() {
    super.initState();
    final random = Random();
    _particles = List.generate(90, (index) {
      double startX;
      double startY;
      double vx;
      double vy;

      if (index < 30) {
        startX = 0.05 + (random.nextDouble() * 0.1);
        startY = 0.95;
        final angle = -(pi * 0.15 + random.nextDouble() * pi * 0.35);
        final speed = 450.0 + random.nextDouble() * 550.0;
        vx = cos(angle) * speed;
        vy = sin(angle) * speed;
      } else if (index < 60) {
        startX = 0.85 + (random.nextDouble() * 0.1);
        startY = 0.95;
        final angle = -(pi * 0.5 + random.nextDouble() * pi * 0.35);
        final speed = 450.0 + random.nextDouble() * 550.0;
        vx = cos(angle) * speed;
        vy = sin(angle) * speed;
      } else {
        startX = random.nextDouble();
        startY = -0.05 - (random.nextDouble() * 0.2);
        vx = (random.nextDouble() - 0.5) * 160.0;
        vy = 80.0 + random.nextDouble() * 220.0;
      }

      return _ConfettiParticle(
        x: startX,
        y: startY,
        vx: vx,
        vy: vy,
        rotation: random.nextDouble() * 2 * pi,
        rotationSpeed: (random.nextDouble() - 0.5) * 14.0,
        size: 5.0 + random.nextDouble() * 6.0,
        color: _colors[random.nextInt(_colors.length)],
        shape: random.nextInt(3),
        swaySpeed: 2.0 + random.nextDouble() * 6.0,
        swayAmount: 20.0 + random.nextDouble() * 40.0,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        if (t >= 1.0) return const SizedBox.shrink();
        final opacity = (1.0 - (t * 0.85)).clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: CustomPaint(
            painter: _ConfettiPainter(_particles, t),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 3.2;
    const gravity = 550.0;

    for (final p in particles) {
      final sway = sin(t * p.swaySpeed) * p.swayAmount;
      final currentX = (p.x * size.width) + (p.vx * t) + sway;
      final currentY =
          (p.y * size.height) + (p.vy * t) + (0.5 * gravity * t * t);
      final currentRot = p.rotation + (p.rotationSpeed * t);

      final paint = Paint()..color = p.color;

      canvas.save();
      canvas.translate(currentX, currentY);
      canvas.rotate(currentRot);
      final flip = cos(currentRot * 1.5).abs().clamp(0.15, 1.0);
      canvas.scale(flip, 1.0);

      if (p.shape == 0) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else if (p.shape == 1) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          paint,
        );
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size * 1.5,
            height: p.size * 0.35,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
