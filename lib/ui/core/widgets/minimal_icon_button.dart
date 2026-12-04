import 'package:material_ui/material_ui.dart';
import 'package:match3/ui/core/theme/app_theme_skin.dart';
import 'package:match3/ui/core/utils/haptic_service.dart';

class MinimalIconButton extends StatelessWidget {
  const MinimalIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.theme,
    this.size = 40,
    this.iconSize = 18,
    this.iconColor,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final AppThemeSkin theme;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: theme.surface,
      shape: CircleBorder(
        side: BorderSide(color: theme.border, width: 1),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticService.lightImpact();
          onTap();
        },
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: iconSize,
            color: iconColor ?? theme.textPrimary,
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
