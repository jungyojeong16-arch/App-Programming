import 'dart:math';

import '../models/place.dart';
import '../models/situation.dart';

/// 거리 1km당 감점 (PRD 7-1).
const double kDistancePenaltyPerKm = 0.05;

/// 추천 결과 한 줄.
class Recommendation {
  const Recommendation(this.place, this.score);

  final Place place;
  final double score;

  /// 화면에 보이는 일치도(%).
  int get matchPercent => (score.clamp(0.0, 1.0) * 100).round();
}

/// 사용자 취향과 가게 특성의 일치도.
/// 가중 코사인 유사도에서 거리 감점을 뺀다. 광고·평균 별점은 쓰지 않는다.
double matchScore(
  Map<String, double> taste,
  Place place, {
  Situation situation = Situation.basic,
}) {
  double dot = 0, tasteNorm = 0, placeNorm = 0;
  for (final key in kAttributeKeys) {
    final w = situation.weights[key] ?? 1.0;
    final u = taste[key] ?? 0.5;
    final p = place.attributes[key] ?? 0.5;
    dot += w * u * p;
    tasteNorm += w * u * u;
    placeNorm += w * p * p;
  }
  if (tasteNorm == 0 || placeNorm == 0) return 0;
  final cosine = dot / (sqrt(tasteNorm) * sqrt(placeNorm));
  return cosine - kDistancePenaltyPerKm * place.distanceKm;
}

/// 일치도가 높은 순서로 정렬한 추천 목록.
List<Recommendation> rankPlaces(
  Map<String, double> taste,
  List<Place> places, {
  Situation situation = Situation.basic,
}) {
  final list = [
    for (final p in places) Recommendation(p, matchScore(taste, p, situation: situation)),
  ];
  list.sort((a, b) => b.score.compareTo(a.score));
  return list;
}
