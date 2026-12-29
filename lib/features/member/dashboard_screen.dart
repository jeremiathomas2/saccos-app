import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/auth/session.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/header.dart';
import '../../core/widgets/lists.dart';
import '../../core/widgets/quick_transfer.dart';
import '../../core/widgets/sheets.dart';
import '../../core/widgets/wallet_hero.dart';
import '../shell/app_shell.dart';
import '../shell/glass_nav_bar.dart';
import '../../models/dashboard.dart';

/// Bell icon with unread-count badge → notifications screen.
class _NotificationBell extends ConsumerWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationsProvider).value?.unread ?? 0;
    return RoundIconButton(
      icon: Icons.notifications_outlined,
      tooltip: 'Notifications',
      badgeCount: unread,
      onTap: () => context.push('/notifications'),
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
              // Header — round buttons, centered greeting, bell.
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.sm),
                  child: RoundHeaderBar(
                    title: session?.displayName.isNotEmpty == true
                        ? session!.displayName
                        : 'T20 Kiganjani',
                    subtitle:
                        '${_greeting()} · ${session?.memberNo.isNotEmpty == true ? 'Member ${session!.memberNo}' : 'Member'}',
                    leading: RoundIconButton(
                      icon: Icons.person_outline_rounded,
                      tooltip: 'Profile',
                      onTap: () =>
                          ref.read(shellTabProvider.notifier).state = 4,
                    ),
                    trailing: const _NotificationBell(),
                  ),
                ),
              ),

              dashboard.when(
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        SkeletonBox(height: 280, radius: 32),
                        SizedBox(height: AppSpacing.xl),
                        SkeletonBox(height: 92, radius: 22),
                        SizedBox(height: AppSpacing.xl),
                        SkeletonBox(height: 148, radius: 22),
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
                    // Wallet hero — savings with shares/loans sub-tiles.
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl),
                      child: WalletHeroCard(
                        label: 'Total savings',
                        amount: data.savingsBalance,
                        memberName: data.name,
                        memberNo: data.memberNo,
                        stats: [
                          WalletStat(
                            label: 'Shares',
                            amount: data.shareBalance,
                          ),
                          WalletStat(
                            label: 'Loan balance',
                            amount: data.outstandingLoans,
                          ),
                        ],
                        onAddSavings: () =>
                            _openDepositSheet(context, ref, data),
                        onTransfer: () => _openQuickActions(context, ref),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Quick transfer row — dashed Add + avatar shortcuts.
                    QuickTransferRow(
                      onAdd: () => _openDepositSheet(context, ref, data),
                      contacts: [
                        QuickTransferContact(
                          name: 'Deposit',
                          initials: 'DP',
                          color: AppColors.success,
                          onTap: () =>
                              _openDepositSheet(context, ref, data),
                        ),
                        QuickTransferContact(
                          name: 'Loans',
                          initials: 'LN',
                          onTap: () =>
                              ref.read(shellTabProvider.notifier).state = 2,
                        ),
                        QuickTransferContact(
                          name: 'Activity',
                          initials: 'AC',
                          color: AppColors.info,
                          onTap: () =>
                              ref.read(shellTabProvider.notifier).state = 3,
                        ),
                        QuickTransferContact(
                          name: 'Profile',
                          initials: 'PR',
                          color: AppColors.warning,
                          onTap: () =>
                              ref.read(shellTabProvider.notifier).state = 4,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Next installment
                    if (data.nextInstallment != null) ...[
                      const SectionHeader(title: 'Next repayment'),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl),
                        child: _NextInstallmentCard(data.nextInstallment!),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],

                    // Latest transactions as horizontal TxnCards.
                    SectionHeader(
                      title: 'Latest transactions',
                      actionLabel: 'View all',
                      onAction: () =>
                          ref.read(shellTabProvider.notifier).state = 3,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (data.recentTransactions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No transactions yet',
                          message:
                              'Your deposits, withdrawals and repayments will appear here.',
                        ),
                      )
                    else
                      TxnCardStrip(
                        children: data.recentTransactions
                            .take(8)
                            .map(
                              (t) => TxnCard(
                                title: t.title,
                                subtitle: t.reference ??
                                    t.narration ??
                                    formatDate(t.date),
                                amount: t.amount,
                                isCredit: t.isCredit,
                              ),
                            )
                            .toList(),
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
    showAppSheet(
      context,
      child: const _DepositSheet(),
    );
  }

  void _openQuickActions(BuildContext context, WidgetRef ref) {
    showAppSheet(
      context,
      child: AppSheet(
        title: 'Quick actions',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _actionTile(
              context,
              icon: Icons.add_card_rounded,
              label: 'Deposit savings',
              onTap: () {
                Navigator.pop(context);
                final data = ref.read(memberDashboardProvider).value;
                if (data != null) _openDepositSheet(context, ref, data);
              },
            ),
            _actionTile(
              context,
              icon: Icons.account_balance_outlined,
              label: 'My loans',
              onTap: () {
                Navigator.pop(context);
                ref.read(shellTabProvider.notifier).state = 2;
              },
            ),
            _actionTile(
              context,
              icon: Icons.receipt_long_rounded,
              label: 'Activity',
              onTap: () {
                Navigator.pop(context);
                ref.read(shellTabProvider.notifier).state = 3;
              },
            ),
            _actionTile(
              context,
              icon: Icons.description_outlined,
              label: 'Statements',
              onTap: () {
                Navigator.pop(context);
                context.push('/statements');
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: context.tintColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: context.accentColor),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: context.textPrimaryColor,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded,
          color: context.textSecondaryColor),
      onTap: onTap,
    );
  }
}

class _NextInstallmentCard extends StatelessWidget {
  const _NextInstallmentCard(this.installment);

  final NextInstallment installment;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: context.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.event_outlined,
                color: isDark ? AppColors.warning : AppColors.warningText,
                size: 20),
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
                    fontWeight: FontWeight.w800,
                    color: context.textPrimaryColor,
                  ),
                ),
                Text(
                  'Due ${formatDate(installment.dueDate)} · ${installment.loanNo}',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push('/loan/${installment.loanId}'),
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
    final isDark = context.isDarkMode;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        child: accounts.when(
        loading: () => const SizedBox(
            height: 200, child: Center(child: CircularProgressIndicator())),
        error: (e, _) => SizedBox(
          height: 200,
          child: ErrorState(message: apiErrorMessage(e)),
        ),
        data: (data) {
          final savings =
              data.savings.where((a) => a.status == 'active').toList();
          if (_accountId == null && savings.isNotEmpty) {
            _accountId = savings.first.id;
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: SheetHandle()),
              const SizedBox(height: AppSpacing.lg),
              Text(
                _done ? 'Deposit requested' : 'Deposit',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: context.textPrimaryColor,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_done) ...[
                const Center(child: SuccessBadge()),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Your deposit of ${formatMoney(double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0)} was submitted for confirmation.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(color: context.textSecondaryColor),
                ),
                if (_reference != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Reference: $_reference',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'The balance updates once the SACCOS confirms your request. You will see it in your activity feed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondaryColor),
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
                    color: context.textSecondaryColor,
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
                        label: Text(
                            '${a.product ?? 'Savings'} · ${maskAccount(a.accountNo)}'),
                        selected: selected,
                        onSelected: (_) => setState(() => _accountId = a.id),
                        selectedColor: AppColors.brand,
                        backgroundColor: context.cardColor,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w600,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.brand
                              : context.borderColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.chip),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount (TZS)',
                    hintText: '0',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(_error!,
                      style: TextStyle(
                          color: isDark
                              ? AppColors.error
                              : AppColors.errorText,
                          fontSize: 13)),
                ],
                const SizedBox(height: AppSpacing.lg),
                SlideToConfirm(
                  label: 'Slide to request deposit',
                  enabled: !_loading,
                  onConfirmed: _submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Deposits are confirmed by the SACCOS cashier before they are posted to your account.',
                  style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondaryColor),
                ),
              ],
            ],
          );
        },
        ),
      ),
    );
  }
}
