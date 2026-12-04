import '../constants.dart';

class UserSettings {
  const UserSettings({
    this.aiConsentGiven = false,
    this.aiConsentAt,
    this.weeklySummaryEnabled = false,
    this.weeklySummaryTime,
    this.bellHintSeen = false,
  });

  final bool aiConsentGiven;
  final int? aiConsentAt;
  final bool weeklySummaryEnabled;
  final String? weeklySummaryTime;
  final bool bellHintSeen;

  UserSettings copyWith({
    bool? aiConsentGiven,
    int? aiConsentAt,
    bool? weeklySummaryEnabled,
    String? weeklySummaryTime,
    bool? bellHintSeen,
  }) {
    return UserSettings(
      aiConsentGiven: aiConsentGiven ?? this.aiConsentGiven,
      aiConsentAt: aiConsentAt ?? this.aiConsentAt,
      weeklySummaryEnabled: weeklySummaryEnabled ?? this.weeklySummaryEnabled,
      weeklySummaryTime: weeklySummaryTime ?? this.weeklySummaryTime,
      bellHintSeen: bellHintSeen ?? this.bellHintSeen,
    );
  }

  factory UserSettings.fromMap(Map<String, Object?> m) {
    return UserSettings(
      aiConsentGiven: (m['ai_consent_given'] as num) != 0,
      aiConsentAt: (m['ai_consent_at'] as num?)?.toInt(),
      weeklySummaryEnabled: (m['weekly_summary_enabled'] as num) != 0,
      weeklySummaryTime: m['weekly_summary_time'] as String?,
      bellHintSeen: (m['bell_hint_seen'] as num) != 0,
    );
  }

  Map<String, Object?> toMap() => {
        'profile_id': kProfileId,
        'ai_consent_given': aiConsentGiven ? 1 : 0,
        'ai_consent_at': aiConsentAt,
        'weekly_summary_enabled': weeklySummaryEnabled ? 1 : 0,
        'weekly_summary_time': weeklySummaryTime,
        'bell_hint_seen': bellHintSeen ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      };
}
