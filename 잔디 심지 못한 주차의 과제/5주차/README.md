# 5주차 과제: 상태 기능과 작업 컨텍스트

- 학번·이름: 2023136073 정준교
- 작성일: 2026-12-14. 5주차에 GitHub 기록을 남기지 못해, 교수님 안내에 따라 해당 주차 과제를 뒤늦게 제출합니다.
- 대상 앱: 개인 프로젝트 "취향지도" (`taste_map/`)
- 대상 기능 하나: **가게 상세 화면의 원탭 반응 😍(최고)과 되돌리기**
  - 가게에 😍를 누르면 반응이 기록되고, 취향과 일치도, 취향 정확도가 함께 바뀝니다.
  - 아래 알림의 **되돌리기**를 누르면 값과 화면이 처음으로 돌아갑니다.

| 제출물 | 파일 |
| --- | --- |
| 1. 입력에 반응하는 상태 기능 | `taste_map/lib/state/recommend_store.dart`의 `sendFeedback`, `undoLastFeedback` / `taste_map/lib/widgets/feedback_bar.dart` |
| 2. 상태 계약 + 이벤트→상태→UI 흐름도 | 이 문서 2~3장 |
| 3. 프로젝트 컨텍스트 지도 | [`CONTEXT_MAP.md`](CONTEXT_MAP.md) |
| 4. 컨텍스트 묶음 | [`CONTEXT_PACKET.md`](CONTEXT_PACKET.md) |
| 5. 요청 A/B 비교 | [`PROMPT_COMPARISON.md`](PROMPT_COMPARISON.md). AI 실행 결과는 **미실행**이며, 이유는 문서에 적었습니다 |
| 6. 초기·변경·원복 화면, 분석 결과, 커밋 | [`실행화면/`](실행화면/), [`flutter_analyze_test_결과.txt`](flutter_analyze_test_결과.txt), 맨 위 [`../README.md`](../README.md)의 커밋 기록 |

## 1. 실행 화면 (초기 → 변경 → 원복)

순서: 웹으로 빌드한 앱을 휴대폰 크기(390×844) 브라우저 창에서 열었습니다. 홈에서 **공부·작업** 칩을 누르고 **브런치 카페 C**를 연 뒤 아래 순서로 눌렀습니다. 반응 기록이 없는 상태로 시작했습니다.

| 단계 | 행동 | 화면에서 보이는 것 | 기기 저장소의 실제 값 |
| --- | --- | --- | --- |
| 초기 | 가게 상세를 연다 | 일치도 **86%**, 세 반응 버튼 모두 선택 안 됨 | `feedbackLog` 0건 |
| 변경 | 😍 **최고**를 누른다 | 일치도 **91%**, 😍 버튼 주황 테두리, 알림 "취향에 반영했어요 · 취향 정확도 63%" + **되돌리기** | `feedbackLog` 1건 (`brunch_c`, `love`), `feedbackCount` 1 |
| 원복 | 알림의 **되돌리기**를 누른다 | 일치도 **86%**, 선택 표시 사라짐 | `feedbackLog` 0건, `feedbackCount` 0 |

<p>
<img src="실행화면/1_초기.png" width="230" alt="초기: 일치도 86%">
<img src="실행화면/2_변경_최고누름.png" width="230" alt="변경: 일치도 91%, 정확도 63%">
<img src="실행화면/3_원복_되돌리기.png" width="230" alt="원복: 일치도 86%">
</p>

"기기 저장소의 실제 값"은 각 단계 직후 브라우저의 `localStorage`(`flutter.taste_map_state_v1`)를 읽어 확인했습니다.

## 2. 상태 계약

상태를 가진 곳은 하나, `RecommendStore`(ChangeNotifier)입니다. 화면은 이 값을 읽기만 하고 직접 바꾸지 않습니다.

### 원본 상태 (저장하고, 직접 바꾸는 값)

| 이름 | 뜻 | 바꾸는 곳 |
| --- | --- | --- |
| `_base` | 온보딩 직후 취향 (피드백 반영 전 기준점) | `completeOnboarding` |
| `_feedbackLog` | 가게별 마지막 반응 목록 (가게마다 하나) | `sendFeedback`, `undoLastFeedback` |
| `_logBeforeLastFeedback` | 되돌리기용 직전 반응 목록. 저장하지 않음 | `sendFeedback`에서 복사, `undoLastFeedback`에서 비움 |
| `_situation` | 선택한 상황 칩. 저장하지 않음 | `selectSituation` |
| `_savedIds` | 저장한 가게 | `toggleSave` |

### 계산값 (원본에서 매번 계산하고, 따로 바꾸지 않는 값)

| 이름 | 계산 방법 | 화면 |
| --- | --- | --- |
| `_profile` (지금 취향) | `_recompute()`: `_base`에 `_feedbackLog`를 기록 순서대로 반영 | 내 취향 화면 |
| `feedbackCount` | `_feedbackLog.length` | 정확도 계산에 사용 |
| `accuracy` (취향 정확도 %) | `accuracyPercent(feedbackCount)` = min(95, 60 + 3 × 반응 수) | 알림 "취향 정확도 63%", 홈 배지 |
| 일치도 % | `recommendationFor(place)`: 지금 취향 + 상황 가중치 + 가게별 조정 | 상세의 "일치도 86%" |
| 버튼 선택 표시 | `lastReactionFor(placeId)` | 😍 주황 테두리 |
| `canUndo` | `_logBeforeLastFeedback != null` | 되돌리기 가능 여부 |

### 확인한 것과 남은 위험

- 정확도, 일치도, 순위는 저장 파일에 없습니다. 저장 파일의 키는 `userName`, `baseProfile`, `profile`, `feedbackLog`, `savedPlaceIds`뿐입니다(실제 `localStorage` 값으로 확인).
- **남은 위험:** `profile`(지금 취향)은 계산값인데 저장 파일에 사본이 같이 들어갑니다.
  - 다만 앱을 다시 켤 때는 이 사본을 쓰지 않습니다. `RecommendStore.restore`가 `baseProfile`과 `feedbackLog`로 다시 계산합니다.
  - 그래서 값이 어긋나지는 않지만 지워도 되는 중복입니다. 다음 수정 후보로 남깁니다.
  - 지금 바꾸지 않은 이유: 저장 형식이 바뀌면 기존 사용자 데이터 처리가 필요하기 때문입니다.
- `_profile`은 필드로 들고 있지만 값을 넣는 곳이 두 군데뿐입니다(`grep`으로 확인): 생성자(반응 0건이라 기준점 그대로)와 `_recompute()`. 다른 곳에서 직접 고치는 코드는 없습니다.

## 3. 이벤트 → 상태 → UI 흐름도

```mermaid
flowchart LR
  A["😍 최고 탭<br/>(feedback_bar.dart _react)"] --> B["store.sendFeedback(place, love)"]
  B --> C["_logBeforeLastFeedback = 지금 목록 복사<br/>_feedbackLog에 브런치 카페 C 😍 추가"]
  C --> D["_recompute()<br/>_base + _feedbackLog → _profile"]
  D --> E["_changed()<br/>notifyListeners() + 기기 저장"]
  E --> F["context.watch로 화면 다시 그림<br/>일치도 86→91%, 😍 테두리"]
  B --> G["알림: 취향에 반영했어요 · 정확도 63%<br/>+ 되돌리기"]
  G -->|되돌리기 탭| H["store.undoLastFeedback()<br/>_feedbackLog = 직전 목록"]
  H --> D
```

글로 쓰면:

1. **이벤트:** 사용자가 😍를 누른다.
2. **상태:** `sendFeedback`이 직전 목록을 복사해 두고 반응을 기록한다. `_recompute()`가 지금 취향을 다시 계산한다.
3. **알림:** `notifyListeners()`가 화면에 바뀌었다고 알린다. 같은 상태를 기기에도 저장한다.
4. **UI:** `context.watch<RecommendStore>()`를 쓰는 상세 화면과 피드백 바가 다시 그려진다.
5. **되돌리기:** `undoLastFeedback()`이 직전 목록으로 바꾸고 2~4번을 똑같이 탄다. 그래서 값과 화면이 함께 돌아온다.

## 4. 인수 조건(AC) 확인 결과

| AC | 내용 | 결과 | 확인 근거 |
| --- | --- | --- | --- |
| AC1 | 초기값이 첫 화면과 같다 | 통과 | 저장 값 0건 = 화면 선택 없음·86% (`1_초기.png`) |
| AC2 | 입력 한 번에 상태와 화면이 함께 바뀐다 | 통과 | 0건→1건과 86%→91%, 정확도 63% (`2_변경_최고누름.png`) |
| AC3 | 반대 행동이 값과 화면을 함께 복구한다 | 통과 | 1건→0건과 91%→86% (`3_원복_되돌리기.png`). 단위 테스트 `feedback_flow_test.dart` "되돌리기를 누르면 피드백 전 순위와 정확도로 돌아간다"와 `one_reaction_test.dart` "반응을 바꾼 뒤 되돌리기를 누르면 이전 반응(😍)으로 돌아간다" 통과 |
| AC4 | 계산 가능한 표시값을 원본으로 따로 저장하지 않는다 | 통과, 남은 위험 1건 | 정확도·일치도·순위는 저장하지 않음. `profile` 사본은 저장되지만 복원에 쓰지 않음 (2장) |
| AC5 | 컨텍스트의 파일·제약·AC가 실제 프로젝트와 맞다 | 통과 | `CONTEXT_PACKET.md`에 적은 파일 경로 10개가 모두 저장소에 있는지 `ls`로 확인 |
| AC6 | 두 요청을 실제 관찰한 응답으로 비교한다 | **미실행** | A/B를 같은 조건으로 따로 실행하지 않았습니다. 결과를 지어내지 않고 이유와 실행 방법만 적었습니다 (`PROMPT_COMPARISON.md`) |
| AC7 | 상태 기능, 문서, 화면 증거, 분석 결과가 같은 기능을 가리킨다 | 통과 (AC6 제외) | 모든 문서가 "브런치 카페 C에 😍 → 되돌리기" 하나를 다룬다 |

- `flutter analyze`: **No issues found!**
- `flutter test`: **51개 전부 통과**. 전체 출력은 [`flutter_analyze_test_결과.txt`](flutter_analyze_test_결과.txt)에 있습니다.
- 실행 환경: 과제 안내의 Windows 명령 프롬프트가 아니라 Claude Code 클라우드 작업 환경(Linux, Flutter 3.50.2)에서 같은 명령을 실행했습니다.
- 커밋 메시지: 과제 예시는 `feat: document state and task context`입니다. 이 저장소는 한국어 커밋 메시지를 써 와서 한국어로 남겼습니다(맨 위 `README.md`의 커밋 기록).

## 5. 제출 설명

- **누가 상태를 소유하는가:** `RecommendStore` 하나가 소유합니다. 원본은 `_base`와 `_feedbackLog`이고, 지금 취향·정확도·일치도는 여기서 계산합니다.
  - `provider`로 앱 전체에 한 개만 둡니다.
  - 화면은 `context.watch`로 읽고, 바꿀 때는 `sendFeedback`/`undoLastFeedback` 메서드만 부릅니다.
- **AI에게 어떤 자료를 왜 제공했는가:** `CONTEXT_PACKET.md`를 기준으로 아래를 줍니다.
  - 상태 파일과 화면 파일 경로: 어디를 고칠지 헤매지 않게 하려고
  - 기존 테스트 이름: 깨면 안 되는 기준을 알려 주려고
  - 개발 기준 문서 `docs/antigravity_prompt.md`의 해당 줄(8장 216행, 9장 257행)
  - 저장소 규칙 `AGENTS.md`: 한국어 문구, 패키지 추가 금지, 테스트 데이터 고정 같은 제약을 지키게 하려고
- **실행 증거가 어느 AC를 확인하는가:**
  - 화면 3장과 저장 값: AC1·AC2·AC3
  - 저장 키 확인: AC4
  - 경로 확인: AC5
  - 단위 테스트 2개: AC3를 한 번 더
  - AC6은 미실행입니다.
- **다음 수정에 무엇을 다시 읽어야 하는가:**
  - `taste_map/lib/state/recommend_store.dart`의 `sendFeedback`·`undoLastFeedback`·`_recompute`, `taste_map/lib/data/local_storage.dart`의 저장 형식
  - 테스트 `feedback_flow_test.dart`·`one_reaction_test.dart`
  - `docs/PROJECT_CONTEXT.md` 5장 "가게마다 반응 하나" 결정
  - 특히 저장 파일의 `profile` 사본을 없앨 때는 `local_storage.dart`와 복원 코드를 함께 봐야 합니다.
