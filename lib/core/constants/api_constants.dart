/// Endpoint paths. Replace `baseDomain` with your real API base URL and
/// add sections the same way `auth` is structured, one class per resource.
class ApiConstants {
  ApiConstants._();

  // static const String baseDomain = 'http://187.77.187.56:5001'; // [OV]
  // static const String baseDomain = 'http://localhost:5001'; // [Home]
  static const String baseDomain = 'https://api.snapndesign.us'; // [Live]

  static const String baseUrl = '$baseDomain/api/v1';

  /// Dynamically generated WebSocket URL based on baseDomain
  static String get webSocketUrl {
    if (baseDomain.startsWith('https://')) {
      return baseDomain.replaceFirst('https://', 'wss://');
    } else if (baseDomain.startsWith('http://')) {
      return baseDomain.replaceFirst('http://', 'ws://');
    }
    // Fallback for unexpected cases (e.g., no scheme)
    return 'ws://$baseDomain';
  }

  /// [Headers]
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> authHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };

  static Map<String, String> get multipartHeaders => {
    'Accept': 'application/json',
    // Content-Type will be set automatically for multipart
  };

  static const AuthEndpoints auth = AuthEndpoints();
}

class AuthEndpoints {
  const AuthEndpoints();

  static const String _base = '/auth/';

  // String get login => '${_base}login';
  // String get register => '${_base}register';
  // String get resendOtp => '${_base}resend-otp';
  // String get verifyEmail => '${_base}verify-email';
  // String get forgotPassword => '${_base}forgot-password';
  // String get verifyResetOtp => '${_base}verify-reset-otp';
  // String get resetPassword => '${_base}reset-password';

  String get refreshToken => '${_base}refresh-token';
}