// =============================================================================
//  viewing/quad_transform.dart - 직사각형 그림을 사다리꼴에 딱 맞게 붙이기
// =============================================================================
//
//  스크린은 3D 공간의 직사각형이지만, 옆자리나 앞자리에서 보면
//  사다리꼴(정확히는 일반 사각형)로 보입니다.
//
//     정면에서 본 스크린       왼쪽 앞자리에서 본 스크린
//    ┌──────────┐          ┌───___
//    │          │          │      ‾‾‾───┐
//    │   영화   │    →     │            │   ← 가까운 왼쪽은 크게,
//    │          │          │      ___───┘      먼 오른쪽은 작게
//    └──────────┘          └───‾‾‾
//
//  영화 장면(직사각형 그림)을 그 사각형에 맞게 "찌그러뜨려" 그리려면
//  원근 변환 행렬(호모그래피)이 필요합니다. 직사각형의 네 모서리가
//  투영된 네 점으로 가도록 하는 3×3 행렬을 구해서, 플러터 Canvas 가 쓰는
//  4×4 행렬로 바꿔 돌려줍니다. 그러면 canvas.transform() 한 번으로
//  글자, 그림, 그라데이션 모두가 원근에 맞게 그려집니다.
//
//  (계산 방법: Paul Heckbert, "Fundamentals of Texture Mapping", 1989 의
//   "정사각형 → 사각형" 공식)
// =============================================================================

import 'dart:typed_data';
import 'dart:ui' show Offset, Size;

/// [source] 크기의 직사각형을 [quad] 네 점(왼쪽 위, 오른쪽 위, 오른쪽 아래,
/// 왼쪽 아래 순서)에 맞추는 Canvas 용 4×4 행렬(열 우선 순서)을 만듭니다.
Float64List quadTransform(Size source, List<Offset> quad) {
  assert(quad.length == 4, '꼭짓점 4개가 필요합니다');
  final p0 = quad[0], p1 = quad[1], p2 = quad[2], p3 = quad[3];

  final dx1 = p1.dx - p2.dx, dy1 = p1.dy - p2.dy;
  final dx2 = p3.dx - p2.dx, dy2 = p3.dy - p2.dy;
  final dx3 = p0.dx - p1.dx + p2.dx - p3.dx;
  final dy3 = p0.dy - p1.dy + p2.dy - p3.dy;

  // g, h 는 "원근감" 성분. 평행사변형이면 0 (원근감 없음)이 됩니다.
  final den = dx1 * dy2 - dx2 * dy1;
  final g = den == 0 ? 0.0 : (dx3 * dy2 - dx2 * dy3) / den;
  final h = den == 0 ? 0.0 : (dx1 * dy3 - dx3 * dy1) / den;

  final a = p1.dx - p0.dx + g * p1.dx;
  final b = p3.dx - p0.dx + h * p3.dx;
  final c = p0.dx;
  final d = p1.dy - p0.dy + g * p1.dy;
  final e = p3.dy - p0.dy + h * p3.dy;
  final f = p0.dy;

  // 위 공식은 (0,0)~(1,1) 정사각형 기준이므로 그림 크기로 나눠 줍니다.
  final sx = 1 / source.width;
  final sy = 1 / source.height;

  // 화면 x = (a·u + b·v + c) / (g·u + h·v + 1)
  // 화면 y = (d·u + e·v + f) / (g·u + h·v + 1)
  return Float64List.fromList([
    a * sx, d * sx, 0, g * sx, // 1열
    b * sy, e * sy, 0, h * sy, // 2열
    0, 0, 1, 0, //                3열 (z 는 그대로)
    c, f, 0, 1, //                4열
  ]);
}

/// [matrix] 로 점 하나를 변환합니다. (테스트에서 결과를 확인할 때 씁니다)
Offset applyTransform(Float64List matrix, Offset point) {
  final x = matrix[0] * point.dx + matrix[4] * point.dy + matrix[12];
  final y = matrix[1] * point.dx + matrix[5] * point.dy + matrix[13];
  final w = matrix[3] * point.dx + matrix[7] * point.dy + matrix[15];
  return Offset(x / w, y / w);
}
