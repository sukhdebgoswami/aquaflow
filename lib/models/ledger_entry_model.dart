class LedgerEntryModel {
  final int id;
  final String entryDate;
  final String refType;
  final int? refId;
  final String? description;
  final double debit;
  final double credit;
  final double runningBalance;
  final String? paymentMethod;

  LedgerEntryModel({
    required this.id,
    required this.entryDate,
    required this.refType,
    this.refId,
    this.description,
    required this.debit,
    required this.credit,
    required this.runningBalance,
    this.paymentMethod,
  });

  factory LedgerEntryModel.fromJson(Map<String, dynamic> json) {
    return LedgerEntryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      entryDate: json['entry_date']?.toString() ?? '',
      refType: json['ref_type']?.toString() ?? '',
      refId: (json['ref_id'] as num?)?.toInt(),
      description: json['description']?.toString(),
      debit: (json['debit'] as num?)?.toDouble() ?? 0,
      credit: (json['credit'] as num?)?.toDouble() ?? 0,
      runningBalance: (json['running_balance'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['payment_method']?.toString(),
    );
  }
}

class LedgerSummaryModel {
  final double totalDebit;
  final double totalCredit;
  final double currentBalance;

  LedgerSummaryModel({
    required this.totalDebit,
    required this.totalCredit,
    required this.currentBalance,
  });

  factory LedgerSummaryModel.fromJson(Map<String, dynamic> json) {
    return LedgerSummaryModel(
      totalDebit: (json['total_debit'] as num?)?.toDouble() ?? 0,
      totalCredit: (json['total_credit'] as num?)?.toDouble() ?? 0,
      currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0,
    );
  }
}
