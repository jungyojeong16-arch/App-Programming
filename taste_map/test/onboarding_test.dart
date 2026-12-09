// 온보딩(취향 월드컵·아는 가게 3곳)과 기기 저장 테스트.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taste_map/data/asset_repository.dart';
import 'package:taste_map/data/local_storage.dart';
import 'package:taste_map/main.dart';
import 'package:taste_map/models/feedback_entry.dart';
import 'package:taste_map/models/taste_profile.dart';
import 'package:taste_map/models/worldcup_candidate.dart';
import 'package:taste_map/services/worldcup_game.dart';
import 'package:taste_map/state/recommend_store.dart';

void main() {
  final places = parsePlaces(File(kPlacesAsset).readAsStringSync());
  final candidates = parseWorldcup(File(kWorldcupAsset).readAsStringSync());

  group('단위 테스트: 취향 월드컵 진행', () {
    test('16강부터 결승까지 15번 고르면 우승 후보가 정해진다', () {
      // Arrange(준비)
      final game = WorldcupGame(candidates);
      expect(game.round, WorldcupRound.roundOf16);
      expect(game.matchesInRound, 8);

      // Act(실행): 매번 첫 번째 후보를 고른다
      while (!game.isFinished) {
        game.pick(game.currentPair.$1);
      }

      // Assert(검증)
      expect(game.pickCount, 15);
      expect(game.champion!.id, candidates.first.id);
      expect(game.picks.where((p) => p.round == WorldcupRound.roundOf16), hasLength(8));
      expect(game.picks.where((p) => p.round == WorldcupRound.quarterFinal), hasLength(4));
      expect(game.picks.where((p) => p.round == WorldcupRound.semiFinal), hasLength(2));
      expect(game.picks.where((p) => p.round == WorldcupRound.finalRound), hasLength(1));
    });

    test('대결 중이 아닌 후보는 고를 수 없다', () {
      final game = WorldcupGame(candidates);
      expect(() => game.pick(candidates.last), throwsArgumentError);
    });
  });

  group('단위 테스트: 기기 저장', () {
    test('취향·피드백·저장 목록을 저장했다가 그대로 되살린다', () async {
      // Arrange(준비): 빈 저장소와, 피드백 1건·저장 1곳이 있는 상태
      SharedPreferences.setMockInitialValues({});
      final storage = await LocalStorage.open();
      final store = RecommendStore(
          userName: '서연', taste: neutralTaste(), places: places, onSave: storage.save);
      store.sendFeedback(places.first, Reaction.love);
      store.toggleSave(places[1].id);

      // Act(실행): 앱을 다시 켠 것처럼 저장소에서 읽는다
      final restored = RecommendStore.restore(storage.load()!, places: places);

      // Assert(검증)
      expect(restored.userName, '서연');
      expect(restored.feedbackLog, hasLength(1));
      expect(restored.isSaved(places[1].id), isTrue);
      expect(restored.accuracy, store.accuracy);
      expect(restored.taste, store.taste);
    });

    test('저장된 내용이 깨져 있으면 null을 돌려준다 (온보딩부터 다시 시작)', () async {
      SharedPreferences.setMockInitialValues({'taste_map_state_v1': '{깨진 JSON'});
      final storage = await LocalStorage.open();
      expect(storage.load(), isNull);
    });
  });

  testWidgets('위젯 테스트: 첫 실행 → 닉네임 → 월드컵 15번 → 가게 3곳 → 유형 결과 → 홈', (tester) async {
    // Arrange(준비): 첫 실행 상태
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = RecommendStore(userName: '사용자', taste: neutralTaste(), places: places);
    await tester.pumpWidget(TasteMapApp(
        places: places, candidates: candidates, store: store, startWithOnboarding: true));

    // Act(실행)
    await tester.enterText(find.byKey(const Key('nickname-field')), '서연');
    await tester.tap(find.byKey(const Key('nickname-next')));
    await tester.pump();
    expect(find.text('16강 · 1 / 8'), findsOneWidget);
    for (var i = 0; i < WorldcupGame.totalPicks; i++) {
      await tester.tap(find.byKey(const Key('worldcup-top')));
      await tester.pump();
    }
    for (final id in ['rooftop_e', 'macaron_f', 'gukbap_g']) {
      await tester.tap(find.byKey(Key('pick-$id')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('pick-next')));
    await tester.pump();
    expect(find.byKey(const Key('result-type')), findsOneWidget);
    await tester.tap(find.byKey(const Key('result-start')));
    await tester.pumpAndSettle();

    // Assert(검증): 이름이 반영된 홈, 선호 카테고리 저장
    expect(find.text('서연님, 지금 취향에 맞는 곳이에요'), findsOneWidget);
    expect(store.profile.favoriteCategories, ['카페', '디저트', '한식']);
    expect(store.accuracy, 60);
  });
}
