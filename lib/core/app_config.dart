// import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  /// Function calling Stevi (baca data lokal + usulan target dengan
  /// konfirmasi). Matikan bila perlu dengan
  /// `--dart-define=AI_FUNCTION_CALLING=false`.
  static const bool aiFunctionCalling = bool.fromEnvironment(
    'AI_FUNCTION_CALLING',
    defaultValue: true,
  );

  static const bool seedDemoData = bool.fromEnvironment(
    'SEED_DEMO_DATA',
    defaultValue: false,
  );
}
