import 'package:flutter/foundation.dart';

class AppConstants {
  static const String appName = 'Live Kick';
  static const String _backendFromEnv = String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static String get apiBaseUrl {
    if (_backendFromEnv.isNotEmpty) {
      return _backendFromEnv;
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:4000/api';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:4000/api';
      default:
        return 'http://127.0.0.1:4000/api';
    }
  }
  static const String currentSeason = '2024-2025';
  static const String androidApplicationId = 'com.livekick.app';
  static const String leagueEpl = '4328';
  static const String leagueLaLiga = '4335';
  static const String leagueUcl = '4480';
  static const String leagueBundesliga = '4331';
  static const String leagueSerieA = '4332';
  static const String leagueLigue1 = '4334';
}
