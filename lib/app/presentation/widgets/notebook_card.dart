import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

class NotebookCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final double? borderBottomExtraWidth;
  final double? borderRadius;
  final double? elevation;
  final bool isDotted;
  final VoidCallback? onTap;

  const NotebookCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.borderBottomExtraWidth,
    this.borderRadius,
    this.elevation,
    this.isDotted = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.all(AppDimensions.paddingSM),
      child: Material(
        color: backgroundColor ?? AppColors.card,
        borderRadius: BorderRadius.circular(
          (borderRadius ?? AppDimensions.mediumRadius) * 1.4,
        ),
        elevation: elevation ?? AppDimensions.cardElevation,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(
            (borderRadius ?? AppDimensions.mediumRadius) * 1.4,
          ),
          child: Container(
            padding: padding ?? const EdgeInsets.all(AppDimensions.paddingMD),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                (borderRadius ?? AppDimensions.mediumRadius) * 1.4,
              ),
              border: isDotted
                  ? Border(
                      top: BorderSide(
                        color: borderColor ?? AppColors.border,
                        width: borderWidth ?? AppDimensions.cardBorderWidth,
                        style: BorderStyle.solid,
                      ),
                      left: BorderSide(
                        color: borderColor ?? AppColors.border,
                        width: borderWidth ?? AppDimensions.cardBorderWidth,
                        style: BorderStyle.solid,
                      ),
                      right: BorderSide(
                        color: borderColor ?? AppColors.border,
                        width: borderWidth ?? AppDimensions.cardBorderWidth,
                        style: BorderStyle.solid,
                      ),
                      bottom: BorderSide(
                        color: borderColor ?? AppColors.border,
                        width: (borderWidth ?? AppDimensions.cardBorderWidth) + (borderBottomExtraWidth ?? 0),
                        style: BorderStyle.solid,
                      ),
                    )
                  : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class DottedNotebookCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final VoidCallback? onTap;

  const DottedNotebookCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.all(AppDimensions.paddingSM),
      child: Material(
        color: backgroundColor ?? AppColors.card,
        borderRadius: BorderRadius.circular(
          borderRadius ?? AppDimensions.mediumRadius,
        ),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(
            borderRadius ?? AppDimensions.mediumRadius,
          ),
          child: Container(
            padding: padding ?? const EdgeInsets.all(AppDimensions.paddingMD),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                borderRadius ?? AppDimensions.mediumRadius,
              ),
              border: Border.all(
                color: borderColor ?? AppColors.border,
                width: 1.5,
                style: BorderStyle.solid,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
