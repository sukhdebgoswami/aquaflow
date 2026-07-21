class CustomerModel {
  final int id;
  final String name;
  final String? phone;
  final String? location;
  final double openingBalance;
  final double currentBalance;
  final String? customerSince;

  CustomerModel({
    required this.id,
    required this.name,
    this.phone,
    this.location,
    this.openingBalance = 0,
    this.currentBalance = 0,
    this.customerSince,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString(),
      location: json['location']?.toString(),
      openingBalance: (json['opening_balance'] as num?)?.toDouble() ?? 0,
      currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0,
      customerSince: json['customer_since']?.toString(),
    );
  }
}

class BusinessModel {
  final String name;
  final String? marketLocation;
  final String? phone;

  BusinessModel({required this.name, this.marketLocation, this.phone});

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      name: json['name']?.toString() ?? '',
      marketLocation: json['market_location']?.toString(),
      phone: json['phone']?.toString(),
    );
  }
}
