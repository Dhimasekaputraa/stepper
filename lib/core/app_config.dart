import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  static const bool seedDemoData = bool.fromEnvironment(
    'SEED_DEMO_DATA',
    defaultValue: kDebugMode,
  );
}
