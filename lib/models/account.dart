class MemberAccount {
  const MemberAccount({
    required this.id,
    required this.kind, // savings | shares
    required this.accountNo,
    this.product,
    this.type,
    this.interestRate,
    this.shares,
    required this.balance,
    this.availableBalance,
    required this.status,
    this.openedOn,
  });

  final int id;
  final String kind;
  final String accountNo;
  final String? product;
  final String? type;
  final double? interestRate;
  final double? shares;
  final double balance;
  final double? availableBalance;
  final String status;
  final String? openedOn;

  factory MemberAccount.fromJson(Map<String, dynamic> json) => MemberAccount(
        id: json['id'] as int,
        kind: json['kind'] as String? ?? 'savings',
        accountNo: json['account_no'] as String? ?? '',
        product: json['product'] as String?,
        type: json['type'] as String?,
        interestRate: (json['interest_rate'] as num?)?.toDouble(),
        shares: (json['shares'] as num?)?.toDouble(),
        balance: (json['balance'] as num?)?.toDouble() ?? 0,
        availableBalance: (json['available_balance'] as num?)?.toDouble(),
        status: json['status'] as String? ?? '',
        openedOn: json['opened_on'] as String?,
      );
}

class AccountsResponse {
  const AccountsResponse({required this.savings, required this.shares});

  final List<MemberAccount> savings;
  final List<MemberAccount> shares;

  factory AccountsResponse.fromJson(Map<String, dynamic> json) =>
      AccountsResponse(
        savings: (json['savings'] as List?)
                ?.map((e) => MemberAccount.fromJson(e))
                .toList() ??
            const [],
        shares: (json['shares'] as List?)
                ?.map((e) => MemberAccount.fromJson(e))
                .toList() ??
            const [],
      );
}
