// =============================================================================
//  widgets/seat_view_preview.dart - 화면 위쪽의 "이 자리에서 보이는 화면" 미리보기
// =============================================================================
//
//  좌석을 바꾸면 카메라(눈 위치)가 이전 좌석에서 새 좌석으로 0.5초 동안
//  부드럽게 이동합니다. TweenAnimationBuilder 가 그 사이의 눈 위치를
//  매 프레임 계산해서 SeatViewPainter 에 넘겨 줍니다.
//
//      이전 좌석의 눈 ●─────────▶● 새 좌석의 눈
//                     Vec3Tween(lerp)
// =============================================================================

import 'package:flutter/material.dart';

import '../models/seat.dart';
import '../models/theater.dart';
import '../viewing/vec3.dart';
import '../viewing/view_metrics.dart';
import 'seat_view_painter.dart';

/// 고른 좌석에서 본 스크린 미리보기. 좌석이 없으면 안내 문구를 보여 줍니다.
class SeatViewPreview extends StatelessWidget {
  const SeatViewPreview({
    super.key,
    required this.theater,
    required this.seat,
    required this.audience,
    this.metrics,
  });

  final Theater theater;

  /// 미리보기할 좌석. null 이면 안내 문구.
  final Seat? seat;

  /// 머리를 그릴 다른 관객의 좌석.
  final Set<Seat> audience;

  /// 왼쪽 아래 점수 배지에 쓸 시야 분석 결과.
  final ViewMetrics? metrics;

  @override
  Widget build(BuildContext context) {
    final seat = this.seat;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: seat == null ? const _Placeholder() : _buildView(context, seat),
      ),
    );
  }

  Widget _buildView(BuildContext context, Seat seat) {
    return Stack(
      fit: StackFit.expand,
      children: [
        TweenAnimationBuilder<Vec3>(
          tween: Vec3Tween(end: theater.eyeOf(seat)),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOutCubic,
          builder: (context, eye, _) => CustomPaint(
            painter: SeatViewPainter(
              theater: theater,
              eye: eye,
              audience: audience,
            ),
          ),
        ),
        Positioned(
          left: 10,
          top: 10,
          child: _Badge(
            icon: Icons.visibility_outlined,
            text: '${seat.label}에서 본 화면',
          ),
        ),
        if (metrics case final metrics?)
          Positioned(
            left: 10,
            bottom: 10,
            child: _Badge(
              icon: Icons.star_rounded,
              text: '${metrics.score}점 · ${metrics.grade}',
            ),
          ),
      ],
    );
  }
}

/// 미리보기 위에 얹는 반투명 이름표.
class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// 아직 좌석을 고르지 않았을 때.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chair_outlined, size: 36, color: scheme.primary),
            const SizedBox(height: 8),
            const Text(
              '좌석을 누르면\n그 자리에서 보이는 화면을 미리 볼 수 있어요',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
