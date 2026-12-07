import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 지도 탭 (MVP에서는 안내만).
class MapPlaceholderScreen extends StatelessWidget {
  const MapPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🗺️', style: TextStyle(fontSize: 48)),
            SizedBox(height: 10),
            Text('지도는 곧 열려요',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink)),
            SizedBox(height: 4),
            Text('지금은 홈에서 맞춤 추천을 확인해 주세요',
                style: TextStyle(fontSize: 13, color: AppColors.sub)),
          ],
        ),
      ),
    );
  }
}
