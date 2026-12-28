import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../../models/account.dart';
import '../shell/glass_nav_bar.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My accounts'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: isDark ? AppColors.brandLight : AppColors.brand,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          indicatorColor: isDark ? AppColors.brandLight : AppColors.brand,
          tabs: const [Tab(text: 'Savings'), Tab(text: 'Shares')],
        ),
      ),
      body: accounts.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
          children: const [
            SkeletonBox(height: 110, radius: 20),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 110, radius: 20),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 110, radius: 20),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(accountsProvider),
        ),
        data: (data) => TabBarView(
          controller: _tabController,
          children: [
            _AccountList(accounts: data.savings, kind: 'savings'),
            _AccountList(accounts: data.shares, kind: 'shares'),
          ],
        ),
      ),
    );
  }
}

class _AccountList extends StatelessWidget {
  const _AccountList({required this.accounts, required this.kind});

  final List<MemberAccount> accounts;
  final String kind;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return EmptyState(
        icon: kind == 'savings'
            ? Icons.savings_outlined
            : Icons.pie_chart_outline_rounded,
        title: kind == 'savings' ? 'No savings accounts' : 'No share accounts',
        message: kind == 'savings'
            ? 'Your savings accounts will appear here once opened by the SACCOS.'
            : 'Share accounts will appear here once you purchase shares.',
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      color: context.accentColor,
      onRefresh: () async {},
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
        itemCount: accounts.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          final a = accounts[i];
          return Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        a.product ?? (kind == 'savings' ? 'Savings' : 'Shares'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusChip(status: a.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  maskAccount(a.accountNo),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  formatMoney(a.balance),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    if (kind == 'savings' && a.interestRate != null)
                      _metaChip(isDark, Icons.percent_rounded, '${a.interestRate}% p.a.'),
                    if (kind == 'shares' && a.shares != null)
                      _metaChip(isDark, Icons.confirmation_number_outlined, '${a.shares} shares'),
                    if (a.openedOn != null)
                      _metaChip(isDark, Icons.calendar_today_outlined, 'Opened ${formatDate(a.openedOn)}'),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _metaChip(bool isDark, IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 13,
              color: isDark ? AppColors.brandLight : AppColors.brand),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
