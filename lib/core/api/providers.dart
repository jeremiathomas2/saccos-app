import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/account.dart';
import '../../models/dashboard.dart';
import '../../models/loan.dart';
import '../api/api_client.dart';

/// Global balance-visibility flag. When true, every money amount rendered
/// through the shared widgets (wallet hero, transaction rows/cards, KPI and
/// account tiles) is masked — the spec's "hidden balance" rule.
final balanceVisibilityProvider = StateProvider<bool>((ref) => false);

/// ---------------------------- Member data ----------------------------

final memberDashboardProvider = FutureProvider<MemberDashboard>((ref) async {
  final response = await ref.read(dioProvider).get('/member/dashboard');
  return MemberDashboard.fromJson(response.data as Map<String, dynamic>);
});

final accountsProvider = FutureProvider<AccountsResponse>((ref) async {
  final response = await ref.read(dioProvider).get('/member/accounts');
  return AccountsResponse.fromJson(response.data as Map<String, dynamic>);
});

class TransactionFilter {
  const TransactionFilter({
    this.type,
    this.status,
    this.kind,
    this.accountId,
    this.query = '',
    this.page = 1,
  });

  final String? type;
  final String? status;

  /// 'savings' | 'shares' | 'loan_repayment' — narrows the feed to one ledger.
  final String? kind;

  /// Restrict to a single account (savings_account_id / share_account_id).
  final int? accountId;
  final String query;
  final int page;

  TransactionFilter copyWith({
    String? type,
    String? status,
    String? kind,
    int? accountId,
    String? query,
    int? page,
  }) =>
      TransactionFilter(
        type: type ?? this.type,
        status: status ?? this.status,
        kind: kind ?? this.kind,
        accountId: accountId ?? this.accountId,
        query: query ?? this.query,
        page: page ?? this.page,
      );
}

final transactionsProvider =
    FutureProvider.family<TransactionsPage, TransactionFilter>((ref, filter) async {
  final response = await ref.read(dioProvider).get('/member/transactions', queryParameters: {
    if (filter.type != null && filter.type!.isNotEmpty) 'type': filter.type,
    if (filter.status != null && filter.status!.isNotEmpty) 'status': filter.status,
    if (filter.kind != null && filter.kind!.isNotEmpty) 'kind': filter.kind,
    if (filter.accountId != null) 'account_id': filter.accountId,
    if (filter.query.isNotEmpty) 'q': filter.query,
    'page': filter.page,
  });
  final data = response.data as Map<String, dynamic>;
  final meta = data['meta'] as Map<String, dynamic>? ?? {};
  return TransactionsPage(
    items: (data['data'] as List?)
            ?.map((e) => AppTransaction.fromJson(e))
            .toList() ??
        const [],
    currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
    lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
    total: (meta['total'] as num?)?.toInt() ?? 0,
  );
});

class TransactionsPage {
  const TransactionsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<AppTransaction> items;
  final int currentPage;
  final int lastPage;
  final int total;
}

final loanProductsProvider = FutureProvider<List<LoanProduct>>((ref) async {
  final response = await ref.read(dioProvider).get('/member/loan-products');
  return (response.data['data'] as List)
      .map((e) => LoanProduct.fromJson(e))
      .toList();
});

final loansProvider = FutureProvider<List<Loan>>((ref) async {
  final response = await ref.read(dioProvider).get('/member/loans');
  return (response.data['data'] as List)
      .map((e) => Loan.fromJson(e))
      .toList();
});

final loanDetailProvider = FutureProvider.family<Loan, int>((ref, id) async {
  final response = await ref.read(dioProvider).get('/member/loans/$id');
  return Loan.fromJson(response.data['data'] as Map<String, dynamic>);
});

final memberProfileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final response = await ref.read(dioProvider).get('/member/profile');
  return response.data['data'] as Map<String, dynamic>;
});

class NotificationsFeed {
  const NotificationsFeed({required this.items, required this.unread});

  final List<Map<String, dynamic>> items;
  final int unread;
}

final notificationsProvider = FutureProvider<NotificationsFeed>((ref) async {
  final response = await ref.read(dioProvider).get('/member/notifications');
  final data = response.data as Map<String, dynamic>;
  return NotificationsFeed(
    items: (data['data'] as List?)
            ?.map((e) => e as Map<String, dynamic>)
            .toList() ??
        const [],
    unread: (data['meta']?['unread'] as num?)?.toInt() ?? 0,
  );
});

/// Public institution config (name, contacts, currency) — no auth required.
final appConfigProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final response = await ref.read(dioProvider).get('/config');
  return response.data as Map<String, dynamic>;
});

/// Upload a profile photo (member or staff) to the given API path.
/// Returns the new photo/avatar URL.
Future<String> uploadProfilePhoto(
  WidgetRef ref,
  String path,
  String filePath, {
  String? fileName,
}) async {
  try {
    final form = FormData.fromMap({
      'photo': await MultipartFile.fromFile(filePath, filename: fileName),
    });
    final response = await ref.read(dioProvider).post(path, data: form);
    final data = response.data as Map<String, dynamic>;
    return (data['photo_url'] ?? data['avatar_url']) as String? ?? '';
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e), statusCode: e.response?.statusCode);
  }
}

// ---------------------------- Mutations ----------------------------

class ApiException implements Exception {
  ApiException(this.message, {this.errors = const {}, this.statusCode});

  final String message;
  final Map<String, dynamic> errors;
  final int? statusCode;

  @override
  String toString() => message;
}

String apiErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) return data['message'] as String;
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstValue = errors.values.first;
        if (firstValue is List && firstValue.isNotEmpty) {
          return firstValue.first.toString();
        }
        return firstValue.toString();
      }
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return 'No internet connection. Please check your network and try again.';
    }
    return 'Something went wrong. Please try again.';
  }
  return error.toString();
}

/// Submit a mobile deposit request (pending until cashier confirmation).
Future<Map<String, dynamic>> submitDeposit(
  WidgetRef ref, {
  required int accountId,
  required double amount,
  String? channel,
  String? narration,
  String? idempotencyKey,
}) async {
  try {
    final response = await ref.read(dioProvider).post('/member/deposits', data: {
      'account_id': accountId,
      'amount': amount,
      'channel': channel,
      'narration': narration,
      'idempotency_key': idempotencyKey,
    });
    ref.invalidate(memberDashboardProvider);
    ref.invalidate(transactionsProvider);
    return response.data as Map<String, dynamic>;
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e), statusCode: e.response?.statusCode);
  }
}

Future<Map<String, dynamic>> submitLoanApplication(
  WidgetRef ref, {
  required int productId,
  required double principal,
  required int termMonths,
  String? purpose,
}) async {
  try {
    final response = await ref.read(dioProvider).post('/member/loans', data: {
      'loan_product_id': productId,
      'principal': principal,
      'term_months': termMonths,
      'purpose': purpose,
    });
    ref.invalidate(loansProvider);
    return response.data as Map<String, dynamic>;
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e), statusCode: e.response?.statusCode);
  }
}

Future<Map<String, dynamic>> submitLoanRepayment(
  WidgetRef ref, {
  required int loanId,
  required double amount,
  String? idempotencyKey,
}) async {
  try {
    final response = await ref.read(dioProvider)
        .post('/member/loans/$loanId/repayments', data: {
      'amount': amount,
      'channel': 'mobile',
      'idempotency_key': idempotencyKey,
    });
    ref.invalidate(loanDetailProvider(loanId));
    return response.data as Map<String, dynamic>;
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e), statusCode: e.response?.statusCode);
  }
}

Future<void> updateMemberPin(
  WidgetRef ref, {
  required String currentPin,
  required String newPin,
}) async {
  try {
    await ref.read(dioProvider).put('/member/profile/pin', data: {
      'current_pin': currentPin,
      'new_pin': newPin,
    });
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e));
  }
}

// ---------------------------- Staff data ----------------------------

final staffDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final response = await ref.read(dioProvider).get('/staff/dashboard');
  return response.data as Map<String, dynamic>;
});

final staffLoansProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final response = await ref.read(dioProvider).get('/staff/loan-applications');
  return (response.data['data'] as List)
      .map((e) => e as Map<String, dynamic>)
      .toList();
});

final pendingRequestsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final response = await ref.read(dioProvider).get('/staff/pending-requests');
  return (response.data['data'] as List)
      .map((e) => e as Map<String, dynamic>)
      .toList();
});

final staffProfileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final response = await ref.read(dioProvider).get('/staff/profile');
  return response.data['data'] as Map<String, dynamic>;
});

Future<Map<String, dynamic>> confirmDepositRequest(WidgetRef ref, int id) async {
  try {
    final response = await ref
        .read(dioProvider)
        .post('/staff/pending-requests/deposits/$id/confirm');
    ref.invalidate(pendingRequestsProvider);
    return response.data['data'] as Map<String, dynamic>;
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e));
  }
}

Future<Map<String, dynamic>> confirmRepaymentRequest(WidgetRef ref, int id) async {
  try {
    final response = await ref
        .read(dioProvider)
        .post('/staff/pending-requests/repayments/$id/confirm');
    ref.invalidate(pendingRequestsProvider);
    return response.data['data'] as Map<String, dynamic>;
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e));
  }
}

Future<void> rejectRequest(WidgetRef ref, String kind, int id) async {
  try {
    await ref
        .read(dioProvider)
        .post('/staff/pending-requests/$kind/$id/reject');
    ref.invalidate(pendingRequestsProvider);
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e));
  }
}

Future<Map<String, dynamic>> recommendLoan(
  WidgetRef ref,
  int id, {
  String? comments,
}) async {
  try {
    final response = await ref
        .read(dioProvider)
        .post('/staff/loan-applications/$id/recommend', data: {'comments': comments});
    ref.invalidate(staffLoansProvider);
    return response.data['data'] as Map<String, dynamic>;
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e));
  }
}

Future<Map<String, dynamic>> decideLoan(
  WidgetRef ref,
  int id, {
  required String decision,
  double? amount,
  String? comments,
}) async {
  try {
    final response = await ref
        .read(dioProvider)
        .post('/staff/loan-applications/$id/decision', data: {
      'decision': decision,
      'amount': amount,
      'comments': comments,
    });
    ref.invalidate(staffLoansProvider);
    ref.invalidate(staffDashboardProvider);
    return response.data['data'] as Map<String, dynamic>;
  } on DioException catch (e) {
    throw ApiException(apiErrorMessage(e));
  }
}
