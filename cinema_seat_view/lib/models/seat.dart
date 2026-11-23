// =============================================================================
//  models/seat.dart - 좌석 한 개
// =============================================================================
//
//  좌석은 "몇 번째 줄(row)의 몇 번(number)" 두 값만으로 구분합니다.
//    - row    : 0 이 스크린에서 가장 가까운 A열, 1 이 B열 ...
//    - number : 1 번부터 시작 (왼쪽 → 오른쪽, 스크린을 바라봤을 때 기준)
//
//  좌석이 "예매됐는지 / 내가 골랐는지" 같은 상태는 여기에 넣지 않습니다.
//  그런 값은 바뀌는 값(상태)이라서 state/booking_store.dart 가 관리합니다.
//  Seat 는 바뀌지 않는 "이름표" 역할만 합니다. (그래서 Set 에 넣어 쓰기 좋습니다)
// =============================================================================

import 'package:flutter/foundation.dart';

/// 좌석 한 개를 가리키는 불변(immutable) 값.
@immutable
class Seat {
  const Seat(this.row, this.number);

  /// 줄 번호. 0 = A열 (스크린 바로 앞).
  final int row;

  /// 좌석 번호. 1 부터 시작.
  final int number;

  /// 'A', 'B', 'C' ... 형태의 열 이름.
  String get rowLabel => String.fromCharCode('A'.codeUnitAt(0) + row);

  /// 'F8' 처럼 짧은 이름. 예매 바, 확인 창에 씁니다.
  String get code => '$rowLabel$number';

  /// 'F열 8번' 처럼 읽기 쉬운 이름.
  String get label => '$rowLabel열 $number번';

  // Set<Seat> 에서 "같은 좌석"을 찾을 수 있도록 값으로 비교합니다.
  @override
  bool operator ==(Object other) =>
      other is Seat && other.row == row && other.number == number;

  @override
  int get hashCode => Object.hash(row, number);

  @override
  String toString() => 'Seat($code)';
}
