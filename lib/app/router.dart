import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/session.dart';
import '../features/auth/activate_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/member/loan_detail_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/staff/loan_detail_screen.dart' as staff_loan;

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);

  return GoRouter(
    initialLocation: '/welcome',
    redirect: (context, state) {
      final status = session.value?.status ?? SessionStatus.unknown;
      final loc = state.matchedLocation;
      final onAuthPage =
          loc == '/welcome' || loc == '/login' || loc == '/activate';

      if (status == SessionStatus.unknown) return null; // splash handles it
      if (status == SessionStatus.unauthenticated) {
        return onAuthPage ? null : '/welcome';
      }
      // Authenticated
      if (onAuthPage) return '/app';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/activate', builder: (_, _) => const ActivateScreen()),
      GoRoute(path: '/app', builder: (_, _) => const AppShell()),
      GoRoute(
        path: '/loan/:id',
        builder: (_, state) => MemberLoanDetailScreen(
          loanId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/staff/loan/:id',
        builder: (_, state) => staff_loan.StaffLoanDetailScreen(
          loanId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
});
