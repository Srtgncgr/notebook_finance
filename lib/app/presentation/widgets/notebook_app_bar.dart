import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_typography.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NotebookAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final IconData? titleIcon;

  const NotebookAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.showBackButton = true,
    this.onBackPressed,
    this.titleIcon,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  titleIcon ?? LucideIcons.notebookPen, 
                  size: 18, 
                  color: AppColors.foreground
                ),
                const SizedBox(width: 8),
                Text(
                  title!,
                  style: AppTypography.h5.copyWith(
                    color: foregroundColor ?? AppColors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          : null,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.backgroundGradient,
          ),
        ),
      ),
      leading: leading ??
          (showBackButton
              ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios,
                    color: foregroundColor ?? AppColors.foreground,
                    size: AppDimensions.iconSM,
                  ),
                  onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                )
              : null),
      actions: actions,
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? AppColors.surface,
      foregroundColor: foregroundColor ?? AppColors.foreground,
      elevation: elevation ?? AppDimensions.appBarElevation,
      shape: const Border(
        top: BorderSide(
          color: AppColors.border,
          width: 1,
        ),
        bottom: BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(10),
        child: PerforatedStrip(height: 10),
      ),
      iconTheme: IconThemeData(
        color: foregroundColor ?? AppColors.foreground,
        size: AppDimensions.iconMD,
      ),
      actionsIconTheme: IconThemeData(
        color: foregroundColor ?? AppColors.foreground,
        size: AppDimensions.iconMD,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(AppDimensions.appBarHeight);
}

class NotebookSliverAppBar extends StatelessWidget {
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? flexibleSpace;
  final bool pinned;
  final bool floating;
  final bool snap;

  const NotebookSliverAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.showBackButton = true,
    this.onBackPressed,
    this.flexibleSpace,
    this.pinned = true,
    this.floating = false,
    this.snap = false,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      title: title != null
          ? Text(
              title!,
              style: AppTypography.h5.copyWith(
                color: foregroundColor ?? AppColors.foreground,
              ),
            )
          : null,
      leading: leading ??
          (showBackButton
              ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios,
                    color: foregroundColor ?? AppColors.foreground,
                    size: AppDimensions.iconSM,
                  ),
                  onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                )
              : null),
      actions: actions,
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? AppColors.surface,
      foregroundColor: foregroundColor ?? AppColors.foreground,
      elevation: elevation ?? AppDimensions.appBarElevation,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(
        color: foregroundColor ?? AppColors.foreground,
        size: AppDimensions.iconMD,
      ),
      actionsIconTheme: IconThemeData(
        color: foregroundColor ?? AppColors.foreground,
        size: AppDimensions.iconMD,
      ),
      flexibleSpace: flexibleSpace,
      pinned: pinned,
      floating: floating,
      snap: snap,
    );
  }
}

class PerforatedStrip extends StatelessWidget {
  final double height;
  const PerforatedStrip({super.key, this.height = 12});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 3,
            offset: Offset(0, 0.5),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dots = (constraints.maxWidth / 18).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              dots,
              (_) => Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.68),
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 0.4,
                      offset: Offset(0, 0.4),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
