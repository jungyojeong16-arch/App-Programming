import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const WidgetLabApp());
}

/// 4주차 과제: 표시·배치·동작 위젯을 조합한 모바일 화면 하나.
/// 개인 프로젝트 '취향지도'의 홈 화면을 작게 줄인 연습판이다.
class WidgetLabApp extends StatelessWidget {
  const WidgetLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '취향지도 위젯 연습',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFFE8590C)),
      home: const TodayPlacesScreen(),
    );
  }
}

/// 화면에 보여 줄 가게 한 곳.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.reason,
  });

  final String id;
  final String name;
  final String category;
  final IconData icon;
  final String reason;
}

const List<Place> samplePlaces = [
  Place(
    id: 'a',
    name: '조용한 북카페 A',
    category: '카페',
    icon: Icons.local_cafe,
    reason: '조용해요 · 오래 있기 좋아요',
  ),
  Place(
    id: 'b',
    name: '정문 앞 국밥집 B',
    category: '한식',
    icon: Icons.ramen_dining,
    reason: '가까워요 · 혼밥하기 좋아요',
  ),
  Place(
    id: 'c',
    name: '브런치 카페 C',
    category: '카페',
    icon: Icons.brunch_dining,
    reason: '분위기가 좋아요 · 디저트',
  ),
];

/// 오늘의 가게 목록 화면.
/// 원본 상태는 '좋아요를 누른 가게 id 집합' 하나뿐이고,
/// 개수와 안내 문구는 그 집합에서 계산해 보여 준다.
class TodayPlacesScreen extends StatefulWidget {
  const TodayPlacesScreen({super.key});

  @override
  State<TodayPlacesScreen> createState() => _TodayPlacesScreenState();
}

class _TodayPlacesScreenState extends State<TodayPlacesScreen> {
  final Set<String> _likedIds = {};

  void _toggleLike(Place place) {
    setState(() {
      if (!_likedIds.remove(place.id)) {
        _likedIds.add(place.id);
      }
    });
  }

  String get _summaryText {
    if (_likedIds.isEmpty) {
      return '아직 좋아요를 누른 가게가 없어요';
    }
    return '좋아요 ${_likedIds.length}곳 · 내 취향에 반영했어요';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 가게'),
        backgroundColor: colors.primaryContainer,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const Key('summary'),
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _likedIds.isEmpty
                  ? colors.surfaceContainerHighest
                  : colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _likedIds.isEmpty ? Icons.explore_outlined : Icons.favorite,
                  color: colors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _summaryText,
                    key: const Key('summaryText'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: samplePlaces.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final place = samplePlaces[index];
                return _PlaceCard(
                  place: place,
                  liked: _likedIds.contains(place.id),
                  onLike: () => _toggleLike(place),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 가게 한 곳을 보여 주는 카드. 추천 이유와 좋아요 버튼을 함께 둔다.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.place,
    required this.liked,
    required this.onLike,
  });

  final Place place;
  final bool liked;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(place.icon, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: textTheme.titleMedium),
                  Text(place.category, style: textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text('추천 이유: ${place.reason}', style: textTheme.bodyMedium),
                ],
              ),
            ),
            liked
                ? FilledButton.icon(
                    key: Key('like_${place.id}'),
                    onPressed: onLike,
                    icon: const Icon(Icons.favorite),
                    label: const Text('취소'),
                  )
                : OutlinedButton.icon(
                    key: Key('like_${place.id}'),
                    onPressed: onLike,
                    icon: const Icon(Icons.favorite_border),
                    label: const Text('좋아요'),
                  ),
          ],
        ),
      ),
    );
  }
}
