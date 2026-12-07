import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/asset_repository.dart';
import 'data/sample_data.dart';
import 'models/place.dart';
import 'screens/main_shell.dart';
import 'state/recommend_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 실제 앱은 assets/places.json의 가게 20곳을 쓴다.
  final places = await AssetRepository().loadPlaces();
  runApp(TasteMapApp(places: places));
}

class TasteMapApp extends StatelessWidget {
  /// places를 주지 않으면 테스트용 가게 3곳(sample_data.dart)을 쓴다.
  const TasteMapApp({super.key, this.places = samplePlaces});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecommendStore(userName: '준교', taste: junkyoTaste, places: places),
      child: MaterialApp(
        title: '취향지도',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const MainShell(),
      ),
    );
  }
}
