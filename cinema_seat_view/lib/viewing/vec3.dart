// =============================================================================
//  viewing/vec3.dart - 3차원 좌표 (x, y, z)
// =============================================================================
//
//  상영관 안의 모든 위치(스크린 모서리, 내 눈, 앞사람 머리 ...)를
//  미터(m) 단위의 3차원 좌표로 나타냅니다.
//
//            y (위)
//            │
//            │      스크린은 z = 0 평면에 서 있고,
//            │      관객석은 z 가 커지는 쪽(스크린에서 멀어지는 쪽)에 있습니다.
//            └──────── x (스크린을 바라볼 때 오른쪽)
//           ╱
//          z (스크린에서 관객석 쪽으로)
// =============================================================================

import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// 3차원 벡터(위치 또는 방향).
@immutable
class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  /// 하늘 방향.
  static const up = Vec3(0, 1, 0);

  Vec3 operator +(Vec3 other) => Vec3(x + other.x, y + other.y, z + other.z);
  Vec3 operator -(Vec3 other) => Vec3(x - other.x, y - other.y, z - other.z);
  Vec3 operator *(double scale) => Vec3(x * scale, y * scale, z * scale);

  /// 내적: 두 방향이 얼마나 같은 쪽을 향하는지 (수직이면 0).
  double dot(Vec3 other) => x * other.x + y * other.y + z * other.z;

  /// 외적: 두 방향에 모두 수직인 방향.
  Vec3 cross(Vec3 other) => Vec3(
        y * other.z - z * other.y,
        z * other.x - x * other.z,
        x * other.y - y * other.x,
      );

  /// 길이 (두 점 사이의 거리를 구할 때 씁니다).
  double get length => math.sqrt(dot(this));

  /// 길이가 1 인 같은 방향의 벡터.
  Vec3 normalized() {
    final len = length;
    return len == 0 ? this : this * (1 / len);
  }

  /// a 와 b 사이의 t (0 ~ 1) 위치. 좌석을 옮길 때 시점을 부드럽게 움직이는 데 씁니다.
  static Vec3 lerp(Vec3 a, Vec3 b, double t) => a + (b - a) * t;

  @override
  bool operator ==(Object other) =>
      other is Vec3 && other.x == x && other.y == y && other.z == z;

  @override
  int get hashCode => Object.hash(x, y, z);

  @override
  String toString() =>
      'Vec3(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)}, ${z.toStringAsFixed(2)})';
}

/// TweenAnimationBuilder 로 "눈 위치"를 애니메이션하기 위한 Tween.
class Vec3Tween extends Tween<Vec3> {
  Vec3Tween({super.begin, super.end});

  @override
  Vec3 lerp(double t) => Vec3.lerp(begin!, end!, t);
}
