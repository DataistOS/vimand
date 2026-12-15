// lib/core/ledger/vimand_models.dart
enum VimandAccountType {
  wallet,
  savingPot,
  gold,
  crypto,
  creditLine;

  static VimandAccountType fromString(String? value) {
    switch (value) {
      case 'saving_pot':
        return VimandAccountType.savingPot;
      case 'gold':
        return VimandAccountType.gold;
      case 'crypto':
        return VimandAccountType.crypto;
      case 'credit_line':
        return VimandAccountType.creditLine;
      case 'wallet':
      default:
        return VimandAccountType.wallet;
    }
  }
}

class VimandAccount {
  final String id;
  final String title;
  final VimandAccountType accountType;
  final String currency;
  final double balance;
  final double blockedBalance;
  final String status;

  const VimandAccount({
    required this.id,
    required this.title,
    required this.accountType,
    required this.currency,
    required this.balance,
    this.blockedBalance = 0,
    this.status = 'active',
  });

  double get availableBalance =>
      (balance - blockedBalance).clamp(0, double.infinity);

  factory VimandAccount.fromMap(Map<String, dynamic> map) {
    return VimandAccount(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? 'کیف پول اصلی').toString(),
      accountType: VimandAccountType.fromString(
        map['account_type']?.toString(),
      ),
      currency: (map['currency'] ?? 'IRR').toString(),
      balance: _toDouble(map['balance']),
      blockedBalance: _toDouble(map['blocked_balance']),
      status: (map['status'] ?? 'active').toString(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}

class VimandLedgerEntry {
  final String id;
  final String trackingCode;
  final String direction; // credit | debit
  final String module;
  final String title;
  final double amount;
  final String currency;
  final double balanceAfter;
  final String status;
  final String? counterparty;
  final DateTime createdAt;

  const VimandLedgerEntry({
    required this.id,
    required this.trackingCode,
    required this.direction,
    required this.module,
    required this.title,
    required this.amount,
    required this.currency,
    required this.balanceAfter,
    required this.status,
    this.counterparty,
    required this.createdAt,
  });

  bool get isCredit => direction == 'credit';

  factory VimandLedgerEntry.fromMap(Map<String, dynamic> map) {
    final createdRaw = map['created']?.toString();
    return VimandLedgerEntry(
      id: (map['id'] ?? '').toString(),
      trackingCode: (map['tracking_code'] ?? '').toString(),
      direction: (map['direction'] ?? 'debit').toString(),
      module: (map['module'] ?? 'wallet').toString(),
      title: (map['title'] ?? 'تراکنش مالی').toString(),
      amount: VimandAccount._toDouble(map['amount']),
      currency: (map['currency'] ?? 'IRR').toString(),
      balanceAfter: VimandAccount._toDouble(map['balance_after']),
      status: (map['status'] ?? 'completed').toString(),
      counterparty: map['counterparty']?.toString(),
      createdAt: DateTime.tryParse(createdRaw ?? '') ?? DateTime.now(),
    );
  }
}
