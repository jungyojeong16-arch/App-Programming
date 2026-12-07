import 'place.dart';
import 'situation.dart';

/// 원탭 피드백 반응. rate는 취향을 가게 쪽으로 옮기는 비율(음수면 멀어짐).
enum Reaction {
  love('😍', '최고', 0.10),
  okay('🙂', '괜찮음', 0.03),
  meh('😕', '별로', -0.05);

  const Reaction(this.emoji, this.label, this.rate);

  final String emoji;
  final String label;
  final double rate;
}

/// 😕를 눌렀을 때 고를 수 있는 이유와, 이유가 가리키는 특성.
enum FeedbackReason {
  noisy('시끄러웠어요', ['quiet']),
  expensive('비쌌어요', ['price']),
  smallPortion('양이 적었어요', ['portion']),
  tasteMismatch('맛이 안 맞았어요', kTasteAttributeKeys),
  longWait('웨이팅이 길었어요', ['noWait']);

  const FeedbackReason(this.label, this.attributes);

  final String label;
  final List<String> attributes;
}

/// 이유로 고른 특성에 쓰는 비율 (Reaction.meh의 0.05 대신).
const double kReasonRate = 0.20;

/// 피드백 한 건의 기록. 기기에 저장된다.
class FeedbackEntry {
  const FeedbackEntry({
    required this.placeId,
    required this.category,
    required this.reaction,
    required this.situation,
    required this.timestamp,
    this.reasons = const [],
  });

  factory FeedbackEntry.fromJson(Map<String, dynamic> json) => FeedbackEntry(
        placeId: json['placeId'] as String,
        category: json['category'] as String,
        reaction: Reaction.values.byName(json['reaction'] as String),
        situation: Situation.values.byName(json['situation'] as String),
        timestamp: DateTime.parse(json['timestamp'] as String),
        reasons: [
          for (final r in (json['reasons'] as List<dynamic>? ?? const []))
            FeedbackReason.values.byName(r as String),
        ],
      );

  final String placeId;

  /// 반응한 가게의 카테고리 (새로운 발견 슬롯 계산에 쓴다).
  final String category;
  final Reaction reaction;
  final Situation situation;
  final DateTime timestamp;
  final List<FeedbackReason> reasons;

  Map<String, dynamic> toJson() => {
        'placeId': placeId,
        'category': category,
        'reaction': reaction.name,
        'situation': situation.name,
        'timestamp': timestamp.toIso8601String(),
        'reasons': [for (final r in reasons) r.name],
      };
}
