import 'chalan_model.dart';
import 'order_request_model.dart';
import 'customer_model.dart';

class DashboardModel {
  final String customerName;
  final double currentBalance;
  final double monthTotalPurchases;
  final int monthChalanCount;
  final int pendingOrderRequests;
  final List<ChalanModel> recentChalans;
  final List<OrderRequestModel> recentOrders;
  final BusinessModel business;

  DashboardModel({
    required this.customerName,
    required this.currentBalance,
    required this.monthTotalPurchases,
    required this.monthChalanCount,
    required this.pendingOrderRequests,
    required this.recentChalans,
    required this.recentOrders,
    required this.business,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final thisMonth = (json['this_month'] as Map?)?.cast<String, dynamic>() ?? {};
    return DashboardModel(
      customerName: json['customer_name']?.toString() ?? '',
      currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0,
      monthTotalPurchases: (thisMonth['total_purchases'] as num?)?.toDouble() ?? 0,
      monthChalanCount: (thisMonth['chalan_count'] as num?)?.toInt() ?? 0,
      pendingOrderRequests: (json['pending_order_requests'] as num?)?.toInt() ?? 0,
      recentChalans: ((json['recent_chalans'] as List?) ?? [])
          .map((e) => ChalanModel.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      recentOrders: ((json['recent_orders'] as List?) ?? [])
          .map((e) => OrderRequestModel.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      business: BusinessModel.fromJson(
        (json['business'] as Map?)?.cast<String, dynamic>() ?? {'name': ''},
      ),
    );
  }
}
