import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/recommend_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'place_detail_screen.dart';

/// 저장 탭: 🤍로 저장한 가게 목록.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecommendStore>();
    final saved = store.savedPlaces;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          const Text('저장한 곳',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
          const SizedBox(height: 14),
          if (saved.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(
                child: Text('마음에 드는 곳을 🤍로 저장해 보세요',
                    style: TextStyle(fontSize: 14, color: AppColors.sub)),
              ),
            ),
          for (final place in saved)
            Card(
              elevation: 0,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: const BorderSide(color: AppColors.line),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                leading: PlaceVisual(place, size: 52),
                title: Text(place.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('도보 ${place.walkMinutes}분 · ${place.category}'),
                trailing: MatchBadge(store.recommendationFor(place).matchPercent, compact: true),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => PlaceDetailScreen(place: place)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
