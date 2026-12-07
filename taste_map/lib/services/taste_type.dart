import '../models/place.dart';

/// 취향 유형 결과 카드에 보여줄 이름과 이모지.
class TasteType {
  const TasteType(this.name, this.emoji, this.topAttributes);

  final String name;
  final String emoji;

  /// 유형을 정한 상위 특성 2개.
  final List<String> topAttributes;
}

const Map<String, String> _typeEmoji = {
  'quiet': '📚', 'sweet': '🍰', 'spicy': '🌶️', 'aesthetic': '🌸', 'solo': '🍚', 'noWait': '⚡',
  'novel': '🧭', 'work': '💻', 'portion': '🍖', 'light': '🥗', 'salty': '🧂',
};

/// 두 특성 조합별 유형 이름 (순서 상관없음).
const Map<String, String> _pairNames = {
  'quiet+sweet': '조용한 디저트 탐험가',
  'quiet+work': '집중하는 카공러',
  'aesthetic+sweet': '감성 디저트 헌터',
  'portion+spicy': '화끈한 대식가',
  'noWait+solo': '빠른 혼밥 마스터',
};

/// 가장 높은 특성 2개로 유형을 정한다. price는 "선호"가 아니라 "허용 범위"라서 제외한다.
TasteType tasteTypeOf(Map<String, double> taste) {
  final keys = kAttributeKeys.where((k) => k != 'price').toList()
    ..sort((a, b) {
      final diff = (taste[b] ?? 0.5).compareTo(taste[a] ?? 0.5);
      // 값이 같으면 kAttributeKeys 순서를 따른다 (결과가 항상 같도록).
      return diff != 0 ? diff : kAttributeKeys.indexOf(a).compareTo(kAttributeKeys.indexOf(b));
    });
  final first = keys[0], second = keys[1];
  final emoji = _typeEmoji[first] ?? '🍽️';
  final pair = ([first, second]..sort()).join('+');

  final String name;
  if (_pairNames.containsKey(pair)) {
    name = _pairNames[pair]!;
  } else if (first == 'novel') {
    name = '새로운 맛 탐험가';
  } else {
    final label = kAttributeLabels[first]!;
    name = '$label${_objectParticle(label)} 좋아하는 미식가';
  }
  return TasteType(name, emoji, [first, second]);
}

/// 받침이 있으면 "을", 없으면 "를".
String _objectParticle(String word) {
  final last = word.codeUnitAt(word.length - 1);
  if (last < 0xAC00 || last > 0xD7A3) return '을(를)';
  return (last - 0xAC00) % 28 == 0 ? '를' : '을';
}
