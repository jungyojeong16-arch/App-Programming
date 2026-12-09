import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../models/worldcup_candidate.dart';
import '../services/taste_type.dart';
import '../state/recommend_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'onboarding_flow.dart';

/// 내 취향 탭: 취향 유형, 취향 정확도, 특성별 취향, 최근 반응, 추천 기준 안내.
class MyTasteScreen extends StatelessWidget {
  const MyTasteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecommendStore>();
    final type = tasteTypeOf(store.taste);
    final next = store.nextAccuracy;
    final sorted = kAttributeKeys.where((k) => k != 'price').toList()
      ..sort((a, b) => (store.taste[b] ?? 0).compareTo(store.taste[a] ?? 0));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          Text('${store.userName}님의 취향',
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFF7A52), Color(0xFFFF5A86)]),
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Row(
              children: [
                Text(type.emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('나의 취향 유형',
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(type.name,
                          key: const Key('taste-type'),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('취향 정확도',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                    const Spacer(),
                    Text('${store.accuracy}%',
                        key: const Key('taste-accuracy'),
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.brand)),
                  ],
                ),
                const SizedBox(height: 8),
                AccuracyBar(store.accuracy),
                const SizedBox(height: 6),
                Text(
                  next == null
                      ? '충분히 정확해졌어요'
                      : '${next.moreReactions}번만 더 반응하면 ${next.targetPercent}%가 돼요',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.brandDark, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('특성별 취향',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
          const SizedBox(height: 8),
          for (final key in sorted.take(6))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(kAttributeLabels[key]!,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: store.taste[key] ?? 0.5,
                        minHeight: 9,
                        backgroundColor: AppColors.chipOff,
                        valueColor: const AlwaysStoppedAnimation(AppColors.brand),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text('${((store.taste[key] ?? 0.5) * 100).round()}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 12, color: AppColors.sub)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Text('최근 반응 ${store.feedbackLog.length}건',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ink)),
          const SizedBox(height: 6),
          if (store.feedbackLog.isEmpty)
            const Text('가게 상세에서 😍 · 🙂 · 😕 를 눌러 보세요',
                style: TextStyle(fontSize: 13, color: AppColors.sub)),
          for (final f in store.feedbackLog.reversed.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${f.reaction.emoji} ${store.places.firstWhere((p) => p.id == f.placeId).name}'
                '${f.reasons.isEmpty ? '' : ' · ${f.reasons.map((r) => r.label).join(', ')}'}',
                style: const TextStyle(fontSize: 13, color: AppColors.ink),
              ),
            ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: const Text(
              '추천 기준 안내\n순위는 오직 내 취향과 가게 특성의 일치도로 정해요. '
              '광고비·평균 별점·리뷰 수는 쓰지 않아요.',
              style: TextStyle(fontSize: 12, color: AppColors.sub, height: 1.5),
            ),
          ),
          if (context.read<List<WorldcupCandidate>>().length == 16) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              key: const Key('reset-taste'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.line),
              ),
              onPressed: () => _confirmReset(context),
              child: const Text('취향 다시 설정하기', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('취향을 다시 설정할까요?'),
        content: const Text('지금까지의 반응과 저장한 가게가 지워지고, 취향 월드컵부터 다시 시작해요.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('다시 설정')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OnboardingFlow()),
      (_) => false,
    );
  }
}
