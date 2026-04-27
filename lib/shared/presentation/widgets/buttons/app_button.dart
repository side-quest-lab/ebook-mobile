import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = _getColors(theme);
    final dimensions = _getDimensions();

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? AppAnimations.scalePressed : 1.0,
        duration: AppAnimations.durationFast,
        curve: AppAnimations.emphasized,
        child: AnimatedContainer(
          duration: AppAnimations.durationFast,
          width: widget.isFullWidth ? double.infinity : null,
          height: dimensions.height,
          decoration: BoxDecoration(
            color: widget.onPressed == null
                ? colors.disabledBg
                : colors.background,
            borderRadius: BorderRadius.circular(dimensions.radius),
            border: widget.variant == AppButtonVariant.outlined
                ? Border.all(color: colors.border, width: 1.5)
                : null,
            boxShadow:
                widget.variant == AppButtonVariant.primary &&
                    widget.onPressed != null
                ? [
                    BoxShadow(
                      color: colors.background.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.isLoading ? null : widget.onPressed,
              borderRadius: BorderRadius.circular(dimensions.radius),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: dimensions.padding),
                child: Center(
                  child: widget.isLoading
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(
                              colors.foreground,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(
                                widget.icon,
                                size: dimensions.iconSize,
                                color: widget.onPressed == null
                                    ? colors.disabledFg
                                    : colors.foreground,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            Text(
                              widget.text,
                              style: dimensions.textStyle.copyWith(
                                color: widget.onPressed == null
                                    ? colors.disabledFg
                                    : colors.foreground,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonColors _getColors(ThemeData theme) {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return _ButtonColors(
          background: AppColors.primary,
          foreground: AppColors.white,
          border: AppColors.primary,
          disabledBg: const Color(0xFFE0E0E0),
          disabledFg: const Color(0xFF9E9E9E),
        );
      case AppButtonVariant.secondary:
        return _ButtonColors(
          background: AppColors.secondary,
          foreground: AppColors.white,
          border: AppColors.secondary,
          disabledBg: const Color(0xFFE0E0E0),
          disabledFg: const Color(0xFF9E9E9E),
        );
      case AppButtonVariant.outlined:
        return _ButtonColors(
          background: Colors.transparent,
          foreground: AppColors.primary,
          border: AppColors.primary,
          disabledBg: Colors.transparent,
          disabledFg: const Color(0xFF9E9E9E),
        );
      case AppButtonVariant.ghost:
        return _ButtonColors(
          background: Colors.transparent,
          foreground: AppColors.primary,
          border: Colors.transparent,
          disabledBg: Colors.transparent,
          disabledFg: const Color(0xFF9E9E9E),
        );
      case AppButtonVariant.accent:
        return _ButtonColors(
          background: AppColors.accent,
          foreground: AppColors.white,
          border: AppColors.accent,
          disabledBg: const Color(0xFFE0E0E0),
          disabledFg: const Color(0xFF9E9E9E),
        );
    }
  }

  _ButtonDimensions _getDimensions() {
    switch (widget.size) {
      case AppButtonSize.small:
        return _ButtonDimensions(
          height: 40,
          padding: AppSpacing.md,
          radius: AppRadius.sm,
          iconSize: 18,
          textStyle: AppTypography.buttonSmall,
        );
      case AppButtonSize.medium:
        return _ButtonDimensions(
          height: 48,
          padding: AppSpacing.lg,
          radius: AppRadius.md,
          iconSize: 20,
          textStyle: AppTypography.buttonMedium,
        );
      case AppButtonSize.large:
        return _ButtonDimensions(
          height: 56,
          padding: AppSpacing.lg,
          radius: AppRadius.md,
          iconSize: 22,
          textStyle: AppTypography.buttonLarge,
        );
    }
  }
}

enum AppButtonVariant { primary, secondary, outlined, ghost, accent }

enum AppButtonSize { small, medium, large }

class _ButtonColors {
  final Color background;
  final Color foreground;
  final Color border;
  final Color disabledBg;
  final Color disabledFg;

  _ButtonColors({
    required this.background,
    required this.foreground,
    required this.border,
    required this.disabledBg,
    required this.disabledFg,
  });
}

class _ButtonDimensions {
  final double height;
  final double padding;
  final double radius;
  final double iconSize;
  final TextStyle textStyle;

  _ButtonDimensions({
    required this.height,
    required this.padding,
    required this.radius,
    required this.iconSize,
    required this.textStyle,
  });
}

/// Icon button with ripple and scale animation
class AppIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final String? tooltip;
  final bool hasBadge;
  final int badgeCount;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.backgroundColor,
    this.size = 24,
    this.tooltip,
    this.hasBadge = false,
    this.badgeCount = 0,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = widget.color ?? theme.colorScheme.onSurface;

    Widget button = GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: AppAnimations.durationFast,
        curve: AppAnimations.emphasized,
        child: Container(
          width: widget.size + 16,
          height: widget.size + 16,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(100),
              child: Center(
                child: Icon(
                  widget.icon,
                  size: widget.size,
                  color: widget.onPressed == null
                      ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                      : iconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.hasBadge) {
      button = Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(right: 0, top: 0, child: _Badge(count: widget.badgeCount)),
        ],
      );
    }

    if (widget.tooltip != null) {
      button = Tooltip(message: widget.tooltip, child: button);
    }

    return button;
  }
}

class _Badge extends StatelessWidget {
  final int count;

  const _Badge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: AppColors.error,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          count > 99 ? '99+' : count.toString(),
          style: AppTypography.caption.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ).animate().scale(
      begin: const Offset(0, 0),
      duration: AppAnimations.durationNormal,
      curve: AppAnimations.spring,
    );
  }
}

/// Social login button
class SocialButton extends StatelessWidget {
  final String label;
  final String iconPath;
  final VoidCallback? onPressed;

  const SocialButton({
    super.key,
    required this.label,
    required this.iconPath,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.network(
            iconPath,
            width: 24,
            height: 24,
            errorBuilder: (_, _, _) =>
                Icon(Icons.login, size: 24, color: theme.colorScheme.onSurface),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(label),
        ],
      ),
    );
  }
}
