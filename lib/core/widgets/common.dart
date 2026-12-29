import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'header.dart';

/// Small tinted-circle quick action used on dashboards.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = color ?? (isDark ? AppColors.brandLight : AppColors.brand);

    return Pressable(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: 1,
            duration: const Duration(milliseconds: 120),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: isDark ? 0.2 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: tint, size: 26),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Section title with optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.accentColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Status pill — colour + label, never colour alone.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _colors(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            _label(status),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  /// Returns (tint background, AA-safe foreground, icon).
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
          Icons.check_circle_outline,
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
          Icons.schedule_outlined,
        );
      case 'rejected':
      case 'failed':
      case 'overdue':
      case 'suspended':
        return (
          tint(AppColors.error),
          isDark ? AppColors.error : AppColors.errorText,
          Icons.error_outline,
        );
      case 'reversed':
      case 'draft':
        return (
          tint(AppColors.info),
          isDark ? AppColors.info : const Color(0xFF175CD3),
          Icons.undo,
        );
      default:
        return (
          tint(context.accentColor),
          context.accentColor,
          Icons.info_outline,
        );
    }
  }

  String _label(String s) {
    if (s.isEmpty) return 'Unknown';
    return s.split('_').map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
  }
}
