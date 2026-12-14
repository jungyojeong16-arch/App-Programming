# 4주차 과제: 위젯을 조합한 모바일 화면

- 학번·이름: 2023136073 정준교
- 작성일: 2026-12-14. 4주차에 GitHub 기록을 남기지 못해, 교수님 안내에 따라 해당 주차 과제를 뒤늦게 제출합니다.
- 프로젝트: [`week04_widget_lab/`](week04_widget_lab/). 과제 안내의 저장소 이름 `week04_widget_lab`을 이 폴더 이름으로 썼습니다.
- 주제: 개인 프로젝트 "취향지도"의 홈 화면을 작게 줄인 연습판, **오늘의 가게** 화면

## 1. 만든 화면

| AC | 행동 | 기대 결과 | 실행 화면 |
| --- | --- | --- | --- |
| AC1 | 앱을 처음 연다 | 위에 "오늘의 가게" 제목, 그 아래 "아직 좋아요를 누른 가게가 없어요" 안내, 가게 3곳 카드(아이콘·이름·종류·추천 이유·좋아요 버튼)가 보인다 | [AC1_첫화면.png](실행화면/AC1_첫화면.png) |
| AC2 | "조용한 북카페 A"의 **좋아요**를 누른다 | 안내 문구가 "좋아요 1곳 · 내 취향에 반영했어요"로, 아이콘이 꽉 찬 하트로, 안내 칸 색이 바뀐다. 누른 버튼은 채워진 "취소" 버튼이 된다 | [AC2_좋아요_누른후.png](실행화면/AC2_좋아요_누른후.png) |
| AC3 | 같은 버튼(**취소**)을 한 번 더 누른다 | 안내 문구, 아이콘, 버튼이 AC1과 같은 처음 상태로 돌아간다 | [AC3_다시_눌러_취소.png](실행화면/AC3_다시_눌러_취소.png) |

<p>
<img src="실행화면/AC1_첫화면.png" width="230" alt="AC1 첫 화면">
<img src="실행화면/AC2_좋아요_누른후.png" width="230" alt="AC2 좋아요 누른 뒤">
<img src="실행화면/AC3_다시_눌러_취소.png" width="230" alt="AC3 다시 눌러 취소">
</p>

- 실행 화면은 `flutter build web`으로 만든 웹 앱을 휴대폰 크기(390×844) 브라우저 창에서 열고 실제로 버튼을 눌러 찍었습니다.
- 같은 AC1~AC3를 위젯 테스트 3개로도 확인했습니다: [`test/widget_test.dart`](week04_widget_lab/test/widget_test.dart).

## 2. 위젯 선택표

줄 번호는 [`week04_widget_lab/lib/main.dart`](week04_widget_lab/lib/main.dart) 기준입니다.

| 만들 기능 | 위젯 범주 | 선택한 위젯 | 선택 이유 | 코드 위치 |
| --- | --- | --- | --- | --- |
| 화면 뼈대와 제목 | 배치(화면 틀) | `Scaffold`, `AppBar` | 제목 줄과 본문 자리를 따로 나눠 주는 기본 틀. 휴대폰 앱의 익숙한 모양을 바로 얻는다 | 95–99행 |
| 제목·가게 이름·추천 이유 글자 | 표시 | `Text` | 글자는 모두 `Text`로 보여 준다. 글자 크기는 `textTheme`(titleMedium, bodySmall)로 맞춰 이름과 설명의 무게를 다르게 했다 | 97, 121, 177–180행 |
| 가게 종류와 반응 상태를 그림으로 | 표시 | `Icon` | 이미지 파일 없이 카페·국밥·브런치를 한눈에 구분한다. 안내 칸의 아이콘은 상태(나침반 → 하트)에 따라 바뀐다 | 115–118, 171행 |
| 안내 칸 + 목록을 위아래로 | 배치 | `Column` | 안내 칸은 고정하고 아래 목록만 남은 공간을 쓰게 하려고 세로로 쌓았다 | 100행 |
| 아이콘 옆에 글자, 카드 안 가로 배치 | 배치 | `Row` + `Expanded` | 아이콘·설명·버튼을 가로로 놓고, 설명 글자만 남는 너비를 차지하게 해 긴 추천 이유가 버튼을 밀어내지 않게 했다 | 113, 120, 169, 173행 |
| 가게 이름·종류·이유를 세로로 | 배치 | `Column` | 카드 안 설명 세 줄을 왼쪽 정렬로 쌓는다 | 174행 |
| 가게 목록 | 배치(스크롤) | `ListView.separated` | 가게가 늘어나도 화면 밖은 스크롤된다. 카드 사이 간격을 구분자로 넣어 카드마다 여백 코드를 반복하지 않았다 | 131–144행 |
| 가게 한 곳 묶음 | 표시(묶음) | `Card` | 가게 하나의 정보와 버튼이 한 덩어리라는 것을 테두리·그림자로 보여 준다 | 166행 |
| 좋아요 / 취소 | 동작 | `OutlinedButton.icon` → `FilledButton.icon` | 누르기 전에는 가벼운 테두리 버튼, 누른 뒤에는 채워진 버튼으로 바꿔 "반영됨"이 눈에 보이게 했다 | 185–196행 |
| 누르면 화면이 바뀌게 | 상태 | `StatefulWidget` + `setState` | 좋아요를 누른 가게 id 집합 하나만 원본으로 두고, 개수와 안내 문구는 그 집합에서 계산한다 | 75–90행 |

## 3. 결정 근거표

이 작업 환경에서는 공식 웹 문서(api.flutter.dev)에 접속할 수 없었습니다(네트워크 허용 목록 밖). 그래서 **공식 문서 위치**에는 웹 주소만 적고, **직접 확인한 내용**은 설치된 Flutter SDK와 `material_ui` 패키지 소스의 문서 주석, 그리고 실행 결과로만 적었습니다.

| 위젯 | 공식 문서 위치 | 직접 확인한 내용 (어디서 확인했는지) | 현재 화면에 적용한 이유 |
| --- | --- | --- | --- |
| `ListView.separated` | api.flutter.dev/flutter/widgets/ListView/ListView.separated.html | SDK `widgets/scroll_view.dart`의 문서 주석: "builders are only called for the children that are actually visible", "Separators only appear between list items" | 가게가 늘어나도 보이는 카드만 만들고, 카드 사이에만 간격이 들어간다 |
| `Expanded` | api.flutter.dev/flutter/widgets/Expanded-class.html | SDK `widgets/basic.dart`의 문서 주석: Row·Column 안에서 자식이 남는 공간을 채우게 한다 | 추천 이유가 길어도 버튼 자리가 줄지 않고 글자가 줄바꿈된다 (AC1 화면에서 확인) |
| `FilledButton` | api.flutter.dev/flutter/material/FilledButton-class.html | `material_ui` 1.13.0 `filled_button.dart` 문서 주석: "most visual impact … for important, final actions" | 반응을 마친 상태를 가장 눈에 띄는 버튼으로 보여 준다 |
| `Scaffold`, `AppBar` | api.flutter.dev/flutter/material/Scaffold-class.html, api.flutter.dev/flutter/material/AppBar-class.html | `material_ui` 1.13.0 `scaffold.dart`에 `Scaffold`가 있는 것, 이 Flutter 3.50.2에서는 `package:material_ui/material_ui.dart`로 가져와야 하는 것 | 과제 조건(Scaffold + AppBar)과 개인 프로젝트 규칙(`AGENTS.md` 5번)을 함께 지킨다 |
| `Card` | api.flutter.dev/flutter/material/Card-class.html | 문서 주석 "See also: ListTile, to display icons and text in a card" | 구성이 `ListTile`보다 자유로워야 해서(설명 3줄 + 오른쪽 버튼) `Card` 안에 `Row`를 직접 놓았다 |
| `setState` | api.flutter.dev/flutter/widgets/State/setState.html | 실행: 버튼을 누르면 같은 화면이 다시 그려지는 것을 AC2·AC3 화면과 위젯 테스트로 확인 | 화면 하나 안의 작은 상태라 외부 상태 관리 패키지가 필요 없다 |

## 4. 분석 결과와 커밋

- `flutter analyze`: **No issues found!** (경고·오류 0건)
- `flutter test`: 3개 전부 통과
- 전체 출력: [`flutter_analyze_test_결과.txt`](flutter_analyze_test_결과.txt) (Flutter 3.50.2, Dart 3.14.2)
- 실행 환경: 과제 안내는 Windows 명령 프롬프트 기준이지만, 이 결과는 Claude Code 클라우드 작업 환경(Linux)에서 같은 명령으로 실행한 것입니다.
- Git 커밋 ID: 이 폴더 맨 위 [`../README.md`](../README.md)의 "커밋 기록"을 봐 주세요.

## 5. 점검표

| 항목 | 결과 |
| --- | --- |
| `Scaffold` + `AppBar`로 화면 틀 | O (95–99행) |
| `Text`/`Icon`/`Image` 중 2개 이상 | O: `Text`, `Icon` (`Image`는 쓰지 않음) |
| `Row`/`Column`/`ListView` 중 2개 이상 | O: 셋 다 사용 |
| 버튼을 누르면 화면에 보이는 결과 | O: AC2·AC3 화면 |
| 선택표의 각 줄이 실제 코드와 연결 | O: 2장 코드 위치 열 |
| 공식 문서 위치와 직접 확인한 내용 구분 | O: 3장 두 열로 나눔, 웹 문서는 열지 못했다고 밝힘 |
| `flutter analyze` 경고·오류 없음 | O |
| 비밀번호·토큰·개인 식별 정보 없음 | O: 코드에는 가상 가게 이름만 있음 |
