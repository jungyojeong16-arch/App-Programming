// 가게마다 반응은 하나만 남는지 확인한다 (같은 반응을 여러 번 눌러도 쌓이지 않음).
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taste_map/data/asset_repository.dart';
import 'package:taste_map/data/local_storage.dart';
import 'package:taste_map/data/sample_data.dart';
import 'package:taste_map/main.dart';
import 'package:taste_map/models/feedback_entry.dart';
import 'package:taste_map/models/situation.dart';
import 'package:taste_map/state/recommend_store.dart';

RecommendStore newStore() =>
    RecommendStore(userName: '준교', taste: junkyoTaste, places: samplePlaces)
      ..selectSituation(Situation.study);

void main() {
  final brunch = samplePlaces.firstWhere((p) => p.id == 'brunch_c');

  group('단위 테스트: 가게마다 반응 하나', () {
    test('같은 가게에 😍를 3번 눌러도 기록 1건, 정확도 63%, 취향은 한 번 누른 것과 같다', () {
      // Arrange(준비)
      final once = newStore()..sendFeedback(brunch, Reaction.love);
      final store = newStore();

      // Act(실행)
      final results = [for (var i = 0; i < 3; i++) store.sendFeedback(brunch, Reaction.love)];

      // Assert(검증)
      expect(results, [FeedbackResult.added, FeedbackResult.unchanged, FeedbackResult.unchanged]);
      expect(store.feedbackLog, hasLength(1));
      expect(store.accuracy, 63);
      expect(store.taste, once.taste);
    });

    test('😍 뒤에 😕 시끄러웠어요를 누르면 반응이 바뀌고, 😕만 누른 것과 같은 취향이 된다', () {
      // Arrange(준비)
      final mehOnly = newStore()
        ..sendFeedback(brunch, Reaction.meh, reasons: [FeedbackReason.noisy]);
      final store = newStore()..sendFeedback(brunch, Reaction.love);

      // Act(실행)
      final result = store.sendFeedback(brunch, Reaction.meh, reasons: [FeedbackReason.noisy]);

      // Assert(검증)
      expect(result, FeedbackResult.changed);
      expect(store.feedbackLog.single.reaction, Reaction.meh);
      expect(store.lastReactionFor('brunch_c'), Reaction.meh);
      expect(store.taste, mehOnly.taste);
      expect(store.profile.importance, mehOnly.profile.importance);
      expect(store.accuracy, 63);
    });

    test('반응을 바꾼 뒤 되돌리기를 누르면 이전 반응(😍)으로 돌아간다', () {
      final loveOnly = newStore()..sendFeedback(brunch, Reaction.love);
      final store = newStore()
        ..sendFeedback(brunch, Reaction.love)
        ..sendFeedback(brunch, Reaction.meh, reasons: [FeedbackReason.noisy]);

      store.undoLastFeedback();

      expect(store.lastReactionFor('brunch_c'), Reaction.love);
      expect(store.taste, loveOnly.taste);
    });

    test('다른 가게에 반응하면 각각 1건씩 쌓인다', () {
      final store = newStore()
        ..sendFeedback(brunch, Reaction.love)
        ..sendFeedback(samplePlaces.first, Reaction.okay);
      expect(store.feedbackLog, hasLength(2));
      expect(store.accuracy, 66);
    });
  });

  group('단위 테스트: 저장과 복원', () {
    final places = parsePlaces(File(kPlacesAsset).readAsStringSync());

    test('저장했다가 복원하면 기준점과 반응으로 같은 취향을 다시 계산한다', () async {
      // Arrange(준비)
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorage.open();
      final store = RecommendStore(
          userName: '준교', taste: junkyoTaste, places: places, onSave: storage.save)
        ..sendFeedback(places[2], Reaction.meh, reasons: [FeedbackReason.noisy])
        ..sendFeedback(places[0], Reaction.love);

      // Act(실행)
      final restored = RecommendStore.restore(storage.load()!, places: places);

      // Assert(검증)
      expect(restored.taste, store.taste);
      expect(restored.feedbackLog, hasLength(2));
      expect(restored.accuracy, 66);
    });

    test('예전 형식(기준점 없음)으로 저장된 값은 읽지 않는다 → 온보딩부터 다시', () async {
      SharedPreferences.setMockInitialValues({
        'taste_map_state_v1':
            '{"userName":"gyo","profile":{"taste":{},"feedbackCount":17},"feedbackLog":[]}',
      });
      final storage = await LocalStorage.open();
      expect(storage.load(), isNull);
    });
  });

  testWidgets('위젯 테스트: 상세에서 😍를 두 번 누르면 두 번째는 "이미 반영했어요"', (tester) async {
    // Arrange(준비): 공부·작업 칩 → 2위 브런치 카페 C 상세
    await tester.pumpWidget(const TasteMapApp());
    await tester.tap(find.byKey(const Key('chip-study')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('rank-2')));
    await tester.pumpAndSettle();

    // Act(실행): 😍 두 번
    await tester.tap(find.byKey(const Key('feedback-love')));
    await tester.pumpAndSettle();
    expect(find.text('취향에 반영했어요 · 취향 정확도 63%'), findsOneWidget);
    await tester.tap(find.byKey(const Key('feedback-love')));
    await tester.pumpAndSettle();

    // Assert(검증): 안내만 나오고 정확도는 그대로
    expect(find.text('이미 😍 최고로 반영했어요. 다른 반응을 누르면 바꿀 수 있어요'), findsOneWidget);
    await tester.tap(find.byKey(const Key('detail-back')));
    await tester.pumpAndSettle();
    expect(find.text('취향 정확도 63%'), findsOneWidget);
  });
}
