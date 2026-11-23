// =============================================================================
//  screens/booking_screen.dart - 좌석 선택 화면
// =============================================================================
//
//  ┌──────────────────────────────┐
//  │ 좌석 선택                     │  AppBar
//  │ 노을의 끝 · 3관 · 19:30        │
//  ├──────────────────────────────┤
//  │ [ F열 8번에서 본 화면 ]        │  ← SeatViewPreview (고정, 스크롤되지 않음)
//  ├──────────────────────────────┤
//  │ 앞자리가 모두 찼다고 가정  [ ] │  ↑
//  │        ━━ SCREEN ━━          │  │
//  │   A ■■■■ ■■■■■■■■ ■■■■ A     │  │ 스크롤 영역
//  │   ...                        │  │
//  │ [F열 8번 시야 분석 카드]       │  ↓
//  ├──────────────────────────────┤
//  │ F8, F9 · 28,000원  [예매하기] │  예매 바
//  └──────────────────────────────┘
//
//  ■ 공유 상태와 지역 상태
//    - 예매 현황, 고른 좌석, 미리보기 좌석 → BookingStore (공유 상태)
//    - "앞자리가 모두 찼다고 가정" 스위치 → 이 화면의 setState (지역 상태)
//      이 스위치는 이 화면에서 무엇을 보여 줄지만 바꾸고, 예매 데이터는 건드리지
//      않기 때문입니다.
// =============================================================================

import 'package:flutter/material.dart';

import '../models/seat.dart';
import '../state/booking_store.dart';
import '../utils/format.dart';
import '../viewing/view_metrics.dart';
import '../widgets/seat_map.dart';
import '../widgets/seat_view_preview.dart';
import '../widgets/view_info_card.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.store});

  final BookingStore store;

  /// 예제용 상영 정보.
  static const movieTitle = '노을의 끝';
  static const showInfo = '3관 · 오늘 19:30';

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  /// 앞자리가 모두 찼다고 가정하고 볼지 (지역 상태).
  bool _assumeFullHouse = false;

  BookingStore get _store => widget.store;

  /// [seat] 에서 볼 때 앞에 앉아 있을 사람들.
  Set<Seat> _audienceFor(Seat seat) {
    final people = _assumeFullHouse
        ? _store.theater.allSeats.toSet()
        : _store.occupiedSeats;
    return people..remove(seat);
  }

  void _onSeatTap(Seat seat) {
    final result = _store.tap(seat);
    final message = switch (result) {
      SeatTapResult.alreadyReserved => '이미 예매된 좌석이에요',
      SeatTapResult.limitReached => '한 번에 ${_store.maxSelection}석까지 고를 수 있어요',
      _ => null,
    };
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _confirm() async {
    final seats = _store.selectedSeats.map((s) => s.code).join(', ');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('예매 확인'),
        content: Text(
          '${BookingScreen.movieTitle} · ${BookingScreen.showInfo}\n'
          '좌석: $seats\n'
          '결제 금액: ${formatWon(_store.totalPrice)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('예매'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _store.confirmBooking();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$seats 좌석 예매가 완료되었어요')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final focused = _store.focusedSeat;
        final audience = focused == null ? <Seat>{} : _audienceFor(focused);
        final metrics = focused == null
            ? null
            : ViewMetrics.of(_store.theater, focused, audience: audience);

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('좌석 선택'),
                Text(
                  '${BookingScreen.movieTitle} · ${BookingScreen.showInfo}',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  // ① 미리보기: 스크롤해도 항상 보이도록 위에 고정
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: SeatViewPreview(
                      theater: _store.theater,
                      seat: focused,
                      audience: audience,
                      metrics: metrics,
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text('앞자리가 모두 찼다고 가정'),
                          subtitle: const Text('나중에 앞자리에 누가 앉아도 잘 보일지 확인해요'),
                          value: _assumeFullHouse,
                          onChanged: (v) =>
                              setState(() => _assumeFullHouse = v),
                        ),
                        const SizedBox(height: 8),
                        // ② 좌석 배치도
                        SeatMap(store: _store, onSeatTap: _onSeatTap),
                        const SizedBox(height: 12),
                        const SeatLegend(),
                        const SizedBox(height: 12),
                        // ③ 시야 분석
                        if (focused != null && metrics != null)
                          ViewInfoCard(seat: focused, metrics: metrics),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _BookingBar(store: _store, onConfirm: _confirm),
        );
      },
    );
  }
}

/// 화면 아래 예매 바.
class _BookingBar extends StatelessWidget {
  const _BookingBar({required this.store, required this.onConfirm});

  final BookingStore store;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final seats = store.selectedSeats;
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: seats.isEmpty
                    ? const Text('좌석을 골라 주세요')
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            seats.map((s) => s.code).join(', '),
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${seats.length}석 · ${formatWon(store.totalPrice)}',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
              ),
              FilledButton(
                onPressed: seats.isEmpty ? null : onConfirm,
                child: const Text('예매하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
