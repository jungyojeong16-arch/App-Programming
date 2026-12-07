import 'dart:math';

import '../models/place.dart';
import '../models/situation.dart';

/// 거리 1km당 감점 (PRD 7-1).
const double kDistancePenaltyPerKm = 0.05;

/// 선호 카테고리 가산점.
const double kFavoriteCategoryBonus = 0.05;

/// 추천 목록 길이.
const int kRecommendationCount = 10;

/// 새로운 발견 슬롯 최대 개수.
const int kDiscoverySlots = 2;

/// 이유 태그 최대 개수와, 이유가 되려면 넘어야 하는 값.
const int kMaxReasonTags = 3;
const double kReasonThreshold = 0.6;

/// 이유가 하나도 없을 때 보여줄 문구.
const String kFallbackReason = '취향과 전반적으로 비슷해요';

/// 특성별 이유 태그 이름. price는 이유 태그로 쓰지 않는다(가성비 규칙은 따로).
const Map<String, String> kReasonTagLabels = {
  'quiet': '조용함',
  'work': '작업하기 좋음',
  'sweet': '단맛',
  'spicy': '매운맛',
  'aesthetic': '감성 인테리어',
  'solo': '혼밥 편함',
  'portion': '넉넉한 양',
  'noWait': '웨이팅 없음',
  'light': '담백함',
  'novel': '새로운 맛',
  'salty': '간이 센 편',
};
const String kValueTag = '가성비';

/// 추천 결과 한 줄.
class Recommendation {
  const Recommendation(this.place, this.score, {this.isDiscovery = false});

  final Place place;
  final double score;

  /// 평소 반응하지 않은 카테고리에서 일부러 섞은 추천인지.
  final bool isDiscovery;

  /// 화면에 보이는 일치도(%).
  int get matchPercent => (score.clamp(0.0, 1.0) * 100).round();
}

/// 사용자 취향과 가게 특성의 일치도.
/// 가중 코사인 유사도에서 거리 감점을 빼고, 선호 카테고리면 가산한다.
/// 광고·평균 별점·리뷰 수는 어떤 형태로도 쓰지 않는다.
double matchScore(
  Map<String, double> taste,
  Place place, {
  Situation situation = Situation.basic,
  List<String> favoriteCategories = const [],
  Map<String, double> importance = const {},
}) {
  double dot = 0, tasteNorm = 0, placeNorm = 0;
  for (final key in kAttributeKeys) {
    // 상황 가중치 × 사용자가 피드백 이유로 알려 준 특성 중요도
    final w = (situation.weights[key] ?? 1.0) * (importance[key] ?? 1.0);
    final u = taste[key] ?? 0.5;
    final p = place.attributes[key] ?? 0.5;
    dot += w * u * p;
    tasteNorm += w * u * u;
    placeNorm += w * p * p;
  }
  final cosine =
      (tasteNorm == 0 || placeNorm == 0) ? 0.0 : dot / (sqrt(tasteNorm) * sqrt(placeNorm));
  final bonus = favoriteCategories.contains(place.category) ? kFavoriteCategoryBonus : 0.0;
  return cosine - kDistancePenaltyPerKm * place.distanceKm + bonus;
}

/// 일치도가 높은 순서로 정렬한 전체 목록.
List<Recommendation> rankPlaces(
  Map<String, double> taste,
  List<Place> places, {
  Situation situation = Situation.basic,
  List<String> favoriteCategories = const [],
  Map<String, double> importance = const {},
  Map<String, double> placeAdjustments = const {},
}) {
  final list = [
    for (final p in places)
      Recommendation(
        p,
        matchScore(taste, p,
                situation: situation,
                favoriteCategories: favoriteCategories,
                importance: importance) +
            (placeAdjustments[p.id] ?? 0),
      ),
  ];
  list.sort((a, b) => b.score.compareTo(a.score));
  return list;
}

/// 홈 화면용 추천 목록: 상위 10곳 중 마지막 1~2곳을 "새로운 발견"으로 바꾼다.
///
/// 새로운 발견 = 사용자가 한 번도 반응하지 않은 카테고리의 가게 중 일치도가 가장 높은 곳.
/// 해당 가게가 없으면 바꾸지 않는다.
List<Recommendation> buildRecommendations(
  Map<String, double> taste,
  List<Place> places, {
  Situation situation = Situation.basic,
  List<String> favoriteCategories = const [],
  Set<String> reactedCategories = const {},
  Map<String, double> importance = const {},
  Map<String, double> placeAdjustments = const {},
  int count = kRecommendationCount,
  int discoverySlots = kDiscoverySlots,
}) {
  final ranked = rankPlaces(taste, places,
      situation: situation,
      favoriteCategories: favoriteCategories,
      importance: importance,
      placeAdjustments: placeAdjustments);
  if (ranked.length <= count) {
    // 가게가 목록 길이보다 적으면 바꿀 자리가 없다.
    return ranked;
  }
  final keep = ranked.take(count - discoverySlots).toList();
  final keptIds = {for (final r in keep) r.place.id};

  final discoveries = <Recommendation>[];
  final usedCategories = <String>{};
  for (final r in ranked) {
    if (discoveries.length == discoverySlots) break;
    final category = r.place.category;
    if (keptIds.contains(r.place.id) ||
        reactedCategories.contains(category) ||
        usedCategories.contains(category)) {
      continue;
    }
    discoveries.add(Recommendation(r.place, r.score, isDiscovery: true));
    usedCategories.add(category);
  }

  // 새로운 발견이 모자라면 원래 순위로 채운다.
  final usedIds = {...keptIds, for (final d in discoveries) d.place.id};
  final fillers = ranked
      .where((r) => !usedIds.contains(r.place.id))
      .take(discoverySlots - discoveries.length);

  return [...keep, ...fillers, ...discoveries];
}

/// 추천 이유 태그 (최대 3개).
///
/// 기여도 w·u·p가 큰 특성 순서로, 취향(u)과 가게(p)가 모두 0.6 이상인 특성만 이유가 된다.
/// 사용자와 가게의 price가 모두 0.3 이하이면, 자리가 남을 때 "가성비"를 붙인다.
List<String> reasonTags(
  Map<String, double> taste,
  Place place, {
  Situation situation = Situation.basic,
}) {
  final tags = [
    for (final key in reasonAttributeKeys(taste, place, situation: situation))
      kReasonTagLabels[key]!,
  ];

  final userPrice = taste['price'] ?? 0.5;
  final placePrice = place.attributes['price'] ?? 0.5;
  if (userPrice <= 0.3 && placePrice <= 0.3 && tags.length < kMaxReasonTags) {
    tags.add(kValueTag);
  }
  return tags;
}

/// 이유가 되는 특성 키 (기여도 w·u·p 큰 순서, 최대 3개). 상세 화면의 이유 막대에 쓴다.
List<String> reasonAttributeKeys(
  Map<String, double> taste,
  Place place, {
  Situation situation = Situation.basic,
}) {
  final candidates = <MapEntry<String, double>>[];
  for (final key in kReasonTagLabels.keys) {
    final u = taste[key] ?? 0.5;
    final p = place.attributes[key] ?? 0.5;
    if (u >= kReasonThreshold && p >= kReasonThreshold) {
      final w = situation.weights[key] ?? 1.0;
      candidates.add(MapEntry(key, w * u * p));
    }
  }
  candidates.sort((a, b) => b.value.compareTo(a.value));
  return [for (final c in candidates.take(kMaxReasonTags)) c.key];
}
