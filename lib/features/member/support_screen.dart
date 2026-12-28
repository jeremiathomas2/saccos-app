import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/lists.dart';
import '../shell/glass_nav_bar.dart';

/// Help & support: FAQs plus direct contact channels from the institution
/// config (phone / email / address).
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  static const _faqs = [
    (
      'How do I deposit money?',
      'Open the Accounts tab, choose Deposit, enter the amount and confirm with your PIN. The deposit is posted once a cashier confirms it.',
    ),
    (
      'How do I apply for a loan?',
      'Go to the Loans tab and tap Apply. Choose a loan product, enter the principal and term, then submit. You will be notified once the loan officer reviews it.',
    ),
    (
      'How do I repay my loan?',
      'Open your loan from the Loans tab and tap Repay. Repayments are requests until confirmed by staff — keep your receipt number.',
    ),
    (
      'I forgot my PIN. What do I do?',
      'Members can reset their PIN from the login screen via “Forgot password” using their member number and registered phone. Staff should contact their administrator.',
    ),
    (
      'Why is my deposit still pending?',
      'Mobile deposits require cashier confirmation for security. It is usually confirmed within business hours; check Activity for the final status.',
    ),
    (
      'How do I update my profile photo?',
      'Open the Profile tab and tap the camera badge on your photo to take or choose a new picture.',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Support')),
      body: config.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            SkeletonBox(height: 140, radius: 20),
            SizedBox(height: AppSpacing.lg),
            SkeletonBox(height: 300, radius: 20),
          ],
        ),
        error: (e, _) => ErrorState(
          message: apiErrorMessage(e),
          onRetry: () => ref.invalidate(appConfigProvider),
        ),
        data: (data) {
          final institution =
              data['institution'] as Map<String, dynamic>? ?? const {};
          return ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
            children: [
              _contactHeader(context, institution, isDark),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(title: 'Frequently asked questions'),
              const SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < _faqs.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: AppSpacing.lg,
                          color: isDark ? AppColors.darkBorder : AppColors.border,
                        ),
                      _faqTile(context, _faqs[i].$1, _faqs[i].$2, isDark),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Center(
                child: Text(
                  'T20 Kiganjani SACCOS · ${institution['registration_no'] ?? ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _contactHeader(
      BuildContext context, Map<String, dynamic> inst, bool isDark) {
    final phone = inst['phone'] as String?;
    final email = inst['email'] as String?;
    final address = inst['address'] as String?;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.brandGradientDark : AppColors.brandGradient,
        borderRadius: BorderRadius.circular(AppRadii.card + 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need a hand?',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            inst['name'] as String? ?? 'T20 Kiganjani SACCOS',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (phone != null)
            _contactRow(
              context,
              Icons.phone_outlined,
              phone,
              () => launchUrl(Uri(
                  scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), ''))),
            ),
          if (email != null)
            _contactRow(
              context,
              Icons.email_outlined,
              email,
              () => launchUrl(Uri(scheme: 'mailto', path: email)),
            ),
          if (address != null)
            _contactRow(context, Icons.location_on_outlined, address, null),
        ],
      ),
    );
  }

  Widget _contactRow(
      BuildContext context, IconData icon, String value, VoidCallback? onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(icon, color: Colors.white.withValues(alpha: 0.85), size: 18),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
              if (onTap != null)
                Icon(Icons.open_in_new_rounded,
                    color: Colors.white.withValues(alpha: 0.7), size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _faqTile(BuildContext context, String q, String a, bool isDark) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        childrenPadding:
            const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
        title: Text(
          q,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        iconColor: isDark ? AppColors.brandLight : AppColors.brand,
        collapsedIconColor:
            isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              a,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
