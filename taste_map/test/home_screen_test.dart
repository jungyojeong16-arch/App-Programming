// 위젯 테스트: 홈 화면에서 칩을 눌렀을 때 화면의 목록이 실제로 바뀌는지 확인한다.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taste_map/main.dart';

/// 순위 카드 안의 가게 이름이 화면에 보이는지 찾는다.
Finder nameInRank(int rank, String name) => find.descendant(
      of: find.byKey(Key('rank-$rank')),
      matching: find.text(name),
    );

void main() {
  testWidgets('공부·작업 칩을 누르면 인사 문구와 1위 카드가 바뀐다', (tester) async {
    // Arrange(준비): 앱을 띄우면 기본 칩이 선택되어 있고 1위는 브런치 카페 C
    await tester.pumpWidget(const TasteMapApp());
    expect(find.text('준교님, 지금 취향에 맞는 곳이에요'), findsOneWidget);
    expect(nameInRank(1, '브런치 카페 C'), findsOneWidget);
    expect(nameInRank(2, '카페 A'), findsOneWidget);

    // Act(실행): 공부·작업 칩을 탭
    await tester.tap(find.byKey(const Key('chip-study')));
    await tester.pump();

    // Assert(검증): 칩 선택 표시, 인사 문구, 1위 카드와 일치도가 바뀐다
    final chip = tester.widget<ChoiceChip>(find.byKey(const Key('chip-study')));
    expect(chip.selected, isTrue);
    expect(find.text('준교님, 지금 공부하기 좋은 곳이에요'), findsOneWidget);
    expect(nameInRank(1, '카페 A'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('rank-1')), matching: find.text('일치도 88%')),
      findsOneWidget,
    );
    expect(nameInRank(2, '브런치 카페 C'), findsOneWidget);
  });
}
