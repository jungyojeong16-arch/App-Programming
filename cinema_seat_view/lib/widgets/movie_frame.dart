// =============================================================================
//  widgets/movie_frame.dart - 스크린에 띄울 영화 장면 한 컷
// =============================================================================
//
//  실제 영상 대신 노을 풍경을 직접 그립니다. 이 장면은 1850 × 1000 크기의
//  "평평한" 그림으로 그리고, 미리보기에서는 원근 변환(quad_transform.dart)을
//  걸어서 좌석에서 보이는 모양대로 찌그러뜨립니다.
//
//  화면 아래쪽에 자막을 넣어 두었습니다. 앞사람 머리가 자막을 가리는지,
//  옆자리에서 자막이 얼마나 비스듬해지는지 바로 확인할 수 있습니다.
// =============================================================================

import 'package:flutter/painting.dart';

/// 영화 장면 한 컷을 그리는 도구.
class MovieFrame {
  MovieFrame._();

  /// 장면 크기. 스크린 비율(1.85 : 1)과 같습니다.
  static const size = Size(1850, 1000);

  /// 자막 문구.
  static const subtitle = '자막은 이 위치에 나와요';

  /// (0, 0) ~ [size] 범위에 장면을 그립니다.
  static void paint(Canvas canvas) {
    final rect = Offset.zero & size;

    // 하늘: 위는 짙은 파랑, 아래로 갈수록 노을빛
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1D3B78), Color(0xFF6C6FB8), Color(0xFFF2A65A)],
          stops: [0, 0.45, 0.78],
        ).createShader(rect),
    );

    // 해
    canvas.drawCircle(
      const Offset(1280, 610),
      120,
      Paint()..color = const Color(0xFFFFE7A3),
    );

    // 먼 산
    canvas.drawPath(
      _mountains(const [
        Offset(0, 700), Offset(250, 520), Offset(480, 640), Offset(760, 470),
        Offset(1050, 650), Offset(1350, 540), Offset(1600, 620),
        Offset(1850, 500), //
      ]),
      Paint()..color = const Color(0xFF6A5A9C),
    );

    // 가까운 산
    canvas.drawPath(
      _mountains(const [
        Offset(0, 820), Offset(300, 700), Offset(620, 800), Offset(900, 690),
        Offset(1250, 820), Offset(1550, 720), Offset(1850, 800), //
      ]),
      Paint()..color = const Color(0xFF2C2547),
    );

    // 자막
    final text = TextPainter(
      text: const TextSpan(
        text: subtitle,
        style: TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 66,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(blurRadius: 8, color: Color(0xCC000000))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset((size.width - text.width) / 2, 880));
    text.dispose();

    // 스크린 테두리
    canvas.drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0x55FFFFFF),
    );
  }

  /// 능선 꼭짓점을 이어서 아래쪽 끝까지 채운 산 모양.
  static Path _mountains(List<Offset> ridge) {
    final path = Path()..moveTo(ridge.first.dx, ridge.first.dy);
    for (final p in ridge.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    return path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }
}
