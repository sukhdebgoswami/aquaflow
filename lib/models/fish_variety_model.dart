class FishVarietyModel {
  final int id;
  final String nameEn;
  final String? nameBn;
  final String category;
  final double defaultRate;

  FishVarietyModel({
    required this.id,
    required this.nameEn,
    this.nameBn,
    this.category = 'fresh',
    this.defaultRate = 0,
  });

  factory FishVarietyModel.fromJson(Map<String, dynamic> json) {
    return FishVarietyModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nameEn: json['name_en']?.toString() ?? '',
      nameBn: json['name_bn']?.toString(),
      category: json['category']?.toString() ?? 'fresh',
      defaultRate: (json['default_rate'] as num?)?.toDouble() ?? 0,
    );
  }
}
