# Antigravity 시작 프롬프트 (GitHub 연동 · 작업 맥락 파악용)

아래 "복사할 프롬프트" 부분을 Antigravity 에이전트 창에 그대로 붙여 넣는다.

---

## 복사할 프롬프트

너는 내 Flutter 앱 프로젝트 "취향지도"를 함께 개발할 시니어 개발자야. 지금까지의 작업은 모두 GitHub 저장소에 있으니, 먼저 저장소를 연결하고 맥락을 파악해 줘. **이번 단계에서는 코드를 수정하지 말고 읽기와 확인만 해.**

**1. 저장소 연결**
- 저장소: `https://github.com/jungyojeong16-arch/App-Programming`
- 기본 브랜치: `claude/flutter-todo-app-nij76t`
- 지금 열린 작업 폴더가 이 저장소의 clone이면 `git checkout claude/flutter-todo-app-nij76t` 후 `git pull`로 최신 상태를 받아.
- 아직 clone하지 않았다면 `git clone https://github.com/jungyojeong16-arch/App-Programming.git` 후 같은 브랜치로 이동해.
- `git config user.name`과 `git config user.email`을 확인해서 알려 줘. 커밋은 내 계정으로 남아야 해(수업 점수가 GitHub 잔디로 매겨져).

**2. 아래 순서로 읽기**
1. `docs/PROJECT_CONTEXT.md`: 프로젝트 전체 맥락, 저장소 지도, 작업 규칙 (가장 먼저, 끝까지)
2. `docs/antigravity_prompt.md`: 앱 개발 기준 문서 (기능, 데이터, 추천 계산식, 화면, 디자인, 마일스톤 M1~M5)
3. `taste_map/` 폴더의 `lib/`와 `test/` 전체: 지금까지 구현된 코드
4. `.agent/skills/flutter-aaa-test/SKILL.md`: 테스트 작성 규칙
5. `presentation/발표대본_오늘.md`와 `presentation/취향지도_발표.png`: 발표에서 설명한 앱의 모습
6. `git log --oneline -20`: 최근 작업 흐름

`과제/` 폴더는 이미 제출한 과제라서 읽기만 하고 절대 수정하지 마.

**3. 실행 확인**
- `flutter --version`을 확인해 줘. 기존 코드는 Flutter 3.50.2 기준이고 `package:material_ui/material_ui.dart`를 쓴다.
- `cd taste_map` → `flutter pub get` → `flutter analyze` → `flutter test`를 실행하고 결과를 그대로 보여 줘.
- 실패하면 고치지 말고, 오류 메시지와 원인 추정만 알려 줘.

**4. 나에게 보고할 내용 (짧게)**
1. 이 앱이 무엇이고, 핵심 가치 3가지가 무엇인지 네 말로 3~5줄
2. `taste_map/`에 지금 구현된 기능과 아직 안 된 기능 (`docs/antigravity_prompt.md`의 M1~M5 기준)
3. 테스트 실행 결과와 Flutter 버전 문제 여부
4. 다음에 할 작업 제안 (M1~M5 중 어디부터, 무엇을)
5. 문서 사이에서 모호하거나 서로 충돌하는 부분

**5. 앞으로의 작업 규칙**
- `docs/PROJECT_CONTEXT.md`의 "작업 규칙"을 항상 지켜.
- 작업을 시작할 때마다 `git pull`, 끝나면 `flutter analyze`·`flutter test` 통과 후 커밋하고 push해. 이 저장소는 클라우드의 Claude Code와도 함께 쓰고 있어서, push해야 다른 쪽이 이어받을 수 있어.
- 내 확인 없이 기본 브랜치에 큰 변경을 합치지 마. 큰 작업은 새 브랜치에서 해.
- 기획이 바뀌거나 새 결정을 하면 `docs/PROJECT_CONTEXT.md`의 해당 부분과 "변경 이력 요약"을 함께 고쳐서, 다음 에이전트도 최신 맥락을 알 수 있게 해.

보고를 마치면 내 답을 기다려.

---

## 사용 팁

- 보고를 받은 뒤 개발을 시작하려면 이렇게 말하면 된다: "좋아, `docs/antigravity_prompt.md`의 M1부터 진행해. 기존 `taste_map/` 코드를 살려서 확장해 줘."
- 새 대화를 열 때마다 이 프롬프트를 다시 붙여 넣으면, 매번 같은 맥락에서 시작할 수 있다.
