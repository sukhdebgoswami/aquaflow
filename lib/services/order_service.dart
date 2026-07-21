import '../models/customer_model.dart';
import '../models/dashboard_model.dart';
import '../models/fish_variety_model.dart';
import '../models/order_item.dart';
import '../models/order_request_model.dart';
import '../models/chalan_model.dart';
import 'api_service.dart';

class OrderService {
  final ApiService api;
  OrderService(this.api);

  Future<DashboardModel> getDashboard() async {
    final data = await api.get('/dashboard.php');
    return DashboardModel.fromJson(data);
  }

  Future<CustomerModel> getProfile() async {
    final data = await api.get('/profile.php');
    final customerJson = (data['customer'] as Map?)?.cast<String, dynamic>() ?? {};
    return CustomerModel.fromJson(customerJson);
  }

  Future<BusinessModel> getBusiness() async {
    final data = await api.get('/profile.php');
    final businessJson = (data['business'] as Map?)?.cast<String, dynamic>() ?? {};
    return BusinessModel.fromJson(businessJson);
  }

  Future<List<FishVarietyModel>> getFishVarieties() async {
    final data = await api.get('/fish_varieties.php');
    final list = (data['varieties'] as List?) ?? [];
    return list.map((e) => FishVarietyModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<Map<String, dynamic>> createOrder({
    required List<OrderItem> items,
    required String requestedDate,
    String note = '',
  }) async {
    return api.post('/order_create.php', body: {
      'requested_date': requestedDate,
      'note': note,
      'items': items.map((e) => e.toJson()).toList(),
    });
  }

  Future<List<OrderRequestModel>> getOrderList({String status = ''}) async {
    final data = await api.get('/order_list.php', query: status.isNotEmpty ? {'status': status} : null);
    final list = (data['orders'] as List?) ?? [];
    return list.map((e) => OrderRequestModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<Map<String, dynamic>> getOrderDetail(int orderId) async {
    return api.get('/order_detail.php', query: {'id': orderId});
  }

  Future<void> cancelOrder(int orderId) async {
    await api.post('/order_cancel.php', body: {'order_id': orderId});
  }

  Future<List<ChalanModel>> getChalanList() async {
    final data = await api.get('/chalan_list.php');
    final list = (data['chalans'] as List?) ?? [];
    return list.map((e) => ChalanModel.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<Map<String, dynamic>> getChalanDetail(int chalanId) async {
    return api.get('/chalan_detail.php', query: {'id': chalanId});
  }
}
