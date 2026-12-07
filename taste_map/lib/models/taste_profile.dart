import 'place.dart';

/// 사용자 취향 프로필. 기기에 저장된다.
class TasteProfile {
  const TasteProfile({
    required this.taste,
    this.feedbackCount = 0,
    this.onboardingSkipped = false,
    this.favoriteCategories = const [],
    this.importance = const {},
  });

  /// 온보딩 전 기본값: 12개 특성 모두 0.5.
  factory TasteProfile.neutral() => TasteProfile(taste: neutralTaste());

  factory TasteProfile.fromJson(Map<String, dynamic> json) => TasteProfile(
        taste: readAttributes(json['taste'] as Map<String, dynamic>),
        feedbackCount: (json['feedbackCount'] as num?)?.toInt() ?? 0,
        onboardingSkipped: json['onboardingSkipped'] as bool? ?? false,
        favoriteCategories: [
          for (final c in (json['favoriteCategories'] as List<dynamic>? ?? const [])) c as String,
        ],
        importance: {
          for (final e in (json['importance'] as Map<String, dynamic>? ?? const {}).entries)
            e.key: (e.value as num).toDouble(),
        },
      );

  /// 12개 특성 취향 (0~1).
  final Map<String, double> taste;

  /// 지금까지 남긴 피드백 수 (취향 정확도 계산에 쓴다).
  final int feedbackCount;

  /// 온보딩(월드컵·아는 가게 3곳)을 모두 건너뛰었는지.
  final bool onboardingSkipped;

  /// 선호 카테고리. 아는 가게 3곳의 카테고리에서 정한다.
  final List<String> favoriteCategories;

  /// 피드백 이유로 배운 특성 중요도 (없으면 1.0).
  final Map<String, double> importance;

  TasteProfile copyWith({
    Map<String, double>? taste,
    int? feedbackCount,
    bool? onboardingSkipped,
    List<String>? favoriteCategories,
    Map<String, double>? importance,
  }) =>
      TasteProfile(
        taste: taste ?? this.taste,
        feedbackCount: feedbackCount ?? this.feedbackCount,
        onboardingSkipped: onboardingSkipped ?? this.onboardingSkipped,
        favoriteCategories: favoriteCategories ?? this.favoriteCategories,
        importance: importance ?? this.importance,
      );

  Map<String, dynamic> toJson() => {
        'taste': taste,
        'feedbackCount': feedbackCount,
        'onboardingSkipped': onboardingSkipped,
        'favoriteCategories': favoriteCategories,
        'importance': importance,
      };
}

/// 12개 특성이 모두 0.5인 취향.
Map<String, double> neutralTaste() => {for (final k in kAttributeKeys) k: 0.5};
