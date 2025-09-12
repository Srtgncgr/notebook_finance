import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_typography.dart';

class NotebookTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final String? helperText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final int? maxLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool isDotted;
  final Color? borderColor;
  final Color? fillColor;
  final TextStyle? textStyle;

  const NotebookTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.controller,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.isDotted = true,
    this.borderColor,
    this.fillColor,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXS),
        ],
        TextFormField(
          controller: controller,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          keyboardType: keyboardType,
          obscureText: obscureText,
          enabled: enabled,
          maxLines: maxLines,
          maxLength: maxLength,
          style: textStyle ?? AppTypography.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: fillColor ?? const Color(0xFFFAF9F7),
            border: isDotted
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: 1.5,
                    ),
                  )
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: AppDimensions.inputBorderWidth,
                    ),
                  ),
            enabledBorder: isDotted
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: 1.5,
                    ),
                  )
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: AppDimensions.inputBorderWidth,
                    ),
                  ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
              borderSide: BorderSide(
                color: const Color(0xFF4B4439),
                width: 2.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
              borderSide: BorderSide(
                color: AppColors.destructive,
                width: AppDimensions.inputBorderWidth,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMD,
              vertical: AppDimensions.paddingMD,
            ),
            hintStyle: AppTypography.bodyMedium.copyWith(
              color: AppColors.foreground.withOpacity(0.5),
            ),
            helperStyle: AppTypography.caption,
            errorStyle: AppTypography.caption.copyWith(
              color: AppColors.destructive,
            ),
          ),
        ),
      ],
    );
  }
}

class NotebookDropdownField<T> extends StatelessWidget {
  final String? label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final bool enabled;
  final bool isDotted;
  final Color? borderColor;
  final Color? fillColor;

  const NotebookDropdownField({
    super.key,
    this.label,
    this.hint,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.isDotted = true,
    this.borderColor,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXS),
        ],
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: enabled ? onChanged : null,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: fillColor ?? const Color(0xFFFAF9F7),
            border: isDotted
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: 1.5,
                    ),
                  )
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: AppDimensions.inputBorderWidth,
                    ),
                  ),
            enabledBorder: isDotted
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: 1.5,
                    ),
                  )
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                    borderSide: BorderSide(
                      color: borderColor ?? const Color(0xFF4B4439).withOpacity(0.4),
                      width: AppDimensions.inputBorderWidth,
                    ),
                  ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
              borderSide: BorderSide(
                color: const Color(0xFF4B4439),
                width: 2.0,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMD,
              vertical: AppDimensions.paddingMD,
            ),
            hintStyle: AppTypography.bodyMedium.copyWith(
              color: AppColors.foreground.withOpacity(0.5),
            ),
          ),
          style: AppTypography.bodyMedium,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.foreground.withOpacity(0.7),
          ),
          dropdownColor: fillColor ?? AppColors.card,
          menuMaxHeight: 200,
        ),
      ],
    );
  }
}
