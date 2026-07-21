/// A single line item while the customer is building a new order request.
/// [indicativeRate] is only a hint for the office staff — the business
/// always confirms the final rate when they price and accept the order.
class OrderItem {
  final int? fishVarietyId;
  final String fishName;
  final String? sizeLabel;
  final double weightKg;
  final double? indicativeRate;

  OrderItem({
    this.fishVarietyId,
    required this.fishName,
    this.sizeLabel,
    required this.weightKg,
    this.indicativeRate,
  });

  Map<String, dynamic> toJson() {
    return {
      'fish_variety_id': fishVarietyId,
      'fish_name': fishName,
      'size_label': sizeLabel,
      'weight_kg': weightKg,
      'indicative_rate': indicativeRate,
    };
  }

  OrderItem copyWith({double? weightKg, double? indicativeRate}) {
    return OrderItem(
      fishVarietyId: fishVarietyId,
      fishName: fishName,
      sizeLabel: sizeLabel,
      weightKg: weightKg ?? this.weightKg,
      indicativeRate: indicativeRate ?? this.indicativeRate,
    );
  }
}
