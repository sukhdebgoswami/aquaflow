import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthResult {
  final String token;
  final int customerId;
  final String customerName;
  final String businessName;

  AuthResult({
    required this.token,
    required this.customerId,
    required this.customerName,
    required this.businessName,
  });
}

class AuthService {
  static const _tokenKey = 'af_customer_token';
  static const _customerIdKey = 'af_customer_id';
  static const _customerNameKey = 'af_customer_name';
  static const _businessNameKey = 'af_business_name';

  final ApiService api;

  AuthService(this.api);

  Future<AuthResult> login({
    required String phone,
    required String pin,
    String businessPhone = '',
  }) async {
    final data = await api.post('/login.php', body: {
      'phone': phone,
      'pin': pin,
      'business_phone': businessPhone,
      'device_info': 'flutter-app',
    });

    final token = data['token']?.toString() ?? '';
    final customer = (data['customer'] as Map?)?.cast<String, dynamic>() ?? {};

    final result = AuthResult(
      token: token,
      customerId: (customer['id'] as num?)?.toInt() ?? 0,
      customerName: customer['name']?.toString() ?? '',
      businessName: customer['business_name']?.toString() ?? '',
    );

    await _persist(result);
    api.setToken(result.token);
    return result;
  }

  Future<String> setupPin({
    required String phone,
    required String newPin,
    required String confirmPin,
    String businessPhone = '',
  }) async {
    final data = await api.post('/setup_pin.php', body: {
      'phone': phone,
      'new_pin': newPin,
      'confirm_pin': confirmPin,
      'business_phone': businessPhone,
    });
    return data['message']?.toString() ?? 'PIN set up successfully.';
  }

  Future<String> changePin({required String oldPin, required String newPin}) async {
    final data = await api.post('/change_pin.php', body: {
      'old_pin': oldPin,
      'new_pin': newPin,
    });
    return data['message']?.toString() ?? 'PIN changed successfully.';
  }

  Future<void> logout() async {
    try {
      await api.post('/logout.php');
    } catch (_) {
      // Even if the network call fails, still clear local state below.
    }
    api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_customerIdKey);
    await prefs.remove(_customerNameKey);
    await prefs.remove(_businessNameKey);
  }

  Future<AuthResult?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return null;

    api.setToken(token);
    return AuthResult(
      token: token,
      customerId: prefs.getInt(_customerIdKey) ?? 0,
      customerName: prefs.getString(_customerNameKey) ?? '',
      businessName: prefs.getString(_businessNameKey) ?? '',
    );
  }

  Future<void> _persist(AuthResult result) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, result.token);
    await prefs.setInt(_customerIdKey, result.customerId);
    await prefs.setString(_customerNameKey, result.customerName);
    await prefs.setString(_businessNameKey, result.businessName);
  }
}
