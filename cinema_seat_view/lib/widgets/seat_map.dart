// =============================================================================
//  widgets/seat_map.dart - 좌석 배치도
// =============================================================================
//
//  화면 너비에 맞춰 좌석 한 칸의 크기를 정합니다. (LayoutBuilder)
//  좌석을 누르면 onSeatTap 으로 "이 좌석이 눌렸어요"만 알리고,
//  실제로 상태를 바꾸는 일은 화면(BookingScreen)과 저장소가 합니다.
// =============================================================================

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/seat.dart';
import '../state/booking_store.dart';

/// 좌석 배치도 (스크린 표시 + A~L열 좌석).
class SeatMap extends StatelessWidget {
  const SeatMap({super.key, required this.store, required this.onSeatTap});

  final BookingStore store;
  final ValueChanged<Seat> onSeatTap;

  /// 통로 너비 (좌석 한 칸 대비).
  static const _aisleUnits = 0.8;

  /// 양옆 열 이름(A, B ...) 칸 너비 (좌석 한 칸 대비).
  static const _labelUnits = 1.4;

  @override
  Widget build(BuildContext context) {
    final theater = store.theater;
    return LayoutBuilder(builder: (context, constraints) {
      final units = theater.seatsPerRow +
          theater.aisleAfter.length * _aisleUnits +
          _labelUnits * 2;
      final cell = math.min(30.0, constraints.maxWidth / units);

      return Column(
        children: [
          _ScreenBar(width: cell * theater.seatsPerRow),
          SizedBox(height: cell * 0.8),
          for (var row = 0; row < theater.rowCount; row++)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RowLabel(Seat(row, 1).rowLabel, width: cell * _labelUnits),
                for (var number = 1;
                    number <= theater.seatsPerRow;
                    number++) ...[
                  if (theater.aisleAfter.contains(number - 1))
                    SizedBox(width: cell * _aisleUnits),
                  _SeatCell(
                    seat: Seat(row, number),
                    size: cell,
                    reserved: store.isReserved(Seat(row, number)),
                    selected: store.isSelected(Seat(row, number)),
                    focused: store.focusedSeat == Seat(row, number),
                    onTap: () => onSeatTap(Seat(row, number)),
                  ),
                ],
                _RowLabel(Seat(row, 1).rowLabel, width: cell * _labelUnits),
              ],
            ),
        ],
      );
    });
  }
}

/// 배치도 맨 위의 스크린 표시.
class _ScreenBar extends StatelessWidget {
  const _ScreenBar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: width,
          height: 6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: LinearGradient(colors: [
              scheme.primary.withValues(alpha: 0.2),
              scheme.primary,
              scheme.primary.withValues(alpha: 0.2),
            ]),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'SCREEN',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 4,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RowLabel extends StatelessWidget {
  const _RowLabel(this.label, {required this.width});

  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// 좌석 한 칸.
class _SeatCell extends StatelessWidget {
  const _SeatCell({
    required this.seat,
    required this.size,
    required this.reserved,
    required this.selected,
    required this.focused,
    required this.onTap,
  });

  final Seat seat;
  final double size;
  final bool reserved;
  final bool selected;

  /// 지금 미리보기 중인 좌석이면 테두리를 둘러 표시합니다.
  final bool focused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = reserved
        ? scheme.onSurface.withValues(alpha: 0.12)
        : selected
            ? scheme.primary
            : scheme.secondaryContainer;
    final inner = size * 0.82;

    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Semantics(
          button: true,
          label:
              '${seat.label}${reserved ? ', 예매 완료' : selected ? ', 선택됨' : ''}',
          child: Material(
            color: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(inner * 0.35),
                bottom: Radius.circular(inner * 0.15),
              ),
              side: focused
                  ? BorderSide(color: scheme.tertiary, width: 2)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('seat-${seat.code}'),
              onTap: onTap,
              child: SizedBox.square(
                dimension: inner,
                child: reserved
                    ? Icon(Icons.close,
                        size: inner * 0.6,
                        color: scheme.onSurface.withValues(alpha: 0.3))
                    : selected
                        ? Icon(Icons.check,
                            size: inner * 0.7, color: scheme.onPrimary)
                        : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 좌석 색깔 안내.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget item(Color color, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(fontSize: 12)),
          ],
        );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 4,
      children: [
        item(scheme.secondaryContainer, '선택 가능'),
        item(scheme.primary, '내 좌석'),
        item(scheme.onSurface.withValues(alpha: 0.12), '예매 완료'),
      ],
    );
  }
}
