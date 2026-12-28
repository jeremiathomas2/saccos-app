import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/api/providers.dart';
import '../../core/auth/session.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/lists.dart';
import '../shell/glass_nav_bar.dart';
import '../../core/widgets/editable_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final principal = ref.watch(sessionProvider).value?.principal;
    final profile = ref.watch(memberProfileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profile.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
          children: const [
            SkeletonBox(height: 120, radius: 20),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: 200, radius: 20),
          ],
        ),
        error: (e, _) => ListView(
          children: [
            // Fall back to session data if the profile endpoint fails.
            _header(principal?.displayName ?? '', principal?.memberNo ?? '', isDark),
            ErrorState(
              message: apiErrorMessage(e),
              onRetry: () => ref.invalidate(memberProfileProvider),
            ),
          ],
        ),
        data: (p) => ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, kGlassNavBarClearance),
          children: [
            _header(p['name'] as String? ?? '', p['member_no'] as String? ?? '', isDark,
                status: p['status'] as String?,
                photoUrl: p['photo_url'] as String?,
                onPhotoUploaded: () => ref.invalidate(memberProfileProvider)),
            const SizedBox(height: AppSpacing.xl),
            _section('Personal', isDark, [
              _row(context, Icons.person_outline, 'Full name', p['name']),
              _row(context, Icons.phone_outlined, 'Phone', p['phone']),
              _row(context, Icons.email_outlined, 'Email', p['email']),
              _row(context, Icons.location_on_outlined, 'Address', p['address']),
              _row(context, Icons.business_outlined, 'Branch', p['branch']),
              _row(context, Icons.calendar_today_outlined, 'Joined', formatDate(p['joined_on'] as String?)),
              _row(context, Icons.badge_outlined, 'Category', p['member_category']),
            ]),
            const SizedBox(height: AppSpacing.lg),
            _section('Services', isDark, [
              ListTile(
                leading: Icon(Icons.description_outlined,
                    color: isDark ? AppColors.brandLight : AppColors.brand),
                title: const Text('Statements'),
                subtitle: const Text('Account statements and history'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/statements'),
              ),
              ListTile(
                leading: Icon(Icons.notifications_outlined,
                    color: isDark ? AppColors.brandLight : AppColors.brand),
                title: const Text('Notifications'),
                subtitle: const Text('Alerts and announcements'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/notifications'),
              ),
              ListTile(
                leading: Icon(Icons.support_agent_outlined,
                    color: isDark ? AppColors.brandLight : AppColors.brand),
                title: const Text('Support'),
                subtitle: const Text('Help centre and contact us'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/support'),
              ),
            ]),
            const SizedBox(height: AppSpacing.lg),
            _section('Security', isDark, [
              ListTile(
                leading: Icon(Icons.lock_reset_rounded,
                    color: isDark ? AppColors.brandLight : AppColors.brand),
                title: const Text('Change PIN'),
                subtitle: const Text('Update your mobile sign-in PIN'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _changePin(context, ref),
              ),
            ]),
            const SizedBox(height: AppSpacing.lg),
            _section('Session', isDark, [
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
                title: const Text('Sign out', style: TextStyle(color: AppColors.danger)),
                onTap: () => _confirmLogout(context, ref),
              ),
            ]),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _header(String name, String memberNo, bool isDark,
      {String? status, String? photoUrl, VoidCallback? onPhotoUploaded}) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.brandGradientDark : AppColors.brandGradient,
        borderRadius: BorderRadius.circular(AppRadii.card + 4),
      ),
      child: Row(
        children: [
          EditableAvatar(
            radius: 30,
            imageUrl: photoUrl,
            initials: _initials(name),
            uploadPath: '/member/profile/photo',
            onUploaded: onPhotoUploaded,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  memberNo,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
                if (status != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, bool isDark, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, dynamic value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (value == null || value.toString().isEmpty) return const SizedBox.shrink();
    return ListTile(
      dense: true,
      leading: Icon(icon, color: context.accentColor, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 13)),
      subtitle: Text(
        value.toString(),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to access your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(sessionProvider.notifier).logout();
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  void _changePin(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ChangePinSheet(),
    );
  }
}

class _ChangePinSheet extends ConsumerStatefulWidget {
  const _ChangePinSheet();

  @override
  ConsumerState<_ChangePinSheet> createState() => _ChangePinSheetState();
}

class _ChangePinSheetState extends ConsumerState<_ChangePinSheet> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _done = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_newCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'New PINs do not match.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await updateMemberPin(
        ref,
        currentPin: _currentCtrl.text,
        newPin: _newCtrl.text,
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
            _done ? 'PIN updated' : 'Change PIN',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_done) ...[
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 48),
            const SizedBox(height: AppSpacing.md),
            const Text('Your mobile PIN was updated successfully.'),
            const SizedBox(height: AppSpacing.xl),
            GradientButton(
              label: 'Done',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ] else ...[
            TextField(
              controller: _currentCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Current PIN'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _newCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'New PIN'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _confirmCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Confirm new PIN'),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
            ],
            const SizedBox(height: AppSpacing.xl),
            GradientButton(
              label: 'Update PIN',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ],
      ),
    );
  }
}
