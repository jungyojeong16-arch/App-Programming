/// 취향과 가게를 표현하는 12개 특성. 값은 모두 0.0~1.0이다.
const List<String> kAttributeKeys = [
  'spicy', 'sweet', 'salty', 'novel', 'light', 'quiet',
  'aesthetic', 'solo', 'work', 'price', 'portion', 'noWait',
];

/// 추천 대상 가게.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.distanceKm,
    required this.walkMinutes,
    required this.attributes,
  });

  final String id;
  final String name;
  final String category;
  final double distanceKm;
  final int walkMinutes;

  /// 12개 특성 점수 (kAttributeKeys 참고).
  final Map<String, double> attributes;
}
