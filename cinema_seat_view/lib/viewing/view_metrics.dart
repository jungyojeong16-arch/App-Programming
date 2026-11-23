// =============================================================================
//  viewing/view_metrics.dart - 그 자리의 "보는 맛"을 숫자로
// =============================================================================
//
//  그림만 보고는 "이 정도면 괜찮은가?"를 판단하기 어려워서,
//  같은 3D 모델로 네 가지를 계산해 점수와 한 줄 설명으로 보여 줍니다.
//
//  1) 화면 크기 (screenAngle)
//     스크린 왼쪽 끝과 오른쪽 끝이 눈에서 이루는 각도.
//     영화관 설계 권장치(THX 약 36~40°, SMPTE 최소 30°)를 참고해
//     34~48° 를 "몰입감 좋음"으로 봅니다. 너무 크면 고개를 돌려야 합니다.
//
//  2) 고개 각도 (lookUpAngle)
//     스크린 중앙을 보려고 고개를 드는 각도. 앞줄일수록 커집니다.
//
//  3) 보는 방향 (sideAngle)
//     스크린 정면에서 얼마나 옆으로 비껴 있는지. 클수록 화면이 비스듬해 보입니다.
//
//  4) 앞사람에게 가리는 정도 (blockedRatio)
//     내 눈 → 앞사람 정수리로 선을 그어 스크린 면(z = 0)까지 늘였을 때
//     스크린 바닥보다 위에 닿으면, 그 높이까지 앞사람 머리가 가립니다.
//
//          내 눈 ●
//                  ╲
//                   ● 앞사람 정수리
//                    ╲
//         ┃           ╲
//         ┃← 여기까지 가림(스크린 아래 12%)
//         ┗━━━━━━━━━━━━━━━━
// =============================================================================

import 'dart:math' as math;

import '../models/seat.dart';
import '../models/theater.dart';
import 'vec3.dart';

/// 평가 단계. 화면에서 초록 / 노랑 / 빨강 점으로 표시합니다.
enum ViewLevel { good, okay, bad }

/// 항목 하나의 평가: 단계 + 한 줄 설명.
class ViewComment {
  const ViewComment(this.level, this.text);

  final ViewLevel level;
  final String text;
}

/// 한 좌석에서 스크린이 보이는 모습을 숫자로 정리한 결과.
class ViewMetrics {
  const ViewMetrics({
    required this.distance,
    required this.screenAngle,
    required this.lookUpAngle,
    required this.sideAngle,
    required this.isLeftSide,
    required this.blockedRatio,
  });

  /// [seat] 에서의 시야를 계산합니다.
  /// [audience] 는 지금 자리에 앉아 있는(앉을) 다른 관객입니다.
  factory ViewMetrics.of(
    Theater theater,
    Seat seat, {
    Iterable<Seat> audience = const [],
  }) {
    final eye = theater.eyeOf(seat);
    final center = theater.screenCenter;
    final toCenter = center - eye;

    // 1) 화면 크기: 스크린 왼쪽 끝 ↔ 오른쪽 끝 사이의 각도
    final leftEdge = Vec3(-theater.screenWidth / 2, center.y, 0);
    final rightEdge = Vec3(theater.screenWidth / 2, center.y, 0);
    final screenAngle = _angleBetween(leftEdge - eye, rightEdge - eye);

    // 2) 고개 각도: 바닥과 나란한 거리 대비 높이 차이
    final flatDistance =
        math.sqrt(toCenter.x * toCenter.x + toCenter.z * toCenter.z);
    final lookUp = _degrees(math.atan2(toCenter.y, flatDistance));

    // 3) 보는 방향: 스크린 정면(z 축)에서 옆으로 벗어난 각도
    final side = _degrees(math.atan2(eye.x.abs(), eye.z));

    // 4) 앞사람 머리가 스크린을 가리는 비율 (가장 많이 가리는 사람 기준)
    var blocked = 0.0;
    for (final other in audience) {
      if (other.row >= seat.row) continue; // 앞줄 사람만
      final head = theater.headTopOf(other);
      // 눈 → 정수리 직선이 스크린 면(z = 0)에 닿는 지점
      final t = eye.z / (eye.z - head.z);
      final hit = eye + (head - eye) * t;
      // 머리 너비도 같은 비율로 커져서 스크린에 비칩니다
      final halfHeadOnScreen = Theater.headRadiusX * t;
      if (hit.x.abs() - halfHeadOnScreen > theater.screenWidth / 2) continue;
      final ratio = (hit.y - theater.screenBottom) / theater.screenHeight;
      blocked = math.max(blocked, ratio);
    }

    return ViewMetrics(
      distance: toCenter.length,
      screenAngle: screenAngle,
      lookUpAngle: lookUp,
      sideAngle: side,
      isLeftSide: eye.x < 0,
      blockedRatio: blocked.clamp(0.0, 1.0),
    );
  }

  /// 눈에서 스크린 중앙까지의 거리 (m).
  final double distance;

  /// 스크린이 차지하는 가로 시야각 (도).
  final double screenAngle;

  /// 스크린 중앙을 보려고 고개를 드는 각도 (도). 음수면 내려다봄.
  final double lookUpAngle;

  /// 스크린 정면에서 옆으로 벗어난 각도 (도).
  final double sideAngle;

  /// 스크린을 바라봤을 때 왼쪽 구역인지.
  final bool isLeftSide;

  /// 앞사람 머리가 가리는 스크린 아래쪽 비율 (0 ~ 1).
  final double blockedRatio;

  // ---------------------------------------------------------------------------
  // 점수 (0 ~ 100)
  // ---------------------------------------------------------------------------

  /// 화면 크기 30점 + 고개 30점 + 방향 30점 + 앞사람 가림 10점.
  /// 항목마다 0 ~ 1 사이 값으로 바꾼 뒤 배점을 곱해 더합니다.
  int get score {
    final size = screenAngle < 34
        ? (screenAngle - 18) / 16 // 작을수록 감점
        : screenAngle <= 48
            ? 1.0
            : 1 - (screenAngle - 48) / 30; // 클수록 감점
    final neck = 1 - (lookUpAngle - 8) / 16; // 8° 까지 만점, 24° 면 0점
    final direction = 1 - (sideAngle - 10) / 30; // 10° 까지 만점, 40° 면 0점
    final block = 1 - blockedRatio * 4; // 화면 아래 25% 를 가리면 0점

    double clamp01(double v) => v.clamp(0.0, 1.0);
    final total = 30 * clamp01(size) +
        30 * clamp01(neck) +
        30 * clamp01(direction) +
        10 * clamp01(block);
    return total.round();
  }

  /// 점수를 한마디로.
  String get grade {
    final s = score;
    if (s >= 85) return '명당';
    if (s >= 70) return '좋은 자리';
    if (s >= 50) return '무난한 자리';
    return '아쉬운 자리';
  }

  // ---------------------------------------------------------------------------
  // 항목별 설명
  // ---------------------------------------------------------------------------

  ViewComment get sizeComment {
    if (screenAngle > 60) {
      return const ViewComment(ViewLevel.bad, '화면이 너무 커서 한눈에 다 들어오지 않아요');
    }
    if (screenAngle > 48) {
      return const ViewComment(ViewLevel.okay, '몰입감은 크지만 자막을 보려면 눈을 꽤 움직여야 해요');
    }
    if (screenAngle >= 34) {
      return const ViewComment(ViewLevel.good, '화면이 시야를 알맞게 채워서 몰입감이 좋아요');
    }
    if (screenAngle >= 28) {
      return const ViewComment(ViewLevel.okay, '화면이 조금 작게 느껴질 수 있어요');
    }
    return const ViewComment(ViewLevel.bad, '화면이 작게 보여요');
  }

  ViewComment get neckComment {
    if (lookUpAngle > 20) {
      return const ViewComment(ViewLevel.bad, '고개를 많이 들어야 해서 목이 아플 수 있어요');
    }
    if (lookUpAngle > 10) {
      return const ViewComment(ViewLevel.okay, '화면을 살짝 올려다봐요');
    }
    return const ViewComment(ViewLevel.good, '고개를 들지 않고 편하게 볼 수 있어요');
  }

  ViewComment get sideComment {
    if (sideAngle > 30) {
      return const ViewComment(
          ViewLevel.bad, '옆으로 많이 비껴 있어서 화면이 비스듬히 찌그러져 보여요');
    }
    if (sideAngle > 15) {
      return const ViewComment(ViewLevel.okay, '약간 옆에서 보는 각도예요');
    }
    return const ViewComment(ViewLevel.good, '화면 정면에 가까워요');
  }

  ViewComment get blockComment {
    if (blockedRatio > 0.08) {
      return ViewComment(
          ViewLevel.bad, '앞사람 머리가 화면 아래 $percentBlocked%를 가려서 자막이 안 보일 수 있어요');
    }
    if (blockedRatio > 0) {
      return const ViewComment(ViewLevel.okay, '앞사람 머리가 화면 아래 끝에 살짝 걸려요');
    }
    return const ViewComment(ViewLevel.good, '앞사람에게 가리지 않아요');
  }

  /// 가리는 비율을 % 정수로.
  int get percentBlocked => (blockedRatio * 100).round();

  // ---------------------------------------------------------------------------

  static double _degrees(double radians) => radians * 180 / math.pi;

  static double _angleBetween(Vec3 a, Vec3 b) {
    final cos = a.dot(b) / (a.length * b.length);
    return _degrees(math.acos(cos.clamp(-1.0, 1.0)));
  }
}
