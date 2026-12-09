import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/feedback_entry.dart';
import '../models/place.dart';
import '../state/recommend_store.dart';
import '../theme/app_theme.dart';

/// 원탭 피드백 버튼 3개 (😍 · 🙂 · 😕). 😕는 이유 시트를 띄운다.
class FeedbackBar extends StatelessWidget {
  const FeedbackBar(this.place, {super.key});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecommendStore>();
    final last = store.lastReactionFor(place.id);
    return Row(
      children: [
        for (final r in Reaction.values) ...[
          Expanded(
            child: _ReactionButton(
              key: Key('feedback-${r.name}'),
              reaction: r,
              selected: last == r,
              onTap: () => _react(context, r),
            ),
          ),
          if (r != Reaction.values.last) const SizedBox(width: 8),
        ],
      ],
    );
  }

  Future<void> _react(BuildContext context, Reaction reaction) async {
    final store = context.read<RecommendStore>();
    final messenger = ScaffoldMessenger.of(context);
    var reasons = const <FeedbackReason>[];
    if (reaction == Reaction.meh) {
      final picked = await showReasonSheet(context);
      if (picked == null) return; // 시트를 닫으면 반영하지 않는다.
      reasons = picked;
    }
    final result = store.sendFeedback(place, reaction, reasons: reasons);
    messenger.hideCurrentSnackBar();
    if (result == FeedbackResult.unchanged) {
      // 같은 반응은 한 번만 반영한다.
      messenger.showSnackBar(SnackBar(
        content: Text('이미 ${reaction.emoji} ${_withRo(reaction.label)} 반영했어요. 다른 반응을 누르면 바꿀 수 있어요'),
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    messenger.showSnackBar(SnackBar(
      content: Text(result == FeedbackResult.changed
          ? '반응을 ${reaction.emoji} ${_withRo(reaction.label)} 바꿨어요 · 취향 정확도 ${store.accuracy}%'
          : '취향에 반영했어요 · 취향 정확도 ${store.accuracy}%'),
      duration: const Duration(seconds: 3),
      action: SnackBarAction(label: '되돌리기', onPressed: store.undoLastFeedback),
    ));
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    super.key,
    required this.reaction,
    required this.selected,
    required this.onTap,
  });

  final Reaction reaction;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.brandSoft : AppColors.chipOff,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? AppColors.brand : Colors.transparent, width: 2),
          ),
          child: Column(
            children: [
              Text(reaction.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 2),
              Text(reaction.label,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 😕 이유 고르기. 반영하면 고른 이유 목록(빈 목록 가능), 닫으면 null.
Future<List<FeedbackReason>?> showReasonSheet(BuildContext context) {
  return showModalBottomSheet<List<FeedbackReason>>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _ReasonSheet(),
  );
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet();

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final Set<FeedbackReason> _picked = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('어떤 점이 아쉬웠나요?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink)),
            const SizedBox(height: 4),
            const Text('고른 이유는 내 취향에 더 크게 반영돼요 (선택)',
                style: TextStyle(fontSize: 13, color: AppColors.sub)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in FeedbackReason.values)
                  FilterChip(
                    key: Key('reason-${r.name}'),
                    label: Text(r.label),
                    selected: _picked.contains(r),
                    showCheckmark: false,
                    selectedColor: AppColors.brandSoft,
                    side: BorderSide(
                        color: _picked.contains(r) ? AppColors.brand : AppColors.line),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _picked.contains(r) ? AppColors.brandDark : AppColors.ink,
                    ),
                    onSelected: (on) => setState(() => on ? _picked.add(r) : _picked.remove(r)),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('reason-submit'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brand,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.of(context).pop(_picked.toList()),
                child: Text(_picked.isEmpty ? '이유 없이 반영하기' : '취향에 반영하기',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "최고로", "괜찮음으로"처럼 받침에 맞춰 (으)로를 붙인다.
String _withRo(String word) {
  final last = word.codeUnitAt(word.length - 1);
  if (last < 0xAC00 || last > 0xD7A3) return '$word(으)로';
  final jong = (last - 0xAC00) % 28;
  // 받침이 없거나 ㄹ(8)이면 "로", 그 밖의 받침이면 "으로"
  return (jong == 0 || jong == 8) ? '$word로' : '$word으로';
}
