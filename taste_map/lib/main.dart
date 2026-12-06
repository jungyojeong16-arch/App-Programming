import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/sample_data.dart';
import 'screens/home_screen.dart';
import 'state/recommend_store.dart';

void main() {
  runApp(const TasteMapApp());
}

class TasteMapApp extends StatelessWidget {
  const TasteMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecommendStore(userName: '준교', taste: junkyoTaste, places: samplePlaces),
      child: MaterialApp(
        title: '취향지도',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFFFF5A36), useMaterial3: true),
        home: const HomeScreen(),
      ),
    );
  }
}
