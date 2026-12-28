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
import '../shell/app_shell.dart';
import '../shell/glass_nav_bar.dart';

/// Per-role dashboard emphasis. The backend returns a fixed KPI set; each
/// staff role highlights the metrics and sections relevant to its job.
class _RoleFocus {
  const _RoleFocus({
    required this.headlineKey,
    required this.headlineLabel,
    required this.kpiOrder,
    required this.loansTitle,
    this.banner,
    this.quickActions = const [],
  });

  /// KPI key shown in the hero card.
  final String headlineKey;
  final String headlineLabel;

  /// KPI keys rendered in the grid, in order (missing keys are skipped).
  final List<String> kpiOrder;
  final String loansTitle;
  final String? banner;

  /// (label, tab index resolver inputs) — indices resolved at build time.
  final List<String> quickActions;
}

const _allKpis = [
  'members',
  'savings_total',
  'share_capital',
  'loans_outstanding',
  'loans_active',
  'pending_applications',
  'pending_deposit_requests',
  'received_today',
];

const _kpiMeta = <String, (String, IconData, Color)>{
  'members': ('Members', Icons.people_outline, AppColors.brand),
  'savings_total': ('Savings', Icons.savings_outlined, AppColors.success),
  'share_capital': ('Share capital', Icons.pie_chart_outline, AppColors.warning),
  'loans_outstanding': (
    'Loans outstanding',
    Icons.account_balance_outlined,
    AppColors.brandLight
  ),
  'loans_active': ('Active loans', Icons.handshake_outlined, AppColors.success),
  'pending_applications': (
    'Pending applications',
    Icons.assignment_outlined,
    AppColors.warning
  ),
  'pending_deposit_requests': (
    'Pending requests',
    Icons.payments_outlined,
    AppColors.danger
  ),
  'received_today': ('Received today', Icons.today_outlined, AppColors.brand),
};

const _roleFocus = <String, _RoleFocus>{
  'super-admin': _RoleFocus(
    headlineKey: 'pending_applications',
    headlineLabel: 'Pending applications',
    kpiOrder: _allKpis,
    loansTitle: 'Recent loan applications',
    banner: 'Full system overview — all modules and branches.',
    quickActions: ['loans', 'requests', 'profile'],
  ),
  'general-manager': _RoleFocus(
    headlineKey: 'loans_outstanding',
    headlineLabel: 'Loans outstanding',
    kpiOrder: _allKpis,
    loansTitle: 'Recent loan applications',
    banner: 'Executive overview of portfolio, deposits and member growth.',
    quickActions: ['loans', 'requests', 'profile'],
  ),
  'branch-manager': _RoleFocus(
    headlineKey: 'members',
    headlineLabel: 'Active members',
    kpiOrder: _allKpis,
    loansTitle: 'Recent loan applications',
    banner: 'Branch operations — members, teller activity and loan pipeline.',
    quickActions: ['loans', 'requests', 'profile'],
  ),
  'accountant': _RoleFocus(
    headlineKey: 'savings_total',
    headlineLabel: 'Total savings',
    kpiOrder: [
      'savings_total',
      'share_capital',
      'received_today',
      'loans_outstanding',
      'members',
    ],
    loansTitle: 'Recent loan applications',
    banner: 'Financial position — balances, collections and share capital.',
    quickActions: ['requests', 'loans', 'profile'],
  ),
  'cashier': _RoleFocus(
    headlineKey: 'pending_deposit_requests',
    headlineLabel: 'Requests awaiting confirmation',
    kpiOrder: [
      'pending_deposit_requests',
      'received_today',
      'savings_total',
      'members',
    ],
    loansTitle: 'Recent loan applications',
    banner: 'Teller dashboard — confirm mobile deposits and repayments.',
    quickActions: ['requests', 'loans', 'profile'],
  ),
  'loan-officer': _RoleFocus(
    headlineKey: 'pending_applications',
    headlineLabel: 'Pending applications',
    kpiOrder: [
      'pending_applications',
      'loans_active',
      'loans_outstanding',
      'members',
    ],
    loansTitle: 'Loan pipeline',
    banner: 'Review, recommend and track member loan applications.',
    quickActions: ['loans', 'requests', 'profile'],
  ),
  'credit-manager': _RoleFocus(
    headlineKey: 'loans_outstanding',
    headlineLabel: 'Loans outstanding',
    kpiOrder: [
      'loans_outstanding',
      'loans_active',
      'pending_applications',
      'members',
    ],
    loansTitle: 'Credit pipeline',
    banner: 'Loan book quality, approvals and portfolio risk.',
    quickActions: ['loans', 'requests', 'profile'],
  ),
  'membership-officer': _RoleFocus(
    headlineKey: 'members',
    headlineLabel: 'Active members',
    kpiOrder: ['members', 'savings_total', 'share_capital', 'received_today'],
    loansTitle: 'Recent loan applications',
    banner: 'Membership growth, onboarding and share capital.',
    quickActions: ['requests', 'loans', 'profile'],
  ),
  'internal-auditor': _RoleFocus(
    headlineKey: 'pending_deposit_requests',
    headlineLabel: 'Pending requests',
    kpiOrder: _allKpis,
    loansTitle: 'Recent loan applications',
    banner: 'Audit view — exceptions, pending items and activity across modules.',
    quickActions: ['requests', 'loans', 'profile'],
  ),
  'board-member': _RoleFocus(
    headlineKey: 'savings_total',
    headlineLabel: 'Total savings',
    kpiOrder: [
      'savings_total',
      'share_capital',
      'loans_outstanding',
      'members',
      'loans_active',
    ],
    loansTitle: 'Recent loan applications',
    banner: 'Governance overview — portfolio, capital and membership.',
    quickActions: ['loans', 'profile'],
  ),
  'hr-officer': _RoleFocus(
    headlineKey: 'members',
    headlineLabel: 'Active members',
    kpiOrder: ['members', 'savings_total', 'received_today'],
    loansTitle: 'Recent loan applications',
    banner: 'HR & procurement — staff and member directory context.',
    quickActions: ['profile'],
  ),
  'procurement-officer': _RoleFocus(
    headlineKey: 'members',
    headlineLabel: 'Active members',
    kpiOrder: ['members', 'savings_total', 'received_today'],
    loansTitle: 'Recent loan applications',
    banner: 'HR & procurement — staff and member directory context.',
    quickActions: ['profile'],
  ),
};

const _defaultFocus = _RoleFocus(
  headlineKey: 'pending_applications',
  headlineLabel: 'Pending applications',
  kpiOrder: _allKpis,
  loansTitle: 'Recent loan applications',
  quickActions: ['loans', 'requests', 'profile'],
);

_RoleFocus _focusFor(String? role) =>
    _roleFocus[role?.toLowerCase()] ?? _defaultFocus;

class StaffDashboardScreen extends ConsumerWidget {
  const StaffDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value?.principal;
    final dashboard = ref.watch(staffDashboardProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final focus = _focusFor(session?.user?.role);

    // Mirrors AppShell's tab layout so quick actions can jump tabs.
    final canSeeRequests = session?.isStaff == true &&
        (session!.user!.permissions.contains('*') ||
            session.user!.permissions.any((p) =>
                p == 'cashier.view' ||
                p == 'cashier.transaction' ||
                p == 'savings.transaction' ||
                p == 'loan.repay'));
    final pageCount = canSeeRequests ? 4 : 3;
    int tabFor(String action) => switch (action) {
          'loans' => 1,
          'requests' => canSeeRequests ? 2 : 1,
          'profile' => pageCount - 1,
          _ => 0,
        };
    const actionMeta = {
      'loans': (Icons.assignment_outlined, 'Loans'),
      'requests': (Icons.payments_outlined, 'Requests'),
      'profile': (Icons.person_outline_rounded, 'Profile'),
    };

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: context.accentColor,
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
                  final headlineValue = kpis[focus.headlineKey];

                  return SliverList(
                    delegate: SliverChildListDelegate([
                      if (focus.banner != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.brand.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.brand.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.dashboard_customize_outlined,
                                    size: 16,
                                    color: isDark
                                        ? AppColors.brandLight
                                        : AppColors.brand),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    focus.banner!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? AppColors.brandLight
                                          : AppColors.brand,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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
                                focus.headlineLabel,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _kpiDisplay(headlineValue, focus.headlineKey),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if ((kpis['pending_deposit_requests'] ?? 0) > 0 &&
                                  focus.headlineKey != 'pending_deposit_requests') ...[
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

                      // Quick actions → shell tabs
                      if (focus.quickActions.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              for (final action in focus.quickActions)
                                ActionTile(
                                  icon: actionMeta[action]!.$1,
                                  label: actionMeta[action]!.$2,
                                  onTap: () =>
                                      ref.read(shellTabProvider.notifier).state =
                                          tabFor(action),
                                ),
                            ],
                          ),
                        ),

                      // KPI grid (role-ordered)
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
                            for (final key in focus.kpiOrder)
                              if (kpis.containsKey(key))
                                _kpiTile(context, key, kpis[key], isDark),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      SectionHeader(title: focus.loansTitle),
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

  String _kpiDisplay(dynamic value, String key) {
    if (value == null) return key.contains('total') || key.contains('outstanding') || key == 'received_today' ? 'TZS 0' : '0';
    if (value is num && (key.contains('total') || key.contains('outstanding') || key == 'received_today')) {
      return formatMoney(value, compact: true);
    }
    return '$value';
  }

  Widget _kpiTile(BuildContext context, String key, dynamic value, bool isDark) {
    final meta = _kpiMeta[key] ?? ('', Icons.circle_outlined, AppColors.brand);
    final accent =
        meta.$3 == AppColors.brand && isDark ? AppColors.brandLight : meta.$3;
    final isMoney = key.contains('total') ||
        key.contains('outstanding') ||
        key == 'received_today';
    final display = value == null
        ? (isMoney ? 'TZS 0' : '0')
        : isMoney
            ? formatMoney(value as num, compact: true)
            : '$value';
    return _kpi(context, meta.$1, display, meta.$2, accent);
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
