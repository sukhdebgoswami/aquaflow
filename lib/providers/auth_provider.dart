import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

class AuthProvider extends ChangeNotifier {
  final ApiService api;
  late final AuthService authService;

  AuthStatus status = AuthStatus.unknown;
  String customerName = '';
  String businessName = '';
  int customerId = 0;

  AuthProvider({ApiService? apiService}) : api = apiService ?? ApiService() {
    authService = AuthService(api);
  }

  Future<void> tryRestoreSession() async {
    final result = await authService.restoreSession();
    if (result != null && result.token.isNotEmpty) {
      customerName = result.customerName;
      businessName = result.businessName;
      status = AuthStatus.loggedIn;
    } else {
      status = AuthStatus.loggedOut;
    }
    notifyListeners();
  }

  Future<void> login({required String phone, required String pin, String businessPhone = ''}) async {
    final result = await authService.login(phone: phone, pin: pin, businessPhone: businessPhone);
    customerId = result.customerId;
    customerName = result.customerName;
    businessName = result.businessName;
    status = AuthStatus.loggedIn;
    notifyListeners();
  }

  Future<void> logout() async {
    await authService.logout();
    customerId = 0;
    customerName = '';
    businessName = '';
    status = AuthStatus.loggedOut;
    notifyListeners();
  }
}
