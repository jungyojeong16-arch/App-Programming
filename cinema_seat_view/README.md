# 좌석 시야 미리보기: 영화관 예매 예제 앱

영화관 좌석을 예매할 때 **그 자리에서 스크린이 어떻게 보일지** 미리 알 수 없다는 문제를 해결하는 앱입니다.
좌석을 누르면 그 자리에 앉았을 때 보이는 화면을 그려 줍니다.

![좌석별 미리보기: A열 8번, C열 1번, H열 8번, L열 16번](docs/seat_views.png)

| 좌석 | 미리보기에서 보이는 것 |
|---|---|
| A열 8번 (맨 앞 가운데) | 스크린이 너무 커서 한눈에 들어오지 않고, 자막이 아래로 잘림 |
| C열 1번 (앞쪽 왼쪽 끝) | 스크린이 사다리꼴로 비스듬하고, 앞사람 머리가 자막을 가림 |
| H열 8번 (중간 가운데) | 스크린이 시야를 알맞게 채움. 100점 명당 |
| L열 16번 (맨 뒤 오른쪽 끝) | 스크린이 작고 조금 비스듬함 |

## 기능

- **좌석 시점 미리보기**: 좌석을 누르면 그 자리 눈높이에서 본 상영관, 스크린, 앞줄 관객을 그립니다. 다른 좌석을 누르면 시점이 0.5초 동안 부드럽게 이동합니다.
- **시야 분석**: 네 가지 항목을 숫자와 한 줄 설명으로 보여 주고 100점 만점으로 매깁니다.

  | 항목 | 계산 | 좋은 범위 |
  |---|---|---|
  | 화면 크기 | 스크린 왼쪽 끝과 오른쪽 끝이 눈에서 이루는 각도 | 34°~48° |
  | 고개 각도 | 스크린 중앙을 보려고 고개를 드는 각도 | 10° 이하 |
  | 보는 방향 | 스크린 정면에서 옆으로 벗어난 각도 | 15° 이하 |
  | 앞사람 | 앞사람 정수리가 가리는 스크린 아래쪽 비율 | 0% |

- **만석 가정**: 지금은 앞자리가 비어 있어도 나중에 누가 앉을 수 있습니다. 스위치를 켜면 모든 좌석에 관객이 있다고 가정하고 미리보기와 가림 정도를 다시 계산합니다.
- **예매**: 좌석을 최대 8석까지 고르고 [예매하기]를 누르면 예매 완료 좌석으로 바뀝니다.

<img src="docs/screenshot.png" alt="좌석 선택 화면" width="300">

## 어떻게 그리나요?

사진을 찍어 두는 대신 **상영관을 3D 모델로 만들고, 좌석 위치에 가상 카메라를 놓고 계산으로 그립니다.**
그래서 상영관 크기나 좌석 배치를 바꾸면 모든 좌석의 미리보기가 저절로 바뀝니다.

```
① 상영관 3D 모델 (미터 단위)        models/theater.dart
   스크린 9m × 4.9m, A열은 스크린에서 4.5m, 줄 간격 1m,
   A~C열은 평평하고 D열부터 한 줄에 32cm씩 높아지는 계단식
        │
② 좌석 → 눈 위치                    Theater.eyeOf(seat)
   F열 8번 = (x -0.28m, y 2.11m, z 9.5m)
        │
③ 눈 위치에서 스크린 중앙을 바라보는 카메라    viewing/seat_camera.dart
        │
④ 원근 투영: 멀수록 작게            화면 x = f · x / z,  화면 y = f · y / z
        │
⑤ 먼 것부터 그리기 (화가 알고리즘)   widgets/seat_view_painter.dart
   벽·천장 → 스크린 → A열 → B열 → … → 내 바로 앞줄
        │
⑥ 영화 장면을 스크린 사다리꼴에 맞춰 원근 변환    viewing/quad_transform.dart
```

앞사람이 가리는 정도는 **내 눈에서 앞사람 정수리로 선을 그어 스크린까지 늘였을 때** 스크린 바닥보다 얼마나 위에 닿는지로 계산합니다.
평평한 B열은 A열 사람에게 화면 아래 약 20%가 가리지만, 계단식인 D열부터는 거의 가리지 않습니다.

## 소스 코드

| 파일 | 설명 |
|---|---|
| [`lib/main.dart`](lib/main.dart) | 앱 시작점. **맨 위에 앱 전체 동작 설명** |
| [`lib/models/seat.dart`](lib/models/seat.dart) | 좌석 한 개 (`A열 1번`) |
| [`lib/models/theater.dart`](lib/models/theater.dart) | ★ 상영관 3D 치수와 좌석 위치 |
| [`lib/viewing/vec3.dart`](lib/viewing/vec3.dart) | 3D 좌표 계산 (내적, 외적) |
| [`lib/viewing/seat_camera.dart`](lib/viewing/seat_camera.dart) | ★ 카메라와 원근 투영, 카메라 뒤 잘라 내기 |
| [`lib/viewing/quad_transform.dart`](lib/viewing/quad_transform.dart) | 직사각형 그림을 사다리꼴에 붙이는 행렬 (호모그래피) |
| [`lib/viewing/view_metrics.dart`](lib/viewing/view_metrics.dart) | 시야 점수 계산 |
| [`lib/state/booking_store.dart`](lib/state/booking_store.dart) | 예매 상태 (`ChangeNotifier`) |
| [`lib/screens/booking_screen.dart`](lib/screens/booking_screen.dart) | 좌석 선택 화면 |
| [`lib/widgets/seat_view_preview.dart`](lib/widgets/seat_view_preview.dart) | 미리보기와 시점 이동 애니메이션 (`TweenAnimationBuilder`) |
| [`lib/widgets/seat_view_painter.dart`](lib/widgets/seat_view_painter.dart) | ★ 좌석에서 본 상영관 그리기 (`CustomPainter`) |
| [`lib/widgets/movie_frame.dart`](lib/widgets/movie_frame.dart) | 스크린에 띄울 영화 장면 |
| [`lib/widgets/seat_map.dart`](lib/widgets/seat_map.dart) | 좌석 배치도 |
| [`lib/widgets/view_info_card.dart`](lib/widgets/view_info_card.dart) | 시야 분석 카드 |
| [`test/seat_view_test.dart`](test/seat_view_test.dart) | 카메라, 시야 점수, 가림, 저장소 계산 테스트 (화면 없이) |
| [`test/widget_test.dart`](test/widget_test.dart) | 좌석 누르기 / 예매된 좌석 / 예매 화면 테스트 |

## 실행 방법

```bash
cd cinema_seat_view
flutter pub get
flutter run
flutter test
```

## 실험해 보기

1. `booking_store.dart`의 `withSamples()`에 있는 `const Theater()`를 `const Theater(screenWidth: 12)`로 바꿔 보세요. 스크린이 커져서 점수가 높은 줄이 뒤로 이동합니다.
2. 같은 곳을 `Theater(flatRows: 1, riserStep: 0.45)`로 바꿔 계단을 가파르게 만들어 보세요. 앞사람 머리가 거의 가리지 않습니다. 요즘 영화관이 계단식인 이유입니다.
3. `seat_view_painter.dart`의 `fovDegrees`를 50으로 줄여 보세요. 망원 렌즈처럼 확대된 그림이 됩니다. 점수는 눈 위치로 계산하므로 그대로입니다.
