class MemberDashboard {
  const MemberDashboard({
    required this.memberNo,
    required this.name,
    required this.status,
    required this.branch,
    required this.savingsBalance,
    required this.shareBalance,
    required this.outstandingLoans,
    required this.activeLoans,
    this.nextInstallment,
    this.recentTransactions = const [],
  });

  final String memberNo;
  final String name;
  final String status;
  final String? branch;
  final double savingsBalance;
  final double shareBalance;
  final double outstandingLoans;
  final int activeLoans;
  final NextInstallment? nextInstallment;
  final List<AppTransaction> recentTransactions;

  factory MemberDashboard.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map<String, dynamic>? ?? {};
    final member = json['member'] as Map<String, dynamic>? ?? {};
    return MemberDashboard(
      memberNo: member['member_no'] as String? ?? '',
      name: member['name'] as String? ?? '',
      status: member['status'] as String? ?? '',
      branch: member['branch'] as String?,
      savingsBalance: (summary['savings_balance'] as num?)?.toDouble() ?? 0,
      shareBalance: (summary['share_balance'] as num?)?.toDouble() ?? 0,
      outstandingLoans: (summary['outstanding_loans'] as num?)?.toDouble() ?? 0,
      activeLoans: (summary['active_loans'] as num?)?.toInt() ?? 0,
      nextInstallment: json['next_installment'] != null
          ? NextInstallment.fromJson(json['next_installment'])
          : null,
      recentTransactions: (json['recent_transactions'] as List?)
              ?.map((e) => AppTransaction.fromJson(e))
              .toList() ??
          const [],
    );
  }
}

class NextInstallment {
  const NextInstallment({
    required this.loanId,
    required this.loanNo,
    required this.installmentNo,
    required this.dueDate,
    required this.totalDue,
    required this.status,
  });

  final int loanId;
  final String loanNo;
  final int installmentNo;
  final String dueDate;
  final double totalDue;
  final String status;

  factory NextInstallment.fromJson(Map<String, dynamic> json) => NextInstallment(
        loanId: (json['loan_id'] as num?)?.toInt() ?? 0,
        loanNo: json['loan_no'] as String? ?? '',
        installmentNo: json['installment_no'] as int? ?? 0,
        dueDate: json['due_date'] as String? ?? '',
        totalDue: (json['total_due'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? '',
      );
}

class AppTransaction {
  const AppTransaction({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.direction,
    required this.status,
    this.reference,
    this.date,
    this.narration,
    this.balanceAfter,
    this.channel,
  });

  final String id;
  final String type;
  final String title;
  final double amount;
  final String direction; // credit | debit
  final String status;
  final String? reference;
  final String? date;
  final String? narration;
  final double? balanceAfter;
  final String? channel;

  bool get isCredit => direction == 'credit';

  factory AppTransaction.fromJson(Map<String, dynamic> json) => AppTransaction(
        id: '${json['kind'] ?? 'tx'}-${json['id']}',
        type: json['type'] as String? ?? '',
        title: json['title'] as String? ?? json['type'] as String? ?? 'Transaction',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        direction: json['direction'] as String? ?? 'debit',
        status: json['status'] as String? ?? '',
        reference: json['reference'] as String?,
        date: json['date'] as String?,
        narration: json['narration'] as String?,
        balanceAfter: (json['balance_after'] as num?)?.toDouble(),
        channel: json['channel'] as String?,
      );
}
