/// 홈 화면 상황 칩. 상황마다 더 중요하게 볼 특성의 가중치가 다르다 (PRD 7-2).
enum Situation {
  basic('기본', '취향에 맞는', {}),
  solo('혼밥', '혼밥하기 좋은', {'solo': 2.0, 'noWait': 2.0, 'aesthetic': 0.5}),
  study('공부·작업', '공부하기 좋은', {'quiet': 2.0, 'work': 2.0, 'portion': 0.5}),
  date('데이트', '데이트하기 좋은', {'aesthetic': 2.0, 'quiet': 2.0, 'solo': 0.5}),
  group('모임', '모임하기 좋은', {'portion': 2.0, 'price': 2.0, 'quiet': 0.5, 'solo': 0.5});

  const Situation(this.label, this.phrase, this.weights);

  /// 칩에 보이는 이름.
  final String label;

  /// 인사 문구에 들어가는 말. 예: "지금 공부하기 좋은 곳이에요".
  final String phrase;

  /// 특성별 가중치. 없는 특성은 1.0.
  final Map<String, double> weights;
}
