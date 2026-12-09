import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/feedback_entry.dart';
import '../models/taste_profile.dart';

/// 기기에 저장하는 앱 상태 (앱을 껐다 켜도 유지).
class SavedState {
  const SavedState({
    required this.userName,
    required this.baseProfile,
    required this.profile,
    this.feedbackLog = const [],
    this.savedPlaceIds = const [],
  });

  factory SavedState.fromJson(Map<String, dynamic> json) => SavedState(
        userName: json['userName'] as String,
        // 예전 형식(기준점 없음)은 읽지 않고 온보딩부터 다시 시작한다.
        baseProfile: TasteProfile.fromJson(json['baseProfile'] as Map<String, dynamic>),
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

  /// 온보딩 직후 취향 (피드백 반영 전 기준점).
  final TasteProfile baseProfile;

  /// 지금 취향 (기준점 + 가게별 반응). 저장은 하지만 복원할 때는 다시 계산한다.
  final TasteProfile profile;
  final List<FeedbackEntry> feedbackLog;
  final List<String> savedPlaceIds;

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'baseProfile': baseProfile.toJson(),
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
