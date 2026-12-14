import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:week04_widget_lab/main.dart';

void main() {
  testWidgets('AC1: 첫 화면에 제목, 안내 문구, 가게 3곳이 보인다', (tester) async {
    // 준비(Arrange)
    await tester.pumpWidget(const WidgetLabApp());

    // 실행(Act): 첫 화면을 그대로 둔다.

    // 검증(Assert)
    expect(find.text('오늘의 가게'), findsOneWidget);
    expect(find.text('아직 좋아요를 누른 가게가 없어요'), findsOneWidget);
    expect(find.text('조용한 북카페 A'), findsOneWidget);
    expect(find.text('정문 앞 국밥집 B'), findsOneWidget);
    expect(find.text('브런치 카페 C'), findsOneWidget);
  });

  testWidgets('AC2: 좋아요를 누르면 요약 문구와 버튼이 바뀐다', (tester) async {
    // 준비(Arrange)
    await tester.pumpWidget(const WidgetLabApp());

    // 실행(Act)
    await tester.tap(find.byKey(const Key('like_a')));
    await tester.pump();

    // 검증(Assert)
    expect(find.text('좋아요 1곳 · 내 취향에 반영했어요'), findsOneWidget);
    expect(find.text('취소'), findsOneWidget);
  });

  testWidgets('AC3: 같은 버튼을 다시 누르면 처음 화면으로 돌아간다', (tester) async {
    // 준비(Arrange)
    await tester.pumpWidget(const WidgetLabApp());
    await tester.tap(find.byKey(const Key('like_a')));
    await tester.pump();

    // 실행(Act)
    await tester.tap(find.byKey(const Key('like_a')));
    await tester.pump();

    // 검증(Assert)
    expect(find.text('아직 좋아요를 누른 가게가 없어요'), findsOneWidget);
    expect(find.text('취소'), findsNothing);
  });
}
