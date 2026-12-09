import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../models/worldcup_candidate.dart';
import '../services/taste_learning.dart';
import '../services/taste_type.dart';
import '../services/worldcup_game.dart';
import '../state/recommend_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

/// 첫 실행 온보딩: 닉네임 → 취향 월드컵 → 아는 가게 3곳 → 취향 유형 결과.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

enum _Step { nickname, worldcup, places, result }

class _OnboardingFlowState extends State<OnboardingFlow> {
  _Step _step = _Step.nickname;
  final _nameController = TextEditingController();
  late WorldcupGame _game;
  final List<Place> _picked = [];
  Map<String, double>? _taste;

  @override
  void initState() {
    super.initState();
    _game = WorldcupGame(context.read<List<WorldcupCandidate>>());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _name => _nameController.text.trim().isEmpty ? '사용자' : _nameController.text.trim();

  void _finishPlaces({required bool skip}) {
    if (skip) _picked.clear();
    _taste = initialTaste(
      worldcupTaste: tasteFromWorldcup(_game.picks, winner: _game.champion),
      placesTaste: tasteFromPlaces(_picked),
    );
    setState(() => _step = _Step.result);
  }

  void _start() {
    context.read<RecommendStore>().completeOnboarding(
          userName: _name,
          taste: _taste!,
          favoriteCategories: favoriteCategoriesFrom(_picked),
        );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: switch (_step) {
          _Step.nickname => _nicknameStep(),
          _Step.worldcup => _worldcupStep(),
          _Step.places => _placesStep(),
          _Step.result => _resultStep(),
        },
      ),
    );
  }

  // ① 닉네임
  Widget _nicknameStep() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📍 취향지도',
              style: TextStyle(color: AppColors.brand, fontWeight: FontWeight.w900, fontSize: 20)),
          const SizedBox(height: 16),
          const Text('별점 4.5가 아니라,\n나에게 맞는 곳을 찾아 드릴게요',
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.ink, height: 1.3)),
          const SizedBox(height: 8),
          const Text('30초면 끝나요. 먼저 이름을 알려 주세요.',
              style: TextStyle(fontSize: 14, color: AppColors.sub)),
          const SizedBox(height: 28),
          TextField(
            key: const Key('nickname-field'),
            controller: _nameController,
            maxLength: 10,
            decoration: InputDecoration(
              hintText: '닉네임 (예: 준교)',
              filled: true,
              fillColor: AppColors.chipOff,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const Spacer(),
          _primaryButton(
            key: const Key('nickname-next'),
            label: '취향 월드컵 시작하기',
            onPressed: () => setState(() => _step = _Step.worldcup),
          ),
        ],
      ),
    );
  }

  // ② 취향 월드컵
  Widget _worldcupStep() {
    final (a, b) = _game.currentPair;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text('취향 월드컵',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ink)),
              const Spacer(),
              Text(
                '${_game.round.label} · ${_game.matchNumber} / ${_game.matchesInRound}',
                key: const Key('worldcup-progress'),
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.brand),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AccuracyBar(((_game.pickCount / WorldcupGame.totalPicks) * 100).round(),
              height: 8, background: AppColors.chipOff),
          const SizedBox(height: 14),
          const Text('둘 중 더 끌리는 곳은?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ink)),
          const SizedBox(height: 10),
          Expanded(child: _candidateCard(a, const Key('worldcup-top'), 0)),
          const SizedBox(height: 4),
          Center(
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
              child: const Text('VS',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: _candidateCard(b, const Key('worldcup-bottom'), 1)),
          const SizedBox(height: 10),
          const Text('탭 한 번으로 선택 · 30초면 끝나요',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.sub, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _candidateCard(WorldcupCandidate c, Key key, int index) {
    const gradients = [
      [Color(0xFFE4EEF9), Color(0xFFC9DBF2)],
      [Color(0xFFFFD9B8), Color(0xFFF5A3A8)],
    ];
    return Material(
      key: key,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() {
          _game.pick(c);
          if (_game.isFinished) _step = _Step.places;
        }),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradients[index]),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(c.emoji, style: const TextStyle(fontSize: 54)),
              const SizedBox(height: 6),
              Text(c.title,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.ink)),
              const SizedBox(height: 2),
              Text(c.subtitle, style: const TextStyle(fontSize: 13, color: AppColors.sub)),
            ],
          ),
        ),
      ),
    );
  }

  // ③ 아는 가게 3곳
  Widget _placesStep() {
    final places = context.read<RecommendStore>().places;
    final left = 3 - _picked.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${_picked.length} / 3 선택',
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.brand)),
          const SizedBox(height: 4),
          const Text('자주 가는 가게\n3곳만 골라 주세요',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink, height: 1.3)),
          const SizedBox(height: 4),
          const Text('고른 가게의 특징으로 내 취향을 바로 알아내요',
              style: TextStyle(fontSize: 13, color: AppColors.sub)),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.82,
              children: [
                for (final p in places) _placeTile(p),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _primaryButton(
            key: const Key('pick-next'),
            label: left > 0 ? '$left곳만 더 고르면 추천 시작' : '내 취향 확인하기',
            onPressed: left > 0 ? null : () => _finishPlaces(skip: false),
          ),
          TextButton(
            key: const Key('pick-skip'),
            onPressed: () => _finishPlaces(skip: true),
            child: const Text('아는 가게가 없어요 · 건너뛰기',
                style: TextStyle(color: AppColors.sub, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _placeTile(Place p) {
    final selected = _picked.contains(p);
    return InkWell(
      key: Key('pick-${p.id}'),
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() {
        if (selected) {
          _picked.remove(p);
        } else if (_picked.length < 3) {
          _picked.add(p);
        }
      }),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppColors.brand : AppColors.line, width: selected ? 2.5 : 1),
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            Expanded(child: Stack(
              children: [
                Positioned.fill(child: PlaceVisual(p, height: 80, radius: 12)),
                if (selected)
                  const Positioned(
                    right: 4,
                    top: 4,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: AppColors.brand,
                      child: Icon(Icons.check, size: 14, color: Colors.white),
                    ),
                  ),
              ],
            )),
            const SizedBox(height: 4),
            Text(p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  // ④ 취향 유형 결과
  Widget _resultStep() {
    final taste = _taste!;
    final type = tasteTypeOf(taste);
    final top = kAttributeKeys.where((k) => k != 'price').toList()
      ..sort((a, b) => taste[b]!.compareTo(taste[a]!));
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF7A52), Color(0xFFFF5A86)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 20),
      child: Column(
        children: [
          Text('$_name님의 취향 유형은',
              style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(type.emoji, style: const TextStyle(fontSize: 72)),
          Text(type.name,
              key: const Key('result-type'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, height: 1.25)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (final k in top.take(4))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 100,
                          child: Text(kAttributeLabels[k]!,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: taste[k]!,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.3),
                              valueColor: const AlwaysStoppedAnimation(Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('result-start'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.brandDark,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _start,
              child: const Text('추천 보러 가기',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton({required Key key, required String label, VoidCallback? onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        key: key,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brand,
          disabledBackgroundColor: AppColors.line,
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
      ),
    );
  }
}
