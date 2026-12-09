import 'package:flutter/foundation.dart';

import '../data/local_storage.dart';
import '../models/feedback_entry.dart';
import '../models/place.dart';
import '../models/situation.dart';
import '../models/taste_profile.dart';
import '../services/recommender.dart';
import '../services/taste_learning.dart';

/// 앱 상태: 사용자 취향, 선택한 상황, 피드백 기록, 저장한 가게.
class RecommendStore extends ChangeNotifier {
  RecommendStore({
    required this._userName,
    required Map<String, double> taste,
    required this._places,
    List<String> favoriteCategories = const [],
    this.onSave,
  }) : _profile = TasteProfile(taste: Map.of(taste), favoriteCategories: favoriteCategories);

  /// 저장된 상태에서 다시 시작한다.
  factory RecommendStore.restore(
    SavedState state, {
    required List<Place> places,
    void Function(SavedState state)? onSave,
  }) {
    final known = {for (final p in places) p.id};
    final store = RecommendStore(
      userName: state.userName,
      taste: state.profile.taste,
      places: places,
      onSave: onSave,
    );
    store._profile = state.profile;
    store._feedbackLog.addAll(state.feedbackLog.where((f) => known.contains(f.placeId)));
    store._savedIds.addAll(state.savedPlaceIds.where(known.contains));
    return store;
  }

  /// 상태가 바뀔 때마다 호출된다 (기기 저장용). 테스트에서는 비워 둔다.
  final void Function(SavedState state)? onSave;

  String _userName;
  final List<Place> _places;
  TasteProfile _profile;
  Situation _situation = Situation.basic;
  final List<FeedbackEntry> _feedbackLog = [];
  final Set<String> _savedIds = {};

  /// 마지막 피드백을 되돌리기 위한 직전 상태.
  TasteProfile? _profileBeforeLastFeedback;

  String get userName => _userName;
  List<Place> get places => List.unmodifiable(_places);
  Situation get situation => _situation;
  Map<String, double> get taste => Map.unmodifiable(_profile.taste);
  TasteProfile get profile => _profile;
  List<FeedbackEntry> get feedbackLog => List.unmodifiable(_feedbackLog);
  bool get canUndo => _profileBeforeLastFeedback != null;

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

  /// 이 가게에 마지막으로 남긴 반응.
  Reaction? lastReactionFor(String placeId) {
    for (final f in _feedbackLog.reversed) {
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

  /// 원탭 피드백을 취향에 반영한다. 마지막 한 번은 되돌릴 수 있다.
  void sendFeedback(Place place, Reaction reaction, {List<FeedbackReason> reasons = const []}) {
    _profileBeforeLastFeedback = _profile;
    _profile = _profile.copyWith(
      taste: applyFeedback(_profile.taste, place, reaction, reasons: reasons),
      importance: updateImportance(_profile.importance, reaction, reasons),
      feedbackCount: _profile.feedbackCount + 1,
    );
    _feedbackLog.add(FeedbackEntry(
      placeId: place.id,
      category: place.category,
      reaction: reaction,
      situation: _situation,
      timestamp: DateTime.now(),
      reasons: reaction == Reaction.meh ? reasons : const [],
    ));
    _changed();
  }

  /// 마지막 피드백을 취소한다.
  void undoLastFeedback() {
    final before = _profileBeforeLastFeedback;
    if (before == null) return;
    _profile = before;
    _profileBeforeLastFeedback = null;
    if (_feedbackLog.isNotEmpty) _feedbackLog.removeLast();
    _changed();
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
    _profile = TasteProfile(
      taste: Map.of(taste),
      favoriteCategories: favoriteCategories,
      onboardingSkipped: skipped,
    );
    _feedbackLog.clear();
    _savedIds.clear();
    _profileBeforeLastFeedback = null;
    _situation = Situation.basic;
    _changed();
  }

  SavedState toSavedState() => SavedState(
        userName: _userName,
        profile: _profile,
        feedbackLog: List.of(_feedbackLog),
        savedPlaceIds: _savedIds.toList(),
      );

  void _changed() {
    notifyListeners();
    onSave?.call(toSavedState());
  }
}
