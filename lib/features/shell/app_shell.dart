import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/auth/session.dart';
import '../../core/widgets/sheets.dart';
import '../../core/widgets/theme_toggle.dart';
import '../member/accounts_screen.dart';
import '../member/dashboard_screen.dart';
import '../member/loans_screen.dart';
import '../member/profile_screen.dart';
import '../member/transactions_screen.dart';
import '../staff/requests_screen.dart';
import '../staff/staff_dashboard_screen.dart';
import '../staff/staff_profile_screen.dart';
import 'glass_nav_bar.dart';
import 'staff_loan_queue_tab.dart';

/// Lets inner screens switch the bottom-nav tab.
final shellTabProvider = StateProvider<int>((ref) => 0);

/// Role-aware shell: members get the self-service tabs, staff get the
/// operational tabs derived from their backend permissions. The bottom bar
/// is the wallet-style [FloatingBottomBar]: max 4 items plus a raised centre
/// action button that opens a "More" sheet for overflow destinations.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final PageController _pageController;
  bool _initialSyncDone = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (!_pageController.hasClients) return;
    if (_pageController.page?.round() == index) return;
    _pageController.animateToPage(
      index,
      duration: AppMotion.normal,
      curve: AppMotion.easeOut,
    );
  }

  void _selectPage(int index, int pageCount) {
    final clamped = index.clamp(0, pageCount - 1);
    ref.read(shellTabProvider.notifier).state = clamped;
  }

  void _openMoreSheet(BuildContext context, WidgetRef ref, bool isStaff,
      bool canSeeRequests, int pageCount) {
    showAppSheet(
      context,
      child: AppSheet(
        title: 'More',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isStaff) ...[
              _moreTile(
                context,
                icon: Icons.receipt_long_rounded,
                label: 'Activity',
                onTap: () {
                  Navigator.pop(context);
                  _selectPage(3, pageCount);
                },
              ),
              _moreTile(
                context,
                icon: Icons.description_outlined,
                label: 'Statements',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/statements');
                },
              ),
              _moreTile(
                context,
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/notifications');
                },
              ),
              _moreTile(
                context,
                icon: Icons.support_agent_outlined,
                label: 'Support',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/support');
                },
              ),
            ] else ...[
              if (canSeeRequests)
                _moreTile(
                  context,
                  icon: Icons.payments_outlined,
                  label: 'Requests',
                  onTap: () {
                    Navigator.pop(context);
                    _selectPage(2, pageCount);
                  },
                ),
              _moreTile(
                context,
                icon: Icons.assignment_outlined,
                label: 'Loan applications',
                onTap: () {
                  Navigator.pop(context);
                  _selectPage(1, pageCount);
                },
              ),
              _moreTile(
                context,
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                onTap: () {
                  Navigator.pop(context);
                  _selectPage(pageCount - 1, pageCount);
                },
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            // Appearance toggle relocated from the dashboard header.
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: context.tintColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.contrast_rounded,
                  size: 20,
                  color: context.accentColor,
                ),
              ),
              title: Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: context.textPrimaryColor,
                ),
              ),
              subtitle: Text(
                'Toggle dark mode',
                style: TextStyle(
                  fontSize: 12,
                  color: context.textSecondaryColor,
                ),
              ),
              trailing: const ThemeModeToggle(),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _moreTile(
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

  @override
  Widget build(BuildContext context) {
    final tabIndex = ref.watch(shellTabProvider);
    final session = ref.watch(sessionProvider).value;
    final principal = session?.principal;
    final isStaff = principal?.isStaff ?? false;
    final canSeeRequests = isStaff &&
        (principal!.user!.permissions.contains('*') ||
            principal.user!.permissions.any((p) =>
                p == 'cashier.view' ||
                p == 'cashier.transaction' ||
                p == 'savings.transaction' ||
                p == 'loan.repay'));

    final pages = isStaff
        ? <Widget>[
            const StaffDashboardScreen(),
            const StaffLoanQueueTab(),
            if (canSeeRequests) const StaffRequestsScreen(),
            const StaffProfileScreen(),
          ]
        : const <Widget>[
            MemberDashboardScreen(),
            AccountsScreen(),
            LoansScreen(),
            TransactionsScreen(),
            ProfileScreen(),
          ];

    // Max 4 items + centre action. Members: Home, Accounts, Loans, Profile;
    // Activity lives in the More sheet. Staff: Home, Loans, [Requests,]
    // Profile.
    final items = isStaff
        ? <FloatingNavItem>[
            const FloatingNavItem(
              icon: Icons.space_dashboard_outlined,
              activeIcon: Icons.space_dashboard_rounded,
              label: 'Home',
              pageIndex: 0,
            ),
            const FloatingNavItem(
              icon: Icons.assignment_outlined,
              activeIcon: Icons.assignment_rounded,
              label: 'Loans',
              pageIndex: 1,
            ),
            if (canSeeRequests)
              const FloatingNavItem(
                icon: Icons.payments_outlined,
                activeIcon: Icons.payments_rounded,
                label: 'Requests',
                pageIndex: 2,
              ),
            FloatingNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
              pageIndex: pages.length - 1,
            ),
          ]
        : const <FloatingNavItem>[
            FloatingNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
              pageIndex: 0,
            ),
            FloatingNavItem(
              icon: Icons.account_balance_wallet_outlined,
              activeIcon: Icons.account_balance_wallet_rounded,
              label: 'Accounts',
              pageIndex: 1,
            ),
            FloatingNavItem(
              icon: Icons.account_balance_outlined,
              activeIcon: Icons.account_balance_rounded,
              label: 'Loans',
              pageIndex: 2,
            ),
            FloatingNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
              pageIndex: 4,
            ),
          ];

    final safeIndex = tabIndex.clamp(0, pages.length - 1);

    // Keep the PageView in sync when the tab is changed programmatically
    // (e.g. dashboard quick actions). User swipes already match by the time
    // onPageChanged fires, so this only animates external changes.
    ref.listen(shellTabProvider,
        (_, next) => _goToPage(next.clamp(0, pages.length - 1)));

    if (!_initialSyncDone) {
      _initialSyncDone = true;
      if (safeIndex != 0) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _goToPage(safeIndex));
      }
    }

    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) =>
            ref.read(shellTabProvider.notifier).state = i,
        children: pages,
      ),
      bottomNavigationBar: FloatingBottomBar(
        selectedIndex: safeIndex,
        onSelect: (i) => _selectPage(i, pages.length),
        items: items,
        centerIcon: Icons.add_rounded,
        onCenterTap: () => _openMoreSheet(
          context,
          ref,
          isStaff,
          canSeeRequests,
          pages.length,
        ),
      ),
    );
  }
}
