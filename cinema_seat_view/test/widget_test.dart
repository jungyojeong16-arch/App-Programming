// =============================================================================
//  test/widget_test.dart - 실제 화면을 띄워서 사용자처럼 눌러 보는 테스트
// =============================================================================
//
//  확인하는 내용
//    1) 처음에는 안내 문구가 보이고, 좌석을 누르면 그 좌석의 미리보기와
//       시야 분석이 나타난다. 다른 좌석을 누르면 미리보기가 그 좌석으로 바뀐다.
//    2) 예매된 좌석을 누르면 안내 문구가 나오고 아무것도 바뀌지 않는다.
//    3) [예매하기] → [예매] 하면 고른 좌석이 예매 완료가 된다.
//
//  실행 방법:  flutter test
// =============================================================================

import 'package:cinema_seat_view/main.dart';
import 'package:cinema_seat_view/models/seat.dart';
import 'package:cinema_seat_view/state/booking_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 휴대폰 크기 화면(360 × 800)에서 테스트합니다.
  Future<void> pumpApp(WidgetTester tester, BookingStore store) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(CinemaApp(store: store));
  }

  Finder seat(String code) => find.byKey(ValueKey('seat-$code'));

  testWidgets('좌석을 누르면 그 자리의 미리보기와 시야 분석이 나온다', (tester) async {
    await pumpApp(tester, BookingStore(reserved: [const Seat(0, 8)]));

    expect(find.textContaining('좌석을 누르면'), findsOneWidget);
    expect(find.text('좌석을 골라 주세요'), findsOneWidget);

    await tester.tap(seat('H8'));
    await tester.pumpAndSettle(); // 시점 이동 애니메이션이 끝날 때까지

    expect(find.textContaining('좌석을 누르면'), findsNothing);
    expect(find.text('H열 8번에서 본 화면'), findsOneWidget);
    expect(find.text('100점 · 명당'), findsOneWidget); // 미리보기 배지
    expect(find.text('H8'), findsOneWidget); // 예매 바
    expect(find.text('1석 · 14,000원'), findsOneWidget);

    // 시야 분석 카드 (아래로 스크롤해서 확인)
    await tester.scrollUntilVisible(find.text('H열 8번 시야 분석'), 200);
    expect(find.text('고개를 들지 않고 편하게 볼 수 있어요'), findsOneWidget);

    // 다른 좌석을 누르면 미리보기가 그 좌석으로 바뀐다
    await tester.scrollUntilVisible(seat('A1'), -200);
    await tester.tap(seat('A1'));
    await tester.pumpAndSettle();
    expect(find.text('A열 1번에서 본 화면'), findsOneWidget);
    expect(find.text('H8, A1'), findsOneWidget);
    expect(find.text('2석 · 28,000원'), findsOneWidget);
  });

  testWidgets('예매된 좌석을 누르면 안내만 나온다', (tester) async {
    await pumpApp(tester, BookingStore(reserved: [const Seat(0, 8)]));

    await tester.tap(seat('A8'));
    await tester.pump();

    expect(find.text('이미 예매된 좌석이에요'), findsOneWidget);
    expect(find.textContaining('좌석을 누르면'), findsOneWidget); // 미리보기 그대로
    expect(find.text('좌석을 골라 주세요'), findsOneWidget);
  });

  testWidgets('예매하면 고른 좌석이 예매 완료로 바뀐다', (tester) async {
    final store = BookingStore();
    await pumpApp(tester, store);

    await tester.tap(seat('F8'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('예매하기'));
    await tester.pumpAndSettle();

    expect(find.text('예매 확인'), findsOneWidget);
    await tester.tap(find.text('예매'));
    await tester.pumpAndSettle();

    expect(store.isReserved(const Seat(5, 8)), isTrue);
    expect(find.text('F8 좌석 예매가 완료되었어요'), findsOneWidget);
    expect(find.text('좌석을 골라 주세요'), findsOneWidget);
  });
}
