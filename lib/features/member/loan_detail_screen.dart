import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../../models/loan.dart';

class MemberLoanDetailScreen extends ConsumerWidget {
  const MemberLoanDetailScreen({super.key, required this.loanId});

  final int loanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loan = ref.watch(loanDetailProvider(loanId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Loan details')),
      body: loan.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            SkeletonBox(height: 140, radius: 20),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 200, radius: 20),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(loanDetailProvider(loanId)),
        ),
        data: (l) => _LoanDetail(loan: l, isDark: isDark),
      ),
    );
  }
}

class _LoanDetail extends ConsumerWidget {
  const _LoanDetail({required this.loan, required this.isDark});

  final Loan loan;
  final bool isDark;

  bool get _repayable =>
      ['disbursed', 'active', 'overdue'].contains(loan.status);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Summary card
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: isDark ? AppColors.brandGradientDark : AppColors.brandGradient,
            borderRadius: BorderRadius.circular(AppRadii.card + 4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loan.loanNo,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusLabel(loan.status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                formatMoney(loan.outstandingBalance),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Outstanding balance',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 13,
                ),
              ),
              if (_repayable) ...[
                const SizedBox(height: AppSpacing.lg),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (loan.progressPercent / 100).clamp(0, 1),
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${loan.progressPercent.toStringAsFixed(0)}% repaid · Next due ${formatDate(loan.nextDueOn)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Details
        _detailRow('Product', loan.productName ?? '—'),
        _detailRow('Principal', formatMoney(loan.principal)),
        _detailRow('Interest rate', '${loan.interestRate}% p.a.'),
        _detailRow('Term', '${loan.termMonths} months'),
        _detailRow('Total repayable', formatMoney(loan.totalRepayable)),
        _detailRow('Total paid', formatMoney(loan.totalPaid)),
        _detailRow('Applied', formatDate(loan.appliedOn)),
        _detailRow('Disbursed', formatDate(loan.disbursedOn)),
        _detailRow('Next due', formatDate(loan.nextDueOn)),
        _detailRow('Maturity', formatDate(loan.maturityOn)),
        if (loan.purpose != null && loan.purpose!.isNotEmpty)
          _detailRow('Purpose', loan.purpose!),
        if (loan.status == 'rejected' && loan.repayments.isEmpty)
          _detailRow('Status detail', 'This application was not approved.'),

        if (_repayable) ...[
          const SizedBox(height: AppSpacing.xl),
          GradientButton(
            label: 'Repay loan',
            icon: Icons.payments_rounded,
            onPressed: () => _showRepaySheet(context, ref),
          ),
        ],

        // Schedule
        if (loan.schedule.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxl),
          const SectionHeader(title: 'Repayment schedule'),
          const SizedBox(height: AppSpacing.sm),
          ...loan.schedule.map((s) => _scheduleTile(s, isDark)),
        ],

        // History
        if (loan.repayments.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxl),
          const SectionHeader(title: 'Repayment history'),
          const SizedBox(height: AppSpacing.sm),
          ...loan.repayments.map((r) => TransactionRow(
                title: 'Repayment',
                subtitle: '${r.receiptNo} · ${r.channel ?? ''}',
                amount: r.amount,
                isCredit: false,
                status: r.status,
                date: r.paidOn,
              )),
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scheduleTile(LoanScheduleItem s, bool isDark) {
    final paid = s.status == 'paid';
    final overdue = s.status == 'overdue' ||
        (!paid && DateTime.tryParse(s.dueDate)?.isBefore(DateTime.now()) == true);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            paid
                ? Icons.check_circle_rounded
                : overdue
                    ? Icons.warning_amber_rounded
                    : Icons.schedule_rounded,
            size: 20,
            color: paid
                ? AppColors.success
                : overdue
                    ? AppColors.danger
                    : AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Installment ${s.installmentNo}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                Text(
                  formatDate(s.dueDate),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatMoney(s.totalDue, compact: true),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showRepaySheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RepaySheet(loan: loan),
    );
  }

  String _statusLabel(String s) => s
      .split('_')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

class _RepaySheet extends ConsumerStatefulWidget {
  const _RepaySheet({required this.loan});

  final Loan loan;

  @override
  ConsumerState<_RepaySheet> createState() => _RepaySheetState();
}

class _RepaySheetState extends ConsumerState<_RepaySheet> {
  final _amountCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _done = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter a valid amount.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await submitLoanRepayment(
        ref,
        loanId: widget.loan.id,
        amount: amount,
        idempotencyKey: DateTime.now().millisecondsSinceEpoch.toString(),
      );
      setState(() => _done = true);
    } catch (e) {
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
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
          Text(
            _done ? 'Repayment submitted' : 'Repay ${widget.loan.loanNo}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Outstanding: ${formatMoney(widget.loan.outstandingBalance)}',
            style: TextStyle(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_done) ...[
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 56),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Your repayment was submitted and will be confirmed by the cashier. The loan balance updates after confirmation.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            GradientButton(
              label: 'Done',
              onPressed: () {
                Navigator.of(context).pop();
                ref.invalidate(loanDetailProvider(widget.loan.id));
              },
            ),
          ] else ...[
            TextField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount (TZS)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
            ],
            const SizedBox(height: AppSpacing.xl),
            GradientButton(
              label: 'Submit repayment',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ],
      ),
    );
  }
}
