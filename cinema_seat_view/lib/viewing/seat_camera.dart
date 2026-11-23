// =============================================================================
//  viewing/seat_camera.dart - ★ 좌석에 놓는 가상 카메라 (원근 투영)
// =============================================================================
//
//  "그 자리에서 보이는 화면"은 사실 "그 자리 눈 위치에 카메라를 놓고 찍은 사진"
//  입니다. 이 파일은 3D 좌표 → 미리보기 그림 속 2D 좌표로 바꾸는 계산을 합니다.
//
//  ■ 1단계: 카메라 방향 정하기 (lookAt)
//    관객은 스크린 한가운데를 바라본다고 가정합니다.
//      forward = (스크린 중앙 - 눈).normalized()     카메라가 보는 방향
//      right   = forward × 위쪽                       카메라의 오른쪽
//      up      = right × forward                      카메라의 위쪽
//    → 앞줄은 카메라가 위를, 옆자리는 카메라가 비스듬히 스크린을 향합니다.
//
//  ■ 2단계: 카메라 기준 좌표로 바꾸기 (toCamera)
//    점 p 를 "카메라에서 오른쪽으로 얼마, 위로 얼마, 앞으로 얼마"로 다시 씁니다.
//      x = (p - 눈)·right,  y = (p - 눈)·up,  z = (p - 눈)·forward (= 깊이)
//
//  ■ 3단계: 원근 투영 (projectCamera)
//    멀리 있는 것은 작게 보입니다. 그래서 깊이 z 로 나눕니다.
//      화면 x = 가운데 + f · x / z
//      화면 y = 가운데 - f · y / z      (그림 좌표는 아래로 갈수록 y 가 커지므로 -)
//    f(초점 거리)는 시야각(fov)으로 정합니다: f = (그림 너비 / 2) / tan(fov / 2)
//
//  ■ 카메라 뒤에 있는 점은?
//    z ≤ 0 인 점은 카메라 뒤라서 투영하면 엉뚱한 곳에 찍힙니다.
//    벽처럼 카메라 뒤까지 이어진 면은 near 평면(z = 0.05)에서 잘라 낸 뒤
//    투영합니다. (_clipNear: Sutherland–Hodgman 다각형 자르기)
// =============================================================================

import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'vec3.dart';

/// 눈 위치에서 목표 지점을 바라보는 원근 카메라.
class SeatCamera {
  SeatCamera._(this.eye, this.forward, this.right, this.up, this.fovDegrees);

  /// [eye] 에서 [target] 을 바라보는 카메라를 만듭니다.
  /// [fovDegrees] 는 미리보기 그림의 가로 시야각입니다.
  factory SeatCamera.lookAt({
    required Vec3 eye,
    required Vec3 target,
    double fovDegrees = 75,
  }) {
    final forward = (target - eye).normalized();
    final right = forward.cross(Vec3.up).normalized();
    final up = right.cross(forward);
    return SeatCamera._(eye, forward, right, up, fovDegrees);
  }

  /// 이보다 가까운(또는 카메라 뒤에 있는) 점은 그리지 않습니다.
  static const near = 0.05;

  final Vec3 eye;
  final Vec3 forward;
  final Vec3 right;
  final Vec3 up;
  final double fovDegrees;

  /// 초점 거리 f (픽셀 단위). 그림이 클수록, 시야각이 좁을수록 커집니다.
  double focalLength(Size size) =>
      (size.width / 2) / math.tan(fovDegrees * math.pi / 360);

  /// 월드 좌표 → 카메라 기준 좌표 (x: 오른쪽, y: 위, z: 깊이).
  Vec3 toCamera(Vec3 point) {
    final v = point - eye;
    return Vec3(v.dot(right), v.dot(up), v.dot(forward));
  }

  /// 카메라 기준 좌표 → 그림 위의 점. (깊이 z 가 near 보다 커야 합니다)
  Offset projectCamera(Vec3 c, Size size) {
    final f = focalLength(size);
    return Offset(
      size.width / 2 + f * c.x / c.z,
      size.height / 2 - f * c.y / c.z,
    );
  }

  /// 월드 좌표 → 그림 위의 점. 카메라 뒤에 있으면 null.
  Offset? project(Vec3 point, Size size) {
    final c = toCamera(point);
    return c.z < near ? null : projectCamera(c, size);
  }

  /// 평평한 다각형(벽, 바닥, 좌석 등받이 ...)을 그림 위의 다각형으로 바꿉니다.
  /// 카메라 뒤로 넘어가는 부분은 잘라 냅니다. 전부 뒤에 있으면 빈 목록.
  List<Offset> projectPolygon(List<Vec3> world, Size size) {
    final clipped = _clipNear(world.map(toCamera).toList());
    return [for (final c in clipped) projectCamera(c, size)];
  }

  /// near 평면(z = near)보다 앞에 있는 부분만 남깁니다.
  static List<Vec3> _clipNear(List<Vec3> polygon) {
    final result = <Vec3>[];
    for (var i = 0; i < polygon.length; i++) {
      final a = polygon[i];
      final b = polygon[(i + 1) % polygon.length];
      final aVisible = a.z >= near;
      final bVisible = b.z >= near;
      if (aVisible) result.add(a);
      if (aVisible != bVisible) {
        // 변 a→b 가 near 평면을 지나는 지점을 새 꼭짓점으로 추가
        final t = (near - a.z) / (b.z - a.z);
        result.add(Vec3.lerp(a, b, t));
      }
    }
    return result;
  }
}
