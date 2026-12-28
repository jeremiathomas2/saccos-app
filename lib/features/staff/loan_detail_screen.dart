import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/api/api_client.dart';
import '../../core/api/providers.dart';
import '../../core/auth/session.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/lists.dart';

final staffLoanDetailProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final response = await ref.read(dioProvider).get('/staff/loan-applications/$id');
  return response.data['data'] as Map<String, dynamic>;
});

class StaffLoanDetailScreen extends ConsumerWidget {
  const StaffLoanDetailScreen({super.key, required this.loanId});

  final int loanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loan = ref.watch(staffLoanDetailProvider(loanId));
    final session = ref.watch(sessionProvider).value?.principal;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canRecommend = session?.hasPermission('loan.recommend') == true ||
        session?.hasPermission('loan.assess') == true;
    final canApprove = session?.hasPermission('loan.approve') == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Application review')),
      body: loan.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            SkeletonBox(height: 140, radius: 20),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 220, radius: 20),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(staffLoanDetailProvider(loanId)),
        ),
        data: (l) => _detail(context, ref, l, isDark, canRecommend, canApprove),
      ),
    );
  }

  Widget _detail(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> l,
    bool isDark,
    bool canRecommend,
    bool canApprove,
  ) {
    final status = l['status'] as String? ?? '';
    final actionable = ['submitted', 'under_review', 'recommended'].contains(status);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Member + loan summary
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
                    l['member_name'] as String? ?? '—',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _label(status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${l['member_no']} · ${l['loan_no']}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _stat(formatMoney(l['principal'] as num?), 'Principal'),
                  _stat(formatMoney(l['approved_amount'] as num?), 'Approved'),
                  _stat('${l['term_months']} mo', 'Term'),
                  _stat('${l['interest_rate']}%', 'Rate'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        _section('Details', isDark, [
          _row(isDark, 'Product', l['product_name']),
          _row(isDark, 'Purpose', l['purpose']),
          _row(isDark, 'Channel', l['channel']),
          _row(isDark, 'Applied', formatDate(l['applied_on'] as String?)),
          _row(isDark, 'Branch', l['branch']),
          if ((l['rejection_reason'] as String?)?.isNotEmpty == true)
            _row(isDark, 'Rejection reason', l['rejection_reason']),
          if ((l['recommendation'] as String?)?.isNotEmpty == true)
            _row(isDark, 'Recommendation', l['recommendation']),
        ]),

        const SizedBox(height: AppSpacing.lg),
        _section('Guarantors', isDark, _listSection(isDark, l['guarantors'] as List?, (g) =>
            '${g['name']} · ${g['relationship'] ?? ''} · ${formatMoney(g['guaranteed_amount'] as num?, compact: true)}')),
        const SizedBox(height: AppSpacing.lg),
        _section('Collateral', isDark, _listSection(isDark, l['collaterals'] as List?, (c) =>
            '${c['type'] ?? ''} ${c['description'] ?? ''} · ${formatMoney(c['estimated_value'] as num?, compact: true)}')),
        const SizedBox(height: AppSpacing.lg),
        _section('Decision history', isDark, _listSection(isDark, l['approvals'] as List?, (a) =>
            '${a['approver'] ?? '—'} · ${a['decision']} · ${formatMoney(a['amount'] as num?, compact: true)} · ${formatDate((a['decided_at'] as String?)?.substring(0, 10))}')),

        if (actionable && (canRecommend || canApprove)) ...[
          const SizedBox(height: AppSpacing.xxl),
          if (canRecommend && !canApprove)
            GradientButton(
              label: 'Recommend for approval',
              onPressed: () => _recommend(context, ref),
            ),
          if (canApprove) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _decide(context, ref, 'rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.button),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: GradientButton(
                    label: 'Approve',
                    onPressed: () => _decide(context, ref, 'approved'),
                  ),
                ),
              ],
            ),
          ],
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  List<Widget> _listSection(bool isDark, List? items, String Function(Map<String, dynamic>) format) {
    if (items == null || items.isEmpty) {
      return [Text('None recorded.', style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary))];
    }
    return items
        .map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(format(e as Map<String, dynamic>), style: const TextStyle(fontSize: 14)),
            ))
        .toList();
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
          Text(label,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _section(String title, bool isDark, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _row(bool isDark, String label, dynamic value) {
    if (value == null || value.toString().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary, fontSize: 13)),
          Flexible(
            child: Text(
              value.toString(),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _label(String s) => s
      .split('_')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  Future<void> _recommend(BuildContext context, WidgetRef ref) async {
    final comments = await _prompt(context, 'Recommendation notes');
    if (comments == null) return;
    try {
      await recommendLoan(ref, loanId, comments: comments.isEmpty ? null : comments);
      ref.invalidate(staffLoanDetailProvider(loanId));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application recommended.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }

  Future<void> _decide(BuildContext context, WidgetRef ref, String decision) async {
    final comments = await _prompt(context, 'Decision comments (optional)');
    if (comments == null) return;
    try {
      await decideLoan(ref, loanId, decision: decision, comments: comments.isEmpty ? null : comments);
      ref.invalidate(staffLoanDetailProvider(loanId));
      ref.invalidate(staffLoansProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Loan ${decision == 'approved' ? 'approved' : 'rejected'}.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }

  Future<String?> _prompt(BuildContext context, String label) async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Add a note…'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
