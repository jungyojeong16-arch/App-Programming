// 시연 장면 테스트: 😕 + "시끄러웠어요" 한 번으로 추천이 바뀌는지 확인한다.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taste_map/data/asset_repository.dart';
import 'package:taste_map/data/sample_data.dart';
import 'package:taste_map/main.dart';
import 'package:taste_map/models/feedback_entry.dart';
import 'package:taste_map/models/situation.dart';
import 'package:taste_map/services/taste_learning.dart';
import 'package:taste_map/state/recommend_store.dart';

int rankOf(RecommendStore store, String id) =>
    store.recommendations.indexWhere((r) => r.place.id == id) + 1;

void main() {
  group('단위 테스트: 피드백 이유와 가게 감점', () {
    test('시끄러웠어요를 고르면 조용함 중요도가 1.0 → 1.5로 오른다 (최대 3.0)', () {
      var importance = <String, double>{};
      importance = updateImportance(importance, Reaction.meh, [FeedbackReason.noisy]);
      expect(importance['quiet'], 1.5);
      for (var i = 0; i < 10; i++) {
        importance = updateImportance(importance, Reaction.meh, [FeedbackReason.noisy]);
      }
      expect(importance['quiet'], kMaxImportance);
    });

    test('😍·🙂나 이유 없는 😕는 중요도를 바꾸지 않는다', () {
      expect(updateImportance({}, Reaction.love, [FeedbackReason.noisy]), isEmpty);
      expect(updateImportance({}, Reaction.meh, const []), isEmpty);
    });

    test('같은 가게에 여러 번 반응하면 마지막 반응의 조정값만 쓴다', () {
      final log = [
        FeedbackEntry(
            placeId: 'cafe_a', category: '카페', reaction: Reaction.meh,
            situation: Situation.basic, timestamp: DateTime(2026)),
        FeedbackEntry(
            placeId: 'cafe_a', category: '카페', reaction: Reaction.love,
            situation: Situation.basic, timestamp: DateTime(2026)),
      ];
      expect(placeAdjustmentsFrom(log), {'cafe_a': 0.03});
    });

    test('가게 20곳: 브런치 카페 C에 😕 시끄러웠어요 → 3위에서 8위로, 조용한 북카페 D는 1위 유지', () {
      // Arrange(준비): 준교, 공부·작업 상황, 가게 20곳
      final places = parsePlaces(File(kPlacesAsset).readAsStringSync());
      final store = RecommendStore(userName: '준교', taste: junkyoTaste, places: places)
        ..selectSituation(Situation.study);
      final brunch = places.firstWhere((p) => p.id == 'brunch_c');
      expect(rankOf(store, 'brunch_c'), 3);
      expect(store.accuracy, 60);

      // Act(실행)
      store.sendFeedback(brunch, Reaction.meh, reasons: [FeedbackReason.noisy]);

      // Assert(검증)
      expect(rankOf(store, 'brunch_c'), 8);
      expect(rankOf(store, 'bookcafe_d'), 1);
      expect(store.accuracy, 63);
    });

    test('되돌리기를 누르면 피드백 전 순위와 정확도로 돌아간다', () {
      final store = RecommendStore(userName: '준교', taste: junkyoTaste, places: samplePlaces)
        ..selectSituation(Situation.study);
      final before = store.recommendations.map((r) => r.matchPercent).toList();

      store.sendFeedback(samplePlaces[2], Reaction.meh, reasons: [FeedbackReason.noisy]);
      store.undoLastFeedback();

      expect(store.recommendations.map((r) => r.matchPercent).toList(), before);
      expect(store.accuracy, 60);
      expect(store.feedbackLog, isEmpty);
    });
  });

  testWidgets('위젯 테스트: 상세에서 😕 → 시끄러웠어요 → 홈의 일치도와 정확도가 바뀐다', (tester) async {
    // Arrange(준비): 공부·작업 칩, 2위 브런치 카페 C 86%, 정확도 60%
    await tester.pumpWidget(const TasteMapApp());
    await tester.tap(find.byKey(const Key('chip-study')));
    await tester.pump();
    expect(
      find.descendant(of: find.byKey(const Key('rank-2')), matching: find.text('일치도 86%')),
      findsOneWidget,
    );
    expect(find.text('취향 정확도 60%'), findsOneWidget);

    // Act(실행): 2위 카드 → 상세 → 😕 → 시끄러웠어요 → 반영 → 뒤로
    await tester.tap(find.byKey(const Key('rank-2')));
    await tester.pumpAndSettle();
    expect(find.text('브런치 카페 C'), findsOneWidget);
    await tester.tap(find.byKey(const Key('feedback-meh')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reason-noisy')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('reason-submit')));
    await tester.pumpAndSettle();
    expect(find.text('취향에 반영했어요 · 취향 정확도 63%'), findsOneWidget);
    await tester.tap(find.byKey(const Key('detail-back')));
    await tester.pumpAndSettle();

    // Assert(검증): 브런치 카페 C 일치도 86% → 74%, 정확도 63%
    expect(
      find.descendant(of: find.byKey(const Key('rank-2')), matching: find.text('일치도 74%')),
      findsOneWidget,
    );
    expect(find.text('취향 정확도 63%'), findsOneWidget);
  });
}
