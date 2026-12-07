import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/asset_repository.dart';
import 'data/local_storage.dart';
import 'data/sample_data.dart';
import 'models/place.dart';
import 'models/taste_profile.dart';
import 'models/worldcup_candidate.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_flow.dart';
import 'state/recommend_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final assets = AssetRepository();
  // 실제 앱은 assets/places.json의 가게 20곳과 월드컵 후보 16개를 쓴다.
  final places = await assets.loadPlaces();
  final candidates = await assets.loadWorldcup();
  final storage = await LocalStorage.open();
  final saved = storage.load();

  final store = saved == null
      ? RecommendStore(
          userName: '사용자', taste: neutralTaste(), places: places, onSave: storage.save)
      : RecommendStore.restore(saved, places: places, onSave: storage.save);

  runApp(TasteMapApp(
    places: places,
    candidates: candidates,
    store: store,
    startWithOnboarding: saved == null,
  ));
}

class TasteMapApp extends StatelessWidget {
  /// 인자 없이 만들면 테스트용 가게 3곳과 준교의 취향으로 홈부터 시작한다.
  const TasteMapApp({
    super.key,
    this.places = samplePlaces,
    this.candidates = const [],
    this.store,
    this.startWithOnboarding = false,
  });

  final List<Place> places;
  final List<WorldcupCandidate> candidates;
  final RecommendStore? store;

  /// 첫 실행이면 온보딩부터 보여 준다.
  final bool startWithOnboarding;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<List<WorldcupCandidate>>.value(value: candidates),
        ChangeNotifierProvider<RecommendStore>(
          create: (_) =>
              store ?? RecommendStore(userName: '준교', taste: junkyoTaste, places: places),
        ),
      ],
      child: MaterialApp(
        title: '취향지도',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: startWithOnboarding ? const OnboardingFlow() : const MainShell(),
      ),
    );
  }
}
