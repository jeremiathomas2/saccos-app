import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../../models/account.dart';
import '../../models/dashboard.dart';
import '../shell/glass_nav_bar.dart';

/// Per-account statement: pick an account (or view all activity) and browse
/// its ledger with running balances.
class StatementsScreen extends ConsumerStatefulWidget {
  const StatementsScreen({super.key});

  @override
  ConsumerState<StatementsScreen> createState() => _StatementsScreenState();
}

class _StatementsScreenState extends ConsumerState<StatementsScreen> {
  MemberAccount? _account; // null = all accounts

  TransactionFilter get _filter => TransactionFilter(
        accountId: _account?.id,
        kind: _account?.kind,
      );

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);
    final page = ref.watch(transactionsProvider(_filter));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Statements')),
      body: Column(
        children: [
          accounts.maybeWhen(
            data: (data) => _accountPicker(data, isDark),
            orElse: () => const SizedBox.shrink(),
          ),
          Expanded(
            child: page.when(
              loading: () => ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
                children: const [
                  SkeletonBox(height: 60, radius: 14),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBox(height: 60, radius: 14),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBox(height: 60, radius: 14),
                ],
              ),
              error: (e, _) => ErrorState(
                message: apiErrorMessage(e),
                onRetry: () => ref.invalidate(transactionsProvider(_filter)),
              ),
              data: (data) {
                if (data.items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No transactions',
                    message: 'This account has no statement entries yet.',
                  );
                }
                return RefreshIndicator(
                  color: context.accentColor,
                  onRefresh: () async =>
                      ref.invalidate(transactionsProvider(_filter)),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.sm, 0, AppSpacing.sm, kGlassNavBarClearance),
                    itemCount: data.items.length,
                    itemBuilder: (context, i) {
                      final t = data.items[i];
                      return TransactionRow(
                        title: t.title,
                        subtitle: [
                          if (t.reference != null) t.reference!,
                          if (t.narration != null && t.narration!.isNotEmpty)
                            t.narration!,
                        ].join(' · '),
                        amount: t.amount,
                        isCredit: t.isCredit,
                        status: t.status,
                        date: t.date,
                        onTap: () => _showDetail(context, t, isDark),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountPicker(AccountsResponse data, bool isDark) {
    final accounts = [
      ...data.savings.map((a) => (account: a, label: 'Savings · ${maskAccount(a.accountNo)}')),
      ...data.shares.map((a) => (account: a, label: 'Shares · ${maskAccount(a.accountNo)}')),
    ];

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        children: [
          _chip('All accounts', _account == null, () {
            setState(() => _account = null);
          }, isDark),
          for (final entry in accounts)
            _chip(entry.label, identical(_account, entry.account), () {
              setState(() => _account = entry.account);
            }, isDark),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.brand,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : null,
        ),
        side: BorderSide(
          color: selected ? AppColors.brand : context.borderColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, AppTransaction t, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                StatusChip(status: t.status),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${t.isCredit ? '+' : '−'}${formatMoney(t.amount)}',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: t.isCredit
                    ? (isDark ? AppColors.success : AppColors.successText)
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _row('Reference', t.reference ?? '—', isDark),
            _row('Date', formatDate(t.date), isDark),
            _row('Channel', t.channel ?? '—', isDark),
            if (t.balanceAfter != null)
              _row('Balance after', formatMoney(t.balanceAfter), isDark),
            if (t.narration != null && t.narration!.isNotEmpty)
              _row('Narration', t.narration!, isDark),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
