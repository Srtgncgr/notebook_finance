import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_typography.dart';

class NotebookButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final NotebookButtonType type;
  final NotebookButtonSize size;
  final bool isLoading;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;

  const NotebookButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = NotebookButtonType.primary,
    this.size = NotebookButtonSize.medium,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();
    final dimensions = _getDimensions();
    final textStyle = _getTextStyle();

    return SizedBox(
      height: dimensions.height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? colors.backgroundColor,
          foregroundColor: textColor ?? colors.textColor,
          elevation: type == NotebookButtonType.primary ? 2 : 0,
          padding: dimensions.padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(dimensions.borderRadius),
            side: (type == NotebookButtonType.outline || type == NotebookButtonType.notebookOutline)
                ? BorderSide(
                    color: borderColor ?? colors.borderColor,
                    width: type == NotebookButtonType.notebookOutline ? 2.2 : 1.5,
                  )
                : BorderSide.none,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    textColor ?? colors.textColor,
                  ),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: AppDimensions.paddingSM),
                  ],
                  Text(text, style: textStyle),
                ],
              ),
      ),
    );
  }

  _ButtonColors _getColors() {
    switch (type) {
      case NotebookButtonType.primary:
        return _ButtonColors(
          backgroundColor: AppColors.primary,
          textColor: AppColors.onPrimary,
          borderColor: AppColors.primary,
        );
      case NotebookButtonType.secondary:
        return _ButtonColors(
          backgroundColor: AppColors.secondary,
          textColor: AppColors.onSecondary,
          borderColor: AppColors.border,
        );
      case NotebookButtonType.outline:
        return _ButtonColors(
          backgroundColor: Colors.transparent,
          textColor: AppColors.primary,
          borderColor: AppColors.primary,
        );
      case NotebookButtonType.notebookOutline:
        return _ButtonColors(
          backgroundColor: Colors.transparent,
          textColor: AppColors.foreground,
          borderColor: AppColors.border,
        );
      case NotebookButtonType.text:
        return _ButtonColors(
          backgroundColor: Colors.transparent,
          textColor: AppColors.primary,
          borderColor: Colors.transparent,
        );
    }
  }

  _ButtonDimensions _getDimensions() {
    switch (size) {
      case NotebookButtonSize.small:
        return _ButtonDimensions(
          height: AppDimensions.buttonHeightSM,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMD,
            vertical: AppDimensions.paddingSM,
          ),
          borderRadius: AppDimensions.smallRadius,
        );
      case NotebookButtonSize.medium:
        return _ButtonDimensions(
          height: AppDimensions.buttonHeightMD,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingLG,
            vertical: AppDimensions.paddingMD,
          ),
          borderRadius: AppDimensions.mediumRadius,
        );
      case NotebookButtonSize.large:
        return _ButtonDimensions(
          height: AppDimensions.buttonHeightLG,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingXL,
            vertical: AppDimensions.paddingLG,
          ),
          borderRadius: AppDimensions.largeRadius,
        );
    }
  }

  TextStyle _getTextStyle() {
    final base = () {
      switch (size) {
        case NotebookButtonSize.small:
          return AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600);
        case NotebookButtonSize.medium:
          return AppTypography.button;
        case NotebookButtonSize.large:
          return AppTypography.button.copyWith(fontSize: 18);
      }
    }();

    if (type == NotebookButtonType.notebookOutline) {
      return base.copyWith(fontSize: (base.fontSize ?? 16) + 1, fontWeight: FontWeight.w700);
    }
    return base;
  }
}

enum NotebookButtonType {
  primary,
  secondary,
  outline,
  notebookOutline,
  text,
}

enum NotebookButtonSize {
  small,
  medium,
  large,
}

class _ButtonColors {
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;

  _ButtonColors({
    required this.backgroundColor,
    required this.textColor,
    required this.borderColor,
  });
}

class _ButtonDimensions {
  final double height;
  final EdgeInsets padding;
  final double borderRadius;

  _ButtonDimensions({
    required this.height,
    required this.padding,
    required this.borderRadius,
  });
}
