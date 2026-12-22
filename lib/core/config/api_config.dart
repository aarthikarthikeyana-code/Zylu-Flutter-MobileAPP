import 'package:flutter/foundation.dart';

/// Centralized API configuration for connecting Flutter to the Zylu Laravel backend.
class ApiConfig {
  ApiConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Standalone demo mode is active when running in release without an explicit API_BASE_URL.
  static bool get isStandaloneDemo => kReleaseMode && _envBaseUrl.isEmpty;

  /// Release builds with an explicit API_BASE_URL disable offline demo auth.
  static const bool allowOfflineDemoAuth =
      !kReleaseMode || _envBaseUrl == '';

  /// Release builds enforce HTTPS when API_BASE_URL is provided; debug defaults to local LAN.
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    return kReleaseMode
        ? 'https://api.zylu.com/api'
        : 'http://192.168.1.7:8000/api';
  }

  static const Duration requestTimeout = Duration(seconds: 8);
}
