import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'map_placeholder_screen.dart';
import 'my_taste_screen.dart';
import 'saved_screen.dart';

/// 하단 탭 4개: 홈 · 지도 · 저장 · 내 취향.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _index,
        children: const [HomeScreen(), MapPlaceholderScreen(), SavedScreen(), MyTasteScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.brandSoft,
        height: 64,
        destinations: const [
          NavigationDestination(
              key: Key('tab-home'), icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '홈'),
          NavigationDestination(
              key: Key('tab-map'), icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: '지도'),
          NavigationDestination(
              key: Key('tab-saved'),
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: '저장'),
          NavigationDestination(
              key: Key('tab-taste'),
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: '내 취향'),
        ],
      ),
    );
  }
}
