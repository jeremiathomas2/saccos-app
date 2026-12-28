import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/auth/session.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../../core/widgets/theme_toggle.dart';
import '../shell/glass_nav_bar.dart';

class StaffDashboardScreen extends ConsumerWidget {
  const StaffDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value?.principal;
    final dashboard = ref.watch(staffDashboardProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.brand,
          onRefresh: () async => ref.invalidate(staffDashboardProvider),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              session?.user?.roleName ?? 'Staff',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const ThemeModeToggle(),
                        ],
                      ),
                      Text(
                        [
                          if (session?.displayName.isNotEmpty == true) session!.displayName,
                          if (session?.user?.branch != null) session!.user!.branch!,
                        ].join(' · '),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              dashboard.when(
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Column(children: [
                      SkeletonBox(height: 160, radius: 24),
                      SizedBox(height: AppSpacing.lg),
                      SkeletonBox(height: 120, radius: 20),
                    ]),
                  ),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: ErrorState(
                    message: apiErrorMessage(e),
                    onRetry: () => ref.invalidate(staffDashboardProvider),
                  ),
                ),
                data: (data) {
                  final kpis = data['kpis'] as Map<String, dynamic>? ?? {};
                  final recent = (data['recent_loans'] as List?) ?? const [];

                  return SliverList(
                    delegate: SliverChildListDelegate([
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            gradient: isDark
                                ? AppColors.brandGradientDark
                                : AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(AppRadii.card + 4),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pending applications',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                '${kpis['pending_applications'] ?? 0}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if ((kpis['pending_deposit_requests'] ?? 0) > 0) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  '${kpis['pending_deposit_requests']} mobile deposit request(s) awaiting confirmation',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // KPI grid
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: 1.9,
                          children: [
                            if (kpis.containsKey('members'))
                              _kpi(context, 'Members', '${kpis['members']}', Icons.people_outline, AppColors.brand),
                            if (kpis.containsKey('savings_total'))
                              _kpi(context, 'Savings', formatMoney(kpis['savings_total'], compact: true), Icons.savings_outlined, AppColors.success),
                            if (kpis.containsKey('share_capital'))
                              _kpi(context, 'Share capital', formatMoney(kpis['share_capital'], compact: true), Icons.pie_chart_outline, AppColors.warning),
                            if (kpis.containsKey('loans_outstanding'))
                              _kpi(context, 'Loans out', formatMoney(kpis['loans_outstanding'], compact: true), Icons.account_balance_outlined, AppColors.brandLight),
                            if (kpis.containsKey('loans_active'))
                              _kpi(context, 'Active loans', '${kpis['loans_active']}', Icons.handshake_outlined, AppColors.success),
                            if (kpis.containsKey('received_today'))
                              _kpi(context, 'Received today', formatMoney(kpis['received_today'], compact: true), Icons.today_outlined, AppColors.brand),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      const SectionHeader(title: 'Recent loan applications'),
                      const SizedBox(height: AppSpacing.sm),
                      if (recent.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: EmptyState(
                            icon: Icons.assignment_outlined,
                            title: 'No applications yet',
                          ),
                        )
                      else
                        ...recent.map((l) => _loanTile(context, l as Map<String, dynamic>, isDark)),
                      const SizedBox(height: kGlassNavBarClearance),
                    ]),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kpi(BuildContext context, String label, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loanTile(BuildContext context, Map<String, dynamic> l, bool isDark) {
    return GestureDetector(
      onTap: () => context.push('/staff/loan/${l['id']}'),
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l['member'] as String? ?? '—',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${l['loan_no']} · ${formatMoney(l['principal'] as num?, compact: true)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            StatusChip(status: l['status'] as String? ?? ''),
          ],
        ),
      ),
    );
  }
}
