import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/situation.dart';
import '../services/recommender.dart';
import '../state/recommend_store.dart';

const _brand = Color(0xFFFF5A36);
const _ink = Color(0xFF1D1D1F);
const _sub = Color(0xFF6E6E73);
const _good = Color(0xFF16A05A);
const _goodSoft = Color(0xFFE6F6EC);

/// 홈: 상황 칩 + 맞춤 추천 목록.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecommendStore>();
    final items = store.recommendations;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            const Text('📍 취향지도',
                style: TextStyle(color: _brand, fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 8),
            Text(
              '${store.userName}님, 지금 ${store.situation.phrase} 곳이에요',
              key: const Key('greeting'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _ink),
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
                    selectedColor: _ink,
                    labelStyle: TextStyle(
                      color: store.situation == s ? Colors.white : _sub,
                      fontWeight: FontWeight.w700,
                    ),
                    showCheckmark: false,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < items.length; i++) _PlaceCard(rank: i + 1, item: items[i]),
          ],
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.rank, required this.item});

  final int rank;
  final Recommendation item;

  @override
  Widget build(BuildContext context) {
    final top = rank == 1;
    return Container(
      key: Key('rank-$rank'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: top ? _brand : const Color(0xFFECECEF), width: top ? 2 : 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: top ? _brand : const Color(0xFFF2F2F4),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text('$rank위',
                style: TextStyle(
                    color: top ? Colors.white : _sub, fontWeight: FontWeight.w900, fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.place.name,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _ink)),
                Text('도보 ${item.place.walkMinutes}분 · ${item.place.category}',
                    style: const TextStyle(fontSize: 12, color: _sub)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration:
                BoxDecoration(color: _goodSoft, borderRadius: BorderRadius.circular(999)),
            child: Text('일치도 ${item.matchPercent}%',
                style: const TextStyle(color: _good, fontWeight: FontWeight.w900, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
