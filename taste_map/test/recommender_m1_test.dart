// 단위 테스트: 선호 카테고리 가산, 추천 이유 태그, 새로운 발견 슬롯.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:taste_map/data/asset_repository.dart';
import 'package:taste_map/data/sample_data.dart';
import 'package:taste_map/models/place.dart';
import 'package:taste_map/models/situation.dart';
import 'package:taste_map/models/taste_profile.dart';
import 'package:taste_map/services/recommender.dart';

Place sample(String id) => samplePlaces.firstWhere((p) => p.id == id);

void main() {
  group('선호 카테고리 가산', () {
    test('가게 카테고리가 선호 카테고리면 점수가 0.05 오른다', () {
      // Arrange(준비)
      final cafeA = sample('cafe_a');
      final base = matchScore(junkyoTaste, cafeA);

      // Act(실행)
      final withBonus = matchScore(junkyoTaste, cafeA, favoriteCategories: ['카페']);

      // Assert(검증)
      expect(withBonus - base, closeTo(0.05, 1e-9));
    });
  });

  group('추천 이유 태그', () {
    test('준교와 카페 A: 기여도 순서로 작업하기 좋음 · 조용함 · 단맛', () {
      expect(reasonTags(junkyoTaste, sample('cafe_a')), ['작업하기 좋음', '조용함', '단맛']);
    });

    test('자리가 남고 둘 다 저렴하면 가성비를 붙인다 (준교와 브런치 카페 C)', () {
      expect(reasonTags(junkyoTaste, sample('brunch_c')), ['단맛', '가성비']);
    });

    test('가게가 비싸면 가성비를 붙이지 않는다 (준교와 카페 B)', () {
      expect(reasonTags(junkyoTaste, sample('cafe_b')), ['단맛']);
    });

    test('취향이 모두 0.5면 이유가 없다 (화면에는 대체 문구를 보여준다)', () {
      expect(reasonTags(neutralTaste(), sample('cafe_a')), isEmpty);
      expect(kFallbackReason, '취향과 전반적으로 비슷해요');
    });
  });

  group('새로운 발견 슬롯', () {
    final places = parsePlaces(File(kPlacesAsset).readAsStringSync());

    test('반응하지 않은 카테고리 가게 2곳이 목록 끝에 "새로운 발견"으로 들어간다', () {
      // Arrange(준비): 카페·디저트·한식에만 반응해 온 사용자
      const reacted = {'카페', '디저트', '한식'};
      final ranked = rankPlaces(junkyoTaste, places, situation: Situation.study);

      // Act(실행)
      final list = buildRecommendations(junkyoTaste, places,
          situation: Situation.study, reactedCategories: reacted);

      // Assert(검증)
      expect(list, hasLength(10));
      expect(list.take(8).map((r) => r.place.id), ranked.take(8).map((r) => r.place.id));
      final discoveries = list.skip(8).toList();
      expect(discoveries.every((r) => r.isDiscovery), isTrue);
      expect(discoveries.every((r) => !reacted.contains(r.place.category)), isTrue);
      expect(discoveries.map((r) => r.place.category).toSet(), hasLength(2));
    });

    test('모든 카테고리에 반응했다면 바꾸지 않고 상위 10곳을 그대로 보여준다', () {
      // Arrange(준비)
      final all = places.map((p) => p.category).toSet();

      // Act(실행)
      final list = buildRecommendations(junkyoTaste, places, reactedCategories: all);

      // Assert(검증)
      expect(list.any((r) => r.isDiscovery), isFalse);
      expect(list.map((r) => r.place.id),
          rankPlaces(junkyoTaste, places).take(10).map((r) => r.place.id));
    });

    test('가게가 10곳 이하면 전체 순위를 그대로 돌려준다', () {
      final list = buildRecommendations(junkyoTaste, samplePlaces);
      expect(list.map((r) => r.place.name), ['브런치 카페 C', '카페 A', '카페 B']);
    });
  });
}
