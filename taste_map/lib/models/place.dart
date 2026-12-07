/// 취향과 가게를 표현하는 12개 특성. 값은 모두 0.0~1.0이다.
const List<String> kAttributeKeys = [
  'spicy', 'sweet', 'salty', 'novel', 'light', 'quiet',
  'aesthetic', 'solo', 'work', 'price', 'portion', 'noWait',
];

/// 맛과 관련된 특성 ("맛이 안 맞았어요" 피드백이 바꾸는 범위).
const List<String> kTasteAttributeKeys = ['spicy', 'sweet', 'salty', 'novel', 'light'];

/// 특성의 화면 이름.
const Map<String, String> kAttributeLabels = {
  'spicy': '매운맛',
  'sweet': '단맛',
  'salty': '간 세기',
  'novel': '새로운 음식',
  'light': '담백한 메뉴',
  'quiet': '조용함',
  'aesthetic': '감성 인테리어',
  'solo': '혼밥 편함',
  'work': '작업하기 좋음',
  'price': '가격 부담',
  'portion': '넉넉한 양',
  'noWait': '웨이팅 없음',
};

/// 가게의 대표 메뉴.
class MenuItem {
  const MenuItem(this.name, this.price);

  factory MenuItem.fromJson(Map<String, dynamic> json) =>
      MenuItem(json['name'] as String, (json['price'] as num).toInt());

  final String name;
  final int price;
}

/// 추천 대상 가게.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.distanceKm,
    required this.walkMinutes,
    required this.attributes,
    this.emoji = '',
    this.priceExample = '',
    this.hours = '',
    this.menus = const [],
  });

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        distanceKm: (json['distanceKm'] as num).toDouble(),
        walkMinutes: (json['walkMinutes'] as num).toInt(),
        attributes: readAttributes(json['attributes'] as Map<String, dynamic>),
        emoji: json['emoji'] as String? ?? '',
        priceExample: json['priceExample'] as String? ?? '',
        hours: json['hours'] as String? ?? '',
        menus: [
          for (final m in (json['menus'] as List<dynamic>? ?? const []))
            MenuItem.fromJson(m as Map<String, dynamic>),
        ],
      );

  final String id;
  final String name;
  final String category;
  final double distanceKm;
  final int walkMinutes;

  /// 12개 특성 점수 (kAttributeKeys 참고).
  final Map<String, double> attributes;

  /// 사진 대신 보여줄 이모지.
  final String emoji;

  /// 대표 가격 문구. 예: "아메리카노 3,000원"
  final String priceExample;

  /// 영업시간. 예: "09:00-22:00"
  final String hours;

  final List<MenuItem> menus;
}

/// JSON의 특성 값을 읽는다. 12개가 모두 있어야 하고 0~1 범위여야 한다.
Map<String, double> readAttributes(Map<String, dynamic> json) {
  final result = <String, double>{};
  for (final key in kAttributeKeys) {
    final value = json[key];
    if (value is! num) {
      throw FormatException('특성 "$key" 값이 없습니다');
    }
    final v = value.toDouble();
    if (v < 0 || v > 1) {
      throw FormatException('특성 "$key" 값 $v 이(가) 0~1 범위를 벗어났습니다');
    }
    result[key] = v;
  }
  return result;
}
