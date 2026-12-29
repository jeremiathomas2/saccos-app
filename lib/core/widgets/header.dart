import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// 46px circular white header button with the spec shadow
/// (0 8 20 rgba(16,24,40,.10)). Used at both edges of [RoundHeaderBar].
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    Widget button = Pressable(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: context.cardColor,
          shape: BoxShape.circle,
          boxShadow: isDark
              ? const []
              : const [
                  BoxShadow(
                    color: Color(0x1A101828), // rgba(16,24,40,.10)
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
        ),
        child: Icon(icon, size: 21, color: context.textPrimaryColor),
      ),
    );

    if (badgeCount > 0) {
      button = Badge(
        label: Text('$badgeCount'),
        backgroundColor: AppColors.error,
        textColor: Colors.white,
        child: button,
      );
    }

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Header row: round button — centered title + subtitle — round button.
/// Pass null for [onLeading]/[onTrailing] to render a spacer of equal width.
class RoundHeaderBar extends StatelessWidget {
  const RoundHeaderBar({
    super.key,
    this.title,
    this.subtitle,
    this.leadingIcon = Icons.arrow_back_rounded,
    this.trailingIcon,
    this.onLeading,
    this.onTrailing,
    this.trailingBadge = 0,
    this.leading,
    this.trailing,
  });

  final String? title;
  final String? subtitle;
  final IconData leadingIcon;
  final IconData? trailingIcon;
  final VoidCallback? onLeading;
  final VoidCallback? onTrailing;
  final int trailingBadge;

  /// Fully custom widgets override the round-icon defaults.
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: SizedBox(
        height: 46,
        child: Row(
          children: [
            SizedBox(
              width: 46,
              child: leading ??
                  (onLeading != null
                      ? RoundIconButton(
                          icon: leadingIcon,
                          onTap: onLeading,
                        )
                      : null),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: context.textPrimaryColor,
                      ),
                    ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: context.textSecondaryColor,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: 46,
              child: trailing ??
                  (trailingIcon != null
                      ? RoundIconButton(
                          icon: trailingIcon!,
                          onTap: onTrailing,
                          badgeCount: trailingBadge,
                        )
                      : null),
            ),
          ],
        ),
      ),
    );
  }
}

/// Press feedback: scales to 0.98 while touched (spec motion rule).
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final HitTestBehavior behavior;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return GestureDetector(
      behavior: widget.behavior,
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down && !reduceMotion ? AppMotion.pressScale : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.easeOut,
        child: widget.child,
      ),
    );
  }
}
