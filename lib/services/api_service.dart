import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Thrown for any failed API call. [code] mirrors the machine-readable
/// `error_code` the PHP backend sends (see includes/response.php), so the UI
/// can react to specific cases like PIN_NOT_SET or TOKEN_EXPIRED.
class ApiException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  ApiException(this.message, {this.code, this.statusCode});

  bool get isAuthError =>
      statusCode == 401 || code == 'TOKEN_EXPIRED' || code == 'NOT_LOGGED_IN';

  @override
  String toString() => message;
}

class ApiService {
  final http.Client _client;
  String? _token;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  void setToken(String? token) {
    _token = token;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final fullUrl = '$base$cleanPath';
    final uri = Uri.parse(fullUrl);
    if (query == null || query.isEmpty) return uri;
    final stringQuery = query.map((k, v) => MapEntry(k, '$v'));
    return uri.replace(queryParameters: stringQuery);
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    return _send(() => _client
        .get(_uri(path, query), headers: _headers)
        .timeout(AppConfig.requestTimeout));
  }

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) async {
    return _send(() => _client
        .post(_uri(path), headers: _headers, body: jsonEncode(body ?? {}))
        .timeout(AppConfig.requestTimeout));
  }

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    late http.Response response;
    try {
      response = await request();
    } on TimeoutException {
      throw ApiException('The server took too long to respond. Please check your connection and try again.');
    } catch (e) {
      throw ApiException('Could not reach the server. Please check your internet connection.');
    }

    Map<String, dynamic> decoded;
    try {
      final body = response.body.isEmpty ? '{}' : response.body;
      final parsed = jsonDecode(body);
      decoded = parsed is Map<String, dynamic> ? parsed : <String, dynamic>{};
    } catch (e) {
      throw ApiException('Unexpected response from the server (status ${response.statusCode}).', statusCode: response.statusCode);
    }

    // Backend envelope (includes/response.php):
    //   success -> { "ok": true,  "data": {...} }
    //   failure -> { "ok": false, "error": "message", "code": "OPTIONAL_CODE" }
    final ok = decoded['ok'] == true;
    if (!ok) {
      final message = decoded['error']?.toString() ?? 'Something went wrong. Please try again.';
      final code = decoded['code']?.toString();
      throw ApiException(message, code: code, statusCode: response.statusCode);
    }

    final data = decoded['data'];
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return data.cast<String, dynamic>();
    return <String, dynamic>{};
  }
}
