import '../models/worldcup_candidate.dart';

/// 취향 월드컵 진행 (16강 → 8강 → 4강 → 결승, 총 15번 선택).
class WorldcupGame {
  WorldcupGame(List<WorldcupCandidate> candidates)
      : assert(candidates.length == 16, '후보는 16개여야 합니다'),
        _round = List.of(candidates);

  /// 지금 라운드에 남은 후보 (두 개씩 짝을 지어 대결).
  List<WorldcupCandidate> _round;
  final List<WorldcupCandidate> _winners = [];
  final List<WorldcupPick> _picks = [];
  int _pairIndex = 0;
  WorldcupCandidate? _champion;

  bool get isFinished => _champion != null;
  WorldcupCandidate? get champion => _champion;
  List<WorldcupPick> get picks => List.unmodifiable(_picks);

  /// 지금 라운드 (16강·8강·4강·결승).
  WorldcupRound get round => switch (_round.length) {
        16 => WorldcupRound.roundOf16,
        8 => WorldcupRound.quarterFinal,
        4 => WorldcupRound.semiFinal,
        _ => WorldcupRound.finalRound,
      };

  /// 이번 라운드의 몇 번째 대결인지 (1부터).
  int get matchNumber => _pairIndex + 1;

  /// 이번 라운드의 대결 수.
  int get matchesInRound => _round.length ~/ 2;

  /// 지금까지 한 선택 수 (0~15).
  int get pickCount => _picks.length;

  static const int totalPicks = 15;

  /// 지금 대결하는 두 후보.
  (WorldcupCandidate, WorldcupCandidate) get currentPair =>
      (_round[_pairIndex * 2], _round[_pairIndex * 2 + 1]);

  /// 두 후보 중 하나를 고른다.
  void pick(WorldcupCandidate chosen) {
    if (isFinished) return;
    final (a, b) = currentPair;
    if (chosen.id != a.id && chosen.id != b.id) {
      throw ArgumentError('지금 대결 중인 후보가 아닙니다: ${chosen.id}');
    }
    _picks.add(WorldcupPick(chosen, round));
    _winners.add(chosen);
    _pairIndex++;
    if (_pairIndex < matchesInRound) return;

    // 라운드 끝: 이긴 후보들로 다음 라운드
    if (_winners.length == 1) {
      _champion = _winners.single;
      return;
    }
    _round = List.of(_winners);
    _winners.clear();
    _pairIndex = 0;
  }
}
