// =============================================================================
//  widgets/view_info_card.dart - 시야 분석 카드
// =============================================================================
//
//  ViewMetrics 가 계산한 숫자를 "화면 크기 / 고개 각도 / 보는 방향 / 앞사람"
//  네 줄로 보여 줍니다. 줄마다 초록·노랑·빨강 점으로 좋고 나쁨을 표시합니다.
// =============================================================================

import 'package:flutter/material.dart';

import '../models/seat.dart';
import '../viewing/view_metrics.dart';

class ViewInfoCard extends StatelessWidget {
  const ViewInfoCard({super.key, required this.seat, required this.metrics});

  final Seat seat;
  final ViewMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final m = metrics;
    final theme = Theme.of(context);

    final look = m.lookUpAngle >= 1
        ? '위로 ${m.lookUpAngle.round()}°'
        : m.lookUpAngle <= -1
            ? '아래로 ${(-m.lookUpAngle).round()}°'
            : '수평';
    final direction = m.sideAngle < 3
        ? '정면'
        : '${m.isLeftSide ? '왼쪽' : '오른쪽'} ${m.sideAngle.round()}°';
    final blocked = m.blockedRatio > 0 ? '아래 ${m.percentBlocked}% 가림' : '가림 없음';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${seat.label} 시야 분석',
                          style: theme.textTheme.titleMedium),
                      Text(
                        '스크린까지 ${m.distance.toStringAsFixed(1)}m',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                _ScoreBadge(score: m.score, grade: m.grade),
              ],
            ),
            const SizedBox(height: 12),
            _MetricRow(
              icon: Icons.fit_screen_outlined,
              title: '화면 크기',
              value: '시야각 ${m.screenAngle.round()}°',
              comment: m.sizeComment,
            ),
            _MetricRow(
              icon: Icons.swap_vert,
              title: '고개 각도',
              value: look,
              comment: m.neckComment,
            ),
            _MetricRow(
              icon: Icons.swap_horiz,
              title: '보는 방향',
              value: direction,
              comment: m.sideComment,
            ),
            _MetricRow(
              icon: Icons.person_outline,
              title: '앞사람',
              value: blocked,
              comment: m.blockComment,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.score, required this.grade});

  final int score;
  final String grade;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$score점',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: scheme.onPrimaryContainer,
            ),
          ),
          Text(
            grade,
            style: TextStyle(fontSize: 11, color: scheme.onPrimaryContainer),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.comment,
  });

  final IconData icon;
  final String title;
  final String value;
  final ViewComment comment;

  static Color colorOf(ViewLevel level) => switch (level) {
        ViewLevel.good => const Color(0xFF4CC38A),
        ViewLevel.okay => const Color(0xFFF5B942),
        ViewLevel.bad => const Color(0xFFFF6B6B),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: theme.textTheme.labelLarge),
                    const SizedBox(width: 8),
                    Text(value, style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 2),
                Text(comment.text, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 8),
            child: Icon(Icons.circle, size: 10, color: colorOf(comment.level)),
          ),
        ],
      ),
    );
  }
}
