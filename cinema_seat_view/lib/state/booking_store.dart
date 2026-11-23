// =============================================================================
//  state/booking_store.dart - 예매 상태 저장소 (ChangeNotifier)
// =============================================================================
//
//  ■ 이 앱에서 바뀌는 데이터(상태)
//    1) _reserved : 이미 예매된 좌석 (다른 관객)
//    2) _selected : 내가 고른 좌석 (고른 순서대로)
//    3) _focused  : 미리보기로 보고 있는 좌석 ← 방금 누른 좌석
//
//  좌석 지도, 미리보기, 시야 분석 카드, 아래쪽 예매 바가 모두 이 값을 함께 씁니다.
//  그래서 가계부 앱처럼 위젯 밖의 ChangeNotifier 에 두었습니다.
//
//  ■ 좌석을 눌렀을 때 (tap)
//    빈 좌석      → 내 좌석으로 고르고, 미리보기도 그 좌석으로
//    고른 좌석    → 고르기 취소, 미리보기는 남은 좌석 중 마지막 것으로
//    예매된 좌석  → 아무것도 바꾸지 않고 결과만 알려 줌 (화면이 안내 문구를 띄움)
// =============================================================================

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/seat.dart';
import '../models/theater.dart';

/// 좌석을 눌렀을 때의 결과. 화면은 이 값을 보고 안내 문구를 고릅니다.
enum SeatTapResult { selected, deselected, alreadyReserved, limitReached }

/// 예매 화면의 공유 상태.
class BookingStore extends ChangeNotifier {
  BookingStore({
    this.theater = const Theater(),
    Iterable<Seat> reserved = const [],
    this.maxSelection = 8,
  }) : _reserved = {...reserved};

  /// 예시 예매 현황이 들어 있는 저장소. (앱을 처음 켰을 때)
  /// 가운데 좌석일수록 인기가 많아서 더 많이 팔린 것처럼 만듭니다.
  /// Random 에 고정된 씨앗(seed)을 넣어서 실행할 때마다 같은 배치가 나옵니다.
  factory BookingStore.withSamples() {
    const theater = Theater();
    final random = math.Random(2026);
    final reserved = theater.allSeats.where((seat) {
      final middle = (theater.seatsPerRow + 1) / 2;
      final centerness = 1 - (seat.number - middle).abs() / middle; // 0 ~ 1
      return random.nextDouble() < 0.12 + 0.4 * centerness;
    });
    return BookingStore(theater: theater, reserved: reserved);
  }

  /// 좌석 한 장 가격.
  static const ticketPrice = 14000;

  final Theater theater;

  /// 한 번에 고를 수 있는 최대 좌석 수.
  final int maxSelection;

  // ---------------------------------------------------------------------------
  // 상태
  // ---------------------------------------------------------------------------

  final Set<Seat> _reserved;
  final List<Seat> _selected = [];
  Seat? _focused;

  /// 내가 고른 좌석 (고른 순서).
  List<Seat> get selectedSeats => List.unmodifiable(_selected);

  /// 미리보기로 보고 있는 좌석. 아무것도 안 골랐으면 null.
  Seat? get focusedSeat => _focused;

  bool isReserved(Seat seat) => _reserved.contains(seat);
  bool isSelected(Seat seat) => _selected.contains(seat);

  /// 누군가 앉을 좌석 = 예매된 좌석 + 내가 고른 좌석.
  /// 미리보기에서 "앞사람 머리"를 그릴 때 씁니다.
  Set<Seat> get occupiedSeats => {..._reserved, ..._selected};

  /// 결제 금액.
  int get totalPrice => _selected.length * ticketPrice;

  // ---------------------------------------------------------------------------
  // 상태를 바꾸는 메서드
  // ---------------------------------------------------------------------------

  /// 좌석을 눌렀을 때.
  SeatTapResult tap(Seat seat) {
    if (_reserved.contains(seat)) return SeatTapResult.alreadyReserved;

    if (_selected.remove(seat)) {
      _focused = _selected.isEmpty ? null : _selected.last;
      notifyListeners();
      return SeatTapResult.deselected;
    }

    if (_selected.length >= maxSelection) return SeatTapResult.limitReached;

    _selected.add(seat);
    _focused = seat; // ★ 방금 누른 좌석의 시점으로 미리보기를 바꿉니다
    notifyListeners();
    return SeatTapResult.selected;
  }

  /// 고른 좌석을 예매합니다.
  void confirmBooking() {
    _reserved.addAll(_selected);
    _selected.clear();
    _focused = null;
    notifyListeners();
  }
}
