import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/lists.dart';
import '../shell/glass_nav_bar.dart';

/// Cashier view of pending mobile deposit/repayment requests.
class StaffRequestsScreen extends ConsumerWidget {
  const StaffRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(pendingRequestsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Pending requests')),
      body: requests.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
          children: const [
            SkeletonBox(height: 72, radius: 14),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 72, radius: 14),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(pendingRequestsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.task_alt_rounded,
              title: 'All caught up',
              message: 'No mobile deposit or repayment requests are waiting for confirmation.',
            );
          }
          return RefreshIndicator(
            color: context.accentColor,
            onRefresh: () async => ref.invalidate(pendingRequestsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final r = items[i];
                final isDeposit = r['kind'] == 'deposit';
                return Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: context.cardDecoration(radius: AppRadii.cardSmall),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isDeposit
                                ? Icons.south_east_rounded
                                : Icons.account_balance_outlined,
                            color: isDeposit
                                ? AppColors.success
                                : (isDark ? AppColors.brandLight : AppColors.brand),
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${isDeposit ? 'Deposit' : 'Loan repayment'} · ${r['reference']}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${r['member'] ?? ''} (${r['member_no'] ?? ''})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatMoney(r['amount'] as num?),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _reject(context, ref, r),
                            child: Text('Reject',
                                style:
                                    TextStyle(color: context.errorColor)),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          FilledButton(
                            onPressed: () => _confirm(context, ref, r),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.brand,
                              minimumSize: const Size(90, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.button),
                              ),
                            ),
                            child: const Text('Confirm'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref, Map<String, dynamic> r) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (r['kind'] == 'deposit') {
        await confirmDepositRequest(ref, r['id'] as int);
      } else {
        await confirmRepaymentRequest(ref, r['id'] as int);
      }
      messenger.showSnackBar(const SnackBar(content: Text('Request confirmed and posted.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref, Map<String, dynamic> r) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await rejectRequest(ref, r['kind'] == 'deposit' ? 'deposits' : 'repayments', r['id'] as int);
      messenger.showSnackBar(const SnackBar(content: Text('Request rejected.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }
}
