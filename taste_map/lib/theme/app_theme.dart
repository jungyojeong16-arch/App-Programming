import 'package:material_ui/material_ui.dart';

/// 디자인 토큰 (발표 목업과 같은 색).
abstract final class AppColors {
  static const brand = Color(0xFFFF5A36);
  static const brandDark = Color(0xFFE2431F);
  static const brandSoft = Color(0xFFFFF0EA);
  static const ink = Color(0xFF1D1D1F);
  static const sub = Color(0xFF6E6E73);
  static const line = Color(0xFFECECEF);
  static const chipOff = Color(0xFFF2F2F4);
  static const good = Color(0xFF16A05A);
  static const goodSoft = Color(0xFFE6F6EC);
  static const discovery = Color(0xFF5B47C8);
  static const discoverySoft = Color(0xFFF7F4FF);
}

/// 모서리 둥글기.
abstract final class AppRadius {
  static const card = 18.0;
  static const pill = 999.0;
}

/// 카테고리별 카드 그라데이션. 샐러드는 양식에 포함한다.
const Map<String, List<Color>> kCategoryGradients = {
  '카페': [Color(0xFFF6E7D3), Color(0xFFE9CFAF)], // 베이지
  '디저트': [Color(0xFFFFE1EA), Color(0xFFF7C3E0)], // 분홍
  '한식': [Color(0xFFFFF3C4), Color(0xFFFFE08A)], // 노랑
  '분식': [Color(0xFFFFE0D6), Color(0xFFFFB9A3)], // 빨강
  '중식': [Color(0xFFFFD6D6), Color(0xFFF59B9B)], // 진한 빨강
  '양식': [Color(0xFFE9E3FF), Color(0xFFCFC3FF)], // 보라
  '일식': [Color(0xFFE4EEF9), Color(0xFFC9DBF2)], // 하늘
  '아시안': [Color(0xFFDDF0F7), Color(0xFFB7DDEB)], // 하늘(청록)
};

LinearGradient categoryGradient(String category) => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: kCategoryGradients[category] ?? const [AppColors.chipOff, AppColors.line],
    );

ThemeData buildAppTheme() => ThemeData(
      colorSchemeSeed: AppColors.brand,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
    );
