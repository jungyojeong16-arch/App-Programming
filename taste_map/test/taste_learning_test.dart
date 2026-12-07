// 단위 테스트: 초기 취향, 원탭 피드백 학습, 취향 정확도, 취향 유형, 저장 형식.
import 'package:flutter_test/flutter_test.dart';
import 'package:taste_map/data/sample_data.dart';
import 'package:taste_map/models/feedback_entry.dart';
import 'package:taste_map/models/place.dart';
import 'package:taste_map/models/situation.dart';
import 'package:taste_map/models/taste_profile.dart';
import 'package:taste_map/models/worldcup_candidate.dart';
import 'package:taste_map/services/taste_learning.dart';
import 'package:taste_map/services/taste_type.dart';

Map<String, double> attrs(Map<String, double> overrides) => {...neutralTaste(), ...overrides};

Place placeWith(Map<String, double> overrides, {String category = '카페'}) => Place(
      id: 'p',
      name: '테스트 가게',
      category: category,
      distanceKm: 0,
      walkMinutes: 0,
      attributes: attrs(overrides),
    );

WorldcupCandidate candidate(String id, Map<String, double> overrides) => WorldcupCandidate(
    id: id, title: id, subtitle: '', emoji: '', attributes: attrs(overrides));

void main() {
  group('원탭 피드백 학습', () {
    test('😍: 취향이 가게 쪽으로 10% 이동한다 (감성 0.30 → 0.36)', () {
      // Arrange(준비)
      final taste = attrs({'aesthetic': 0.3});
      final cafe = placeWith({'aesthetic': 0.9});

      // Act(실행)
      final updated = applyFeedback(taste, cafe, Reaction.love);

      // Assert(검증)
      expect(updated['aesthetic'], closeTo(0.36, 1e-9));
    });

    test('🙂: 3%만 이동한다', () {
      final updated = applyFeedback(attrs({'sweet': 0.5}), placeWith({'sweet': 1.0}), Reaction.okay);
      expect(updated['sweet'], closeTo(0.515, 1e-9));
    });

    test('😕 + 시끄러웠어요: 조용함은 0.20 비율로 멀어지고 0~1로 잘린다, 나머지는 0.05', () {
      // Arrange(준비): 준교와 카페 B
      final cafeB = samplePlaces.firstWhere((p) => p.id == 'cafe_b');

      // Act(실행)
      final updated = applyFeedback(junkyoTaste, cafeB, Reaction.meh,
          reasons: [FeedbackReason.noisy]);

      // Assert(검증): 0.9 − 0.2 × (0.2 − 0.9) = 1.04 → 1.0
      expect(updated['quiet'], 1.0);
      // 가격: 0.2 − 0.05 × (0.7 − 0.2) = 0.175
      expect(updated['price'], closeTo(0.175, 1e-9));
    });

    test('😕 + 맛이 안 맞았어요: 맛 특성 5개만 0.20 비율로 바뀌고, 0 아래로 내려가지 않는다', () {
      // Arrange(준비)
      final taste = attrs({'spicy': 0.1, 'quiet': 0.5});
      final mala = placeWith({'spicy': 1.0, 'quiet': 1.0});

      // Act(실행)
      final updated =
          applyFeedback(taste, mala, Reaction.meh, reasons: [FeedbackReason.tasteMismatch]);

      // Assert(검증): 매운맛 0.1 − 0.2 × 0.9 = −0.08 → 0, 조용함은 0.05 비율 (0.5 − 0.025)
      expect(updated['spicy'], 0.0);
      expect(updated['quiet'], closeTo(0.475, 1e-9));
    });

    test('😍에서는 이유를 함께 보내도 무시한다', () {
      final a = applyFeedback(junkyoTaste, samplePlaces.first, Reaction.love);
      final b = applyFeedback(junkyoTaste, samplePlaces.first, Reaction.love,
          reasons: [FeedbackReason.noisy]);
      expect(b, a);
    });
  });

  group('초기 취향', () {
    test('월드컵: 라운드 가중치로 평균하고 우승 후보를 한 번 더 반영한다', () {
      // Arrange(준비): 16강에서 조용함 0.0을, 결승에서 조용함 1.0을 고르고 그 후보가 우승
      final loud = candidate('loud', {'quiet': 0.0});
      final quiet = candidate('quiet', {'quiet': 1.0});
      final picks = [
        WorldcupPick(loud, WorldcupRound.roundOf16),
        WorldcupPick(quiet, WorldcupRound.finalRound),
      ];

      // Act(실행)
      final taste = tasteFromWorldcup(picks, winner: quiet)!;

      // Assert(검증): (0×1 + 1×4 + 1×5) / (1 + 4 + 5) = 0.9
      expect(taste['quiet'], closeTo(0.9, 1e-9));
    });

    test('월드컵과 아는 가게가 모두 있으면 반씩 섞는다', () {
      final mixed = initialTaste(
        worldcupTaste: attrs({'sweet': 1.0}),
        placesTaste: attrs({'sweet': 0.0}),
      );
      expect(mixed['sweet'], closeTo(0.5, 1e-9));
    });

    test('아무것도 없으면 12개 특성 모두 0.5', () {
      expect(initialTaste(), neutralTaste());
      expect(tasteFromPlaces(const []), isNull);
    });

    test('아는 가게 3곳의 카테고리가 선호 카테고리가 된다 (중복 제거)', () {
      expect(favoriteCategoriesFrom(samplePlaces), ['카페', '디저트']);
    });
  });

  group('취향 정확도', () {
    test('피드백 6번이면 78%, 다음 목표는 1번 더 반응해서 80%', () {
      expect(accuracyPercent(6), 78);
      final step = nextAccuracyStep(6)!;
      expect(step.moreReactions, 1);
      expect(step.targetPercent, 80);
    });

    test('온보딩을 건너뛰면 40%에서 시작하고, 최대는 95%', () {
      expect(accuracyPercent(0, onboardingSkipped: true), 40);
      expect(accuracyPercent(100), 95);
      expect(nextAccuracyStep(100), isNull);
    });
  });

  group('취향 유형 이름', () {
    test('조용함 + 작업하기 좋음 → 집중하는 카공러', () {
      expect(tasteTypeOf(junkyoTaste).name, '집중하는 카공러');
    });

    test('조용함 + 단맛 → 조용한 디저트 탐험가', () {
      expect(tasteTypeOf(attrs({'quiet': 0.95, 'sweet': 0.9})).name, '조용한 디저트 탐험가');
    });

    test('새로운 음식이 1위면 → 새로운 맛 탐험가', () {
      expect(tasteTypeOf(attrs({'novel': 0.95, 'spicy': 0.8})).name, '새로운 맛 탐험가');
    });

    test('정해진 조합이 없으면 → "1위 특성을 좋아하는 미식가"', () {
      expect(tasteTypeOf(attrs({'spicy': 0.95, 'salty': 0.8})).name, '매운맛을 좋아하는 미식가');
    });
  });

  group('저장 형식', () {
    test('피드백 기록은 JSON으로 저장했다가 그대로 되살릴 수 있다', () {
      // Arrange(준비)
      final entry = FeedbackEntry(
        placeId: 'cafe_b',
        category: '디저트',
        reaction: Reaction.meh,
        situation: Situation.study,
        timestamp: DateTime.utc(2026, 12, 7, 12),
        reasons: const [FeedbackReason.noisy],
      );

      // Act(실행)
      final restored = FeedbackEntry.fromJson(entry.toJson());

      // Assert(검증)
      expect(restored.toJson(), entry.toJson());
    });

    test('취향 프로필도 JSON으로 저장했다가 되살릴 수 있다', () {
      const profile = TasteProfile(
        taste: junkyoTaste,
        feedbackCount: 6,
        favoriteCategories: ['카페'],
      );
      expect(TasteProfile.fromJson(profile.toJson()).toJson(), profile.toJson());
    });
  });
}
