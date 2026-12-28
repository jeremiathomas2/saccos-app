import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../../models/loan.dart';
import '../shell/glass_nav_bar.dart';

class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loans = ref.watch(loansProvider);
    final products = ref.watch(loanProductsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Loans')),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: kGlassNavBarClearance - 8),
        child: FloatingActionButton.extended(
          onPressed: () => _showApplySheet(context, ref, products.value ?? const []),
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Apply'),
        ),
      ),
      body: loans.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
          children: const [
            SkeletonBox(height: 120, radius: 20),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 120, radius: 20),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(loansProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.account_balance_outlined,
              title: 'No loans yet',
              message: 'Apply for a loan to get started. Your applications and repayments will appear here.',
              actionLabel: 'Apply for a loan',
              onAction: () => _showApplySheet(context, ref, products.value ?? const []),
            );
          }
          return RefreshIndicator(
            color: context.accentColor,
            onRefresh: () async => ref.invalidate(loansProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) => _LoanCard(loan: items[i], isDark: isDark),
            ),
          );
        },
      ),
    );
  }

  void _showApplySheet(BuildContext context, WidgetRef ref, List<LoanProduct> products) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ApplyLoanSheet(products: products),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.loan, required this.isDark});

  final Loan loan;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/loan/${loan.id}'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    loan.productName ?? 'Loan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                ),
                StatusChip(status: loan.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${loan.loanNo} · ${formatMoney(loan.principal)} · ${loan.termMonths} months',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
            if (loan.status == 'disbursed' ||
                loan.status == 'active' ||
                loan.status == 'overdue') ...[
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (loan.progressPercent / 100).clamp(0, 1),
                  minHeight: 6,
                  backgroundColor: AppColors.brand.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation(
                      isDark ? AppColors.brandLight : AppColors.brand),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Outstanding ${formatMoney(loan.outstandingBalance)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${loan.progressPercent.toStringAsFixed(0)}% repaid',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ApplyLoanSheet extends ConsumerStatefulWidget {
  const _ApplyLoanSheet({required this.products});

  final List<LoanProduct> products;

  @override
  ConsumerState<_ApplyLoanSheet> createState() => _ApplyLoanSheetState();
}

class _ApplyLoanSheetState extends ConsumerState<_ApplyLoanSheet> {
  LoanProduct? _product;
  final _amountCtrl = TextEditingController();
  final _termCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _done = false;
  String? _loanNo;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _termCtrl.dispose();
    _purposeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_product == null) {
      setState(() => _error = 'Choose a loan product.');
      return;
    }
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    final term = int.tryParse(_termCtrl.text);
    if (amount == null || term == null) {
      setState(() => _error = 'Enter a valid amount and term.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await submitLoanApplication(
        ref,
        productId: _product!.id,
        principal: amount,
        termMonths: term,
        purpose: _purposeCtrl.text.trim().isEmpty ? null : _purposeCtrl.text.trim(),
      );
      setState(() {
        _done = true;
        _loanNo = result['data']?['loan_no'] as String?;
      });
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
      child: SingleChildScrollView(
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
              _done ? 'Application submitted' : 'Apply for a loan',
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
                'Your loan application${_loanNo != null ? ' $_loanNo' : ''} was submitted and is now under review.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              GradientButton(
                label: 'Done',
                onPressed: () {
                  Navigator.of(context).pop();
                  ref.invalidate(loansProvider);
                },
              ),
            ] else ...[
              if (widget.products.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text('No loan products are currently available.'),
                )
              else
                ...widget.products.map((p) => _productTile(p, isDark)),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount (TZS)',
                  hintText: _product != null
                      ? '${formatMoney(_product!.minAmount)} – ${formatMoney(_product!.maxAmount)}'
                      : '0',
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _termCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Term (months)',
                  hintText: _product != null
                      ? '${_product!.minTermMonths} – ${_product!.maxTermMonths}'
                      : '12',
                  prefixIcon: const Icon(Icons.calendar_month_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _purposeCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Purpose (optional)',
                  hintText: 'What will the loan be used for?',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
              ],
              const SizedBox(height: AppSpacing.xl),
              GradientButton(
                label: 'Submit application',
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }

  Widget _productTile(LoanProduct p, bool isDark) {
    final selected = _product?.id == p.id;
    return GestureDetector(
      onTap: () => setState(() => _product = p),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brand.withValues(alpha: isDark ? 0.2 : 0.08)
              : (isDark ? AppColors.darkSurface : AppColors.brandSurface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? (isDark ? AppColors.brandLight : AppColors.brand)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.account_balance_outlined,
              color: selected
                  ? (isDark ? AppColors.brandLight : AppColors.brand)
                  : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${p.interestRate}% p.a. · up to ${formatMoney(p.maxAmount, compact: true)} · ${p.maxTermMonths} months',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected
                  ? (isDark ? AppColors.brandLight : AppColors.brand)
                  : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
