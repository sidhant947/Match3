import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:match3/ui/core/utils/haptic_service.dart';
import 'package:match3/ui/providers.dart';

class TangibleButton extends ConsumerStatefulWidget {
  const TangibleButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isSecondary = false,
    this.height = 52,
    this.color,
    this.textColor,
    this.borderColor,
    this.icon,
    this.fontSize,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isSecondary;
  final double height;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final IconData? icon;
  final double? fontSize;

  @override
  ConsumerState<TangibleButton> createState() => _TangibleButtonState();
}

class _TangibleButtonState extends ConsumerState<TangibleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onPressed != null) {
      _animController.reverse();
      HapticService.lightImpact();
    }
  }

  void _handleTapUp(TapUpDetails _) {
    if (widget.onPressed != null) {
      _animController.forward();
      widget.onPressed!();
    }
  }

  void _handleTapCancel() {
    if (widget.onPressed != null) {
      _animController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onPressed != null;
    final theme = ref.watch(activeThemeSkinProvider);

    final Color bgColor =
        widget.color ??
        (widget.isSecondary ? theme.surface : theme.primaryAccent);

    final Color strokeColor =
        widget.borderColor ??
        (widget.color != null
            ? widget.color!
            : (widget.isSecondary ? theme.border : theme.primaryAccent));

    final Color effectiveTextColor =
        widget.textColor ??
        (widget.isSecondary && widget.color == null
            ? theme.textPrimary
            : (bgColor.computeLuminance() > 0.5
                  ? const Color(0xFF111113)
                  : Colors.white));

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _animController,
        builder: (context, child) {
          return Transform.scale(
            scale: _animController.value,
            child: Opacity(
              opacity: isInteractive ? 1.0 : 0.45,
              child: Container(
                height: widget.height,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: strokeColor, width: 1),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: effectiveTextColor, size: 18),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text,
                        style: TextStyle(
                          color: effectiveTextColor,
                          fontSize: widget.fontSize ?? 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
