import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import 'glass_nav_bar.dart';

/// Staff loan-application queue, embedded as a shell tab.
class StaffLoanQueueTab extends ConsumerWidget {
  const StaffLoanQueueTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(staffLoansProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Loan applications')),
      body: loans.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
          children: const [
            SkeletonBox(height: 72, radius: 14),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 72, radius: 14),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 72, radius: 14),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(staffLoansProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No applications',
              message: 'Loan applications awaiting review will appear here.',
            );
          }
          return RefreshIndicator(
            color: context.accentColor,
            onRefresh: () async => ref.invalidate(staffLoansProvider),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final l = items[i];
                return GestureDetector(
                  onTap: () => context.push('/staff/loan/${l['id']}'),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l['member_name'] as String? ?? '—',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${l['loan_no']} · ${l['product_name'] ?? ''} · ${formatMoney(l['principal'] as num?, compact: true)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        StatusChip(status: l['status'] as String? ?? ''),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
