# CONTEXT_PACKET: 원탭 반응 😍과 되돌리기

AI 도구에게 이 기능을 고치거나 확인하게 할 때 함께 주는 자료 묶음입니다. 여기 적은 파일 경로 10개가 모두 저장소에 있는지 `ls`로 확인했습니다(2026-12-14).

## 1. 목표

가게 상세 화면에서 반응 버튼(😍·🙂·😕)을 한 번 누르면 아래 세 가지가 **함께** 바뀌어야 합니다.

- 반응 기록
- 지금 취향과 일치도
- 취향 정확도

알림의 **되돌리기**를 누르면 값과 화면이 모두 누르기 전으로 돌아가야 합니다.

## 2. 현재 코드

| 파일 | 이 기능에서 하는 일 |
| --- | --- |
| `taste_map/lib/state/recommend_store.dart` | 상태 소유자. `sendFeedback`(반응 기록), `undoLastFeedback`(되돌리기), `_recompute`(기준점 + 반응 → 지금 취향), `accuracy`, `lastReactionFor` |
| `taste_map/lib/widgets/feedback_bar.dart` | 😍·🙂·😕 버튼, 😕 이유 시트, "취향에 반영했어요 · 취향 정확도 N%" 알림과 되돌리기 버튼 |
| `taste_map/lib/screens/place_detail_screen.dart` | `context.watch<RecommendStore>()`로 일치도와 피드백 바를 그림 |
| `taste_map/lib/services/taste_learning.dart` | `applyFeedback`, `updateImportance`, `accuracyPercent` (순수 함수) |
| `taste_map/lib/data/local_storage.dart` | 저장 형식 `SavedState` (`baseProfile`, `profile`, `feedbackLog` …) |
| `taste_map/test/feedback_flow_test.dart` | 반응 → 순위 변화, 되돌리기 단위·위젯 테스트 |
| `taste_map/test/one_reaction_test.dart` | 가게마다 반응 하나, 바꾼 뒤 되돌리기 |

## 3. 근거

| 근거 | 위치 | 내용 |
| --- | --- | --- |
| 개발 기준 | `docs/antigravity_prompt.md` 216행 | "피드백 후 1초 안에 추천 목록이 다시 계산되어야 한다. 마지막 피드백은 '되돌리기'로 취소할 수 있다(이전 취향을 저장해 두고 복원)." |
| 개발 기준 | `docs/antigravity_prompt.md` 257행 | "피드백 바: 😍 최고 / 🙂 괜찮음 / 😕 별로. 누르면 '취향에 반영했어요' 스낵바와 '되돌리기'." |
| 결정 기록 | `docs/PROJECT_CONTEXT.md` 5장 "가게마다 반응 하나" | 취향은 기준점(`baseProfile`)에 가게별 마지막 반응을 차례로 반영해 **다시 계산**한다 |
| 기준과 코드의 차이 | 위 두 근거 | 개발 기준은 "이전 취향을 저장해 두고 복원"이지만, 코드는 "이전 **반응 목록**을 저장해 두고 취향을 다시 계산"한다. 12월 9일 "가게마다 반응 하나" 결정 이후 바뀐 방식이다. 결과는 같고, 계산값(취향)을 원본으로 따로 들고 있지 않아도 된다 |

## 4. 제약

- `AGENTS.md`:
  - 화면 문구는 모두 한국어로 씁니다.
  - 피드백은 탭 한 번으로 끝나야 하고 글쓰기를 요구하지 않습니다.
  - 순위에 광고·별점·리뷰 수를 넣지 않습니다.
- 새 패키지를 추가하지 않습니다. 상태 관리는 지금처럼 `provider` + `ChangeNotifier`를 씁니다.
- `taste_map/lib/data/sample_data.dart`(테스트용 가게 3곳)와 기존 테스트는 바꾸지 않습니다. 13주차 과제의 근거입니다.
- 추천 계산(`lib/services/`)은 화면과 분리된 순수 함수로 둡니다.

## 5. 인수 조건

| AC | 행동 | 기대 결과 | 확인 방법 |
| --- | --- | --- | --- |
| AC1 | 반응 기록이 없는 상태로 공부·작업 → 브런치 카페 C 상세를 연다 | 일치도 86%, 버튼 선택 없음 | 웹 실행 화면 |
| AC2 | 😍를 누른다 | 일치도 91%, 😍 선택 표시, 알림 "취향 정확도 63%", 저장된 반응 1건 | 웹 실행 화면 + `localStorage` |
| AC3 | 알림의 되돌리기를 누른다 | 일치도 86%, 선택 없음, 저장된 반응 0건 | 웹 실행 화면 + `localStorage` + 단위 테스트 |
| AC4 | 저장 파일을 연다 | 정확도·일치도·순위가 저장돼 있지 않다 | `localStorage` 값의 키 확인 |

## 6. 검증

```bash
cd taste_map
flutter analyze
flutter test
```

- 기대 결과: analyze는 "No issues found!", 테스트는 전부 통과(2026-12-14 기준 51개).
- 실패하면 결과를 고쳐 쓰지 말고 오류를 그대로 보고합니다(`AGENTS.md` 8번).
