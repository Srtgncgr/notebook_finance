import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

class NotebookProgressBar extends StatelessWidget {
  final double value;
  final double maxValue;
  final Color? backgroundColor;
  final Color? progressColor;
  final double height;
  final double borderRadius;
  final bool showPercentage;
  final String? label;
  final TextStyle? labelStyle;

  const NotebookProgressBar({
    super.key,
    required this.value,
    required this.maxValue,
    this.backgroundColor,
    this.progressColor,
    this.height = 8,
    this.borderRadius = 4,
    this.showPercentage = true,
    this.label,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / maxValue).clamp(0.0, 1.0);
    final percentage = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: labelStyle ?? const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXS),
        ],
        Row(
          children: [
            Expanded(
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: backgroundColor ?? AppColors.border,
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: progressColor ?? _getProgressColor(progress),
                      borderRadius: BorderRadius.circular(borderRadius),
                    ),
                  ),
                ),
              ),
            ),
            if (showPercentage) ...[
              const SizedBox(width: AppDimensions.paddingSM),
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 0.9) return AppColors.destructive;
    if (progress >= 0.7) return AppColors.warning;
    return AppColors.primary;
  }
}

class NotebookCircularProgress extends StatelessWidget {
  final double value;
  final double maxValue;
  final double size;
  final Color? backgroundColor;
  final Color? progressColor;
  final double strokeWidth;
  final bool showPercentage;
  final String? centerText;
  final TextStyle? centerTextStyle;

  const NotebookCircularProgress({
    super.key,
    required this.value,
    required this.maxValue,
    this.size = 100,
    this.backgroundColor,
    this.progressColor,
    this.strokeWidth = 8,
    this.showPercentage = true,
    this.centerText,
    this.centerTextStyle,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / maxValue).clamp(0.0, 1.0);
    final percentage = (progress * 100).round();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: backgroundColor ?? AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              progressColor ?? _getProgressColor(progress),
            ),
            strokeWidth: strokeWidth,
          ),
          Center(
            child: Text(
              centerText ?? (showPercentage ? '$percentage%' : ''),
              style: centerTextStyle ?? const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 0.9) return AppColors.destructive;
    if (progress >= 0.7) return AppColors.warning;
    return AppColors.primary;
  }
}

class NotebookLinearProgress extends StatelessWidget {
  final double value;
  final double maxValue;
  final Color? backgroundColor;
  final Color? progressColor;
  final double height;
  final double borderRadius;
  final bool showPercentage;
  final String? label;
  final TextStyle? labelStyle;

  const NotebookLinearProgress({
    super.key,
    required this.value,
    required this.maxValue,
    this.backgroundColor,
    this.progressColor,
    this.height = 6,
    this.borderRadius = 3,
    this.showPercentage = false,
    this.label,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / maxValue).clamp(0.0, 1.0);
    final percentage = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: labelStyle ?? const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXS),
        ],
        Row(
          children: [
            Expanded(
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: backgroundColor ?? AppColors.border,
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: progressColor ?? _getProgressColor(progress),
                      borderRadius: BorderRadius.circular(borderRadius),
                    ),
                  ),
                ),
              ),
            ),
            if (showPercentage) ...[
              const SizedBox(width: AppDimensions.paddingSM),
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 0.9) return AppColors.destructive;
    if (progress >= 0.7) return AppColors.warning;
    return AppColors.primary;
  }
}
