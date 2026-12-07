import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/feedback_entry.dart';
import '../models/taste_profile.dart';

/// 기기에 저장하는 앱 상태 (앱을 껐다 켜도 유지).
class SavedState {
  const SavedState({
    required this.userName,
    required this.profile,
    this.feedbackLog = const [],
    this.savedPlaceIds = const [],
  });

  factory SavedState.fromJson(Map<String, dynamic> json) => SavedState(
        userName: json['userName'] as String,
        profile: TasteProfile.fromJson(json['profile'] as Map<String, dynamic>),
        feedbackLog: [
          for (final f in (json['feedbackLog'] as List<dynamic>? ?? const []))
            FeedbackEntry.fromJson(f as Map<String, dynamic>),
        ],
        savedPlaceIds: [
          for (final id in (json['savedPlaceIds'] as List<dynamic>? ?? const [])) id as String,
        ],
      );

  final String userName;
  final TasteProfile profile;
  final List<FeedbackEntry> feedbackLog;
  final List<String> savedPlaceIds;

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'profile': profile.toJson(),
        'feedbackLog': [for (final f in feedbackLog) f.toJson()],
        'savedPlaceIds': savedPlaceIds,
      };
}

/// shared_preferences에 JSON 한 덩어리로 저장한다.
class LocalStorage {
  LocalStorage(this._prefs);

  static const String _key = 'taste_map_state_v1';

  final SharedPreferences _prefs;

  static Future<LocalStorage> open() async => LocalStorage(await SharedPreferences.getInstance());

  /// 저장된 상태. 없거나 읽을 수 없으면 null (온보딩부터 시작).
  SavedState? load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return SavedState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> save(SavedState state) => _prefs.setString(_key, jsonEncode(state.toJson()));

  Future<void> clear() => _prefs.remove(_key);
}
