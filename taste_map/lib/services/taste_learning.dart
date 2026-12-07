import '../models/feedback_entry.dart';
import '../models/place.dart';
import '../models/taste_profile.dart';
import '../models/worldcup_candidate.dart';

/// 월드컵 선택으로 만든 취향: 고른 후보의 특성을 라운드 가중치로 가중 평균한다.
/// 우승 후보는 kWorldcupWinnerWeight만큼 한 번 더 반영한다.
Map<String, double>? tasteFromWorldcup(List<WorldcupPick> picks, {WorldcupCandidate? winner}) {
  final weighted = <(Map<String, double>, double)>[
    for (final p in picks) (p.candidate.attributes, p.round.weight.toDouble()),
    if (winner != null) (winner.attributes, kWorldcupWinnerWeight.toDouble()),
  ];
  return _weightedMean(weighted);
}

/// 아는 가게들의 특성 평균.
Map<String, double>? tasteFromPlaces(List<Place> places) =>
    _weightedMean([for (final p in places) (p.attributes, 1.0)]);

/// 아는 가게들의 카테고리 = 선호 카테고리 (중복 제거, 고른 순서 유지).
List<String> favoriteCategoriesFrom(List<Place> places) =>
    places.map((p) => p.category).toSet().toList();

/// 온보딩 결과로 첫 취향을 만든다.
/// 둘 다 있으면 반씩 섞고, 하나만 있으면 그것을, 둘 다 없으면 모두 0.5.
Map<String, double> initialTaste({
  Map<String, double>? worldcupTaste,
  Map<String, double>? placesTaste,
}) {
  if (worldcupTaste != null && placesTaste != null) {
    return {
      for (final k in kAttributeKeys) k: 0.5 * worldcupTaste[k]! + 0.5 * placesTaste[k]!,
    };
  }
  return Map.of(worldcupTaste ?? placesTaste ?? neutralTaste());
}

/// 원탭 피드백으로 취향을 갱신한다. 결과는 0~1로 자른다.
///
/// 모든 특성: u ← u + rate × (p − u)  (😍 0.10, 🙂 0.03, 😕 −0.05)
/// 😕에서 이유로 고른 특성: u ← u − 0.20 × (p − u)
Map<String, double> applyFeedback(
  Map<String, double> taste,
  Place place,
  Reaction reaction, {
  List<FeedbackReason> reasons = const [],
}) {
  final reasonKeys = reaction == Reaction.meh
      ? {for (final r in reasons) ...r.attributes}
      : const <String>{};
  return {
    for (final k in kAttributeKeys)
      k: _clamp01(_update(
        taste[k] ?? 0.5,
        place.attributes[k] ?? 0.5,
        reasonKeys.contains(k) ? -kReasonRate : reaction.rate,
      )),
  };
}

/// 피드백 이유 한 번에 올라가는 특성 중요도와 그 최댓값.
const double kReasonImportanceStep = 0.5;
const double kMaxImportance = 3.0;

/// 😕 이유로 고른 특성의 중요도를 올린다 (기본 1.0, 한 번에 +0.5, 최대 3.0).
///
/// 일치도는 코사인 유사도라서 취향 "값"만 바꾸면 효과가 묻힌다(0.9 → 1.0으로 올려도 순위가 거의 그대로).
/// 그래서 "이 특성을 중요하게 본다"는 신호를 가중치로 따로 반영한다.
Map<String, double> updateImportance(
  Map<String, double> importance,
  Reaction reaction,
  List<FeedbackReason> reasons,
) {
  if (reaction != Reaction.meh || reasons.isEmpty) return Map.of(importance);
  final result = Map.of(importance);
  for (final key in {for (final r in reasons) ...r.attributes}) {
    final next = (result[key] ?? 1.0) + kReasonImportanceStep;
    result[key] = next > kMaxImportance ? kMaxImportance : next;
  }
  return result;
}

/// 가게에 직접 남긴 반응에 따른 점수 조정: 😕 −0.10, 😍 +0.03, 🙂 0.
/// 같은 가게에 여러 번 반응하면 마지막 반응만 쓴다.
const Map<Reaction, double> kReactionAdjustment = {
  Reaction.love: 0.03,
  Reaction.okay: 0.0,
  Reaction.meh: -0.10,
};

Map<String, double> placeAdjustmentsFrom(List<FeedbackEntry> log) => {
      for (final f in log) f.placeId: kReactionAdjustment[f.reaction]!,
    };

/// 취향 정확도(%) = min(95, 시작값 + 3 × 피드백 수). 시작값은 60, 온보딩을 건너뛰었다면 40.
int accuracyPercent(int feedbackCount, {bool onboardingSkipped = false}) {
  final base = onboardingSkipped ? 40 : 60;
  final value = base + 3 * feedbackCount;
  return value > 95 ? 95 : value;
}

/// "N번만 더 반응하면 M%가 돼요" 안내. 다음 5% 단위를 목표로 한다. 95%면 null.
({int moreReactions, int targetPercent})? nextAccuracyStep(
  int feedbackCount, {
  bool onboardingSkipped = false,
}) {
  final now = accuracyPercent(feedbackCount, onboardingSkipped: onboardingSkipped);
  if (now >= 95) return null;
  final target = ((now ~/ 5) + 1) * 5;
  var more = 0;
  while (accuracyPercent(feedbackCount + more, onboardingSkipped: onboardingSkipped) < target) {
    more++;
  }
  return (moreReactions: more, targetPercent: target);
}

double _update(double u, double p, double rate) => u + rate * (p - u);

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

Map<String, double>? _weightedMean(List<(Map<String, double>, double)> items) {
  final total = items.fold<double>(0, (sum, item) => sum + item.$2);
  if (items.isEmpty || total == 0) return null;
  return {
    for (final k in kAttributeKeys)
      k: items.fold<double>(0, (sum, item) => sum + item.$1[k]! * item.$2) / total,
  };
}
