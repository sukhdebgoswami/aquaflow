class ChalanModel {
  final int id;
  final String chalanNo;
  final String chalanDate;
  final String? createdAt;
  final double subtotal;
  final double preDueSnapshot;
  final double cashPaid;
  final double netDue;
  final String status;
  final String? itemsSummary;
  final String? disputeReason;

  ChalanModel({
    required this.id,
    required this.chalanNo,
    required this.chalanDate,
    this.createdAt,
    required this.subtotal,
    required this.preDueSnapshot,
    required this.cashPaid,
    required this.netDue,
    required this.status,
    this.itemsSummary,
    this.disputeReason,
  });

  factory ChalanModel.fromJson(Map<String, dynamic> json) {
    return ChalanModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      chalanNo: json['chalan_no']?.toString() ?? '',
      chalanDate: json['chalan_date']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      preDueSnapshot: (json['pre_due_snapshot'] as num?)?.toDouble() ?? 0,
      cashPaid: (json['cash_paid'] as num?)?.toDouble() ?? 0,
      netDue: (json['net_due'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? 'pending',
      itemsSummary: json['items_summary']?.toString(),
      disputeReason: json['dispute_reason']?.toString(),
    );
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'part_paid':
        return 'Part Paid';
      case 'paid':
        return 'Paid';
      case 'disputed':
        return 'Disputed';
      default:
        return status;
    }
  }
}

class ChalanItemModel {
  final String fishNameSnapshot;
  final String? sizeLabel;
  final double weightKg;
  final double rate;
  final double lineTotal;

  ChalanItemModel({
    required this.fishNameSnapshot,
    this.sizeLabel,
    required this.weightKg,
    required this.rate,
    required this.lineTotal,
  });

  factory ChalanItemModel.fromJson(Map<String, dynamic> json) {
    return ChalanItemModel(
      fishNameSnapshot: json['fish_name_snapshot']?.toString() ?? '',
      sizeLabel: json['size_label']?.toString(),
      weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0,
      lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0,
    );
  }
}
