class OrderRequestModel {
  final int id;
  final String orderNo;
  final String requestedDate;
  final String status;
  final String? note;
  final String? itemsSummary;
  final double? totalWeightKg;
  final int? chalanId;
  final String? chalanNo;
  final double? chalanSubtotal;
  final double? chalanNetDue;
  final String? rejectionReason;
  final String createdAt;

  OrderRequestModel({
    required this.id,
    required this.orderNo,
    required this.requestedDate,
    required this.status,
    this.note,
    this.itemsSummary,
    this.totalWeightKg,
    this.chalanId,
    this.chalanNo,
    this.chalanSubtotal,
    this.chalanNetDue,
    this.rejectionReason,
    required this.createdAt,
  });

  factory OrderRequestModel.fromJson(Map<String, dynamic> json) {
    return OrderRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderNo: json['order_no']?.toString() ?? '',
      requestedDate: json['requested_date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      note: json['note']?.toString(),
      itemsSummary: json['items_summary']?.toString(),
      totalWeightKg: (json['total_weight_kg'] as num?)?.toDouble(),
      chalanId: (json['chalan_id'] as num?)?.toInt(),
      chalanNo: json['chalan_no']?.toString(),
      chalanSubtotal: (json['chalan_subtotal'] as num?)?.toDouble(),
      chalanNetDue: (json['chalan_net_due'] as num?)?.toDouble(),
      rejectionReason: json['rejection_reason']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pending Review';
      case 'accepted_processing':
        return 'Processing';
      case 'fulfilled':
        return 'Fulfilled';
      case 'rejected':
        return 'Rejected';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }
}

class OrderRequestItemModel {
  final String fishNameSnapshot;
  final String? sizeLabel;
  final double weightKg;
  final double? indicativeRate;

  OrderRequestItemModel({
    required this.fishNameSnapshot,
    this.sizeLabel,
    required this.weightKg,
    this.indicativeRate,
  });

  factory OrderRequestItemModel.fromJson(Map<String, dynamic> json) {
    return OrderRequestItemModel(
      fishNameSnapshot: json['fish_name_snapshot']?.toString() ?? '',
      sizeLabel: json['size_label']?.toString(),
      weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 0,
      indicativeRate: (json['indicative_rate'] as num?)?.toDouble(),
    );
  }
}
