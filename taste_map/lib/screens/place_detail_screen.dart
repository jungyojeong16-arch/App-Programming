import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../services/recommender.dart';
import '../state/recommend_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/feedback_bar.dart';

/// 가게 상세: 일치도, 추천 이유, 원탭 피드백, 메뉴, 저장.
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecommendStore>();
    final rec = store.recommendationFor(place);
    final reasonKeys = store.reasonKeysFor(place);
    final tags = store.reasonTagsFor(place);
    final saved = store.isSaved(place.id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Stack(
                    children: [
                      PlaceVisual(place, height: 190, radius: 0),
                      Positioned(
                        left: 8,
                        top: MediaQuery.paddingOf(context).top + 4,
                        child: IconButton.filledTonal(
                          key: const Key('detail-back'),
                          style: IconButton.styleFrom(backgroundColor: Colors.white70),
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(place.name,
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.ink)),
                            ),
                            MatchBadge(rec.matchPercent, key: const Key('detail-match')),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            '도보 ${place.walkMinutes}분',
                            if (place.priceExample.isNotEmpty) place.priceExample,
                            if (place.hours.isNotEmpty) place.hours,
                          ].join(' · '),
                          style: const TextStyle(fontSize: 13, color: AppColors.sub),
                        ),
                        const SizedBox(height: 16),
                        _WhyBox(
                          userName: store.userName,
                          place: place,
                          taste: store.taste,
                          reasonKeys: reasonKeys,
                          hasValueTag: tags.contains(kValueTag),
                        ),
                        const SizedBox(height: 16),
                        const Text('다녀왔다면 한 번만 눌러 주세요',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
                        const SizedBox(height: 8),
                        FeedbackBar(place),
                        if (place.menus.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          const Text('대표 메뉴',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final m in place.menus)
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.chipOff,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text('${m.name} ${_won(m.price)}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.sub,
                                          fontWeight: FontWeight.w700)),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('save-button'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: AppColors.line),
                        foregroundColor: AppColors.ink,
                      ),
                      onPressed: () => store.toggleSave(place.id),
                      icon: Icon(saved ? Icons.favorite : Icons.favorite_border,
                          color: saved ? AppColors.brand : AppColors.ink),
                      label: Text(saved ? '저장됨' : '저장',
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('길찾기는 준비 중이에요')),
                      ),
                      icon: const Icon(Icons.near_me),
                      label: const Text('길찾기', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "왜 OO님께 추천했나요?" 박스: 이유 특성별 막대 + 광고 없음 문구.
class _WhyBox extends StatelessWidget {
  const _WhyBox({
    required this.userName,
    required this.place,
    required this.taste,
    required this.reasonKeys,
    required this.hasValueTag,
  });

  final String userName;
  final Place place;
  final Map<String, double> taste;
  final List<String> reasonKeys;
  final bool hasValueTag;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('why-box'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFB),
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('왜 $userName님께 추천했나요?',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
          const SizedBox(height: 10),
          if (reasonKeys.isEmpty && !hasValueTag)
            const Text(kFallbackReason, style: TextStyle(fontSize: 13, color: AppColors.sub)),
          for (final key in reasonKeys)
            _bar(kReasonTagLabels[key]!, (taste[key] ?? 0.5) * (place.attributes[key] ?? 0.5)),
          if (hasValueTag) _bar(kValueTag, 1 - (place.attributes['price'] ?? 0.5)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.goodSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text('✓ 광고·평균 별점은 순위에 쓰지 않아요',
                style: TextStyle(
                    color: AppColors.good, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _bar(String label, double value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: const Color(0xFFEFEFF2),
                valueColor: const AlwaysStoppedAnimation(AppColors.good),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _won(int price) {
  final s = price.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '$buf원';
}
