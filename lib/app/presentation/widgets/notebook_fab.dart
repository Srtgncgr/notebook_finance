import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/sound_manager.dart';

class NotebookFAB extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool playSound;

  const NotebookFAB({
    super.key,
    this.onPressed,
    this.child,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.playSound = true,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed != null
          ? () {
              if (playSound) {
                SoundManager.playButtonClick();
              }
              onPressed!();
            }
          : null,
      tooltip: tooltip,
      backgroundColor: backgroundColor ?? AppColors.primary,
      foregroundColor: foregroundColor ?? AppColors.onPrimary,
      elevation: elevation ?? 4,
      shape: const CircleBorder(),
      child: child ?? const Icon(Icons.add),
    );
  }
}

class NotebookExtendedFAB extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget? icon;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool playSound;

  const NotebookExtendedFAB({
    super.key,
    this.onPressed,
    this.icon,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.playSound = true,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed != null
          ? () {
              if (playSound) {
                SoundManager.playButtonClick();
              }
              onPressed!();
            }
          : null,
      backgroundColor: backgroundColor ?? AppColors.primary,
      foregroundColor: foregroundColor ?? AppColors.onPrimary,
      elevation: elevation ?? 4,
      icon: icon ?? const Icon(Icons.add),
      label: Text(label),
    );
  }
}

class NotebookMiniFAB extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool playSound;

  const NotebookMiniFAB({
    super.key,
    this.onPressed,
    this.child,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.playSound = true,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      onPressed: onPressed != null
          ? () {
              if (playSound) {
                SoundManager.playButtonClick();
              }
              onPressed!();
            }
          : null,
      tooltip: tooltip,
      backgroundColor: backgroundColor ?? AppColors.primary,
      foregroundColor: foregroundColor ?? AppColors.onPrimary,
      elevation: elevation ?? 4,
      child: child ?? const Icon(Icons.add),
    );
  }
}
