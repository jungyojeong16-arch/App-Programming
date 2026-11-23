// =============================================================================
//  좌석 시야 미리보기 (Cinema Seat View) - 영화관 예매 예제 앱
// =============================================================================
//
//  ■ 이 앱이 해결하는 문제
//    영화관 좌석을 예매할 때는 "그 자리에서 스크린이 어떻게 보일지" 알 수 없습니다.
//    이 앱은 좌석을 누르면 그 자리에 앉았을 때 보이는 화면을 그려서 보여 줍니다.
//      - 앞줄이면 스크린이 크고, 고개를 들어 올려다보는 모습
//      - 옆자리면 스크린이 사다리꼴로 비스듬히 보이는 모습
//      - 평평한 앞쪽 줄이면 앞사람 머리가 자막을 가리는 모습
//    그리고 화면 크기, 고개 각도, 보는 방향, 앞사람 가림을 숫자와 점수로 알려 줍니다.
//
//  ■ 어떻게 "그 자리에서 본 화면"을 그리나요? (사진 대신 계산으로)
//
//    1) 상영관을 3D 모델로 만든다            models/theater.dart
//       스크린 크기, 줄 간격, 계단 높이 ... 를 미터 단위로 정해 둡니다.
//
//    2) 좌석 → 눈 위치                       Theater.eyeOf(seat)
//       F열 8번 = (x: -0.28m, y: 2.11m, z: 9.5m)  ← 좌석 위치 + 앉은키
//
//    3) 눈 위치에 카메라를 놓고 스크린 중앙을 바라본다   viewing/seat_camera.dart
//
//    4) 원근 투영: 멀수록 작게 (x / z)        SeatCamera.project
//       벽, 스크린 모서리, 앞사람 머리를 모두 그림 위의 점으로 바꿉니다.
//
//    5) 먼 것부터 그린다 (화가 알고리즘)      widgets/seat_view_painter.dart
//       벽 → 스크린 → A열 좌석 → ... → 내 바로 앞줄
//
//    6) 영화 장면은 원근 변환(호모그래피)으로 스크린 사다리꼴에 맞춰 붙인다
//                                            viewing/quad_transform.dart
//
//  ■ 상태 흐름: 좌석을 눌렀을 때
//
//      SeatMap 의 좌석 탭
//           │  onSeatTap(seat)            ← 자식은 "눌렸어요"만 알림
//           ▼
//      BookingScreen._onSeatTap → store.tap(seat)
//           │  _selected 에 추가, _focused = seat → notifyListeners()
//           ▼
//      ListenableBuilder 가 다시 그림
//           ├──▶ SeatViewPreview   카메라가 새 좌석으로 0.5초 동안 이동
//           ├──▶ SeatMap           그 좌석이 "내 좌석" 색 + 테두리
//           ├──▶ ViewInfoCard      그 좌석의 시야 분석
//           └──▶ 예매 바           좌석 목록과 금액
//
//  ■ 파일 구성
//    lib/main.dart                       앱 시작점 (이 파일)
//    lib/models/seat.dart                좌석 한 개 (A열 1번 ...)
//    lib/models/theater.dart             ★ 상영관 3D 치수와 좌석 위치
//    lib/viewing/vec3.dart               3D 좌표 계산
//    lib/viewing/seat_camera.dart        ★ 카메라와 원근 투영
//    lib/viewing/quad_transform.dart     영화 장면을 사다리꼴에 붙이는 행렬
//    lib/viewing/view_metrics.dart       시야 점수 계산 (화면 크기, 고개, 방향, 가림)
//    lib/state/booking_store.dart        예매 상태 (ChangeNotifier)
//    lib/screens/booking_screen.dart     좌석 선택 화면
//    lib/widgets/seat_view_preview.dart  미리보기 + 시점 이동 애니메이션
//    lib/widgets/seat_view_painter.dart  ★ 좌석에서 본 상영관 그리기 (CustomPainter)
//    lib/widgets/movie_frame.dart        스크린에 띄울 영화 장면
//    lib/widgets/seat_map.dart           좌석 배치도
//    lib/widgets/view_info_card.dart     시야 분석 카드
//
//  ■ 실험해 보기
//    1) booking_store.dart 의 withSamples() 에 있는 const Theater() 를
//       const Theater(screenWidth: 12) 로 바꿔 보세요.
//       → 스크린이 커져서 뒷줄도 화면이 크고, 점수가 높은 줄이 뒤로 이동합니다.
//    2) 같은 곳을 Theater(flatRows: 1, riserStep: 0.45) 로 바꿔 계단을 가파르게
//       만들어 보세요.
//       → 앞사람 머리가 거의 가리지 않습니다. 요즘 영화관이 계단식인 이유입니다.
//    3) seat_view_painter.dart 의 fovDegrees 를 50 으로 줄여 보세요.
//       → 망원 렌즈처럼 확대된 그림이 됩니다. (점수는 그대로 - 점수는 눈 기준 계산)
// =============================================================================

import 'package:flutter/material.dart';

import 'screens/booking_screen.dart';
import 'state/booking_store.dart';

void main() {
  runApp(CinemaApp(store: BookingStore.withSamples()));
}

/// 앱 전체를 감싸는 루트 위젯. 테스트에서는 원하는 예매 현황의 저장소를 넣습니다.
class CinemaApp extends StatelessWidget {
  const CinemaApp({super.key, required this.store});

  final BookingStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '좌석 시야 미리보기',
      debugShowCheckedModeBanner: false,
      // 어두운 상영관 분위기에 맞춰 다크 테마
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE94560),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: BookingScreen(store: store),
    );
  }
}
