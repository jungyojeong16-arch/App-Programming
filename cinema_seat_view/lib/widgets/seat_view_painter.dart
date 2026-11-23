// =============================================================================
//  widgets/seat_view_painter.dart - ★ 좌석에서 본 상영관을 그리는 CustomPainter
// =============================================================================
//
//  ■ 그리는 순서 = 먼 것부터 가까운 것으로 (화가 알고리즘, Painter's algorithm)
//    화가가 배경을 먼저 칠하고 그 위에 가까운 물체를 덧칠하듯,
//    나중에 그린 것이 먼저 그린 것을 덮습니다.
//
//      1) 상영관 벽·천장·바닥   (가장 먼 배경)
//      2) 스크린 + 영화 장면     (원근 변환으로 사다리꼴에 맞춰 그림)
//      3) 앞줄 좌석과 관객       A열(스크린 쪽, 멀다) → 내 앞줄(가깝다) 순서로
//         한 좌석 안에서는 머리·어깨 → 등받이 순서 (등받이가 내 쪽에 더 가까움)
//
//  ■ 모든 점은 SeatCamera 로 투영합니다.
//    3D 좌표(m) ── camera.project / projectPolygon ──▶ 그림 위의 점(px)
// =============================================================================

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../models/seat.dart';
import '../models/theater.dart';
import '../viewing/quad_transform.dart';
import '../viewing/seat_camera.dart';
import '../viewing/vec3.dart';
import 'movie_frame.dart';

/// [eye] 위치에서 스크린 중앙을 바라본 모습을 그립니다.
class SeatViewPainter extends CustomPainter {
  SeatViewPainter({
    required this.theater,
    required this.eye,
    required this.audience,
  });

  /// 미리보기 그림의 가로 시야각. 사람이 영화를 볼 때 편하게 들어오는 범위와 비슷하게.
  static const fovDegrees = 75.0;

  final Theater theater;

  /// 카메라(눈) 위치. 좌석을 바꾸면 애니메이션으로 조금씩 움직입니다.
  final Vec3 eye;

  /// 머리를 그릴 좌석 (사람이 앉아 있는 좌석).
  final Set<Seat> audience;

  // 색상
  static const _background = Color(0xFF050508);
  static const _ceiling = Color(0xFF0B0B10);
  static const _sideWall = Color(0xFF1A1A24);
  static const _frontWall = Color(0xFF121219);
  static const _floor = Color(0xFF101015);
  static const _seatBack = Color(0xFF4A1A24);
  static const _seatEdge = Color(0xFF7A2E3B);
  static const _person = Color(0xFF0B0B0F);
  static const _rimLight = Color(0x554A7BD8);

  @override
  void paint(Canvas canvas, Size size) {
    final camera = SeatCamera.lookAt(
      eye: eye,
      target: theater.screenCenter,
      fovDegrees: fovDegrees,
    );

    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = _background);

    _paintRoom(canvas, size, camera);
    _paintScreen(canvas, size, camera);
    _paintRowsInFront(canvas, size, camera);
  }

  // ---------------------------------------------------------------------------
  // 1) 상영관
  // ---------------------------------------------------------------------------

  void _paintRoom(Canvas canvas, Size size, SeatCamera camera) {
    final w = theater.roomWidth / 2;
    final h = theater.roomHeight;
    final d = theater.roomDepth;

    void face(List<Vec3> corners, Color color) =>
        _fillPolygon(canvas, camera.projectPolygon(corners, size), color);

    // 상영관 안쪽에서 보면 면끼리 겹치지 않으므로 순서는 상관없습니다.
    face([Vec3(-w, h, 0), Vec3(w, h, 0), Vec3(w, h, d), Vec3(-w, h, d)],
        _ceiling);
    face([Vec3(-w, 0, 0), Vec3(-w, h, 0), Vec3(-w, h, d), Vec3(-w, 0, d)],
        _sideWall);
    face([Vec3(w, 0, 0), Vec3(w, h, 0), Vec3(w, h, d), Vec3(w, 0, d)],
        _sideWall);
    face([Vec3(-w, 0, 0), Vec3(w, 0, 0), Vec3(w, h, 0), Vec3(-w, h, 0)],
        _frontWall);
    face(
        [Vec3(-w, 0, 0), Vec3(w, 0, 0), Vec3(w, 0, d), Vec3(-w, 0, d)], _floor);

    // 옆벽의 작은 조명 (거리감을 느끼게 해 줍니다)
    final lamp = Paint()
      ..color = const Color(0xFFFFC98A)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    for (var z = 3.0; z < d; z += 3) {
      for (final x in [-w + 0.01, w - 0.01]) {
        final c = camera.toCamera(Vec3(x, 3.2, z));
        if (c.z < SeatCamera.near) continue;
        final radius = camera.focalLength(size) * 0.06 / c.z;
        canvas.drawCircle(camera.projectCamera(c, size), radius, lamp);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 2) 스크린
  // ---------------------------------------------------------------------------

  void _paintScreen(Canvas canvas, Size size, SeatCamera camera) {
    final corners = theater.screenCorners;
    final points = camera.projectPolygon(corners, size);
    if (points.length < 3) return;
    final outline = Path()..addPolygon(points, true);

    // 스크린 빛이 주변 벽에 번지는 효과
    canvas.drawPath(
      outline,
      Paint()
        ..color = const Color(0x664A7BD8)
        ..maskFilter =
            MaskFilter.blur(BlurStyle.normal, size.shortestSide * .06),
    );

    final allInFront =
        corners.every((p) => camera.toCamera(p).z >= SeatCamera.near);
    if (allInFront && points.length == 4) {
      // ★ 평평한 영화 장면을 투영된 네 점에 맞춰 원근 변환해서 그립니다.
      canvas.save();
      canvas.transform(quadTransform(MovieFrame.size, points));
      MovieFrame.paint(canvas);
      canvas.restore();
    } else {
      // (이 상영관 치수에서는 생기지 않지만) 스크린 일부가 카메라 뒤라면 단색으로
      canvas.drawPath(outline, Paint()..color = const Color(0xFF8FB3E8));
    }
  }

  // ---------------------------------------------------------------------------
  // 3) 앞줄 좌석과 관객
  // ---------------------------------------------------------------------------

  void _paintRowsInFront(Canvas canvas, Size size, SeatCamera camera) {
    final w = theater.roomWidth / 2;
    final half = theater.rowPitch / 2;

    for (var row = 0; row < theater.rowCount; row++) {
      final z = theater.rowDistance(row);
      if (z > eye.z - half) break; // 내 줄부터는 카메라 옆·뒤라서 그리지 않음
      final floor = theater.floorHeight(row);

      // 그 줄의 계단 바닥
      _fillPolygon(
        canvas,
        camera.projectPolygon([
          Vec3(-w, floor, z - half),
          Vec3(w, floor, z - half),
          Vec3(w, floor, z + half),
          Vec3(-w, floor, z + half),
        ], size),
        row.isEven ? const Color(0xFF14141A) : const Color(0xFF111116),
      );

      for (var number = 1; number <= theater.seatsPerRow; number++) {
        final seat = Seat(row, number);
        if (audience.contains(seat)) _paintPerson(canvas, size, camera, seat);
        _paintSeatBack(canvas, size, camera, seat);
      }
    }
  }

  /// 앞사람의 어깨와 머리 (뒤에서 보면 어두운 실루엣).
  void _paintPerson(Canvas canvas, Size size, SeatCamera camera, Seat seat) {
    final x = theater.seatX(seat.number);
    final z = theater.rowDistance(seat.row);
    final floor = theater.floorHeight(seat.row);
    final paint = Paint()..color = _person;

    // 어깨: 위쪽이 둥근 사각형
    final shoulders = camera.projectPolygon([
      Vec3(x - .22, floor + 1.05, z),
      Vec3(x + .22, floor + 1.05, z),
      Vec3(x + .22, floor + .80, z),
      Vec3(x - .22, floor + .80, z),
    ], size);
    if (shoulders.length == 4) {
      final rect = _bounds(shoulders);
      final r = Radius.circular(rect.width * .35);
      canvas.drawRRect(
          RRect.fromRectAndCorners(rect, topLeft: r, topRight: r), paint);
    }

    // 머리: 타원. 멀수록 작게 (반지름 × f / 깊이)
    final c = camera.toCamera(theater.headCenterOf(seat));
    if (c.z < SeatCamera.near) return;
    final f = camera.focalLength(size);
    final head = Rect.fromCenter(
      center: camera.projectCamera(c, size),
      width: 2 * f * Theater.headRadiusX / c.z,
      height: 2 * f * Theater.headRadiusY / c.z,
    );
    canvas.drawOval(head, paint);
    // 스크린 빛을 받은 정수리 윤곽 (위쪽 반원만)
    canvas.drawArc(
      head,
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _rimLight,
    );
  }

  /// 좌석 등받이 (뒤에서 본 모습).
  void _paintSeatBack(Canvas canvas, Size size, SeatCamera camera, Seat seat) {
    final x = theater.seatX(seat.number);
    final z = theater.rowDistance(seat.row) + 0.2; // 머리보다 내 쪽으로 20cm
    final floor = theater.floorHeight(seat.row);
    final top = floor + 0.92;

    final points = camera.projectPolygon([
      Vec3(x - .24, top, z),
      Vec3(x + .24, top, z),
      Vec3(x + .24, floor + .15, z),
      Vec3(x - .24, floor + .15, z),
    ], size);
    _fillPolygon(canvas, points, _seatBack);

    // 등받이 윗부분 테두리 (스크린 빛이 살짝 비친 느낌)
    final edgeLeft = camera.project(Vec3(x - .24, top, z), size);
    final edgeRight = camera.project(Vec3(x + .24, top, z), size);
    if (edgeLeft != null && edgeRight != null) {
      canvas.drawLine(
        edgeLeft,
        edgeRight,
        Paint()
          ..color = _seatEdge
          ..strokeWidth = 1.2,
      );
    }
  }

  // ---------------------------------------------------------------------------

  static void _fillPolygon(Canvas canvas, List<Offset> points, Color color) {
    if (points.length < 3) return;
    canvas.drawPath(Path()..addPolygon(points, true), Paint()..color = color);
  }

  static Rect _bounds(List<Offset> points) {
    var left = points.first.dx, right = left;
    var top = points.first.dy, bottom = top;
    for (final p in points) {
      if (p.dx < left) left = p.dx;
      if (p.dx > right) right = p.dx;
      if (p.dy < top) top = p.dy;
      if (p.dy > bottom) bottom = p.dy;
    }
    return Rect.fromLTRB(left, top, right, bottom);
  }

  @override
  bool shouldRepaint(SeatViewPainter oldDelegate) =>
      oldDelegate.eye != eye ||
      oldDelegate.theater != theater ||
      !setEquals(oldDelegate.audience, audience);
}
