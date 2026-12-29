import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import 'header.dart';

/// Small horizontal transaction card (bg #E9EBEF, radius 22) with an icon
/// circle, title, date and a green/red amount. Used in horizontal "Latest
/// transactions" strips.
class TxnCard extends ConsumerWidget {
  const TxnCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    this.icon,
    this.onTap,
    this.width = 220,
  });

  final String title;
  final String subtitle;
  final double amount;
  final bool isCredit;
  final IconData? icon;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final hidden = ref.watch(balanceVisibilityProvider);
    final amountColor = isCredit
        ? (isDark ? AppColors.success : AppColors.successText)
        : context.textPrimaryColor;

    return Pressable(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.tile,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: (isCredit ? AppColors.success : AppColors.error)
                        .withValues(alpha: isDark ? 0.22 : 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon ??
                        (isCredit
                            ? Icons.south_east_rounded
                            : Icons.north_east_rounded),
                    size: 17,
                    color: isCredit
                        ? (isDark ? AppColors.success : AppColors.successText)
                        : (isDark ? AppColors.error : AppColors.errorText),
                  ),
                ),
                const Spacer(),
                Text(
                  hidden ? '••••' : '${isCredit ? '+' : '−'}${_compact(amount)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: amountColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: context.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                color: context.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _compact(num v) {
    final abs = v.abs();
    final sign = v < 0 ? '-' : '';
    if (abs >= 1000000) {
      return '$sign${(abs / 1000000).toStringAsFixed(1)}M';
    }
    if (abs >= 1000) {
      return '$sign${(abs / 1000).toStringAsFixed(0)}K';
    }
    return '$sign${abs.toStringAsFixed(0)}';
  }
}

/// Horizontally scrolling row of [TxnCard]s with section padding built in.
class TxnCardStrip extends StatelessWidget {
  const TxnCardStrip({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

/// Pill status badge — tinted background + bold 11–12px text, always paired
/// with a label so status never relies on colour alone.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.compact = false});

  final String status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _colors(context, status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            _label(status),
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, IconData) _colors(BuildContext context, String s) {
    final isDark = context.isDarkMode;
    Color tint(Color c) => c.withValues(alpha: isDark ? 0.2 : 0.12);
    switch (s.toLowerCase()) {
      case 'posted':
      case 'active':
      case 'approved':
      case 'disbursed':
      case 'closed':
      case 'paid':
      case 'completed':
        return (
          tint(AppColors.success),
          isDark ? AppColors.success : AppColors.successText,
          Icons.check_circle_outline_rounded,
        );
      case 'pending':
      case 'submitted':
      case 'under_review':
      case 'recommended':
      case 'partial':
      case 'processing':
        return (
          tint(AppColors.warning),
          isDark ? AppColors.warning : AppColors.warningText,
          Icons.schedule_rounded,
        );
      case 'rejected':
      case 'failed':
      case 'overdue':
      case 'suspended':
        return (
          tint(AppColors.error),
          isDark ? AppColors.error : AppColors.errorText,
          Icons.error_outline_rounded,
        );
      case 'draft':
      case 'reversed':
        return (
          tint(AppColors.info),
          isDark ? AppColors.info : const Color(0xFF175CD3),
          Icons.undo_rounded,
        );
      default:
        return (
          tint(context.accentColor),
          context.accentColor,
          Icons.info_outline_rounded,
        );
    }
  }

  String _label(String s) {
    if (s.isEmpty) return 'Unknown';
    return s
        .split('_')
        .map((w) => w.isEmpty
            ? w
            : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}

/// Registration step header: segmented progress bars, "Step n of 5" and a
/// large title. Used by multi-step flows.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.step,
    required this.totalSteps,
    required this.title,
    this.subtitle,
  });

  final int step;
  final int totalSteps;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < totalSteps; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.normal,
                  curve: AppMotion.easeOut,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < step
                        ? context.accentColor
                        : context.tileColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Step $step of $totalSteps',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: context.accentColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            height: 1.15,
            color: context.textPrimaryColor,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: context.textSecondaryColor,
            ),
          ),
        ],
      ],
    );
  }
}

/// Bottom-sheet scaffold: radius 32 top, drag handle, dim handled by
/// showModalBottomSheet. Wrap sheet bodies in this for consistency.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: SheetHandle()),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: context.textPrimaryColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 13,
                color: context.textSecondaryColor,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: context.borderColor,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// Opens a modal bottom sheet with the spec styling (radius 32, dimmed
/// background, spring-friendly default transition).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required Widget child,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => Material(
      color: ctx.cardColor,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadii.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

/// Slide-to-confirm control for sensitive money actions: a pill track with
/// a circular primary thumb that must be dragged past the threshold.
class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onConfirmed;
  final bool enabled;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> {
  double _drag = 0;
  bool _confirmed = false;

  static const double _thumb = 52;

  void _onDragUpdate(DragUpdateDetails d, double maxWidth) {
    if (_confirmed || !widget.enabled) return;
    setState(() {
      _drag = (_drag + d.delta.dx).clamp(0.0, maxWidth - _thumb - 8);
    });
  }

  void _onDragEnd(DragEndDetails d, double maxWidth) {
    if (_confirmed || !widget.enabled) return;
    final threshold = (maxWidth - _thumb - 8) * 0.85;
    if (_drag >= threshold) {
      setState(() {
        _confirmed = true;
        _drag = maxWidth - _thumb - 8;
      });
      widget.onConfirmed();
    } else {
      setState(() => _drag = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return LayoutBuilder(
      builder: (context, constraints) {
        final done = _confirmed;
        return Container(
          height: 64,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.tile,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Stack(
            children: [
              Center(
                child: AnimatedOpacity(
                  duration: AppMotion.fast,
                  opacity: done ? 0 : 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: context.textSecondaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (done)
                const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              Positioned(
                left: 6 + _drag,
                top: 6,
                child: GestureDetector(
                  onHorizontalDragUpdate: (d) =>
                      _onDragUpdate(d, constraints.maxWidth),
                  onHorizontalDragEnd: (d) =>
                      _onDragEnd(d, constraints.maxWidth),
                  child: AnimatedContainer(
                    duration: done ? AppMotion.normal : Duration.zero,
                    width: _thumb,
                    height: _thumb,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isDark
                          ? AppColors.brandGradientDark
                          : AppColors.brandGradient,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x59001CED),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      done
                          ? Icons.check_rounded
                          : Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Animated success checkmark for post-action confirmations.
class SuccessBadge extends StatefulWidget {
  const SuccessBadge({super.key, this.size = 72});

  final double size;

  @override
  State<SuccessBadge> createState() => _SuccessBadgeState();
}

class _SuccessBadgeState extends State<SuccessBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _check;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _scale = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0, 0.6, curve: Curves.elasticOut),
    );
    _check = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.3, 1, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return _badge(1, 1);
    }
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => _badge(_scale.value, _check.value),
    );
  }

  Widget _badge(double scale, double check) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.scale(
            scale: scale,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Opacity(
            opacity: check.clamp(0, 1),
            child: Transform.scale(
              scale: 0.5 + check * 0.5,
              child: Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: widget.size * 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
