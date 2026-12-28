class LoanProduct {
  const LoanProduct({
    required this.id,
    required this.name,
    this.code,
    this.category,
    required this.interestRate,
    this.interestMethod,
    required this.minAmount,
    required this.maxAmount,
    required this.minTermMonths,
    required this.maxTermMonths,
    this.repaymentFrequency,
    required this.processingFeeRate,
    required this.requiresGuarantor,
    required this.requiresCollateral,
  });

  final int id;
  final String name;
  final String? code;
  final String? category;
  final double interestRate;
  final String? interestMethod;
  final double minAmount;
  final double maxAmount;
  final int minTermMonths;
  final int maxTermMonths;
  final String? repaymentFrequency;
  final double processingFeeRate;
  final bool requiresGuarantor;
  final bool requiresCollateral;

  factory LoanProduct.fromJson(Map<String, dynamic> json) => LoanProduct(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        code: json['code'] as String?,
        category: json['category'] as String?,
        interestRate: (json['interest_rate'] as num?)?.toDouble() ?? 0,
        interestMethod: json['interest_method'] as String?,
        minAmount: (json['min_amount'] as num?)?.toDouble() ?? 0,
        maxAmount: (json['max_amount'] as num?)?.toDouble() ?? 0,
        minTermMonths: (json['min_term_months'] as num?)?.toInt() ?? 1,
        maxTermMonths: (json['max_term_months'] as num?)?.toInt() ?? 12,
        repaymentFrequency: json['repayment_frequency'] as String?,
        processingFeeRate:
            (json['processing_fee_rate'] as num?)?.toDouble() ?? 0,
        requiresGuarantor: json['requires_guarantor'] == true,
        requiresCollateral: json['requires_collateral'] == true,
      );
}

class Loan {
  const Loan({
    required this.id,
    required this.loanNo,
    required this.status,
    required this.principal,
    required this.approvedAmount,
    required this.outstandingBalance,
    required this.totalRepayable,
    required this.totalPaid,
    required this.interestRate,
    required this.termMonths,
    this.purpose,
    this.appliedOn,
    this.disbursedOn,
    this.nextDueOn,
    this.maturityOn,
    required this.progressPercent,
    this.productName,
    this.schedule = const [],
    this.repayments = const [],
  });

  final int id;
  final String loanNo;
  final String status;
  final double principal;
  final double approvedAmount;
  final double outstandingBalance;
  final double totalRepayable;
  final double totalPaid;
  final double interestRate;
  final int termMonths;
  final String? purpose;
  final String? appliedOn;
  final String? disbursedOn;
  final String? nextDueOn;
  final String? maturityOn;
  final double progressPercent;
  final String? productName;
  final List<LoanScheduleItem> schedule;
  final List<LoanRepaymentItem> repayments;

  factory Loan.fromJson(Map<String, dynamic> json) => Loan(
        id: json['id'] as int,
        loanNo: json['loan_no'] as String? ?? '',
        status: json['status'] as String? ?? '',
        principal: (json['principal'] as num?)?.toDouble() ?? 0,
        approvedAmount: (json['approved_amount'] as num?)?.toDouble() ?? 0,
        outstandingBalance:
            (json['outstanding_balance'] as num?)?.toDouble() ?? 0,
        totalRepayable: (json['total_repayable'] as num?)?.toDouble() ?? 0,
        totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
        interestRate: (json['interest_rate'] as num?)?.toDouble() ?? 0,
        termMonths: (json['term_months'] as num?)?.toInt() ?? 0,
        purpose: json['purpose'] as String?,
        appliedOn: json['applied_on'] as String?,
        disbursedOn: json['disbursed_on'] as String?,
        nextDueOn: json['next_due_on'] as String?,
        maturityOn: json['maturity_on'] as String?,
        progressPercent:
            (json['progress_percent'] as num?)?.toDouble() ?? 0,
        productName: json['product_name'] as String?,
        schedule: (json['schedule'] as List?)
                ?.map((e) => LoanScheduleItem.fromJson(e))
                .toList() ??
            const [],
        repayments: (json['repayments'] as List?)
                ?.map((e) => LoanRepaymentItem.fromJson(e))
                .toList() ??
            const [],
      );
}

class LoanScheduleItem {
  const LoanScheduleItem({
    required this.installmentNo,
    required this.dueDate,
    required this.totalDue,
    required this.amountPaid,
    required this.status,
  });

  final int installmentNo;
  final String dueDate;
  final double totalDue;
  final double amountPaid;
  final String status;

  factory LoanScheduleItem.fromJson(Map<String, dynamic> json) =>
      LoanScheduleItem(
        installmentNo: json['installment_no'] as int? ?? 0,
        dueDate: json['due_date'] as String? ?? '',
        totalDue: (json['total_due'] as num?)?.toDouble() ?? 0,
        amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? '',
      );
}

class LoanRepaymentItem {
  const LoanRepaymentItem({
    required this.receiptNo,
    required this.amount,
    this.channel,
    required this.status,
    this.paidOn,
  });

  final String receiptNo;
  final double amount;
  final String? channel;
  final String status;
  final String? paidOn;

  factory LoanRepaymentItem.fromJson(Map<String, dynamic> json) =>
      LoanRepaymentItem(
        receiptNo: json['receipt_no'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        channel: json['channel'] as String?,
        status: json['status'] as String? ?? '',
        paidOn: json['paid_on'] as String?,
      );
}
