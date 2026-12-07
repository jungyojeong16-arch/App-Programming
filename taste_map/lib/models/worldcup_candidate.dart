import 'place.dart';

/// 취향 월드컵 후보 (assets/worldcup.json).
class WorldcupCandidate {
  const WorldcupCandidate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.attributes,
  });

  factory WorldcupCandidate.fromJson(Map<String, dynamic> json) => WorldcupCandidate(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        emoji: json['emoji'] as String,
        attributes: readAttributes(json['attributes'] as Map<String, dynamic>),
      );

  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final Map<String, double> attributes;
}

/// 월드컵 라운드. 늦은 라운드의 선택일수록 취향을 더 잘 드러내므로 가중치가 크다.
enum WorldcupRound {
  roundOf16(1, '16강'),
  quarterFinal(2, '8강'),
  semiFinal(3, '4강'),
  finalRound(4, '결승');

  const WorldcupRound(this.weight, this.label);

  final int weight;
  final String label;
}

/// 월드컵 우승 후보에 한 번 더 더하는 가중치.
const int kWorldcupWinnerWeight = 5;

/// 월드컵에서 한 번 고른 기록.
class WorldcupPick {
  const WorldcupPick(this.candidate, this.round);

  final WorldcupCandidate candidate;
  final WorldcupRound round;
}
