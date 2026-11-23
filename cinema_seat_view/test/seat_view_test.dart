// =============================================================================
//  test/seat_view_test.dart - 화면 없이 계산만 확인하는 테스트
// =============================================================================
//
//  확인하는 내용
//    1) 카메라: 스크린 중앙은 그림 한가운데, 왼쪽에 있는 점은 왼쪽에 찍힌다.
//    2) 원근: 옆자리에서는 가까운 쪽 스크린 모서리가 더 길어 보인다.
//    3) 시야 점수: 앞줄은 고개를 많이 들고, 뒷줄은 화면이 작고,
//       가운데 중간 줄이 가장 점수가 높다.
//    4) 앞사람 가림: 평평한 앞줄 뒤에서는 가리고, 계단식 줄에서는 가리지 않는다.
//    5) 원근 변환 행렬: 영화 장면의 네 모서리가 투영된 네 점으로 간다.
//    6) 저장소: 좌석을 누르면 고르기 / 취소 / 예매된 좌석 안내.
//
//  실행 방법:  flutter test
// =============================================================================

import 'dart:ui';

import 'package:cinema_seat_view/models/seat.dart';
import 'package:cinema_seat_view/models/theater.dart';
import 'package:cinema_seat_view/state/booking_store.dart';
import 'package:cinema_seat_view/utils/format.dart';
import 'package:cinema_seat_view/viewing/quad_transform.dart';
import 'package:cinema_seat_view/viewing/seat_camera.dart';
import 'package:cinema_seat_view/viewing/vec3.dart';
import 'package:cinema_seat_view/viewing/view_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const theater = Theater();
  const size = Size(320, 180);

  group('SeatCamera', () {
    test('바라보는 스크린 중앙은 그림 한가운데에 찍힌다', () {
      final camera = SeatCamera.lookAt(
        eye: theater.eyeOf(const Seat(7, 3)),
        target: theater.screenCenter,
      );
      final center = camera.project(theater.screenCenter, size)!;
      expect(center.dx, closeTo(160, 1e-6));
      expect(center.dy, closeTo(90, 1e-6));
    });

    test('스크린 왼쪽 끝은 그림의 왼쪽, 위쪽 끝은 그림의 위쪽에 찍힌다', () {
      final camera = SeatCamera.lookAt(
        eye: theater.eyeOf(const Seat(7, 8)),
        target: theater.screenCenter,
      );
      final [topLeft, topRight, bottomRight, _] =
          camera.projectPolygon(theater.screenCorners, size);
      expect(topLeft.dx, lessThan(topRight.dx));
      expect(topRight.dy, lessThan(bottomRight.dy));
    });

    test('왼쪽 앞자리에서는 가까운 왼쪽 모서리가 더 길어 보인다 (사다리꼴)', () {
      final camera = SeatCamera.lookAt(
        eye: theater.eyeOf(const Seat(1, 1)), // B열 1번 (왼쪽 앞)
        target: theater.screenCenter,
      );
      final [tl, tr, br, bl] =
          camera.projectPolygon(theater.screenCorners, size);
      final leftEdge = (bl - tl).distance;
      final rightEdge = (br - tr).distance;
      expect(leftEdge, greaterThan(rightEdge * 1.3));
    });

    test('카메라 뒤로 넘어가는 다각형은 잘라서 앞부분만 남긴다', () {
      final eye = theater.eyeOf(const Seat(5, 8));
      final camera = SeatCamera.lookAt(eye: eye, target: theater.screenCenter);
      // 왼쪽 벽: 스크린 쪽(z=0)부터 관객석 뒤(z=roomDepth)까지
      final w = theater.roomWidth / 2;
      final wall = camera.projectPolygon([
        Vec3(-w, 0, 0),
        Vec3(-w, 8, 0),
        Vec3(-w, 8, theater.roomDepth),
        Vec3(-w, 0, theater.roomDepth),
      ], size);
      expect(wall.length, greaterThanOrEqualTo(3));
      for (final p in wall) {
        expect(p.dx.isFinite && p.dy.isFinite, isTrue);
      }
    });
  });

  group('ViewMetrics', () {
    ViewMetrics of(Seat seat, [Iterable<Seat> audience = const []]) =>
        ViewMetrics.of(theater, seat, audience: audience);

    test('앞줄일수록 화면이 크고, 고개를 더 많이 든다', () {
      final front = of(const Seat(0, 8)); // A열
      final back = of(const Seat(11, 8)); // L열
      expect(front.screenAngle, greaterThan(back.screenAngle));
      expect(front.lookUpAngle, greaterThan(20));
      expect(front.neckComment.level, ViewLevel.bad);
      expect(back.lookUpAngle, lessThan(5));
    });

    test('가운데 좌석은 정면, 끝 좌석은 측면', () {
      expect(of(const Seat(6, 8)).sideAngle, lessThan(3));
      expect(of(const Seat(1, 1)).sideAngle, greaterThan(30));
      expect(of(const Seat(1, 1)).isLeftSide, isTrue);
      expect(of(const Seat(1, 16)).isLeftSide, isFalse);
    });

    test('가운데 중간 줄(H열)이 앞줄 구석보다 점수가 높다', () {
      final best = of(const Seat(7, 8));
      final worst = of(const Seat(0, 1));
      expect(best.score, greaterThanOrEqualTo(85));
      expect(best.grade, '명당');
      expect(worst.score, lessThan(50));
      expect(worst.grade, '아쉬운 자리');
    });

    test('평평한 B열에서는 A열 앞사람 머리가 화면 아래를 가린다', () {
      final alone = of(const Seat(1, 8));
      final withPerson = of(const Seat(1, 8), [const Seat(0, 8)]);
      expect(alone.blockedRatio, 0);
      expect(withPerson.blockedRatio, greaterThan(0.1));
      expect(withPerson.blockComment.level, ViewLevel.bad);
    });

    test('계단식 줄(H열)에서는 앞줄이 모두 차도 가리지 않는다', () {
      final full = of(const Seat(7, 8), theater.allSeats);
      expect(full.blockedRatio, 0);
      expect(full.blockComment.level, ViewLevel.good);
    });

    test('뒷줄 사람은 앞을 가리지 않는다', () {
      final m = of(const Seat(3, 8), [const Seat(4, 8), const Seat(3, 9)]);
      expect(m.blockedRatio, 0);
    });
  });

  test('원근 변환 행렬은 장면의 네 모서리를 투영된 네 점으로 보낸다', () {
    const source = Size(1850, 1000);
    const quad = [
      Offset(30, 10),
      Offset(300, 40),
      Offset(280, 150),
      Offset(20, 170),
    ];
    final matrix = quadTransform(source, quad);
    const corners = [
      Offset(0, 0),
      Offset(1850, 0),
      Offset(1850, 1000),
      Offset(0, 1000),
    ];
    for (var i = 0; i < 4; i++) {
      final p = applyTransform(matrix, corners[i]);
      expect(p.dx, closeTo(quad[i].dx, 1e-6));
      expect(p.dy, closeTo(quad[i].dy, 1e-6));
    }
  });

  group('BookingStore', () {
    test('빈 좌석을 누르면 고르고, 다시 누르면 취소한다', () {
      final store = BookingStore(reserved: [const Seat(0, 1)]);
      expect(store.tap(const Seat(5, 8)), SeatTapResult.selected);
      expect(store.tap(const Seat(5, 9)), SeatTapResult.selected);
      expect(store.focusedSeat, const Seat(5, 9));
      expect(store.totalPrice, 28000);

      expect(store.tap(const Seat(5, 9)), SeatTapResult.deselected);
      expect(store.focusedSeat, const Seat(5, 8)); // 남은 좌석으로 미리보기
      expect(store.selectedSeats, [const Seat(5, 8)]);
    });

    test('예매된 좌석은 고를 수 없다', () {
      final store = BookingStore(reserved: [const Seat(0, 1)]);
      expect(store.tap(const Seat(0, 1)), SeatTapResult.alreadyReserved);
      expect(store.selectedSeats, isEmpty);
      expect(store.focusedSeat, isNull);
    });

    test('최대 좌석 수를 넘으면 더 고를 수 없다', () {
      final store = BookingStore(maxSelection: 2);
      store.tap(const Seat(5, 1));
      store.tap(const Seat(5, 2));
      expect(store.tap(const Seat(5, 3)), SeatTapResult.limitReached);
      expect(store.selectedSeats.length, 2);
    });

    test('예매하면 고른 좌석이 예매 완료로 바뀐다', () {
      final store = BookingStore();
      store.tap(const Seat(5, 8));
      store.confirmBooking();
      expect(store.isReserved(const Seat(5, 8)), isTrue);
      expect(store.selectedSeats, isEmpty);
      expect(store.focusedSeat, isNull);
    });
  });

  test('금액 형식', () {
    expect(formatWon(0), '0원');
    expect(formatWon(14000), '14,000원');
    expect(formatWon(1234567), '1,234,567원');
  });
}
