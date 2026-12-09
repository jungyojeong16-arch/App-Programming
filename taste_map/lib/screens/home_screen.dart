import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/situation.dart';
import '../services/recommender.dart';
import '../state/recommend_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'place_detail_screen.dart';

/// 홈: 상황 칩 + 맞춤 추천 목록.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecommendStore>();
    final items = store.recommendations;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          Row(
            children: [
              const Text('📍 취향지도',
                  style: TextStyle(
                      color: AppColors.brand, fontWeight: FontWeight.w900, fontSize: 18)),
              const Spacer(),
              Container(
                key: const Key('home-accuracy'),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text('취향 정확도 ${store.accuracy}%',
                    style: const TextStyle(
                        color: AppColors.brandDark, fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${store.userName}님, 지금 ${store.situation.phrase} 곳이에요',
            key: const Key('greeting'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ink),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in Situation.values)
                ChoiceChip(
                  key: Key('chip-${s.name}'),
                  label: Text(s.label),
                  selected: store.situation == s,
                  onSelected: (_) => store.selectSituation(s),
                  selectedColor: AppColors.ink,
                  labelStyle: TextStyle(
                    color: store.situation == s ? Colors.white : AppColors.sub,
                    fontWeight: FontWeight.w700,
                  ),
                  showCheckmark: false,
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++)
            i == 0
                ? _TopCard(item: items[i], tags: store.reasonTagsFor(items[i].place))
                : _PlaceCard(
                    rank: i + 1, item: items[i], tags: store.reasonTagsFor(items[i].place)),
        ],
      ),
    );
  }
}

void _openDetail(BuildContext context, Recommendation item) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PlaceDetailScreen(place: item.place)),
  );
}

/// 1위 큰 카드.
class _TopCard extends StatelessWidget {
  const _TopCard({required this.item, required this.tags});

  final Recommendation item;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final place = item.place;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        key: const Key('rank-1'),
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.brand, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openDetail(context, item),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  PlaceVisual(place, height: 112, radius: 0),
                  Positioned(left: 10, top: 10, child: _RankPill(1, top: true)),
                  if (item.isDiscovery)
                    const Positioned(right: 10, top: 10, child: DiscoveryLabel()),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(place.name,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink)),
                        ),
                        MatchBadge(item.matchPercent),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ReasonTagRow(tags, fallback: kFallbackReason),
                    const SizedBox(height: 6),
                    Text(_meta(place.walkMinutes, place.priceExample, place.category),
                        style: const TextStyle(fontSize: 12, color: AppColors.sub)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 2위 이하 카드. 일치도 70% 미만은 흐리게.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.rank, required this.item, required this.tags});

  final int rank;
  final Recommendation item;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final place = item.place;
    return Opacity(
      opacity: item.matchPercent < 70 ? 0.55 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          key: Key('rank-$rank'),
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
            side: const BorderSide(color: AppColors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openDetail(context, item),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  PlaceVisual(place, size: 60),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _RankPill(rank),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(place.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.ink)),
                            ),
                          ],
                        ),
                        if (item.isDiscovery)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: DiscoveryLabel(),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          tags.isEmpty
                              ? _meta(place.walkMinutes, '', place.category)
                              : tags.map((t) => '#$t').join(' '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              color: tags.isEmpty ? AppColors.sub : AppColors.brandDark,
                              fontWeight: tags.isEmpty ? FontWeight.w500 : FontWeight.w700),
                        ),
                        if (tags.isNotEmpty)
                          Text(_meta(place.walkMinutes, '', place.category),
                              style: const TextStyle(fontSize: 12, color: AppColors.sub)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  MatchBadge(item.matchPercent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RankPill extends StatelessWidget {
  const _RankPill(this.rank, {this.top = false});

  final int rank;
  final bool top;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: top ? AppColors.brand : AppColors.chipOff,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text('$rank위',
          style: TextStyle(
              color: top ? Colors.white : AppColors.sub, fontWeight: FontWeight.w900, fontSize: 12)),
    );
  }
}

String _meta(int walkMinutes, String priceExample, String category) =>
    [
      '도보 $walkMinutes분',
      if (priceExample.isNotEmpty) priceExample else category,
    ].join(' · ');
