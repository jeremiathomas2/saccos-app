import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/auth/session.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/balance_card.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../../core/widgets/theme_toggle.dart';
import '../shell/app_shell.dart';
import '../shell/glass_nav_bar.dart';
import '../../models/dashboard.dart';

/// Bell icon with unread-count badge → notifications screen.
class _NotificationBell extends ConsumerWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationsProvider).value?.unread ?? 0;
    return IconButton(
      onPressed: () => context.push('/notifications'),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        backgroundColor: AppColors.danger,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

class MemberDashboardScreen extends ConsumerWidget {
  const MemberDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value?.principal;
    final dashboard = ref.watch(memberDashboardProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: context.accentColor,
          onRefresh: () async => ref.invalidate(memberDashboardProvider),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              session?.memberNo.isNotEmpty == true
                                  ? 'Member No: ${session!.memberNo}'
                                  : session?.displayName ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const _NotificationBell(),
                      const ThemeModeToggle(),
                    ],
                  ),
                ),
              ),

              dashboard.when(
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        SkeletonBox(height: 190, radius: 24),
                        SizedBox(height: AppSpacing.lg),
                        SkeletonBox(height: 90, radius: 20),
                        SizedBox(height: AppSpacing.lg),
                        SkeletonBox(height: 200, radius: 20),
                      ],
                    ),
                  ),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: ErrorState(
                    message: apiErrorMessage(e),
                    onRetry: () => ref.invalidate(memberDashboardProvider),
                  ),
                ),
                data: (data) => SliverList(
                  delegate: SliverChildListDelegate([
                    // Balance carousel (savings / shares / loans)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: _BalanceCarousel(data: data),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Quick actions
                    const SectionHeader(title: 'Quick actions'),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ActionTile(
                            icon: Icons.add_card_rounded,
                            label: 'Deposit',
                            onTap: () => _openDepositSheet(context, ref, data),
                          ),
                          ActionTile(
                            icon: Icons.account_balance_outlined,
                            label: 'Loans',
                            onTap: () =>
                                ref.read(shellTabProvider.notifier).state = 2,
                          ),
                          ActionTile(
                            icon: Icons.receipt_long_rounded,
                            label: 'Activity',
                            onTap: () =>
                                ref.read(shellTabProvider.notifier).state = 3,
                          ),
                          ActionTile(
                            icon: Icons.person_outline_rounded,
                            label: 'Profile',
                            onTap: () =>
                                ref.read(shellTabProvider.notifier).state = 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Next installment
                    if (data.nextInstallment != null) ...[
                      const SectionHeader(title: 'Next repayment'),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: _NextInstallmentCard(data.nextInstallment!),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],

                    // Recent transactions
                    SectionHeader(
                      title: 'Recent activity',
                      actionLabel: 'View all',
                      onAction: () {},
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (data.recentTransactions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No transactions yet',
                          message: 'Your deposits, withdrawals and repayments will appear here.',
                        ),
                      )
                    else
                      ...data.recentTransactions.take(6).map(
                            (t) => TransactionRow(
                              title: t.title,
                              subtitle: t.reference ?? t.narration ?? '',
                              amount: t.amount,
                              isCredit: t.isCredit,
                              status: t.status,
                              date: t.date,
                            ),
                          ),
                    const SizedBox(height: kGlassNavBarClearance),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openDepositSheet(BuildContext context, WidgetRef ref, MemberDashboard data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _DepositSheet(),
    );
  }
}

class _BalanceCarousel extends StatefulWidget {
  const _BalanceCarousel({required this.data});

  final MemberDashboard data;

  @override
  State<_BalanceCarousel> createState() => _BalanceCarouselState();
}

class _BalanceCarouselState extends State<_BalanceCarousel> {
  final _controller = PageController(viewportFraction: 0.92);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cards = [
      BalanceCard(
        title: 'Total savings',
        amount: data.savingsBalance,
        subtitle: '${data.activeLoans} active loan${data.activeLoans == 1 ? '' : 's'}',
        stats: [
          BalanceStat(label: 'Shares', value: formatMoney(data.shareBalance, compact: true)),
          BalanceStat(label: 'Loans', value: formatMoney(data.outstandingLoans, compact: true)),
        ],
      ),
      BalanceCard(
        title: 'Share capital',
        amount: data.shareBalance,
        subtitle: 'Your ownership in the cooperative',
      ),
      BalanceCard(
        title: 'Loan balance',
        amount: data.outstandingLoans,
        subtitle: data.nextInstallment != null
            ? 'Next due ${formatDate(data.nextInstallment!.dueDate)}'
            : 'No active loans',
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 236,
          child: PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _page = i),
            children: cards
                .map(
                  (card) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: card,
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            cards.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _page == i ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _page == i
                    ? (isDark ? AppColors.brandLight : AppColors.brand)
                    : (isDark ? AppColors.darkBorder : AppColors.border),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NextInstallmentCard extends StatelessWidget {
  const _NextInstallmentCard(this.installment);

  final NextInstallment installment;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.event_outlined, color: AppColors.warning, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatMoney(installment.totalDue),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Due ${formatDate(installment.dueDate)} · ${installment.loanNo}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () =>
                context.push('/loan/${installment.loanId}'),
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

}

class _DepositSheet extends ConsumerStatefulWidget {
  const _DepositSheet();

  @override
  ConsumerState<_DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends ConsumerState<_DepositSheet> {
  final _amountCtrl = TextEditingController();
  int? _accountId;
  bool _loading = false;
  String? _error;
  bool _done = false;
  String? _reference;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    if (_accountId == null || amount == null || amount <= 0) {
      setState(() => _error = 'Select an account and enter a valid amount.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await submitDeposit(
        ref,
        accountId: _accountId!,
        amount: amount,
        channel: 'mobile',
        narration: 'Mobile app deposit',
        idempotencyKey: DateTime.now().millisecondsSinceEpoch.toString(),
      );
      setState(() {
        _done = true;
        _reference = result['data']?['reference'] as String?;
      });
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: accounts.when(
        loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
        error: (e, _) => SizedBox(
          height: 200,
          child: ErrorState(message: apiErrorMessage(e)),
        ),
        data: (data) {
          final savings = data.savings.where((a) => a.status == 'active').toList();
          if (_accountId == null && savings.isNotEmpty) {
            _accountId = savings.first.id;
          }

          return Column(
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
              Text(
                _done ? 'Deposit requested' : 'Deposit',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_done) ...[
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 56),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Your deposit of ${formatMoney(double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0)} was submitted for confirmation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
                if (_reference != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Reference: $_reference',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'The balance updates once the SACCOS confirms your request. You will see it in your activity feed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),
                GradientButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ] else ...[
                Text(
                  'Account',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (savings.isEmpty)
                  const Text('No active savings accounts found.')
                else
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: savings.map((a) {
                      final selected = _accountId == a.id;
                      return ChoiceChip(
                        label: Text('${a.product ?? 'Savings'} · ${maskAccount(a.accountNo)}'),
                        selected: selected,
                        onSelected: (_) => setState(() => _accountId = a.id),
                        selectedColor: AppColors.brand.withValues(alpha: 0.12),
                        labelStyle: TextStyle(
                          color: selected
                              ? (isDark ? AppColors.brandLight : AppColors.brand)
                              : null,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount (TZS)',
                    hintText: '0',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                ],
                const SizedBox(height: AppSpacing.lg),
                GradientButton(
                  label: 'Request deposit',
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Deposits are confirmed by the SACCOS cashier before they are posted to your account.',
                  style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
