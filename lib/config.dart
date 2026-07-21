/// Central place to point this app at your AquaFlow backend.
///
/// IMPORTANT: change [apiBaseUrl] to your real domain before building/running.
/// It must include the `/aquaflow` (or whatever AF_BASE_URL is set to in
/// config/constants.php) sub-path if the PHP app is deployed in a subfolder,
/// and it must point at `customer-api`, e.g.:
///   https://yourdomain.com/aquaflow/customer-api
///
/// While developing against an Android emulator hitting your own machine's
/// XAMPP/localhost server, use http://10.0.2.2/aquaflow/customer-api instead
/// of http://localhost/... (10.0.2.2 is the emulator's alias for your host
/// machine's localhost).
class AppConfig {
  static const String apiBaseUrl =
      'https://software365.in/aquaflow/customer-api';

  /// Bump the request timeout if your host is slow to respond.
  static const Duration requestTimeout = Duration(seconds: 20);
}
