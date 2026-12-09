import 'package:flutter/foundation.dart';

import '../data/local_storage.dart';
import '../models/feedback_entry.dart';
import '../models/place.dart';
import '../models/situation.dart';
import '../models/taste_profile.dart';
import '../services/recommender.dart';
import '../services/taste_learning.dart';

/// 원탭 피드백을 보낸 결과.
enum FeedbackResult {
  /// 이 가게에 처음 반응했다.
  added,

  /// 이전 반응을 다른 반응으로 바꿨다.
  changed,

  /// 이미 같은 반응을 남겨서 아무것도 바뀌지 않았다.
  unchanged,
}

/// 앱 상태: 사용자 취향, 선택한 상황, 피드백 기록, 저장한 가게.
///
/// 취향은 "온보딩 직후 취향(기준점)"에 가게별 마지막 반응을 차례로 반영해 계산한다.
/// 그래서 한 가게에는 반응이 하나만 남고, 같은 반응을 여러 번 눌러도 쌓이지 않는다.
class RecommendStore extends ChangeNotifier {
  RecommendStore({
    required this._userName,
    required Map<String, double> taste,
    required this._places,
    List<String> favoriteCategories = const [],
    this.onSave,
  }) : _base = TasteProfile(taste: Map.of(taste), favoriteCategories: favoriteCategories) {
    _profile = _base;
  }

  /// 저장된 상태에서 다시 시작한다.
  factory RecommendStore.restore(
    SavedState state, {
    required List<Place> places,
    void Function(SavedState state)? onSave,
  }) {
    final known = {for (final p in places) p.id};
    final store = RecommendStore(
      userName: state.userName,
      taste: state.baseProfile.taste,
      places: places,
      onSave: onSave,
    );
    store._base = state.baseProfile;
    // 같은 가게 기록이 여러 개면 마지막 것만 남긴다.
    final latest = <String, FeedbackEntry>{};
    for (final f in state.feedbackLog.where((f) => known.contains(f.placeId))) {
      latest.remove(f.placeId);
      latest[f.placeId] = f;
    }
    store._feedbackLog.addAll(latest.values);
    store._savedIds.addAll(state.savedPlaceIds.where(known.contains));
    store._recompute();
    return store;
  }

  /// 상태가 바뀔 때마다 호출된다 (기기 저장용). 테스트에서는 비워 둔다.
  final void Function(SavedState state)? onSave;

  String _userName;
  final List<Place> _places;

  /// 온보딩 직후 취향 (피드백을 반영하기 전 기준점).
  TasteProfile _base;

  /// 기준점 + 가게별 마지막 반응으로 계산한 지금 취향.
  late TasteProfile _profile;
  Situation _situation = Situation.basic;
  final List<FeedbackEntry> _feedbackLog = [];
  final Set<String> _savedIds = {};

  /// 마지막 피드백을 되돌리기 위한 직전 기록.
  List<FeedbackEntry>? _logBeforeLastFeedback;

  String get userName => _userName;
  List<Place> get places => List.unmodifiable(_places);
  Situation get situation => _situation;
  Map<String, double> get taste => Map.unmodifiable(_profile.taste);
  TasteProfile get profile => _profile;
  List<FeedbackEntry> get feedbackLog => List.unmodifiable(_feedbackLog);
  bool get canUndo => _logBeforeLastFeedback != null;

  /// 취향 정확도(%).
  int get accuracy =>
      accuracyPercent(_profile.feedbackCount, onboardingSkipped: _profile.onboardingSkipped);

  ({int moreReactions, int targetPercent})? get nextAccuracy =>
      nextAccuracyStep(_profile.feedbackCount, onboardingSkipped: _profile.onboardingSkipped);

  /// 홈 추천 목록 (상위 10곳, 끝에 새로운 발견 최대 2곳).
  List<Recommendation> get recommendations => buildRecommendations(
        _profile.taste,
        _places,
        situation: _situation,
        favoriteCategories: _profile.favoriteCategories,
        reactedCategories: {for (final f in _feedbackLog) f.category},
        importance: _profile.importance,
        placeAdjustments: placeAdjustmentsFrom(_feedbackLog),
      );

  /// 가게 하나의 일치도 (상세 화면용). 홈 목록과 같은 계산을 쓴다.
  Recommendation recommendationFor(Place place) => Recommendation(
        place,
        matchScore(_profile.taste, place,
                situation: _situation,
                favoriteCategories: _profile.favoriteCategories,
                importance: _profile.importance) +
            (placeAdjustmentsFrom(_feedbackLog)[place.id] ?? 0),
      );

  List<String> reasonTagsFor(Place place) =>
      reasonTags(_profile.taste, place, situation: _situation);

  List<String> reasonKeysFor(Place place) =>
      reasonAttributeKeys(_profile.taste, place, situation: _situation);

  /// 이 가게에 남긴 반응 (가게마다 하나).
  Reaction? lastReactionFor(String placeId) {
    for (final f in _feedbackLog) {
      if (f.placeId == placeId) return f.reaction;
    }
    return null;
  }

  bool isSaved(String placeId) => _savedIds.contains(placeId);

  List<Place> get savedPlaces => [
        for (final p in _places)
          if (_savedIds.contains(p.id)) p,
      ];

  /// 상황 칩을 바꾸면 즉시 다시 정렬한다 (PRD 9장 홈).
  void selectSituation(Situation situation) {
    if (_situation == situation) return;
    _situation = situation;
    _changed();
  }

  /// 원탭 피드백을 취향에 반영한다. 가게마다 반응은 하나만 남는다.
  ///
  /// - 처음 반응하면 기록을 더한다.
  /// - 다른 반응을 누르면 이전 반응을 새 반응으로 바꾼다.
  /// - 같은 반응(같은 이유)을 다시 누르면 아무것도 바꾸지 않는다.
  /// 마지막 한 번은 되돌릴 수 있다.
  FeedbackResult sendFeedback(
    Place place,
    Reaction reaction, {
    List<FeedbackReason> reasons = const [],
  }) {
    final kept = reaction == Reaction.meh ? List<FeedbackReason>.of(reasons) : <FeedbackReason>[];
    final index = _feedbackLog.indexWhere((f) => f.placeId == place.id);
    if (index >= 0) {
      final old = _feedbackLog[index];
      if (old.reaction == reaction && listEquals(old.reasons, kept)) {
        return FeedbackResult.unchanged;
      }
    }
    _logBeforeLastFeedback = List.of(_feedbackLog);
    if (index >= 0) _feedbackLog.removeAt(index);
    _feedbackLog.add(FeedbackEntry(
      placeId: place.id,
      category: place.category,
      reaction: reaction,
      situation: _situation,
      timestamp: DateTime.now(),
      reasons: kept,
    ));
    _recompute();
    _changed();
    return index >= 0 ? FeedbackResult.changed : FeedbackResult.added;
  }

  /// 마지막 피드백을 취소한다.
  void undoLastFeedback() {
    final before = _logBeforeLastFeedback;
    if (before == null) return;
    _feedbackLog
      ..clear()
      ..addAll(before);
    _logBeforeLastFeedback = null;
    _recompute();
    _changed();
  }

  /// 기준점 취향에 가게별 반응을 기록 순서대로 반영한다.
  void _recompute() {
    final byId = {for (final p in _places) p.id: p};
    var taste = Map<String, double>.of(_base.taste);
    var importance = Map<String, double>.of(_base.importance);
    for (final f in _feedbackLog) {
      final place = byId[f.placeId];
      if (place == null) continue;
      taste = applyFeedback(taste, place, f.reaction, reasons: f.reasons);
      importance = updateImportance(importance, f.reaction, f.reasons);
    }
    _profile = _base.copyWith(
      taste: taste,
      importance: importance,
      feedbackCount: _feedbackLog.length,
    );
  }

  void toggleSave(String placeId) {
    if (!_savedIds.remove(placeId)) _savedIds.add(placeId);
    _changed();
  }

  /// 온보딩 결과로 새로 시작한다. 이전 피드백·저장 목록은 지운다.
  void completeOnboarding({
    required String userName,
    required Map<String, double> taste,
    List<String> favoriteCategories = const [],
    bool skipped = false,
  }) {
    _userName = userName.trim().isEmpty ? '사용자' : userName.trim();
    _base = TasteProfile(
      taste: Map.of(taste),
      favoriteCategories: favoriteCategories,
      onboardingSkipped: skipped,
    );
    _feedbackLog.clear();
    _savedIds.clear();
    _logBeforeLastFeedback = null;
    _recompute();
    _situation = Situation.basic;
    _changed();
  }

  SavedState toSavedState() => SavedState(
        userName: _userName,
        baseProfile: _base,
        profile: _profile,
        feedbackLog: List.of(_feedbackLog),
        savedPlaceIds: _savedIds.toList(),
      );

  void _changed() {
    notifyListeners();
    onSave?.call(toSavedState());
  }
}
