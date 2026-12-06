// 단위 테스트: 화면 없이 추천 계산 함수(rankPlaces)만 확인한다.
import 'package:flutter_test/flutter_test.dart';
import 'package:taste_map/data/sample_data.dart';
import 'package:taste_map/models/situation.dart';
import 'package:taste_map/services/recommender.dart';

void main() {
  test('상황을 공부·작업으로 바꾸면 1위가 브런치 카페 C에서 카페 A로 바뀐다', () {
    // Arrange(준비): 준교의 취향, 가게 3곳, 기본 상황 순위
    const taste = junkyoTaste;
    const places = samplePlaces;
    final before = rankPlaces(taste, places, situation: Situation.basic);
    expect(before.first.place.name, '브런치 카페 C');

    // Act(실행): 상황을 공부·작업으로 바꿔 다시 계산
    final after = rankPlaces(taste, places, situation: Situation.study);

    // Assert(검증): 1위가 카페 A로 바뀌고, 일치도는 88%
    expect(after.first.place.name, '카페 A');
    expect(after.first.matchPercent, 88);
    expect(after.map((r) => r.place.name), ['카페 A', '브런치 카페 C', '카페 B']);
  });

  test('광고나 별점이 아닌 취향만으로 순위가 정해진다: 가까운 카페 B도 취향이 안 맞으면 3위', () {
    // Arrange(준비)
    const taste = junkyoTaste;

    // Act(실행)
    final ranked = rankPlaces(taste, samplePlaces, situation: Situation.study);

    // Assert(검증): 카페 B(0.3km)가 카페 A(0.8km)보다 가깝지만 꼴찌
    expect(ranked.last.place.name, '카페 B');
  });
}
