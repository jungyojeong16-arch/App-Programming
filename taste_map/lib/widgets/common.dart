import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../theme/app_theme.dart';

/// 초록색 "일치도 88%" 배지. 70% 미만은 회색.
class MatchBadge extends StatelessWidget {
  const MatchBadge(this.percent, {super.key, this.compact = false});

  final int percent;

  /// true면 "88%"만 표시한다.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final low = percent < 70;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: low ? AppColors.chipOff : AppColors.goodSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        compact ? '$percent%' : '일치도 $percent%',
        style: TextStyle(
          color: low ? AppColors.sub : AppColors.good,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
    );
  }
}

/// 사진 대신 쓰는 카테고리 그라데이션 + 이모지.
class PlaceVisual extends StatelessWidget {
  const PlaceVisual(this.place, {super.key, this.size = 64, this.height, this.radius = 14});

  final Place place;
  final double size;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: height == null ? size : double.infinity,
      height: height ?? size,
      decoration: BoxDecoration(
        gradient: categoryGradient(place.category),
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      padding: EdgeInsets.all((height ?? size) * 0.12),
      // 이모지가 두 개여도 한 줄에 들어가도록 칸에 맞춰 줄인다.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          place.emoji.isEmpty ? '🍽️' : place.emoji,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(fontSize: (height ?? size) * 0.42),
        ),
      ),
    );
  }
}

/// 추천 이유 태그 줄. 비어 있으면 대체 문구를 보여준다.
class ReasonTagRow extends StatelessWidget {
  const ReasonTagRow(this.tags, {super.key, this.fallback});

  final List<String> tags;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return fallback == null
          ? const SizedBox.shrink()
          : Text(fallback!, style: const TextStyle(fontSize: 12, color: AppColors.sub));
    }
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: [
        for (final t in tags)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('#$t',
                style: const TextStyle(
                    color: AppColors.brandDark, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

/// 보라색 "새로운 발견" 라벨.
class DiscoveryLabel extends StatelessWidget {
  const DiscoveryLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.discoverySoft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text('새로운 발견',
          style: TextStyle(color: AppColors.discovery, fontSize: 11, fontWeight: FontWeight.w900)),
    );
  }
}

/// 취향 정확도 막대.
class AccuracyBar extends StatelessWidget {
  const AccuracyBar(this.percent, {super.key, this.height = 9, this.background = Colors.white});

  final int percent;
  final double height;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: percent / 100,
        minHeight: height,
        backgroundColor: background,
        valueColor: const AlwaysStoppedAnimation(AppColors.brand),
      ),
    );
  }
}
