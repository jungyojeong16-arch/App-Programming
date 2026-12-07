// 단위 테스트: 앱에 내장한 JSON 데이터가 규칙에 맞는지 확인한다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:taste_map/data/asset_repository.dart';
import 'package:taste_map/data/sample_data.dart';
import 'package:taste_map/models/place.dart';
import 'package:taste_map/theme/app_theme.dart';

void main() {
  final places = parsePlaces(File(kPlacesAsset).readAsStringSync());
  final candidates = parseWorldcup(File(kWorldcupAsset).readAsStringSync());

  test('가게는 20곳이고 id가 겹치지 않는다', () {
    expect(places, hasLength(20));
    expect(places.map((p) => p.id).toSet(), hasLength(20));
  });

  test('모든 가게 카테고리에 그라데이션이 정해져 있다', () {
    for (final p in places) {
      expect(kCategoryGradients.containsKey(p.category), isTrue, reason: p.name);
    }
  });

  test('테스트용 가게 3곳(카페 A·B, 브런치 카페 C)은 앱 데이터와 특성 값이 같다', () {
    for (final sample in samplePlaces) {
      final real = places.firstWhere((p) => p.id == sample.id);
      expect(real.name, sample.name);
      expect(real.category, sample.category);
      expect(real.distanceKm, sample.distanceKm);
      expect(real.attributes, sample.attributes);
    }
  });

  test('취향 월드컵 후보는 16개이고 12개 특성을 모두 가진다', () {
    expect(candidates, hasLength(16));
    for (final c in candidates) {
      expect(c.attributes.keys.toSet(), kAttributeKeys.toSet(), reason: c.title);
    }
  });

  test('특성 값이 0~1을 벗어나면 읽기를 거부한다', () {
    // Arrange(준비): quiet 값이 1.5인 가게 JSON
    const broken = '[{"id":"x","name":"x","category":"카페","distanceKm":1,"walkMinutes":1,'
        '"attributes":{"spicy":0,"sweet":0,"salty":0,"novel":0,"light":0,"quiet":1.5,'
        '"aesthetic":0,"solo":0,"work":0,"price":0,"portion":0,"noWait":0}}]';

    // Act + Assert(실행·검증): FormatException
    expect(() => parsePlaces(broken), throwsFormatException);
  });
}
