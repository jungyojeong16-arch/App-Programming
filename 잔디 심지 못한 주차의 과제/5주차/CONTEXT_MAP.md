# 프로젝트 컨텍스트 지도: 취향지도 (`taste_map/`)

파일, 화면, 상태, 데이터가 어떻게 이어지는지 한 장으로 정리했습니다. 5주차 대상 기능(원탭 반응과 되돌리기)과 관련된 길은 **굵게** 표시했습니다.

## 1. 한눈에 보기

```mermaid
flowchart TB
  subgraph 데이터
    J1["assets/places.json<br/>가상 가게 20곳"]
    J2["assets/worldcup.json<br/>취향 월드컵 16개"]
    LS["기기 저장소<br/>shared_preferences<br/>taste_map_state_v1"]
  end
  subgraph 상태
    S["RecommendStore<br/>lib/state/recommend_store.dart"]
  end
  subgraph calc["계산 (순수 함수)"]
    R["recommender.dart<br/>일치도·이유 태그·순위"]
    T["taste_learning.dart<br/>피드백 학습·정확도"]
  end
  subgraph 화면
    O["온보딩<br/>onboarding_flow.dart"]
    H["홈<br/>home_screen.dart"]
    D["가게 상세<br/>place_detail_screen.dart"]
    F["피드백 바<br/>feedback_bar.dart"]
    M["내 취향<br/>my_taste_screen.dart"]
    SV["저장<br/>saved_screen.dart"]
  end
  J1 --> S
  J2 --> O
  LS <-->|local_storage.dart| S
  O -->|completeOnboarding| S
  S --> R
  S --> T
  S --> H
  S --> D
  H -->|카드 탭| D
  D --> F
  F ==>|"sendFeedback / undoLastFeedback"| S
  S --> M
  S --> SV
```

## 2. 화면 ↔ 상태 ↔ 파일

| 화면 | 파일 | 읽는 상태 | 바꾸는 메서드 |
| --- | --- | --- | --- |
| 온보딩 | `lib/screens/onboarding_flow.dart` | `places` (아는 가게 고르기) | `completeOnboarding` |
| 홈 | `lib/screens/home_screen.dart` | `recommendations`, `reasonTagsFor`, `accuracy`, `situation`, `userName` | `selectSituation` |
| **가게 상세** | `lib/screens/place_detail_screen.dart` | **`recommendationFor`(일치도)**, `reasonKeysFor`, `reasonTagsFor`, `taste`, `userName`, `isSaved` | `toggleSave` |
| **피드백 바** | `lib/widgets/feedback_bar.dart` | **`lastReactionFor`(선택 표시)**, **`accuracy`(알림 문구)** | **`sendFeedback`, `undoLastFeedback`** |
| 내 취향 | `lib/screens/my_taste_screen.dart` | `taste`, `accuracy`, `nextAccuracy`, `feedbackLog`, `places`, `userName` | (직접 바꾸지 않음. "취향 다시 설정하기"는 온보딩으로 보냄) |
| 저장 | `lib/screens/saved_screen.dart` | `savedPlaces`, `recommendationFor` | (없음) |
| 지도 | `lib/screens/map_placeholder_screen.dart` | (없음, "준비 중" 안내) | (없음) |

## 3. 상태 ↔ 데이터

| 상태 | 처음 값의 출처 | 저장 여부 | 관련 모델 |
| --- | --- | --- | --- |
| `_places` | `assets/places.json` (`lib/data/asset_repository.dart`) | 저장 안 함 (앱에 포함) | `lib/models/place.dart` |
| `_base` | 온보딩 결과 | 저장 (`baseProfile`) | `lib/models/taste_profile.dart` |
| **`_feedbackLog`** | 빈 목록 | **저장 (`feedbackLog`)** | `lib/models/feedback_entry.dart` |
| **`_logBeforeLastFeedback`** | 없음 | **저장 안 함** (앱을 끄면 되돌리기 불가) | — |
| `_profile` | `_recompute()` 계산 | 사본만 저장, 복원 때는 다시 계산 | `lib/models/taste_profile.dart` |
| `_situation` | 기본 | 저장 안 함 | `lib/models/situation.dart` |
| `_savedIds` | 빈 집합 | 저장 (`savedPlaceIds`) | — |

## 4. 기능 ↔ 테스트

| 기능 | 테스트 파일 |
| --- | --- |
| 일치도·순위 계산 | `test/recommender_test.dart`, `test/recommender_m1_test.dart` |
| 피드백 학습·정확도 | `test/taste_learning_test.dart` |
| **반응 → 순위 변화, 되돌리기** | **`test/feedback_flow_test.dart`** |
| **가게마다 반응 하나, 바꾼 뒤 되돌리기** | **`test/one_reaction_test.dart`** |
| 온보딩·저장·복원 | `test/onboarding_test.dart` |
| 홈 상황 칩 (13주차 과제) | `test/home_screen_test.dart` |
| 데이터 파일 검사 | `test/data_test.dart` |

## 5. 문서

| 문서 | 역할 |
| --- | --- |
| `AGENTS.md` | AI 도구가 지킬 저장소 규칙 14개 |
| `docs/PROJECT_CONTEXT.md` | 인수인계 문서: 결정 사항, 구현 현황, 변경 이력 |
| `docs/antigravity_prompt.md` | 개발 기준(PRD를 개발용으로 옮긴 것) |
| `.agent/skills/flutter-aaa-test/SKILL.md` | 테스트 작성 순서 |
