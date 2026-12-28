import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/session.dart';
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
/// operational tabs derived from their backend permissions.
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
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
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

    final items = isStaff
        ? <GlassNavItem>[
            const GlassNavItem(
              icon: Icons.space_dashboard_outlined,
              activeIcon: Icons.space_dashboard_rounded,
              label: 'Home',
            ),
            const GlassNavItem(
              icon: Icons.assignment_outlined,
              activeIcon: Icons.assignment_rounded,
              label: 'Loans',
            ),
            if (canSeeRequests)
              const GlassNavItem(
                icon: Icons.payments_outlined,
                activeIcon: Icons.payments_rounded,
                label: 'Requests',
              ),
            const GlassNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
            ),
          ]
        : const <GlassNavItem>[
            GlassNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
            ),
            GlassNavItem(
              icon: Icons.account_balance_wallet_outlined,
              activeIcon: Icons.account_balance_wallet_rounded,
              label: 'Accounts',
            ),
            GlassNavItem(
              icon: Icons.account_balance_outlined,
              activeIcon: Icons.account_balance_rounded,
              label: 'Loans',
            ),
            GlassNavItem(
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long_rounded,
              label: 'Activity',
            ),
            GlassNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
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
      bottomNavigationBar: GlassNavBar(
        index: safeIndex,
        onTap: (i) => ref.read(shellTabProvider.notifier).state = i,
        items: items,
      ),
    );
  }
}
