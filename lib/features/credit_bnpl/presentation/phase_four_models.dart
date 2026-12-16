// lib/features/credit_bnpl/presentation/phase_four_models.dart
class VimandVirtualCard {
  final String id;
  final String label;
  final String maskedPan;
  final double spendingLimitIrr;
  final double spentIrr;
  final bool isFrozen;

  const VimandVirtualCard({
    required this.id,
    required this.label,
    required this.maskedPan,
    required this.spendingLimitIrr,
    this.spentIrr = 0,
    this.isFrozen = false,
  });

  double get remainingLimitIrr =>
      (spendingLimitIrr - spentIrr).clamp(0, double.infinity);

  VimandVirtualCard copyWith({
    double? spendingLimitIrr,
    double? spentIrr,
    bool? isFrozen,
  }) {
    return VimandVirtualCard(
      id: id,
      label: label,
      maskedPan: maskedPan,
      spendingLimitIrr: spendingLimitIrr ?? this.spendingLimitIrr,
      spentIrr: spentIrr ?? this.spentIrr,
      isFrozen: isFrozen ?? this.isFrozen,
    );
  }
}

class BnplInstallmentPlan {
  final String title;
  final double principalIrr;
  final int months;
  final double monthlyProfitRate;

  const BnplInstallmentPlan({
    required this.title,
    required this.principalIrr,
    required this.months,
    this.monthlyProfitRate = 0.015,
  });

  double get totalPayableIrr =>
      principalIrr * (1 + (monthlyProfitRate * months));

  double get monthlyInstallmentIrr =>
      months > 0 ? totalPayableIrr / months : totalPayableIrr;
}

class VimandMerchantInvoice {
  final String id;
  final String merchantName;
  final String title;
  final double amountIrr;
  final String paymentLink;
  final bool isPaid;

  const VimandMerchantInvoice({
    required this.id,
    required this.merchantName,
    required this.title,
    required this.amountIrr,
    required this.paymentLink,
    this.isPaid = false,
  });

  VimandMerchantInvoice copyWith({bool? isPaid}) {
    return VimandMerchantInvoice(
      id: id,
      merchantName: merchantName,
      title: title,
      amountIrr: amountIrr,
      paymentLink: paymentLink,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}

class VimandCreditInstrument {
  final String id;
  final String type;
  final String serialNumber;
  final String beneficiary;
  final double amountIrr;
  final String dueDateLabel;
  final String status;

  const VimandCreditInstrument({
    required this.id,
    required this.type,
    required this.serialNumber,
    required this.beneficiary,
    required this.amountIrr,
    required this.dueDateLabel,
    this.status = 'issued',
  });

  VimandCreditInstrument copyWith({String? status}) {
    return VimandCreditInstrument(
      id: id,
      type: type,
      serialNumber: serialNumber,
      beneficiary: beneficiary,
      amountIrr: amountIrr,
      dueDateLabel: dueDateLabel,
      status: status ?? this.status,
    );
  }
}

class VimandSupportTicket {
  final String id;
  final String trackingCode;
  final String subject;
  final String message;
  final String status;

  const VimandSupportTicket({
    required this.id,
    required this.trackingCode,
    required this.subject,
    required this.message,
    this.status = 'open',
  });
}
