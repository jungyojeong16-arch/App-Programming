// =============================================================================
//  models/theater.dart - 상영관의 크기와 좌석 배치 (3D 모델)
// =============================================================================
//
//  "그 자리에서 화면이 어떻게 보일까?"를 계산하려면 먼저 상영관을
//  실제 크기(미터)로 만들어 두어야 합니다. 이 클래스가 그 설계도입니다.
//
//  ■ 옆에서 본 모습 (스크린은 왼쪽, 관객석은 오른쪽)
//
//        ┃ 스크린 (가로 9m, 1.85:1)
//        ┃                                       ___ L열
//        ┃                                   ___|
//        ┃                       ...     ___|        ← 계단식(스타디움) 좌석:
//        ┃                           ___|              D열부터 한 줄마다 32cm씩 높아짐
//        ┃            ___ ___ ___ __|
//        ┗━━━━━━━━━━ A   B   C   D                     A~C열은 평평한 바닥
//        |←  4.5m  →|←1m→|
//
//  ■ 위에서 본 모습
//      1  2  3  4 │ 5  6  7  8  9 10 11 12 │ 13 14 15 16    (│ = 통로)
//
//  모든 숫자는 생성자의 기본값으로 들어 있어서, 값을 바꿔 다른 상영관을
//  만들어 볼 수 있습니다. 예) Theater(screenWidth: 14) → 대형 상영관
// =============================================================================

import 'seat.dart';
import '../viewing/vec3.dart';

/// 상영관 한 개의 치수와 좌석 배치.
class Theater {
  const Theater({
    this.rowCount = 12,
    this.seatsPerRow = 16,
    this.aisleAfter = const [4, 12],
    this.screenWidth = 9.0,
    this.screenAspect = 1.85,
    this.screenBottom = 1.0,
    this.firstRowDistance = 4.5,
    this.rowPitch = 1.0,
    this.seatPitch = 0.55,
    this.aisleWidth = 1.0,
    this.flatRows = 3,
    this.riserStep = 0.32,
    this.eyeHeight = 1.15,
    this.roomWidth = 13.0,
    this.roomHeight = 8.5,
  });

  // ── 좌석 배치 ──────────────────────────────────────────────────────────────

  /// 줄 수 (A열 ~ L열).
  final int rowCount;

  /// 한 줄의 좌석 수.
  final int seatsPerRow;

  /// 이 번호의 좌석 "다음"에 통로가 있습니다. [4, 12] → 4번|5번, 12번|13번 사이.
  final List<int> aisleAfter;

  // ── 스크린 (단위: m) ───────────────────────────────────────────────────────

  /// 스크린 가로 길이.
  final double screenWidth;

  /// 스크린 가로:세로 비율. 1.85 = 일반 영화 비율.
  final double screenAspect;

  /// 바닥(A열 높이)에서 스크린 아래쪽 끝까지의 높이.
  final double screenBottom;

  // ── 좌석 간격 (단위: m) ────────────────────────────────────────────────────

  /// 스크린에서 A열까지의 거리.
  final double firstRowDistance;

  /// 앞뒤 줄 사이 간격.
  final double rowPitch;

  /// 옆 좌석 사이 간격.
  final double seatPitch;

  /// 통로 너비.
  final double aisleWidth;

  /// 앞쪽의 평평한 줄 수. 그 뒤로는 계단식으로 높아집니다.
  final int flatRows;

  /// 계단 한 칸의 높이.
  final double riserStep;

  /// 앉았을 때 좌석 바닥에서 눈까지의 높이.
  final double eyeHeight;

  // ── 상영관 벽 (미리보기 그림의 배경) ──────────────────────────────────────

  final double roomWidth;
  final double roomHeight;

  /// 관객 머리 크기 (가로 반지름, 세로 반지름).
  static const headRadiusX = 0.085;
  static const headRadiusY = 0.115;

  // ---------------------------------------------------------------------------
  // 계산으로 얻는 값
  // ---------------------------------------------------------------------------

  /// 스크린 세로 길이.
  double get screenHeight => screenWidth / screenAspect;

  /// 스크린 한가운데. 관객은 자연스럽게 이곳을 바라본다고 가정합니다.
  Vec3 get screenCenter => Vec3(0, screenBottom + screenHeight / 2, 0);

  /// 스크린 네 모서리. 순서: 왼쪽 위 → 오른쪽 위 → 오른쪽 아래 → 왼쪽 아래.
  List<Vec3> get screenCorners {
    final half = screenWidth / 2;
    final top = screenBottom + screenHeight;
    return [
      Vec3(-half, top, 0),
      Vec3(half, top, 0),
      Vec3(half, screenBottom, 0),
      Vec3(-half, screenBottom, 0),
    ];
  }

  /// 상영관 안쪽 깊이 (맨 뒷줄 뒤로 1.5m 여유).
  double get roomDepth => rowDistance(rowCount - 1) + 1.5;

  /// 스크린에서 그 줄까지의 거리 (z 좌표).
  double rowDistance(int row) => firstRowDistance + row * rowPitch;

  /// 그 줄의 바닥 높이 (y 좌표). 평평한 줄은 0, 그 뒤로 한 칸씩 높아집니다.
  double floorHeight(int row) {
    final steps = row - flatRows + 1;
    return steps > 0 ? steps * riserStep : 0.0;
  }

  /// 좌석의 가로 위치 (x 좌표). 가운데가 0, 왼쪽이 음수.
  double seatX(int number) {
    // 1번 좌석 왼쪽 끝에서부터의 거리 (중간에 통로가 있으면 그만큼 더함)
    double fromLeft(int n) =>
        (n - 1) * seatPitch +
        aisleAfter.where((a) => a < n).length * aisleWidth;
    return fromLeft(number) - fromLeft(seatsPerRow) / 2;
  }

  /// 그 좌석에 앉은 사람의 눈 위치. ★ 미리보기 카메라가 놓이는 곳입니다.
  Vec3 eyeOf(Seat seat) => Vec3(
        seatX(seat.number),
        floorHeight(seat.row) + eyeHeight,
        rowDistance(seat.row),
      );

  /// 그 좌석에 앉은 사람의 머리 중심 (눈보다 살짝 위).
  Vec3 headCenterOf(Seat seat) => eyeOf(seat) + const Vec3(0, 0.04, 0);

  /// 그 좌석에 앉은 사람의 정수리.
  Vec3 headTopOf(Seat seat) =>
      headCenterOf(seat) + const Vec3(0, headRadiusY, 0);

  /// 이 상영관의 모든 좌석 (A1, A2, ... L16).
  Iterable<Seat> get allSeats sync* {
    for (var row = 0; row < rowCount; row++) {
      for (var number = 1; number <= seatsPerRow; number++) {
        yield Seat(row, number);
      }
    }
  }
}
