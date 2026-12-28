import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/lists.dart';
import '../shell/glass_nav_bar.dart';

/// Member notification centre. The feed is served by
/// GET /member/notifications; until the backend populates it the screen
/// renders a friendly empty state.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(notificationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: feed.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            SkeletonBox(height: 76, radius: 16),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 76, radius: 16),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 76, radius: 16),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (data) {
          if (data.items.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications',
              message:
                  'You are all caught up. Loan decisions, deposit confirmations and announcements will appear here.',
            );
          }
          return RefreshIndicator(
            color: context.accentColor,
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
              itemCount: data.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) =>
                  _tile(context, data.items[i], isDark),
            ),
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, Map<String, dynamic> n, bool isDark) {
    final type = (n['type'] ?? n['kind'] ?? '').toString();
    final (icon, baseColor) = _style(type);
    final color =
        baseColor == AppColors.brand && isDark ? AppColors.brandLight : baseColor;
    final read = n['read'] == true || n['read_at'] != null;
    final title = n['title'] as String? ?? n['subject'] as String? ?? 'Notification';
    final body = n['body'] as String? ?? n['message'] as String? ?? '';
    final date = n['created_at'] as String?;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.2 : 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (!read)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.brandLight
                              : AppColors.brand,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
                if (date != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    formatDateTime(date),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color) _style(String type) {
    switch (type.toLowerCase()) {
      case 'loan':
      case 'loan_approved':
      case 'loan_rejected':
        return (Icons.account_balance_outlined, AppColors.brand);
      case 'deposit':
      case 'repayment':
      case 'transaction':
        return (Icons.savings_outlined, AppColors.success);
      case 'announcement':
      case 'general':
        return (Icons.campaign_outlined, AppColors.warning);
      case 'alert':
      case 'overdue':
        return (Icons.warning_amber_rounded, AppColors.danger);
      default:
        return (Icons.notifications_outlined, AppColors.brandLight);
    }
  }
}
