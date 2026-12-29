import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../../models/dashboard.dart';
import '../shell/glass_nav_bar.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchCtrl = TextEditingController();
  String? _type;
  TransactionFilter _filter = const TransactionFilter();

  static const _types = [
    ('', 'All'),
    ('deposit', 'Deposits'),
    ('withdrawal', 'Withdrawals'),
    ('loan_repayment', 'Repayments'),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _apply() {
    setState(() {
      _filter = TransactionFilter(
        type: _type,
        query: _searchCtrl.text.trim(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(transactionsProvider(_filter));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: Column(
        children: [
          // Search + filters
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onSubmitted: (_) => _apply(),
                  decoration: InputDecoration(
                    hintText: 'Search transactions…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              _apply();
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _types.map((t) {
                      final selected = (_type ?? '') == t.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: FilterChip(
                          label: Text(t.$2),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _type = t.$1.isEmpty ? null : t.$1);
                            _apply();
                          },
                          selectedColor: AppColors.brand,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : null,
                          ),
                          side: BorderSide(
                            color: selected
                                ? AppColors.brand
                                : context.borderColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.chip),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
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
                    title: 'No transactions found',
                    message: 'Try adjusting your filters or check back after your next transaction.',
                  );
                }
                return RefreshIndicator(
                  color: context.accentColor,
                  onRefresh: () async => ref.invalidate(transactionsProvider(_filter)),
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
                          if (t.narration != null && t.narration!.isNotEmpty) t.narration!,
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
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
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
                    : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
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
          Text(label, style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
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
