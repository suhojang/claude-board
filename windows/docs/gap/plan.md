# Windows 이식 작업 계획

macOS Claude Board 의 기능을 Windows 판(`windows/`)으로 빠짐없이 옮기는 작업 묶음(WP)과 그 순서다.
무엇이 빠졌는지는 `gap-summary.md`(한 장 요약)와 `matrix-s1.md`~`matrix-s6.md`(행별 근거)가 소유한다. 이 문서는 누가 무엇을 어떤 순서로 하는지만 소유한다.
동작 명세는 `windows/docs/SPEC.md` 가 정본이다. WP 가 동작을 바꾸면 SPEC 을 고치는 줄을 통합 요청으로 낸다(§3).

## 0. 원칙

- 층: **rules**(순수 Rust·TS 함수. 자율주행 규칙은 Swift 원본과 그 Swift 시험을 1:1 로 옮기고 `windows/crates/autopilot/PORTED.json` 에 지문을 단다) → **adapter**(OS·git·HTTP·DPAPI·엔진·CLI 연결, 포트 뒤에 숨긴다) → **UI**(Svelte·Tauri 화면). 아래 층이 위 층을 부르지 않는다.
- 순서: ① HIGH·사용자에게 보이는 어긋남(W00) ② 보드의 작은 빈 곳(W01~W04) ③ 자율주행 순수 규칙(s6 §5 차례) ④ 어댑터·엔진(비밀 어댑터 X1 먼저) ⑤ 화면. 계산기(§5)는 이 우선순위로 의존이 풀린 WP 를 채우므로 규칙 웨이브의 빈 칸에 어댑터가 들어간다.
- 한 WP = 1단위 = 일꾼 25분 이내. 그보다 큰 행은 `-a`·`-b` 로 쪼개고 앞 조각이 뒤 조각의 의존이 된다(같은 파일은 같은 웨이브에 오지 않는다).
- 매 웨이브 끝에 트리는 배포 가능하고 CI 가 초록이어야 한다. 미완성 기능은 화면에 노출하지 않는다(설정 키·메뉴 항목은 그 기능의 마지막 WP 가 켠다).

## 1. 규모와 건너뛸 수 있는 것

- 웨이브 38개(W00~W37), WP 256개, 단위 256개. 일꾼 시간으로 약 107시간(256 × 25분), 웨이브마다 통합 약 30분을 더하면 약 126시간이다. 단위 수는 조각의 크기 판단을 옮긴 것이지 잰 값이 아니다.
- 닫는 행 수: 311(부분·없음 305 + 보충 부분 4 + 일이 남은 이식불가 2: C-119·C-327).
- 건너뛸 수 있는 웨이브: **W37(WZ-3) 하나** — 이식불가 행의 실기 확인만 한다. SITE(W31)는 D2 결정이 「고치지 않음」이면 빠지고 M-538 은 PR 에 「저장소 소유자 몫」으로 적는다. 그 밖의 웨이브는 모두 목표 행을 닫으므로 건너뛰면 목표를 잃는다.
- 웨이브 크기는 W00 4개, W01~W30 8개 안팎, W31 6개, W32~W37 1개다. 끝 여섯 웨이브는 출발 준비 시트(U6a~U6d)와 종단 점검이 앞 웨이브 전부에 기대서 줄이 하나다.

## 2. Done when 틀 (모든 WP 공통)

WP 정의 표(§6)의 「시험」 칸은 아래 틀에 더하는 것이다. 명령은 `windows/` 에서 Git Bash 로 돈다. 판정은 종료코드 0 이다(파이프에 물리지 않는다).

**DW-rules**(층 rules, 자율주행)
```sh
cd windows && cargo test -p claude-board-autopilot --test rules_<이름>      # 옮긴 Swift 시험과 같은 이름의 Rust 시험이 모두 통과
cd windows && cargo test -p claude-board-autopilot --test ported            # 지문: 아래 §3.2 절차로 sha256 을 받아 통합 요청에 적는다
cd windows && cargo clippy -p claude-board-autopilot --all-targets -- -D warnings
```
- 기준: Swift 시험 파일의 `func test…` 수와 Rust `#[test]` 수가 같거나, 다르면 보고서에 짝 없는 시험 이름을 적는다. 세는 명령: `grep -c 'func test' Tests/AutopilotRulesTests/<이름>Tests.swift` · `grep -c '#\[test\]' windows/crates/autopilot/tests/rules_<이름>.rs`.

**DW-rules(보드)**(core·프론트 순수 함수)
```sh
cd windows && cargo test -p claude-board-core          # core 규칙
cd windows/app && npm run check && npm test            # 프론트 규칙(node --test)
```

**DW-adapter**
```sh
cd windows && cargo test --workspace && cargo clippy --workspace --all-targets -- -D warnings
cd windows/app/src-tauri && cargo test                 # 백엔드를 고쳤을 때
cd windows && cargo check --target x86_64-pc-windows-msvc   # Windows 전용 코드
```
- `real-git`·`win-only`·`real-wsl` 시험은 이 PC 에서 돌린다. 못 돌리면 「unverified: <무엇>」을 보고에 적는다.

**DW-UI**
```sh
cd windows/app && npm run check && npm test
node --test windows/ci/gui/*.test.mjs                  # GUI 도구 자체
pwsh -File windows/ci/gui/launch-board.ps1 ...         # 격리 보드 + CDP 스크린샷(인자는 SPEC §5.13), 스크린샷 경로를 보고에 적는다
```

**DW-packaging**(설치·제거 스크립트)
```sh
node --test windows/ci/packaging-contract.test.cjs
powershell.exe -NoProfile -File windows/ci/ps51-install.ps1    # Windows PowerShell 5.1 구문·실행
```

## 3. 공유 파일 넘김 약속

### 3.1 통합자가 소유하는 파일

다음 파일은 어느 WP 도 직접 커밋하지 않는다. WP 는 필요한 줄을 보고서의 `SHARED EDITS` 칸에 적고 통합자가 웨이브 끝에 넣는다.

| 파일 | WP 가 적는 것 |
|---|---|
| `windows/docs/SPEC.md` · `windows/CHANGELOG.md` · `windows/README.md` · `windows/docs/설치 가이드.md` | 넣을 절 번호와 문단 전체(사용자 문서에는 긴 줄표를 쓰지 않는다) |
| `windows/crates/autopilot/PORTED.json` | 항목 한 줄 전체(§3.2) |
| `windows/crates/autopilot/src/lib.rs` · `windows/crates/core/src/lib.rs` · `windows/app/src-tauri/src/lib.rs`·`main.rs` | `pub mod …;` 줄 |
| `windows/crates/autopilot/src/ports.rs` · `tests/fakes/mod.rs` | 새 포트 trait 과 가짜 구현 전체(R-Ports-a·b 웨이브만 직접 소유) |
| `windows/app/src-tauri/src/board.rs` | `invoke_handler` 에 넣을 명령 이름, `action_arg` 허용 목록 줄 |
| `windows/app/src-tauri/src/settings.rs` | 필드·기본값·직렬화 이름·왕복 시험 한 개 |
| `windows/app/src/lib/shortcuts/actions.ts` · `dispatch.ts` | 표 한 줄(동작 id·묶음·제목·기본 키)과 분기 한 줄 |
| `Cargo.toml`(둘)·`Cargo.lock`(둘)·`windows/app/package.json`·`package-lock.json` | 의존 이름과 정확한 버전 |

### 3.2 지문 받기 (규칙 WP)

1. 일꾼은 자기 워크트리의 `PORTED.json` 에 항목을 sha256 `"0"` 으로 임시로 넣는다.
2. `cargo test -p claude-board-autopilot --test ported` 를 돌리면 실패 메시지가 `…: Swift 원본이 바뀌었다, 이식을 다시 보라 (새 sha256 <값>)` 로 원본·시험 파일의 값을 낸다(`tests/ported.rs:23`).
3. 그 값으로 바꿔 다시 돌려 통과를 본 뒤, 항목 줄 전체를 `SHARED EDITS` 에 적는다. 워크트리의 `PORTED.json` 변경은 통합자가 가져가지 않는다.

### 3.3 보고서의 `SHARED EDITS` 꼴

```
SHARED EDITS
- file: windows/crates/autopilot/PORTED.json
  insert-after: "Sources/AutopilotRules/Stopline.swift" 항목
  line: {"swift": "Sources/AutopilotRules/Prose.swift", "sha256": "…", "rust": "src/rules/prose.rs", "chunk": "P-R", "tests": []}
- file: windows/crates/autopilot/src/lib.rs
  insert-in: pub mod rules { … }
  line: pub mod prose;
```

## 4. 웨이브 끝 통합 절차

통합자(메인 세션)가 웨이브마다 한 번 한다.

```sh
# 1. 각 WP 워크트리에서 소유 파일만 가져온다
git -C <워크트리> diff <기준 커밋> -- <소유 파일…> > /tmp/<WP>.patch && git apply /tmp/<WP>.patch
# 2. 보고서의 SHARED EDITS 를 손으로 넣는다(§3)
# 3. 전부 초록이어야 커밋한다
cd windows && cargo test --workspace && cargo clippy --workspace --all-targets -- -D warnings
cd windows/app/src-tauri && cargo test && cargo clippy --all-targets -- -D warnings
cd windows/app && npm run check && npm test
node --test windows/ci/packaging-contract.test.cjs windows/ci/gui/*.test.mjs
# 4. 커밋(메시지 꼴 "Windows <영역> — <요약>"), 포크에 push, CI 를 기다린다(일꾼 안에서 기다리지 않는다)
git push origin feature/windows-autopilot
sh ~/harness/.claude/scripts/ci-status.sh HEAD --watch
gh pr checks 59 --repo suhojang/claude-board --watch
```
- 판정: `ci-status.sh` 종료코드 0 과 PR #59 검사 모두 통과. 빨강이면 다음 웨이브를 시작하지 않고 로그 끝을 읽고 고친다.
- 검증한 워크트리는 바로 치운다(`git worktree remove`, `git branch -d`).

## 4.1 W00 의 WP 상세

W00 은 사용자에게 지금 보이는 어긋남이라 표(§6)보다 자세히 적는다.

**W0-1 사용량 `five_hour` 허용** — rules+adapter, 의존 없음
- Goal: 응답에 `five_hour` 가 없거나 null 이거나 객체가 아니어도 주간·모델별 한도를 보이고 「5시간」 칸만 뺀다. 같은 모양의 캐시도 30분 안이면 그대로 쓴다.
- Files: `windows/app/src-tauri/src/usage.rs`, `windows/app/src-tauri/src/usage/table.rs`, `rules-table/usage.json`(D1 승인 뒤, `only` 다섯 줄 정리).
- Swift: `Sources/BoardRules/Usage.swift:5,37-55`, `Tests/BoardRulesTests/UsageTests.swift`(five-hour 사례).
- Done when: `cd windows/app/src-tauri && cargo test usage` 통과, `grep -c '"only"' rules-table/usage.json` 이 고치기 전보다 5 적음, 표 35줄이 모두 Windows 시험에서 돈다.
- Evidence ceiling: Ultra 실응답은 계정이 없어 표 줄로만 확인한다.

**W0-2 알림 패널은 보드가 떠 있을 때만** — rules+adapter, 의존 없음
- Goal: 보드가 꺼져 있으면 `claude-board-hook.exe notify stop|notification` 이 패널을 띄우지 않고 0 으로 끝난다. 패널을 `--activate` 와 함께 띄웠는데 보드가 없으면 창 없이 끝난다.
- Files: `windows/crates/core/src/notify.rs`(포트 `board_running`), `windows/crates/hook/src/main.rs`(프로세스 표로 `ClaudeBoard.exe` 중 `--notify` 없는 것 찾기), `windows/app/src-tauri/src/notify.rs`(`--activate`), `hook-table/notify.json`·`gen.py`·`README.md`(D1 승인 뒤 시나리오 한 줄).
- Done when: `cd windows && cargo test -p claude-board-core notify` 와 `--test hook_table` 통과, real 두 번(보드 끔·켬)의 결과를 보고에 적는다.

**W0-3 `--action quit`** — adapter, 의존 없음. W0-4 와 아래 약속으로 병렬
- 약속: `ClaudeBoard.exe --action quit -` 을 받으면 떠 있는 보드가 업데이트 종료와 같은 확인 창(이유 `install`)을 띄운다. 표지 `%TEMP%\claude-board.quit` 에 확인 창을 띄우는 동안 `asking`, 취소하면 `cancel` 을 쓰고, 계속하면 끊길 세션에 `.paused` 를 남긴 뒤 표지를 지우고 끝난다. 보드 탭 셸의 환경 블록에 `CLAUDE_BOARD_TAB=1` 을 넣는다.
- Files: `session_action.rs`·`shutdown.rs`·`pty/env.rs`. 통합 요청: `board.rs` `action_arg` 허용 목록에 `quit`.
- Done when: `cd windows/app/src-tauri && cargo test session_action shutdown pty` 통과 + GUI 스크린샷 1장.

**W0-4 설치·제거 스크립트** — adapter(packaging), 의존 없음(W0-3 의 약속만 쓴다)
- Goal: `CLAUDE_BOARD_TAB=1` 인 셸에서 돌면 보드를 끄지 않고 파일만 바꿔 끼운 뒤 「보드를 닫았다 다시 열면 새 버전」을 알린다. 아니면 `--action quit -` 을 보내고 최대 120초 동안 프로세스 종료를 기다린다. 표지가 `cancel` 이면 설치를 멈추고, 시간이 지나면 지금처럼 `Stop-Process` 하기 전에 한 번 더 묻는다(무인 `-Update` 는 묻지 않고 멈춘다).
- Files: `install.ps1`·`uninstall.ps1`·`windows/ci/install-checks.ps1`. PS 5.1 규칙(`??`·삼항·`&&` 금지, `exit` 금지, ASCII·BOM 없음)을 지킨다.
- Done when: DW-packaging 통과 + real 두 길(보드 탭 안·밖) 결과.
## 5. 웨이브 표

WP 정의 표(§6)에서 의존과 파일 겹침을 보고 계산한 순서다. 한 웨이브는 WP 8개까지, 4개씩 두 번에 나눠 돌린다(동시 4개). 같은 웨이브 안의 WP 는 파일이 겹치지 않는다(아래 검사 명령).

| 웨이브 | WP | 단위 |
|---|---|---|
| W00 | W0-1 · W0-2 · W0-3 · W0-4 | 4 |
| W01 | W1-1 · W1-2 · W1-3 · W1-4 · W1-5 · W1-6 · W1-7 · W1-8 | 8 |
| W02 | B-01 · B-04 · B-06 · B-08 · B-09 · B-10 · B-11 · B-12 | 8 |
| W03 | B-02 · B-05 · B-07 · R-Prose · R-BoardGit · R-Gitlinks · R-Leftovers · R-History | 8 |
| W04 | B-03 · R-Carry · R-Links · R-Instruction · R-StartSettings · R-ReportGate · R-Branches-a · R-Purge | 8 |
| W05 | R-Branches-b · R-PrepGit-a · R-Formats-a · R-Sequence-a · R-Inbox-a · R-Multirun-a · R-Stack-a · R-Scenarios-a | 8 |
| W06 | R-Promotion · R-PrepGit-b · R-Formats-b · R-Sequence-b · R-Inbox-b · R-Multirun-b · R-Stack-b · R-Scenarios-b | 8 |
| W07 | R-SlotTable · R-Versions-a · R-NewRepo · R-Meta-a · R-Report-a · R-Connections-a · X1a · G1a | 8 |
| W08 | R-Versions-b · R-Meta-b · R-Report-b · R-Connections-b · X1b · G1b · G2a · G2b | 8 |
| W09 | R-BuiltinVersions · R-Meta-c · R-Report-c · G4 · G5a · G7a · D1a · X2a | 8 |
| W10 | R-Meta-d · R-Report-d · G5b · G6a · D1b · S1a · D3b · D4a | 8 |
| W11 | R-Draft-a · R-Harness-a · R-Takeover-a · R-Outbox-a · R-MCPRead-a · R-Evidence · G5c · G5d | 8 |
| W12 | R-Draft-b · R-Harness-b · R-Takeover-b · R-Outbox-b · R-MCPRead-b · G6b · R2a · S1b | 8 |
| W13 | R-Draft-c · R-Harness-c · R-Takeover-c · R-Outbox-c · R2b · R4 · X4 · D5 | 8 |
| W14 | R-Draft-d · R-Takeover-d · R-Outbox-d · H1a · H3b · J1a · U1a · U3a | 8 |
| W15 | R-Skeleton-a · R-Critique-a · R-Misses-a · R-Outbox-e · V1a · D2a · J1b · J2a | 8 |
| W16 | R-Skeleton-b · R-Critique-b · R-Misses-b · R-Tickets-a · R-Notify-a · R-Reading-a · X5 · V1b | 8 |
| W17 | R-Critique-c · R-Misses-c · R-Tickets-b · R-Notify-b · R-Reading-b · X7a · D2b · D4b | 8 |
| W18 | R-Critique-d · R-UnitCommits-a · R-Tickets-c · R-Notify-c · R-Reading-c · X7b · J2b · J3a | 8 |
| W19 | R-Critique-e · R-UnitCommits-b · R-Tickets-d · R-Reading-d · X8 · J3b · J4a · U4b | 8 |
| W20 | R-Import-a · G3 · X3a · T1a · J4b · J5 · U7 · U8 | 8 |
| W21 | R-Import-b · X3b · T1b · T1c · T3a · V3a · J6a · DEV | 8 |
| W22 | R-Import-c · T3b · V3b · J6b · J8a · T-dbl-a · T-anim-a · T-407 | 8 |
| W23 | R-Import-d · J7a · J8b · T-dbl-b · T-anim-b · T-408 · T-409 · T-422 | 8 |
| W24 | R-Import-e · J7b · T-split-a1 · T-split-b1 · T-font-a · T-theme-a1 · G7b · R3a | 8 |
| W25 | R-Ports-a · I1a · T-split-a2 · T-font-b · T-theme-a2 · G7c · G7d · R3b | 8 |
| W26 | R-Ports-b · I1b · I2 · I3 · I4a · T-split-b2 · T-theme-b1 · X2b | 8 |
| W27 | I4b · T-split-c1 · T-theme-b2 · X6a · X9 · T2a · T2b · V2a | 8 |
| W28 | T-split-c2 · X6b · V2b · D3a · I5 · H1b · H2a · H3a | 8 |
| W29 | T-416 · T-417 · T-418 · D6a · I6a · H2b · U1b · U2a | 8 |
| W30 | T-420 · D6b · I6b · I6c · U1c · U2b · U2c · U3b | 8 |
| W31 | U4a · U5 · U6a · DOC · SITE · UI-Z | 6 |
| W32 | U6b | 1 |
| W33 | U6c | 1 |
| W34 | U6d | 1 |
| W35 | WZ-1 | 1 |
| W36 | WZ-2 | 1 |
| W37 | WZ-3 | 1 |

웨이브 38개, WP 256개, 단위 256개(WP 하나 = 1단위 = 일꾼 25분 이내).

## 6. WP 정의 표

열: 층(rules = 순수 규칙, adapter = OS·외부 시스템·엔진 연결, UI = Svelte·Tauri 화면) · 웨이브 · 의존 · 닫는 행 · 소유 파일(이 WP 만 만들고 고친다) · 읽고 옮길 macOS 원본 · 통합 요청(§3 의 공유 파일 몫) · 시험 · 증거 상한(PR 에 미확인으로 적을 것).

| WP | 목표(보이는 결과) | 층 | 웨이브 | 의존 | 닫는 행 | 소유 파일 | macOS 원본·시험 | 통합 요청 | 시험 | 증거 상한 |
|---|---|---|---|---|---|---|---|---|---|---|
| W0-1 | 5시간 한도가 없는 사용량 응답(Ultra)에서도 한도 카드가 뜬다 | rules+adapter | W00 | - | M-023 C-012 C-067 C-077 C-181 C-317 | `windows/app/src-tauri/src/usage.rs`<br>`windows/app/src-tauri/src/usage/table.rs`<br>`rules-table/usage.json` | Sources/BoardRules/Usage.swift · Tests/BoardRulesTests/UsageTests.swift | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(공유 표 35줄 모두 양쪽, five_hour 없음·null·비객체·주간만) + real(실제 사용량 API 1회, 이 PC 계정) | Ultra 요금제 실응답은 계정이 없어 표 줄로만 확인 |
| W0-2 | 보드가 꺼져 있으면 알림 패널이 뜨지 않는다 | rules+adapter | W00 | - | M-155 C-221 C-297 C-301 C-310 C-321 | `windows/crates/core/src/notify.rs`<br>`windows/crates/hook/src/main.rs`<br>`windows/app/src-tauri/src/notify.rs`<br>`hook-table/notify.json`<br>`hook-table/gen.py`<br>`hook-table/README.md` | notify.py:196-202 · ClaudeNotifier.swift(--activate) | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(가짜 포트 켬·끔, hook 표에 「보드 안 떠 있음 → 패널 null」 줄) + real(보드 끈 뒤 `claude-board-hook.exe notify stop` 에 패널 없음, 켠 뒤 있음) | - |
| W0-3 | `ClaudeBoard.exe --action quit` 이 끊길 세션 확인 창을 거쳐 보드를 끈다 | adapter | W00 | - | C-061 C-062 C-091 C-190 C-212 | `windows/app/src-tauri/src/session_action.rs`<br>`windows/app/src-tauri/src/shutdown.rs`<br>`windows/app/src-tauri/src/pty/env.rs` | Sources/ClaudeBoard(quit 분산 알림·.quit 표지) | 명령 등록(board.rs·invoke_handler·action_arg) | unit(`SessionAction::parse` quit, 표지 asking·cancel 쓰기, 환경 블록 `CLAUDE_BOARD_TAB=1`) + GUI(ci/gui 격리 보드에 quit → 확인 창 스크린샷) | - |
| W0-4 | 설치·제거 스크립트가 보드 탭 세션을 묻지 않고 끊지 않는다 | adapter | W00 | - | M-256 C-327 | `windows/packaging/install.ps1`<br>`windows/packaging/uninstall.ps1`<br>`windows/ci/install-checks.ps1` | packaging/install.sh(3.1.1·3.2.5 동작) | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(packaging-contract.test.cjs 에 quit 요청·표지 대기 줄) + real(ci/ps51-install.ps1 로 PS 5.1 구문, 보드 탭 안 설치 = 보드 유지, 다른 창 설치 = 확인 창·취소면 중단) | - |
| W1-1 | WSL 작업 폴더 안내가 실제 규칙(Windows 폴더도 받음)과 같다 | UI | W01 | - | - | `windows/app/src/lib/autopilot/startForm.ts`<br>`windows/app/src/lib/autopilot/startForm.test.ts` | - | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(`syntaxHint` 문구 시험) | - |
| W1-2 | 미니 최소 높이를 실측으로 정한다(D3) | adapter | W01 | - | M-100 | `windows/app/src-tauri/src/window.rs`<br>`windows/app/src-tauri/tauri.windows.conf.json` | Sources/ClaudeBoard(BoardTier mini 300x110) | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(window::tests 프레임) + GUI(110·128·144 미니 스크린샷) | - |
| W1-3 | macOS 쪽 hook·TUI·알림 패널만 바꾼 PR 에도 windows.yml 이 돈다 | adapter | W01 | - | C-333 | `.github/workflows/windows.yml` | - | - | real(포크에 경로만 건드린 커밋을 올려 run 생성 확인) | - |
| W1-4 | 제거하면 남은 자율주행 작업 스케줄러 등록도 지운다 | adapter | W01 | - | C-330 M-308 | `windows/crates/hook/src/setup.rs` | packaging/Uninstall.command | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(가짜 schtasks 목록으로 지울 이름 고르기) + real(등록 하나 만든 뒤 uninstall → `schtasks /query` 에 없음) | - |
| W1-5 | 서브에이전트 줄은 멈춘 진행 중 아이콘을 쓴다 | UI | W01 | - | M-010 | `windows/app/src/lib/board/StateIcon.svelte`<br>`windows/app/src/lib/board/SubagentRow.svelte`<br>`windows/app/src/lib/board/Icon.svelte` | Sources/ClaudeBoard(3.2.1 서브에이전트 아이콘) | - | GUI(ci/gui 가짜 세션 서브에이전트 줄 스크린샷 2장 동일) | - |
| W1-6 | 작업 중·승인 대기가 없으면 애니메이션이 초당 5번으로 낮아진다 | UI | W01 | - | M-032 | `windows/app/src/lib/mascot/clock.svelte.ts`<br>`windows/app/src/lib/mascot/clock.test.ts`<br>`windows/app/src/lib/board/Fit.svelte` | Sources/ClaudeBoard(프레임 낮춤) | - | unit(`frameInterval`) + real(유휴 보드 CPU 30초 표본 전후) | - |
| W1-7 | 가장 좁을 때 세션 줄 정보 라벨이 둘째 줄로 넘어간다 | UI | W01 | - | M-034 | `windows/app/src/lib/board/SessionRow.svelte` | Sources/ClaudeBoard(3.1.0) | - | GUI(보드 300 폭 스크린샷) | - |
| W1-8 | 사용량 오프라인 표지·엔진과 같은 사용량 경로 환경변수 | adapter | W01 | W0-1 | C-135 C-162 | `windows/crates/autopilot/src/adapters/usage.rs`<br>`windows/crates/autopilot/tests/usage.rs` | Sources/ClaudeBoard(환경변수 게이트) | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(게이트: HOME 없으면 무시, 엔진·보드 한 값) | - |
| B-01 | 대화 기록 꼬리의 `continued-in` 을 읽는 순수 함수 | rules | W02 | - | C-007 | `windows/crates/core/src/handoff.rs`<br>`windows/crates/core/tests/handoff.rs` | Sources/ClaudeBoard/BoardData.swift:97-130 · Sources/BoardRules/Sessions.swift(visibleSessions) · Tests/BoardRulesTests/SessionsTests.swift | mod 줄 | unit(넘김만·넘긴 뒤 이어 씀·글 속 문자열·잘린 첫 줄 + SessionsTests 의 숨김 사례) | - |
| B-04 | 보드 글자 크기 배율 규칙과 설정 키(0.8~1.5) | rules | W02 | - | M-107 C-065 C-126 | `windows/app/src/lib/board/fontScale.ts`<br>`windows/app/src/lib/board/fontScale.test.ts`<br>`windows/app/src/lib/board/BoardScale.svelte` | Sources/ClaudeBoard/BoardFontScale.swift | settings.rs 키 | unit(clamp·0.1 단계·모르는 값) + 왕복(settings save→load) | - |
| B-06 | PowerShell 프로필 블록 넣기·빼기 순수 함수 | rules | W02 | - | - | `windows/crates/core/src/profile_block.rs`<br>`windows/crates/core/tests/profile_block.rs` | packaging/user-setup.sh(zshrc 블록) | mod 줄 | unit(삽입·제거·중복·사용자 줄 보존·BOM) | - |
| B-08 | 알림 소리 이름을 시스템 소리 별칭으로 바꾼다 | adapter | W02 | W0-2 | C-219 | `windows/app/src-tauri/src/notify_sound.rs` | ClaudeNotifier.swift(--sound) | mod 줄 | unit(이름→별칭 표) + real(소리 재생) | 자체 선언 21: 소리 실기 |
| B-09 | 카드 머리 클릭이 터미널을 그 경로로 바꾼다 | UI | W02 | - | M-038 | `windows/app/src/lib/board/GroupCard.svelte`<br>`windows/app/src/lib/terminal/hub.svelte.ts` | Sources/ClaudeBoard(showWorkspace) | - | unit(허브 규칙 3분기) + GUI | - |
| B-10 | 세션 줄 메뉴 항목을 macOS 와 맞춘다 | UI | W02 | - | C-240 | `windows/app/src/lib/board/sessionActions.ts`<br>`windows/app/src/lib/board/sessionActions.test.ts` | Sources/ClaudeBoard(세션 메뉴) | - | unit(sessionActions.test.ts) | - |
| B-11 | 창 메뉴 항목(오른쪽 붙이기 등)의 글자 선택 동작 | UI | W02 | - | C-235 | `windows/app/src/lib/board/windowMenu.ts`<br>`windows/app/src/lib/board/windowMenu.test.ts` | Sources/ClaudeBoard(창 메뉴) | - | unit(글자 선택 함수) + GUI | - |
| B-12 | 보드 보기·앞뒤 탭 셋째 키(showBoard·prevTab3·nextTab3) | UI | W02 | - | C-242 M-537 C-261 C-262 | `windows/app/src/lib/shortcuts/showBoard.ts`<br>`windows/app/src/lib/shortcuts/showBoard.test.ts` | Sources/BoardRules/Shortcuts.swift · Tests/BoardRulesTests/ShortcutTests.swift | actions.ts 줄 | unit(dispatch.test.ts 표 행) | - |
| B-02 | 이어받긴 세션이 목록·상태 개수·트레이·알림 요약에서 빠진다 | adapter | W03 | B-01 W0-2 | M-030 | `windows/app/src-tauri/src/readers.rs`<br>`windows/app/src-tauri/src/store.rs`<br>`windows/crates/core/src/notify.rs` | Sources/ClaudeBoard/BoardData.swift | - | unit(store 시험 가짜 대화 기록) + real(실제 `/bg` 한 번) | 실제 `/bg` 줄 모양은 이 PC 실측 1회 |
| B-05 | 보드 글자 크기 단축키 4개와 바뀐 비율 잠깐 표시 | UI | W03 | B-04 | M-527 C-283 C-284 C-285 C-286 | `windows/app/src/lib/board/fontScaleKeys.ts`<br>`windows/app/src/lib/board/fontScaleKeys.test.ts` | Sources/ClaudeBoard/BoardFontScale.swift | actions.ts 줄 | unit(dispatch 표 행) + GUI(150% 미니·전체 스크린샷) | - |
| B-07 | 새 PowerShell 창이 꺼진 보드를 띄운다 | adapter | W03 | B-06 W1-4 | M-304 | `windows/crates/hook/src/profile.rs` | packaging/user-setup.sh | 문서(SPEC·CHANGELOG·README·설치 가이드) | real(pwsh 7·Windows PowerShell 새 창에서 보드 기동, uninstall 이 블록 제거) | - |
| R-Prose | Prose.swift 이식 — PORTED.json 지문 완료 | rules | W03 | - | C-044 | `windows/crates/autopilot/src/rules/prose.rs`<br>`windows/crates/autopilot/tests/rules_prose.rs` | Sources/AutopilotRules/Prose.swift · Tests/AutopilotRulesTests/ProseTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-BoardGit | BoardGit.swift 이식 — PORTED.json 지문 완료 | rules | W03 | - | C-013 | `windows/crates/autopilot/src/rules/board_git.rs`<br>`windows/crates/autopilot/tests/rules_board_git.rs` | Sources/AutopilotRules/BoardGit.swift · Tests/AutopilotRulesTests/BoardGitTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Gitlinks | Gitlinks.swift 이식 — PORTED.json 지문 완료 | rules | W03 | - | C-025 | `windows/crates/autopilot/src/rules/gitlinks.rs`<br>`windows/crates/autopilot/tests/rules_gitlinks.rs` | Sources/AutopilotRules/Gitlinks.swift · Tests/AutopilotRulesTests/GitlinksTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Leftovers | Leftovers.swift 이식 — PORTED.json 지문 완료 | rules | W03 | - | C-032 | `windows/crates/autopilot/src/rules/leftovers.rs`<br>`windows/crates/autopilot/tests/rules_leftovers.rs` | Sources/AutopilotRules/Leftovers.swift · Tests/AutopilotRulesTests/LeftoversTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-History | History.swift 이식 — PORTED.json 지문 완료 | rules | W03 | - | C-027 | `windows/crates/autopilot/src/rules/history.rs`<br>`windows/crates/autopilot/tests/rules_history.rs` | Sources/AutopilotRules/History.swift · Tests/AutopilotRulesTests/HistoryTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| B-03 | 보드 탭에서 /bg 로 보낸 세션을 이어받은 카드가 대신한다 | rules | W04 | B-02 | M-431 | `windows/app/src-tauri/src/terms/pairing.rs`<br>`windows/app/src/lib/terminal/place.ts`<br>`windows/app/src/lib/terminal/place.test.ts` | Sources/ClaudeBoard/EmbeddedTerminal.swift:1026,1162 · Tests/BoardRulesTests/TabPairingTests.swift | - | unit(pairing 표 줄 추가) + real(`claude --bg` 실측) | 자체 선언 16: 실제 --bg 프로세스 모양 |
| R-Carry | Carry.swift 이식 — PORTED.json 지문 완료 | rules | W04 | - | C-016 | `windows/crates/autopilot/src/rules/carry.rs`<br>`windows/crates/autopilot/tests/rules_carry.rs` | Sources/AutopilotRules/Carry.swift · Tests/AutopilotRulesTests/CarryTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Links | Links.swift 이식 — PORTED.json 지문 완료 | rules | W04 | - | C-033 | `windows/crates/autopilot/src/rules/links.rs`<br>`windows/crates/autopilot/tests/rules_links.rs` | Sources/AutopilotRules/Links.swift · Tests/AutopilotRulesTests/LinksTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Instruction | Instruction.swift 이식 — PORTED.json 지문 완료 | rules | W04 | - | C-030 | `windows/crates/autopilot/src/rules/instruction.rs`<br>`windows/crates/autopilot/tests/rules_instruction.rs` | Sources/AutopilotRules/Instruction.swift · Tests/AutopilotRulesTests/InstructionTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-StartSettings | StartSettings.swift 이식 — PORTED.json 지문 완료 | rules | W04 | - | C-055 | `windows/crates/autopilot/src/rules/start_settings.rs`<br>`windows/crates/autopilot/tests/rules_start_settings.rs` | Sources/AutopilotRules/StartSettings.swift · Tests/AutopilotRulesTests/StartSettingsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-ReportGate | ReportGate.swift 이식 — PORTED.json 지문 완료 | rules | W04 | - | C-049 | `windows/crates/autopilot/src/rules/report_gate.rs`<br>`windows/crates/autopilot/tests/rules_report_gate.rs` | Sources/AutopilotRules/ReportGate.swift · Tests/AutopilotRulesTests/ReportGateTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Branches-a | Branches.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W04 | - | - | `windows/crates/autopilot/src/rules/branches.rs`<br>`windows/crates/autopilot/tests/rules_branches.rs` | Sources/AutopilotRules/Branches.swift · Tests/AutopilotRulesTests/BranchesTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Purge | Purge.swift 이식 — PORTED.json 지문 완료 | rules | W04 | - | C-045 | `windows/crates/autopilot/src/rules/purge.rs`<br>`windows/crates/autopilot/tests/rules_purge.rs` | Sources/AutopilotRules/Purge.swift · Tests/AutopilotRulesTests/PurgeTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Branches-b | Branches.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W05 | R-Branches-a | C-014 | `windows/crates/autopilot/src/rules/branches.rs`<br>`windows/crates/autopilot/tests/rules_branches.rs` | Sources/AutopilotRules/Branches.swift · Tests/AutopilotRulesTests/BranchesTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-PrepGit-a | PrepGit.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W05 | R-BoardGit R-Gitlinks | - | `windows/crates/autopilot/src/rules/prep_git.rs`<br>`windows/crates/autopilot/tests/rules_prep_git.rs` | Sources/AutopilotRules/PrepGit.swift · Tests/AutopilotRulesTests/PrepGitTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Formats-a | Formats.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W05 | R-Prose | - | `windows/crates/autopilot/src/rules/formats.rs`<br>`windows/crates/autopilot/tests/rules_formats.rs` | Sources/AutopilotRules/Formats.swift · Tests/AutopilotRulesTests/FormatsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Sequence-a | Sequence.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W05 | R-Prose | - | `windows/crates/autopilot/src/rules/sequence.rs`<br>`windows/crates/autopilot/tests/rules_sequence.rs` | Sources/AutopilotRules/Sequence.swift · Tests/AutopilotRulesTests/SequenceTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Inbox-a | Inbox.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W05 | - | - | `windows/crates/autopilot/src/rules/inbox.rs`<br>`windows/crates/autopilot/tests/rules_inbox.rs` | Sources/AutopilotRules/Inbox.swift · Tests/AutopilotRulesTests/InboxTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Multirun-a | Multirun.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W05 | - | - | `windows/crates/autopilot/src/rules/multirun.rs`<br>`windows/crates/autopilot/tests/rules_multirun.rs` | Sources/AutopilotRules/Multirun.swift · Tests/AutopilotRulesTests/MultirunTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Stack-a | Stack.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W05 | - | - | `windows/crates/autopilot/src/rules/stack.rs`<br>`windows/crates/autopilot/tests/rules_stack.rs` | Sources/AutopilotRules/Stack.swift · Tests/AutopilotRulesTests/StackTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Scenarios-a | Scenarios.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W05 | - | - | `windows/crates/autopilot/src/rules/scenarios.rs`<br>`windows/crates/autopilot/tests/rules_scenarios.rs` | Sources/AutopilotRules/Scenarios.swift · Tests/AutopilotRulesTests/ScenariosTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Promotion | Promotion.swift 이식 — PORTED.json 지문 완료 | rules | W06 | R-Branches-b | C-043 | `windows/crates/autopilot/src/rules/promotion.rs`<br>`windows/crates/autopilot/tests/rules_promotion.rs` | Sources/AutopilotRules/Promotion.swift · Tests/AutopilotRulesTests/PromotionTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-PrepGit-b | PrepGit.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W06 | R-PrepGit-a | C-042 | `windows/crates/autopilot/src/rules/prep_git.rs`<br>`windows/crates/autopilot/tests/rules_prep_git.rs` | Sources/AutopilotRules/PrepGit.swift · Tests/AutopilotRulesTests/PrepGitTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Formats-b | Formats.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W06 | R-Formats-a | C-024 | `windows/crates/autopilot/src/rules/formats.rs`<br>`windows/crates/autopilot/tests/rules_formats.rs` | Sources/AutopilotRules/Formats.swift · Tests/AutopilotRulesTests/FormatsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Sequence-b | Sequence.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W06 | R-Sequence-a | C-051 | `windows/crates/autopilot/src/rules/sequence.rs`<br>`windows/crates/autopilot/tests/rules_sequence.rs` | Sources/AutopilotRules/Sequence.swift · Tests/AutopilotRulesTests/SequenceTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Inbox-b | Inbox.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W06 | R-Inbox-a | C-029 | `windows/crates/autopilot/src/rules/inbox.rs`<br>`windows/crates/autopilot/tests/rules_inbox.rs` | Sources/AutopilotRules/Inbox.swift · Tests/AutopilotRulesTests/InboxTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Multirun-b | Multirun.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W06 | R-Multirun-a | C-037 | `windows/crates/autopilot/src/rules/multirun.rs`<br>`windows/crates/autopilot/tests/rules_multirun.rs` | Sources/AutopilotRules/Multirun.swift · Tests/AutopilotRulesTests/MultirunTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Stack-b | Stack.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W06 | R-Stack-a | C-054 | `windows/crates/autopilot/src/rules/stack.rs`<br>`windows/crates/autopilot/tests/rules_stack.rs` | Sources/AutopilotRules/Stack.swift · Tests/AutopilotRulesTests/StackTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Scenarios-b | Scenarios.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W06 | R-Scenarios-a | C-050 | `windows/crates/autopilot/src/rules/scenarios.rs`<br>`windows/crates/autopilot/tests/rules_scenarios.rs` | Sources/AutopilotRules/Scenarios.swift · Tests/AutopilotRulesTests/ScenariosTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-SlotTable | SlotTable.swift 이식 — PORTED.json 지문 완료 | rules | W07 | R-Multirun-b | C-053 | `windows/crates/autopilot/src/rules/slot_table.rs`<br>`windows/crates/autopilot/tests/rules_slot_table.rs` | Sources/AutopilotRules/SlotTable.swift · Tests/AutopilotRulesTests/SlotTableTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Versions-a | Versions.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W07 | - | - | `windows/crates/autopilot/src/rules/versions.rs`<br>`windows/crates/autopilot/tests/rules_versions.rs` | Sources/AutopilotRules/Versions.swift · Tests/AutopilotRulesTests/VersionsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-NewRepo | NewRepo.swift 이식 — PORTED.json 지문 완료 | rules | W07 | - | C-038 | `windows/crates/autopilot/src/rules/new_repo.rs`<br>`windows/crates/autopilot/tests/rules_new_repo.rs` | Sources/AutopilotRules/NewRepo.swift · Tests/AutopilotRulesTests/NewRepoTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Meta-a | Meta.swift 이식 (1/4) — 공개 선언 앞부분과 그 시험 | rules | W07 | R-Formats-b R-Prose | - | `windows/crates/autopilot/src/rules/meta.rs`<br>`windows/crates/autopilot/tests/rules_meta.rs` | Sources/AutopilotRules/Meta.swift · Tests/AutopilotRulesTests/MetaTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Report-a | Report.swift 이식 (1/4) — 공개 선언 앞부분과 그 시험 | rules | W07 | R-Prose R-Sequence-b | - | `windows/crates/autopilot/src/rules/report.rs`<br>`windows/crates/autopilot/tests/rules_report.rs` | Sources/AutopilotRules/Report.swift · Tests/AutopilotRulesTests/ReportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Connections-a | Connections.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W07 | - | - | `windows/crates/autopilot/src/rules/connections.rs`<br>`windows/crates/autopilot/tests/rules_connections.rs` | Sources/AutopilotRules/Connections.swift · Tests/AutopilotRulesTests/ConnectionsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| X1a | DPAPI 두 함수를 core 로 옮기고 보드는 다시 내보낸다(D8) | adapter | W07 | - | - | `windows/crates/core/src/dpapi.rs`<br>`windows/crates/core/tests/dpapi.rs`<br>`windows/app/src-tauri/src/win.rs` | - | mod 줄 | unit(#[cfg(windows)] 왕복·남의 바이트 거부, 비 Windows 는 Err) | - |
| G1a | 출발 때 PrepGit 확인을 실행하고 보드가 읽기 전에 확인한다 | adapter | W07 | R-PrepGit-b | C-343 C-397 M-708 | `windows/crates/autopilot/src/engine/prep_git.rs`<br>`windows/crates/autopilot/tests/prep_git_engine.rs` | Sources/ClaudeAutopilot/main.swift(prep) | mod 줄 | real-git(중첩 git·`.git` 바로 가기·commondir·include) | - |
| R-Versions-b | Versions.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W08 | R-Versions-a | C-060 | `windows/crates/autopilot/src/rules/versions.rs`<br>`windows/crates/autopilot/tests/rules_versions.rs` | Sources/AutopilotRules/Versions.swift · Tests/AutopilotRulesTests/VersionsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Meta-b | Meta.swift 이식 (2/4) — 공개 선언 앞부분과 그 시험 | rules | W08 | R-Meta-a | - | `windows/crates/autopilot/src/rules/meta.rs`<br>`windows/crates/autopilot/tests/rules_meta.rs` | Sources/AutopilotRules/Meta.swift · Tests/AutopilotRulesTests/MetaTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Report-b | Report.swift 이식 (2/4) — 공개 선언 앞부분과 그 시험 | rules | W08 | R-Report-a | - | `windows/crates/autopilot/src/rules/report.rs`<br>`windows/crates/autopilot/tests/rules_report.rs` | Sources/AutopilotRules/Report.swift · Tests/AutopilotRulesTests/ReportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Connections-b | Connections.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W08 | R-Connections-a | C-018 | `windows/crates/autopilot/src/rules/connections.rs`<br>`windows/crates/autopilot/tests/rules_connections.rs` | Sources/AutopilotRules/Connections.swift · Tests/AutopilotRulesTests/ConnectionsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| X1b | 엔진 `Secrets` 포트의 DPAPI 파일 어댑터 | adapter | W08 | X1a | - | `windows/crates/autopilot/src/adapters/secrets.rs`<br>`windows/crates/autopilot/tests/secrets.rs` | Sources/ClaudeAutopilot(APSecrets) | - | unit(이름 검사·원자 쓰기·없는 것 지우기 성공·엔트로피 다름) win-only | - |
| G1b | 하위 모듈 저장소는 출발을 막고 실행 중 생기면 단위를 멈춘다 | adapter | W08 | R-Gitlinks G1a | M-709 | `windows/crates/autopilot/src/engine/gitlinks_guard.rs`<br>`windows/crates/autopilot/tests/gitlinks_guard.rs` | - | mod 줄 | real-git(submodule add 뒤 정지) | - |
| G2a | 가지 이름·출발 가지를 엔진이 정한다 | adapter | W08 | R-Branches-b | C-342 M-730 | `windows/crates/autopilot/src/engine/branches.rs`<br>`windows/crates/autopilot/tests/branches_engine.rs` | - | mod 줄 | real-git | - |
| G2b | 출발 확인의 승격 차례 줄 | UI | W08 | R-Promotion | C-391 | `windows/app/src/lib/autopilot/promotionLine.ts`<br>`windows/app/src/lib/autopilot/promotionLine.test.ts` | - | - | front | - |
| R-BuiltinVersions | BuiltinVersions.swift 이식 — PORTED.json 지문 완료 | rules | W09 | R-Versions-b | C-015 | `windows/crates/autopilot/src/rules/builtin_versions.rs`<br>`windows/crates/autopilot/tests/rules_builtin_versions.rs` | Sources/AutopilotRules/BuiltinVersions.swift · Tests/AutopilotRulesTests/BuiltinVersionsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Meta-c | Meta.swift 이식 (3/4) — 공개 선언 앞부분과 그 시험 | rules | W09 | R-Meta-b | - | `windows/crates/autopilot/src/rules/meta.rs`<br>`windows/crates/autopilot/tests/rules_meta.rs` | Sources/AutopilotRules/Meta.swift · Tests/AutopilotRulesTests/MetaTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Report-c | Report.swift 이식 (3/4) — 공개 선언 앞부분과 그 시험 | rules | W09 | R-Report-b | - | `windows/crates/autopilot/src/rules/report.rs`<br>`windows/crates/autopilot/tests/rules_report.rs` | Sources/AutopilotRules/Report.swift · Tests/AutopilotRulesTests/ReportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| G4 | 단위 끝 남은 변경을 stash 로 보관한다 | adapter | W09 | R-Leftovers | M-707 | `windows/crates/autopilot/src/engine/leftovers.rs`<br>`windows/crates/autopilot/tests/leftovers_engine.rs` | - | mod 줄 | real-git | - |
| G5a | git worktree 어댑터(add·remove·list) | adapter | W09 | - | - | `windows/crates/autopilot/src/adapters/worktree.rs`<br>`windows/crates/autopilot/tests/worktree.rs` | - | mod 줄 | real-git | - |
| G7a | 보드 쪽 git 호출 어댑터(보호 인자, GIT_* 제거) | adapter | W09 | R-BoardGit | C-378 | `windows/app/src-tauri/src/autopilot_git.rs` | Sources/ClaudeBoard(apGitHardenC) | mod 줄, 명령 등록(board.rs·invoke_handler·action_arg) | unit + real-git | - |
| D1a | 읽기 전용 모델 세션 러너(단위 아닌 세션) 틀 | adapter | W09 | - | - | `windows/crates/autopilot/src/engine/session_runner.rs`<br>`windows/crates/autopilot/tests/session_runner.rs` | - | mod 줄 | fake-claude | - |
| X2a | 연결 목록(비밀 없음)과 연결 확인·시험 글 백엔드 | adapter | W09 | R-Connections-b X1b | C-117 C-203 M-770 | `windows/app/src-tauri/src/autopilot_connections.rs` | Sources/ClaudeBoard/Autopilot*(연결) | mod 줄, 명령 등록(board.rs·invoke_handler·action_arg) | unit + 가짜 HTTP 서버 | 진짜 Atlassian·Notion·Figma 계정 없음(D7) |
| R-Meta-d | Meta.swift 이식 (4/4) — PORTED.json 지문 완료 | rules | W10 | R-Meta-c | C-035 | `windows/crates/autopilot/src/rules/meta.rs`<br>`windows/crates/autopilot/tests/rules_meta.rs` | Sources/AutopilotRules/Meta.swift · Tests/AutopilotRulesTests/MetaTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Report-d | Report.swift 이식 (4/4) — PORTED.json 지문 완료 | rules | W10 | R-Report-c | C-048 | `windows/crates/autopilot/src/rules/report.rs`<br>`windows/crates/autopilot/tests/rules_report.rs` | Sources/AutopilotRules/Report.swift · Tests/AutopilotRulesTests/ReportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| G5b | 엔진이 단일 저장소 단위를 따로 작업 트리에서 돌린다 | adapter | W10 | G5a G1a | C-347 | `windows/crates/autopilot/src/engine/worktree_run.rs`<br>`windows/crates/autopilot/tests/worktree_run.rs` | - | mod 줄 | fakes + real-git | - |
| G6a | `finish merge·promote` 와 git merge 어댑터 | adapter | W10 | R-Promotion R-Purge G5a | - | `windows/crates/autopilot/src/cli/finish.rs`<br>`windows/crates/autopilot/src/adapters/git_merge.rs`<br>`windows/crates/autopilot/tests/finish.rs` | - | mod 줄 | real-git + cli | - |
| D1b | 세션 러너의 비용·시간 상한과 결과 폴더 쓰기 제한 | adapter | W10 | D1a | - | `windows/crates/autopilot/src/engine/session_limits.rs`<br>`windows/crates/autopilot/tests/session_limits.rs` | - | mod 줄 | fake-claude | - |
| S1a | 경로 자리(path_claims)로 같은 경로 두 번째 출발 거부 | adapter | W10 | R-Multirun-b | M-761 C-345 | `windows/crates/autopilot/src/engine/claims.rs`<br>`windows/crates/autopilot/tests/claims.rs` | - | mod 줄 | fakes(동시에 눌러도 하나) | - |
| D3b | 스택 버전 목록 어댑터·하루 캐시와 끄기 환경변수 | adapter | W10 | R-BuiltinVersions | M-713 C-398 C-164 | `windows/crates/autopilot/src/adapters/versions.rs`<br>`windows/crates/autopilot/tests/versions_adapter.rs` | - | mod 줄 | 가짜 HTTP 서버 + real(공개 주소 4곳 1회) | - |
| D4a | 주제로 시작 새 폴더(git init, dev·live·master) | adapter | W10 | R-NewRepo G2a | M-711 C-399 | `windows/crates/autopilot/src/engine/new_repo.rs`<br>`windows/crates/autopilot/tests/new_repo_engine.rs` | - | mod 줄 | real-git | - |
| R-Draft-a | Draft.swift 이식 (1/4) — 공개 선언 앞부분과 그 시험 | rules | W11 | R-Meta-d R-Scenarios-b R-Stack-b | - | `windows/crates/autopilot/src/rules/draft.rs`<br>`windows/crates/autopilot/tests/rules_draft.rs` | Sources/AutopilotRules/Draft.swift · Tests/AutopilotRulesTests/DraftTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Harness-a | Harness.swift 이식 (1/3) — 공개 선언 앞부분과 그 시험 | rules | W11 | R-Meta-d R-Scenarios-b | - | `windows/crates/autopilot/src/rules/harness.rs`<br>`windows/crates/autopilot/tests/rules_harness.rs` | Sources/AutopilotRules/Harness.swift · Tests/AutopilotRulesTests/HarnessTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Takeover-a | Takeover.swift 이식 (1/4) — 공개 선언 앞부분과 그 시험 | rules | W11 | R-Inbox-b R-Meta-d | - | `windows/crates/autopilot/src/rules/takeover.rs`<br>`windows/crates/autopilot/tests/rules_takeover.rs` | Sources/AutopilotRules/Takeover.swift · Tests/AutopilotRulesTests/TakeoverTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Outbox-a | Outbox.swift 이식 (1/5) — 공개 선언 앞부분과 그 시험 | rules | W11 | R-Connections-b R-Formats-b R-Report-d | - | `windows/crates/autopilot/src/rules/outbox.rs`<br>`windows/crates/autopilot/tests/rules_outbox.rs` | Sources/AutopilotRules/Outbox.swift · Tests/AutopilotRulesTests/OutboxTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-MCPRead-a | MCPRead.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W11 | R-Meta-d R-Connections-b | - | `windows/crates/autopilot/src/rules/mcp_read.rs`<br>`windows/crates/autopilot/tests/rules_mcp_read.rs` | Sources/AutopilotRules/MCPRead.swift · Tests/AutopilotRulesTests/MCPReadTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Evidence | Evidence.swift 이식 — PORTED.json 지문 완료 | rules | W11 | R-Meta-d | C-023 | `windows/crates/autopilot/src/rules/evidence.rs`<br>`windows/crates/autopilot/tests/rules_evidence.rs` | Sources/AutopilotRules/Evidence.swift · Tests/AutopilotRulesTests/EvidenceTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| G5c | 어디서 도는지 알림과 끝난 뒤 되돌림 | adapter | W11 | G5b | M-729 | `windows/crates/autopilot/src/engine/where_runs.rs`<br>`windows/crates/autopilot/tests/where_runs.rs` | - | mod 줄 | fakes | - |
| G5d | 격리 확인(하네스·.git 설정 쓰기 금지)을 작업 트리에도 건다 | adapter | W11 | G5b | M-739 | `windows/crates/autopilot/src/engine/isolation.rs`<br>`windows/crates/autopilot/tests/isolation.rs` | - | mod 줄 | fakes + win-only | 자체 선언 26: 네이티브는 샌드박스 없음 |
| R-Draft-b | Draft.swift 이식 (2/4) — 공개 선언 앞부분과 그 시험 | rules | W12 | R-Draft-a | - | `windows/crates/autopilot/src/rules/draft.rs`<br>`windows/crates/autopilot/tests/rules_draft.rs` | Sources/AutopilotRules/Draft.swift · Tests/AutopilotRulesTests/DraftTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Harness-b | Harness.swift 이식 (2/3) — 공개 선언 앞부분과 그 시험 | rules | W12 | R-Harness-a | - | `windows/crates/autopilot/src/rules/harness.rs`<br>`windows/crates/autopilot/tests/rules_harness.rs` | Sources/AutopilotRules/Harness.swift · Tests/AutopilotRulesTests/HarnessTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Takeover-b | Takeover.swift 이식 (2/4) — 공개 선언 앞부분과 그 시험 | rules | W12 | R-Takeover-a | - | `windows/crates/autopilot/src/rules/takeover.rs`<br>`windows/crates/autopilot/tests/rules_takeover.rs` | Sources/AutopilotRules/Takeover.swift · Tests/AutopilotRulesTests/TakeoverTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Outbox-b | Outbox.swift 이식 (2/5) — 공개 선언 앞부분과 그 시험 | rules | W12 | R-Outbox-a | - | `windows/crates/autopilot/src/rules/outbox.rs`<br>`windows/crates/autopilot/tests/rules_outbox.rs` | Sources/AutopilotRules/Outbox.swift · Tests/AutopilotRulesTests/OutboxTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-MCPRead-b | MCPRead.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W12 | R-MCPRead-a | C-034 | `windows/crates/autopilot/src/rules/mcp_read.rs`<br>`windows/crates/autopilot/tests/rules_mcp_read.rs` | Sources/AutopilotRules/MCPRead.swift · Tests/AutopilotRulesTests/MCPReadTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| G6b | `finish discard·cleanup` 과 merge-tree 충돌 미리보기 | adapter | W12 | G6a | - | `windows/crates/autopilot/src/cli/finish_cleanup.rs`<br>`windows/crates/autopilot/tests/finish_cleanup.rs` | - | mod 줄 | real-git(git 2.38 이상) | - |
| R2a | 엔진이 단위 뒤·끝에 report.html 을 쓴다 | adapter | W12 | R-Report-d | M-766 | `windows/crates/autopilot/src/engine/report_hook.rs`<br>`windows/crates/autopilot/tests/report_hook.rs` | - | mod 줄 | fakes(빠진 것만 다시) | - |
| S1b | 멈출 선 자리(슬롯) 대기와 죽은 엔진 자리 15분 풀림 | adapter | W12 | R-SlotTable S1a | M-762 C-349 | `windows/crates/autopilot/src/engine/slots.rs`<br>`windows/crates/autopilot/tests/slots.rs` | - | mod 줄 | fakes | - |
| R-Draft-c | Draft.swift 이식 (3/4) — 공개 선언 앞부분과 그 시험 | rules | W13 | R-Draft-b | - | `windows/crates/autopilot/src/rules/draft.rs`<br>`windows/crates/autopilot/tests/rules_draft.rs` | Sources/AutopilotRules/Draft.swift · Tests/AutopilotRulesTests/DraftTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Harness-c | Harness.swift 이식 (3/3) — PORTED.json 지문 완료 | rules | W13 | R-Harness-b | C-026 | `windows/crates/autopilot/src/rules/harness.rs`<br>`windows/crates/autopilot/tests/rules_harness.rs` | Sources/AutopilotRules/Harness.swift · Tests/AutopilotRulesTests/HarnessTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Takeover-c | Takeover.swift 이식 (3/4) — 공개 선언 앞부분과 그 시험 | rules | W13 | R-Takeover-b | - | `windows/crates/autopilot/src/rules/takeover.rs`<br>`windows/crates/autopilot/tests/rules_takeover.rs` | Sources/AutopilotRules/Takeover.swift · Tests/AutopilotRulesTests/TakeoverTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Outbox-c | Outbox.swift 이식 (3/5) — 공개 선언 앞부분과 그 시험 | rules | W13 | R-Outbox-b | - | `windows/crates/autopilot/src/rules/outbox.rs`<br>`windows/crates/autopilot/tests/rules_outbox.rs` | Sources/AutopilotRules/Outbox.swift · Tests/AutopilotRulesTests/OutboxTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R2b | 단위 보고서 사본(units/<n>/report.html) | adapter | W13 | R2a | C-201 | `windows/crates/autopilot/src/engine/unit_report.rs`<br>`windows/crates/autopilot/tests/unit_report.rs` | - | mod 줄 | fakes | - |
| R4 | `claude-autopilot report <실행 폴더> [--out]` | adapter | W13 | R2a | M-768 | `windows/crates/autopilot/src/cli/report.rs` | - | mod 줄 | cli | - |
| X4 | MCP 읽기 세션과 끄기 환경변수 | adapter | W13 | R-MCPRead-b D1b | M-775 C-159 C-165 | `windows/crates/autopilot/src/engine/mcp_read.rs`<br>`windows/crates/autopilot/tests/mcp_read.rs` | - | mod 줄 | fake-claude | 실제 MCP 서버 미확인 |
| D5 | 판정 시나리오 커밋과 자료 링크 줄 | adapter | W13 | R-Links R-Scenarios-b | M-717 M-719 C-395 | `windows/crates/autopilot/src/engine/scenario_commit.rs`<br>`windows/crates/autopilot/tests/scenario_commit.rs` | - | mod 줄 | real-git | - |
| R-Draft-d | Draft.swift 이식 (4/4) — PORTED.json 지문 완료 | rules | W14 | R-Draft-c | C-021 | `windows/crates/autopilot/src/rules/draft.rs`<br>`windows/crates/autopilot/tests/rules_draft.rs` | Sources/AutopilotRules/Draft.swift · Tests/AutopilotRulesTests/DraftTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Takeover-d | Takeover.swift 이식 (4/4) — PORTED.json 지문 완료 | rules | W14 | R-Takeover-c | C-057 | `windows/crates/autopilot/src/rules/takeover.rs`<br>`windows/crates/autopilot/tests/rules_takeover.rs` | Sources/AutopilotRules/Takeover.swift · Tests/AutopilotRulesTests/TakeoverTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Outbox-d | Outbox.swift 이식 (4/5) — 공개 선언 앞부분과 그 시험 | rules | W14 | R-Outbox-c | - | `windows/crates/autopilot/src/rules/outbox.rs`<br>`windows/crates/autopilot/tests/rules_outbox.rs` | Sources/AutopilotRules/Outbox.swift · Tests/AutopilotRulesTests/OutboxTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| H1a | 하네스 읽기·고정 사본·지문 감시와 `harness` 명령 | adapter | W14 | R-Harness-c | M-725 C-341 C-359 | `windows/crates/autopilot/src/engine/harness.rs`<br>`windows/crates/autopilot/src/cli/harness.rs`<br>`windows/crates/autopilot/tests/harness_engine.rs` | - | mod 줄 | fakes + cli | - |
| H3b | 자율주행 뿌리 파일 약속(projects\·set\autopilot.md·cache) | adapter | W14 | R-Instruction R-Promotion D3b | C-192 M-728 | `windows/crates/autopilot/src/engine/root_files.rs`<br>`windows/crates/autopilot/tests/root_files.rs` | - | mod 줄 | fakes | - |
| J1a | 셸 시나리오 실행기와 판정 병행 | adapter | W14 | R-Scenarios-b | M-740 C-350 | `windows/crates/autopilot/src/engine/scenario_runner.rs`<br>`windows/crates/autopilot/tests/scenario_runner.rs` | - | mod 줄 | fakes + real(네 셸) | - |
| U1a | 자율주행 중 화면 백엔드 읽기(뿌리·tickets.json·store) | adapter | W14 | - | C-102 C-106 | `windows/app/src-tauri/src/autopilot_view.rs` | Sources/ClaudeBoard/AutopilotStore | mod 줄, 명령 등록(board.rs·invoke_handler·action_arg) | unit | - |
| U3a | 지난 실행 읽기(기록 저장소) | adapter | W14 | R-History | C-104 | `windows/app/src-tauri/src/autopilot_history.rs` | - | mod 줄, 명령 등록(board.rs·invoke_handler·action_arg) | unit(임시 sqlite) | - |
| R-Skeleton-a | Skeleton.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W15 | R-Stack-b R-Draft-d | - | `windows/crates/autopilot/src/rules/skeleton.rs`<br>`windows/crates/autopilot/tests/rules_skeleton.rs` | Sources/AutopilotRules/Skeleton.swift · Tests/AutopilotRulesTests/SkeletonTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Critique-a | Critique.swift 이식 (1/5) — 공개 선언 앞부분과 그 시험 | rules | W15 | R-Draft-d R-Meta-d R-Scenarios-b | - | `windows/crates/autopilot/src/rules/critique.rs`<br>`windows/crates/autopilot/tests/rules_critique.rs` | Sources/AutopilotRules/Critique.swift · Tests/AutopilotRulesTests/CritiqueTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Misses-a | Misses.swift 이식 (1/3) — 공개 선언 앞부분과 그 시험 | rules | W15 | R-Draft-d R-Harness-c R-Meta-d | - | `windows/crates/autopilot/src/rules/misses.rs`<br>`windows/crates/autopilot/tests/rules_misses.rs` | Sources/AutopilotRules/Misses.swift · Tests/AutopilotRulesTests/MissesTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Outbox-e | Outbox.swift 이식 (5/5) — PORTED.json 지문 완료 | rules | W15 | R-Outbox-d | C-040 | `windows/crates/autopilot/src/rules/outbox.rs`<br>`windows/crates/autopilot/tests/rules_outbox.rs` | Sources/AutopilotRules/Outbox.swift · Tests/AutopilotRulesTests/OutboxTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| V1a | 이어받기 엔진 상태와 Windows 프로세스 일시정지 | adapter | W15 | R-Takeover-d | C-348 C-096 | `windows/crates/autopilot/src/engine/takeover.rs`<br>`windows/crates/autopilot/src/adapters/suspend.rs`<br>`windows/crates/autopilot/tests/takeover_engine.rs` | - | mod 줄 | fakes + win-only(NtSuspendProcess) | - |
| D2a | 초안 세션(읽기 도구 + 결과 폴더 쓰기만) | adapter | W15 | R-Draft-d D1b | M-715 | `windows/crates/autopilot/src/engine/draft.rs`<br>`windows/crates/autopilot/tests/draft_engine.rs` | - | mod 줄 | fake-claude | 모델 품질은 실제 claude 1회 |
| J1b | 브라우저 시나리오 실행기 | adapter | W15 | J1a | - | `windows/crates/autopilot/src/engine/browser_runner.rs`<br>`windows/crates/autopilot/tests/browser_runner.rs` | - | mod 줄 | real(Edge headless) | - |
| J2a | 판정 고정본·증거 summary.json | adapter | W15 | J1a | M-742 | `windows/crates/autopilot/src/engine/judge_copy.rs`<br>`windows/crates/autopilot/tests/judge_copy.rs` | - | mod 줄 | fakes | - |
| R-Skeleton-b | Skeleton.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W16 | R-Skeleton-a | C-052 | `windows/crates/autopilot/src/rules/skeleton.rs`<br>`windows/crates/autopilot/tests/rules_skeleton.rs` | Sources/AutopilotRules/Skeleton.swift · Tests/AutopilotRulesTests/SkeletonTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Critique-b | Critique.swift 이식 (2/5) — 공개 선언 앞부분과 그 시험 | rules | W16 | R-Critique-a | - | `windows/crates/autopilot/src/rules/critique.rs`<br>`windows/crates/autopilot/tests/rules_critique.rs` | Sources/AutopilotRules/Critique.swift · Tests/AutopilotRulesTests/CritiqueTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Misses-b | Misses.swift 이식 (2/3) — 공개 선언 앞부분과 그 시험 | rules | W16 | R-Misses-a | - | `windows/crates/autopilot/src/rules/misses.rs`<br>`windows/crates/autopilot/tests/rules_misses.rs` | Sources/AutopilotRules/Misses.swift · Tests/AutopilotRulesTests/MissesTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Tickets-a | Tickets.swift 이식 (1/4) — 공개 선언 앞부분과 그 시험 | rules | W16 | R-Outbox-e | - | `windows/crates/autopilot/src/rules/tickets.rs`<br>`windows/crates/autopilot/tests/rules_tickets.rs` | Sources/AutopilotRules/Tickets.swift · Tests/AutopilotRulesTests/TicketsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Notify-a | Notify.swift 이식 (1/3) — 공개 선언 앞부분과 그 시험 | rules | W16 | R-Connections-b R-Outbox-e R-Report-d | - | `windows/crates/autopilot/src/rules/notify.rs`<br>`windows/crates/autopilot/tests/rules_notify.rs` | Sources/AutopilotRules/Notify.swift · Tests/AutopilotRulesTests/NotifyTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Reading-a | Reading.swift 이식 (1/4) — 공개 선언 앞부분과 그 시험 | rules | W16 | R-Connections-b R-Links R-MCPRead-b R-Meta-d R-Outbox-e | - | `windows/crates/autopilot/src/rules/reading.rs`<br>`windows/crates/autopilot/tests/rules_reading.rs` | Sources/AutopilotRules/Reading.swift · Tests/AutopilotRulesTests/ReadingTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| X5 | 엔진이 outbox 에 쓰고 `outbox`·`connection` 명령 | adapter | W16 | R-Outbox-e | C-354 C-389 | `windows/crates/autopilot/src/engine/outbox.rs`<br>`windows/crates/autopilot/src/cli/outbox.rs`<br>`windows/crates/autopilot/tests/outbox_engine.rs` | - | mod 줄 | cli | - |
| V1b | 돌려주기(giveback)와 `control takeover·giveback` | adapter | W16 | V1a | M-758 C-195 | `windows/crates/autopilot/src/engine/giveback.rs`<br>`windows/crates/autopilot/tests/giveback.rs` | - | mod 줄 | fake-claude | - |
| R-Critique-c | Critique.swift 이식 (3/5) — 공개 선언 앞부분과 그 시험 | rules | W17 | R-Critique-b | - | `windows/crates/autopilot/src/rules/critique.rs`<br>`windows/crates/autopilot/tests/rules_critique.rs` | Sources/AutopilotRules/Critique.swift · Tests/AutopilotRulesTests/CritiqueTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Misses-c | Misses.swift 이식 (3/3) — PORTED.json 지문 완료 | rules | W17 | R-Misses-b | C-036 | `windows/crates/autopilot/src/rules/misses.rs`<br>`windows/crates/autopilot/tests/rules_misses.rs` | Sources/AutopilotRules/Misses.swift · Tests/AutopilotRulesTests/MissesTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Tickets-b | Tickets.swift 이식 (2/4) — 공개 선언 앞부분과 그 시험 | rules | W17 | R-Tickets-a | - | `windows/crates/autopilot/src/rules/tickets.rs`<br>`windows/crates/autopilot/tests/rules_tickets.rs` | Sources/AutopilotRules/Tickets.swift · Tests/AutopilotRulesTests/TicketsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Notify-b | Notify.swift 이식 (2/3) — 공개 선언 앞부분과 그 시험 | rules | W17 | R-Notify-a | - | `windows/crates/autopilot/src/rules/notify.rs`<br>`windows/crates/autopilot/tests/rules_notify.rs` | Sources/AutopilotRules/Notify.swift · Tests/AutopilotRulesTests/NotifyTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Reading-b | Reading.swift 이식 (2/4) — 공개 선언 앞부분과 그 시험 | rules | W17 | R-Reading-a | - | `windows/crates/autopilot/src/rules/reading.rs`<br>`windows/crates/autopilot/tests/rules_reading.rs` | Sources/AutopilotRules/Reading.swift · Tests/AutopilotRulesTests/ReadingTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| X7a | 게시 어댑터(Jira 댓글·Confluence·Notion) | adapter | W17 | X5 X1b | C-197 | `windows/crates/autopilot/src/adapters/publish.rs`<br>`windows/crates/autopilot/tests/publish.rs` | Tests/AutopilotRulesTests/PublishTests.swift · Tests/AutopilotRulesTests/Publish/ | mod 줄 | 가짜 HTTP 서버(요청 모양) | 진짜 게시 미확인(D7) |
| D2b | 초안 기계 검사 | adapter | W17 | D2a | M-716 | `windows/crates/autopilot/src/engine/draft_checks.rs`<br>`windows/crates/autopilot/tests/draft_checks.rs` | - | mod 줄 | fakes | - |
| D4b | 뼈대 생성(내장 틀 + Windows 생성기)과 끄기 | adapter | W17 | R-Skeleton-b D4a | M-714 C-161 | `windows/crates/autopilot/src/engine/skeleton.rs`<br>`windows/crates/autopilot/tests/skeleton_engine.rs` | - | mod 줄 | real(npx 없으면 안내) | start.spring.io 실호출은 네트워크 1회 |
| R-Critique-d | Critique.swift 이식 (4/5) — 공개 선언 앞부분과 그 시험 | rules | W18 | R-Critique-c | - | `windows/crates/autopilot/src/rules/critique.rs`<br>`windows/crates/autopilot/tests/rules_critique.rs` | Sources/AutopilotRules/Critique.swift · Tests/AutopilotRulesTests/CritiqueTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-UnitCommits-a | UnitCommits.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W18 | R-Misses-c R-Takeover-d | - | `windows/crates/autopilot/src/rules/unit_commits.rs`<br>`windows/crates/autopilot/tests/rules_unit_commits.rs` | Sources/AutopilotRules/UnitCommits.swift · Tests/AutopilotRulesTests/UnitCommitsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Tickets-c | Tickets.swift 이식 (3/4) — 공개 선언 앞부분과 그 시험 | rules | W18 | R-Tickets-b | - | `windows/crates/autopilot/src/rules/tickets.rs`<br>`windows/crates/autopilot/tests/rules_tickets.rs` | Sources/AutopilotRules/Tickets.swift · Tests/AutopilotRulesTests/TicketsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Notify-c | Notify.swift 이식 (3/3) — PORTED.json 지문 완료 | rules | W18 | R-Notify-b | C-039 | `windows/crates/autopilot/src/rules/notify.rs`<br>`windows/crates/autopilot/tests/rules_notify.rs` | Sources/AutopilotRules/Notify.swift · Tests/AutopilotRulesTests/NotifyTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Reading-c | Reading.swift 이식 (3/4) — 공개 선언 앞부분과 그 시험 | rules | W18 | R-Reading-b | - | `windows/crates/autopilot/src/rules/reading.rs`<br>`windows/crates/autopilot/tests/rules_reading.rs` | Sources/AutopilotRules/Reading.swift · Tests/AutopilotRulesTests/ReadingTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| X7b | 자동 올림(429 재전송, 401·403 쌓기)과 게시 방식 | adapter | W18 | X7a | M-769 M-772 | `windows/crates/autopilot/src/engine/auto_publish.rs`<br>`windows/crates/autopilot/tests/auto_publish.rs` | - | mod 줄 | 가짜 HTTP 서버(429·401·403) | 진짜 서비스 미확인(D7) |
| J2b | 시험 실행기 환경 확인(없으면 출발 잠금) | adapter | W18 | J1a | M-741 | `windows/crates/autopilot/src/engine/runner_env.rs`<br>`windows/crates/autopilot/tests/runner_env.rs` | - | mod 줄 | real | - |
| J3a | WSL 판정 샌드박스 허용 목록(apJudgeNet) | adapter | W18 | J2a | - | `windows/crates/autopilot/src/adapters/judge_net.rs`<br>`windows/crates/autopilot/tests/judge_net.rs` | Sources/AutopilotRules/JudgeSandbox.swift(apJudgeNet 만) | mod 줄 | real-wsl | - |
| R-Critique-e | Critique.swift 이식 (5/5) — PORTED.json 지문 완료 | rules | W19 | R-Critique-d | C-020 | `windows/crates/autopilot/src/rules/critique.rs`<br>`windows/crates/autopilot/tests/rules_critique.rs` | Sources/AutopilotRules/Critique.swift · Tests/AutopilotRulesTests/CritiqueTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-UnitCommits-b | UnitCommits.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W19 | R-UnitCommits-a | C-059 | `windows/crates/autopilot/src/rules/unit_commits.rs`<br>`windows/crates/autopilot/tests/rules_unit_commits.rs` | Sources/AutopilotRules/UnitCommits.swift · Tests/AutopilotRulesTests/UnitCommitsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Tickets-d | Tickets.swift 이식 (4/4) — PORTED.json 지문 완료 | rules | W19 | R-Tickets-c | C-058 | `windows/crates/autopilot/src/rules/tickets.rs`<br>`windows/crates/autopilot/tests/rules_tickets.rs` | Sources/AutopilotRules/Tickets.swift · Tests/AutopilotRulesTests/TicketsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| R-Reading-d | Reading.swift 이식 (4/4) — PORTED.json 지문 완료 | rules | W19 | R-Reading-c | C-046 | `windows/crates/autopilot/src/rules/reading.rs`<br>`windows/crates/autopilot/tests/rules_reading.rs` | Sources/AutopilotRules/Reading.swift · Tests/AutopilotRulesTests/ReadingTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| X8 | webhook 알림(출발·대기·끝·3시간 요약) | adapter | W19 | R-Notify-c X1b | C-355 M-776 | `windows/crates/autopilot/src/engine/webhook.rs`<br>`windows/crates/autopilot/src/cli/notify.rs`<br>`windows/crates/autopilot/tests/webhook.rs` | - | mod 줄 | 로컬 수신 서버로 실제 HTTP | Slack 등 실제 수신처 미확인 |
| J3b | 네이티브 판정은 「샌드박스 없음」 표시 | adapter | W19 | J3a | - | `windows/crates/autopilot/src/engine/judge_native.rs`<br>`windows/crates/autopilot/tests/judge_native.rs` | - | mod 줄 | fakes | - |
| J4a | `prerun` 판정 미리 돌리기 | adapter | W19 | J2a | C-200 M-743 | `windows/crates/autopilot/src/cli/prerun.rs`<br>`windows/crates/autopilot/src/engine/prerun.rs`<br>`windows/crates/autopilot/tests/prerun.rs` | - | mod 줄 | cli + fakes | - |
| U4b | 엔진의 inbox 폴링·상태 바인딩 | adapter | W19 | R-Inbox-b | - | `windows/crates/autopilot/src/engine/inbox.rs`<br>`windows/crates/autopilot/tests/inbox_engine.rs` | - | mod 줄 | fakes | - |
| R-Import-a | Import.swift 이식 (1/5) — 공개 선언 앞부분과 그 시험 | rules | W20 | R-Connections-b R-Draft-d R-Meta-d R-Reading-d R-Outbox-e R-Harness-c R-Scenarios-b R-Instruction | - | `windows/crates/autopilot/src/rules/import.rs`<br>`windows/crates/autopilot/tests/rules_import.rs` | Sources/AutopilotRules/Import.swift · Tests/AutopilotRulesTests/ImportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| G3 | 단위 커밋 기록과 `records scan-reverts` | adapter | W20 | R-UnitCommits-b | C-344 C-346 M-749 | `windows/crates/autopilot/src/engine/unit_commits.rs`<br>`windows/crates/autopilot/src/cli/records.rs`<br>`windows/crates/autopilot/tests/unit_commits_engine.rs` | - | mod 줄 | real-git(`This reverts commit` 짝) + cli | - |
| X3a | 바깥 읽기 `read`(GET 만, 비밀 꼴 가림, 근거 묶음) | adapter | W20 | R-Reading-d X1b | M-773 C-356 | `windows/crates/autopilot/src/cli/read.rs`<br>`windows/crates/autopilot/src/engine/read.rs`<br>`windows/crates/autopilot/tests/read.rs` | - | mod 줄 | cli + 가짜 HTTP 서버 | 진짜 서비스 읽기 미확인(D7) |
| T1a | 출발 때 Jira 티켓 나무 만들기와 끄기 환경변수 | adapter | W20 | R-Tickets-d X7a G2a | C-199 M-732 C-160 | `windows/crates/autopilot/src/engine/tickets.rs`<br>`windows/crates/autopilot/src/cli/tickets.rs`<br>`windows/crates/autopilot/tests/tickets_engine.rs` | - | mod 줄 | 가짜 HTTP 서버 | 진짜 Jira 미확인(D7) |
| J4b | 실행 파일 없는 수용 기준 카드 | adapter | W20 | J4a R-Draft-d | M-744 | `windows/crates/autopilot/src/engine/no_exec_card.rs`<br>`windows/crates/autopilot/tests/no_exec_card.rs` | - | mod 줄 | fakes | - |
| J5 | 반대 탐침 | adapter | W20 | G5a J2a R-Critique-e | M-745 | `windows/crates/autopilot/src/engine/probe.rs`<br>`windows/crates/autopilot/tests/probe.rs` | - | mod 줄 | real-git | - |
| U7 | 제거 때 작업 트리·연결 비밀도 지운다 | adapter | W20 | W1-4 G5a X1b | M-781 | `windows/crates/hook/src/uninstall_autopilot.rs` | - | mod 줄, 문서(SPEC·CHANGELOG·README·설치 가이드) | real(만들고 지우기) | - |
| U8 | `claude-autopilot` 을 PATH 에(.cmd 껍데기) | adapter | W20 | - | M-778 | `windows/crates/hook/src/autopilot_shim.rs` | - | mod 줄, 문서(SPEC·CHANGELOG·README·설치 가이드) | real(새 창에서 `claude-autopilot status`) | - |
| R-Import-b | Import.swift 이식 (2/5) — 공개 선언 앞부분과 그 시험 | rules | W21 | R-Import-a | - | `windows/crates/autopilot/src/rules/import.rs`<br>`windows/crates/autopilot/tests/rules_import.rs` | Sources/AutopilotRules/Import.swift · Tests/AutopilotRulesTests/ImportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| X3b | 근거 묶음 MANIFEST 와 apAddEvidence 연결 | adapter | W21 | X3a R-Evidence | - | `windows/crates/autopilot/src/engine/evidence_bundle.rs`<br>`windows/crates/autopilot/tests/evidence_bundle.rs` | - | mod 줄 | fakes | - |
| T1b | 티켓 만들기 실패·재개 | adapter | W21 | T1a | M-733 | `windows/crates/autopilot/src/engine/tickets_resume.rs`<br>`windows/crates/autopilot/tests/tickets_resume.rs` | - | mod 줄 | 가짜 HTTP 서버 | 진짜 Jira 미확인 |
| T1c | Jira 꼴 가지(스토리·작업 가지, 통과한 작업만 병합) | adapter | W21 | T1a G6a | M-731 | `windows/crates/autopilot/src/engine/jira_branches.rs`<br>`windows/crates/autopilot/tests/jira_branches.rs` | - | mod 줄 | real-git | - |
| T3a | 에픽 칸 확인(번호로 제목·상태) | adapter | W21 | X3a | M-735 | `windows/crates/autopilot/src/engine/epic.rs`<br>`windows/crates/autopilot/tests/epic.rs` | - | mod 줄 | 가짜 HTTP 서버 | 진짜 Jira 미확인 |
| V3a | 이어받기 지시 수집(사람 요청·바꾼 파일) | adapter | W21 | V1a G3 | M-759 | `windows/crates/autopilot/src/engine/takeover_notes.rs`<br>`windows/crates/autopilot/tests/takeover_notes.rs` | - | mod 줄 | fakes | - |
| J6a | 판정 비판 세션(다른 모델, 2 USD·15분) | adapter | W21 | D1b J5 | M-746 C-112 | `windows/crates/autopilot/src/engine/critic.rs`<br>`windows/crates/autopilot/tests/critic_engine.rs` | - | mod 줄 | fake-claude | 모델 품질은 실제 claude 1회 |
| DEV | 시험 빌드 뿌리·board.log 를 설치판과 가른다 | adapter | W21 | - | M-780 C-003 | `windows/app/src-tauri/src/dev_root.rs` | Sources/BoardRules/BoardLog.swift · Tests/BoardRulesTests/BoardLogTests.swift | mod 줄 | unit(BoardLogTests 사례) | - |
| R-Import-c | Import.swift 이식 (3/5) — 공개 선언 앞부분과 그 시험 | rules | W22 | R-Import-b | - | `windows/crates/autopilot/src/rules/import.rs`<br>`windows/crates/autopilot/tests/rules_import.rs` | Sources/AutopilotRules/Import.swift · Tests/AutopilotRulesTests/ImportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| T3b | 단위 시작 전 티켓 읽기(units/<n>/context/) | adapter | W22 | T3a T1a | M-774 | `windows/crates/autopilot/src/engine/ticket_context.rs`<br>`windows/crates/autopilot/tests/ticket_context.rs` | - | mod 줄 | fakes | 진짜 Jira 미확인 |
| V3b | 수집한 지시를 다음 입력에 넣기 | adapter | W22 | V3a | - | `windows/crates/autopilot/src/engine/takeover_feed.rs`<br>`windows/crates/autopilot/tests/takeover_feed.rs` | - | mod 줄 | fake-claude | - |
| J6b | 비판 반례를 버리는 작업 트리에서 판정 | adapter | W22 | J6a | - | `windows/crates/autopilot/src/engine/critic_check.rs`<br>`windows/crates/autopilot/tests/critic_check.rs` | - | mod 줄 | real-git | - |
| J8a | 판정 놓침 기록과 `misses` 명령 | adapter | W22 | R-Misses-c J6a | M-748 C-357 | `windows/crates/autopilot/src/engine/misses.rs`<br>`windows/crates/autopilot/src/cli/misses.rs`<br>`windows/crates/autopilot/tests/misses_engine.rs` | - | mod 줄 | fakes + cli | - |
| T-dbl-a | 작업 영역 전체 ↔ 60% 전환 순수 함수와 명령 | adapter | W22 | W1-2 | M-402 | `windows/app/src-tauri/src/window_toggle.rs` | Sources/ClaudeBoard(제목 막대 두 번 누르기) | mod 줄, 명령 등록(board.rs·invoke_handler·action_arg) | unit(프레임) | - |
| T-anim-a | 펼치기·접기 이징 순수 함수와 설정 키 | rules | W22 | - | C-139 C-085 M-524 | `windows/app/src-tauri/src/window_anim.rs` | Sources/ClaudeBoard(550ms) | settings.rs 키, mod 줄 | unit(이징·프레임 열) | - |
| T-407 | 경로별 마지막 탭을 저장·복원한다 | UI | W22 | - | M-407 | `windows/app/src/lib/terminal/restore.ts`<br>`windows/app/src/lib/terminal/restore.test.ts` | - | - | unit | - |
| R-Import-d | Import.swift 이식 (4/5) — 공개 선언 앞부분과 그 시험 | rules | W23 | R-Import-c | - | `windows/crates/autopilot/src/rules/import.rs`<br>`windows/crates/autopilot/tests/rules_import.rs` | Sources/AutopilotRules/Import.swift · Tests/AutopilotRulesTests/ImportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| J7a | 판정 고치기(최대 2번, 약해진 고침 카드) | adapter | W23 | J6b D2a | M-747 | `windows/crates/autopilot/src/engine/revise.rs`<br>`windows/crates/autopilot/tests/revise.rs` | - | mod 줄 | fake-claude | - |
| J8b | 세션에 놓침 30줄 넣기 | adapter | W23 | J8a | - | `windows/crates/autopilot/src/engine/misses_feed.rs`<br>`windows/crates/autopilot/tests/misses_feed.rs` | - | mod 줄 | fakes | - |
| T-dbl-b | 제목 막대·경로 줄·탭 줄 빈 곳 두 번 누르기 | UI | W23 | T-dbl-a | C-361 | `windows/app/src/lib/terminal/dblToggle.ts`<br>`windows/app/src/lib/terminal/dblToggle.test.ts` | - | - | unit + GUI | - |
| T-anim-b | 창을 프레임마다 옮기는 애니메이션 | adapter | W23 | T-anim-a T-dbl-a | M-404 | `windows/app/src-tauri/src/window_anim_run.rs` | - | mod 줄 | GUI + real(깜빡임 눈으로) | 깜빡임은 이 PC 한 대 |
| T-408 | 화면 닫기 키와 닫기 확인 조건 | UI | W23 | - | M-408 | `windows/app/src/lib/terminal/tabLogic.ts`<br>`windows/app/src/lib/terminal/tabLogic.test.ts` | - | actions.ts 줄 | unit | - |
| T-409 | 접힌 동안 탭·경로 이동 키는 펼친 뒤 실행한다 | UI | W23 | - | M-409 M-410 M-411 | `windows/app/src/lib/shortcuts/gate.ts`<br>`windows/app/src/lib/shortcuts/gate.test.ts` | - | - | unit | - |
| T-422 | 여러 줄 붙여넣기 확인 | UI | W23 | - | M-422 | `windows/app/src/lib/terminal/paste.ts`<br>`windows/app/src/lib/terminal/paste.test.ts`<br>`windows/app/src/lib/terminal/term.ts` | - | - | unit + GUI | - |
| R-Import-e | Import.swift 이식 (5/5) — PORTED.json 지문 완료 | rules | W24 | R-Import-d | C-028 | `windows/crates/autopilot/src/rules/import.rs`<br>`windows/crates/autopilot/tests/rules_import.rs` | Sources/AutopilotRules/Import.swift · Tests/AutopilotRulesTests/ImportTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| J7b | `seed`·`draft`·`critic`·`revise` 명령 연결 | adapter | W24 | J7a | - | `windows/crates/autopilot/src/cli/sessions.rs`<br>`windows/crates/autopilot/tests/cli_sessions.rs` | - | mod 줄 | cli | - |
| T-split-a1 | 나누기 순수 연산(splitLeaf·neighbor·cycle) | rules | W24 | - | - | `windows/app/src/lib/terminal/split.ts`<br>`windows/app/src/lib/terminal/split.test.ts` | Sources/ClaudeBoard(SplitNode) | - | unit | - |
| T-split-b1 | 셸 pid 의 현재 폴더 읽기(PEB) | adapter | W24 | - | - | `windows/crates/core/src/cwd.rs`<br>`windows/crates/core/tests/cwd.rs` | - | mod 줄 | win-only(셸 cd 뒤 읽기) | - |
| T-font-a | 터미널 글자 크기 규칙·설정 키·재측정 | rules | W24 | T-422 | M-423 C-137 | `windows/app/src/lib/terminal/fontRules.ts`<br>`windows/app/src/lib/terminal/fontRules.test.ts` | - | settings.rs 키 | unit + 왕복 | - |
| T-theme-a1 | 테마 데이터와 변환 스크립트(D5) | adapter | W24 | - | - | `windows/app/src/lib/terminal/themes/index.json`<br>`windows/app/scripts/build-themes.mjs` | - | 문서(SPEC·CHANGELOG·README·설치 가이드) | unit(표 검증) | - |
| G7b | 합치기·승격 시트(승격 순서·바뀐 파일) | UI | W24 | G6b G7a | M-763 C-114 | `windows/app/src/lib/autopilot/MergeSheet.svelte`<br>`windows/app/src/lib/autopilot/merge.ts` | - | - | front + GUI | - |
| R3a | 보고서 보기 창(WebView2, 바깥 요청 차단) | UI | W24 | R2a R-ReportGate | M-767 C-375 C-119 | `windows/app/src-tauri/src/report_viewer.rs` | Sources/AutopilotRules/ReportGate.swift | mod 줄, 명령 등록(board.rs·invoke_handler·action_arg) | GUI + unit(차단 규칙) | - |
| R-Ports-a | Ports.swift 이식 (1/2) — 공개 선언 앞부분과 그 시험 | rules | W25 | R-Import-e | - | `windows/crates/autopilot/src/ports.rs`<br>`windows/crates/autopilot/tests/fakes/mod.rs` | Sources/AutopilotRules/Ports.swift · Tests/AutopilotRulesTests/PortsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| I1a | 가져오기 코어(원천 항목을 같은 꼴로) | adapter | W25 | R-Import-e | M-720 | `windows/crates/autopilot/src/engine/import.rs`<br>`windows/crates/autopilot/tests/import_engine.rs` | - | mod 줄 | fakes | - |
| T-split-a2 | 나누기 순수 연산(equalize·resize·zoom 복원) | rules | W25 | T-split-a1 | M-415a | `windows/app/src/lib/terminal/split.ts`<br>`windows/app/src/lib/terminal/split.test.ts` | - | - | unit | - |
| T-font-b | 터미널 글자 크기 키 4개와 설정 조절기 | UI | W25 | T-font-a | M-526 C-238 C-279 C-280 C-281 C-282 C-386 | `windows/app/src/lib/terminal/fontKeys.ts`<br>`windows/app/src/lib/settings/SettingsStepper.svelte` | - | actions.ts 줄 | unit + GUI | - |
| T-theme-a2 | 고른 테마를 xterm 에 적용 | UI | W25 | T-theme-a1 T-font-a | M-424a C-138 M-421 | `windows/app/src/lib/terminal/theme.ts`<br>`windows/app/src/lib/terminal/theme.test.ts` | - | settings.rs 키 | unit + 왕복 | - |
| G7c | 충돌 미리보기·하네스 비교와 `--action autopilot-merge` | UI | W25 | G7b | C-214 | `windows/app/src/lib/autopilot/MergeConflicts.svelte` | - | 명령 등록(board.rs·invoke_handler·action_arg) | front + GUI | - |
| G7d | 합치기 나중에·하루 뒤 다시 알림 | UI | W25 | G7b | C-155 C-156 | `windows/app/src/lib/autopilot/mergeLater.ts`<br>`windows/app/src/lib/autopilot/mergeLater.test.ts` | - | settings.rs 키 | front + 왕복 | - |
| R3b | 보고서 「파일로 저장…」과 https 링크 확인 뒤 열기 | UI | W25 | R3a | - | `windows/app/src/lib/autopilot/reportActions.ts`<br>`windows/app/src/lib/autopilot/reportActions.test.ts` | - | - | front + GUI | - |
| R-Ports-b | Ports.swift 이식 (2/2) — PORTED.json 지문 완료 | rules | W26 | R-Ports-a | C-041 C-393 | `windows/crates/autopilot/src/ports.rs`<br>`windows/crates/autopilot/tests/fakes/mod.rs` | Sources/AutopilotRules/Ports.swift · Tests/AutopilotRulesTests/PortsTests.swift(없으면 `grep -l` 로 그 심볼을 쓰는 시험 파일) | PORTED.json 항목, mod 줄 | ported(같은 이름 Rust 시험) + `cargo test -p claude-board-autopilot --test ported` | - |
| I1b | 저장소 할 일 문서 원천(md·txt·org) | adapter | W26 | I1a | M-721 | `windows/crates/autopilot/src/engine/import_todo.rs`<br>`windows/crates/autopilot/tests/import_todo.rs` | - | mod 줄 | fakes(512KB·바로 가기·저장소 밖) | - |
| I2 | 옛 자동화 원천 | adapter | W26 | I1a | M-723 | `windows/crates/autopilot/src/engine/import_legacy.rs`<br>`windows/crates/autopilot/tests/import_legacy.rs` | - | mod 줄 | fakes(깊이 3·40개·256KB) | - |
| I3 | 바깥 목록 원천(Jira·Notion) | adapter | W26 | I1a X3a | M-722 | `windows/crates/autopilot/src/engine/import_remote.rs`<br>`windows/crates/autopilot/tests/import_remote.rs` | - | mod 줄 | 가짜 HTTP 서버 | 진짜 서비스 미확인(D7) |
| I4a | 가져오기 세션·`import gather` | adapter | W26 | I1a D1b | C-113 C-358 | `windows/crates/autopilot/src/engine/import_session.rs`<br>`windows/crates/autopilot/src/cli/import.rs`<br>`windows/crates/autopilot/tests/import_session.rs` | - | mod 줄 | fake-claude + cli | - |
| T-split-b2 | 허브가 화면 여럿을 쥐고 오른쪽·아래 나누기 키 | UI | W26 | T-split-a2 T-split-b1 B-09 | M-415b M-419 C-265 C-266 | `windows/app/src/lib/terminal/hub.svelte.ts`<br>`windows/app/src/lib/terminal/hubSplit.test.ts` | - | actions.ts 줄 | unit | - |
| T-theme-b1 | 설정 > 터미널 테마 목록·검색 | UI | W26 | T-theme-a2 | M-424b C-100 C-086 | `windows/app/src/lib/settings/groups/ThemeList.svelte`<br>`windows/app/src/lib/settings/groups/themeSearch.ts` | - | - | unit + GUI | - |
| X2b | 설정 > 연결 화면 | UI | W26 | X2a | M-528 | `windows/app/src/lib/settings/groups/Connections.svelte`<br>`windows/app/src/lib/settings/groups/connectionsItems.ts` | - | - | front + GUI | 진짜 계정 연결 미확인(D7) |
| I4b | 다시 가져오기(끝난 항목 빠짐, 변경 표시) | adapter | W27 | I4a | M-724 | `windows/crates/autopilot/src/engine/reimport.rs`<br>`windows/crates/autopilot/tests/reimport.rs` | - | mod 줄 | fakes | - |
| T-split-c1 | PaneView 를 트리 재귀로 그린다 | UI | W27 | T-split-b2 | C-095 | `windows/app/src/lib/terminal/PaneView.svelte` | - | - | GUI | - |
| T-theme-b2 | 견본 터미널과 밝은 테마 대비 | UI | W27 | T-theme-b1 | C-385 | `windows/app/src/lib/settings/groups/ThemePreview.svelte` | - | - | GUI | - |
| X6a | 올릴 글 검수 화면(미리보기·올리기·나중에) | UI | W27 | X5 | M-771 C-118 | `windows/app/src/lib/autopilot/OutboxReview.svelte`<br>`windows/app/src/lib/autopilot/outbox.ts` | - | - | front + GUI | - |
| X9 | 자율주행 끝 알림 판과 `--action autopilot-open` | UI | W27 | U3a | M-777 C-116 C-157 C-158 C-213 | `windows/app/src-tauri/src/autopilot_notice.rs` | - | 명령 등록(board.rs·invoke_handler·action_arg), settings.rs 키 | unit(첫 실행 억제·중복 없음) + GUI | - |
| T2a | 실행 중 필요해진 티켓 카드(TMP-…) | UI | W27 | T1a X5 | M-734 | `windows/app/src/lib/autopilot/TicketCard.svelte` | - | - | front + GUI | - |
| T2b | 티켓 책 기록·보기 | UI | W27 | T1a | C-198 | `windows/app/src/lib/autopilot/TicketBook.svelte` | - | - | front + GUI | - |
| V2a | 보드 탭으로 이어받기 열기와 끄기 | UI | W27 | V1a U1a | M-756 C-103 C-163 | `windows/app/src/lib/autopilot/takeoverOpen.ts`<br>`windows/app/src/lib/autopilot/takeoverOpen.test.ts` | - | - | front + real(보드 탭) | - |
| T-split-c2 | xterm host 옮기기와 칸 크기 변경 반영 | UI | W28 | T-split-c1 | M-415c C-237 | `windows/app/src/lib/terminal/paneHost.ts`<br>`windows/app/src/lib/terminal/paneHost.test.ts` | - | - | unit + GUI + real(실제 claude 크기 장벽) | 자체 선언 14: 크기 장벽 |
| X6b | 올릴 글 모두 처리·중복 방지 | UI | W28 | X6a | - | `windows/app/src/lib/autopilot/outboxBulk.ts`<br>`windows/app/src/lib/autopilot/outboxBulk.test.ts` | - | - | front | - |
| V2b | 이어받기 지속·git 보호·`takeover-check` | UI | W28 | V2a G1a | M-757 M-760 C-353 | `windows/crates/autopilot/src/cli/takeover_check.rs`<br>`windows/app/src/lib/autopilot/takeoverPersist.ts` | - | - | cli + front | - |
| D3a | 기술 스택 선택 칸 | UI | W28 | R-Stack-b | M-712 C-396 | `windows/app/src/lib/autopilot/StackPicker.svelte`<br>`windows/app/src/lib/autopilot/stack.ts` | - | - | front + GUI | - |
| I5 | 지난 실행 이어 가기·미룬 몫 | UI | W28 | R-Carry U3a | C-388 | `windows/app/src/lib/autopilot/carry.ts`<br>`windows/app/src/lib/autopilot/carry.test.ts` | - | - | front | - |
| H1b | 하네스 확인 지점 카드(policy_answers) | UI | W28 | H1a | M-726 | `windows/app/src/lib/autopilot/CheckpointCards.svelte` | - | - | front + GUI | - |
| H2a | 지시 그 자리 고치기(줄 diff) | UI | W28 | R-Instruction H3b | C-110 C-392 | `windows/app/src/lib/autopilot/InstructionEdit.svelte` | - | - | front + GUI | - |
| H3a | 출발 확인 모델·멈출 선·게시 방식과 프로젝트 기억 | UI | W28 | R-StartSettings H3b | M-784 C-390 | `windows/app/src/lib/autopilot/runSettings.ts`<br>`windows/app/src/lib/autopilot/runSettings.test.ts` | - | - | front | - |
| T-416 | 화면 고르기·흐리게와 앞뒤·방향 이동 키 | UI | W29 | T-split-c2 | M-416 C-267 C-268 C-269 C-270 C-271 C-272 | `windows/app/src/lib/terminal/focusNav.ts`<br>`windows/app/src/lib/terminal/focusNav.test.ts` | - | actions.ts 줄 | unit + real(키 겹침) | AltGr 배열 미확인 |
| T-417 | 화면 크기 키와 고르게 | UI | W29 | T-split-c2 | M-417 C-273 C-274 C-275 C-276 C-277 | `windows/app/src/lib/terminal/resizeKeys.ts`<br>`windows/app/src/lib/terminal/resizeKeys.test.ts` | - | actions.ts 줄 | unit + GUI | - |
| T-418 | 줌 | UI | W29 | T-split-c2 | M-418 C-278 | `windows/app/src/lib/terminal/zoom.ts`<br>`windows/app/src/lib/terminal/zoom.test.ts` | - | actions.ts 줄 | unit + GUI | - |
| D6a | 주제로 시작 화면 | UI | W29 | D3a D2a D4b | M-710 C-120 C-394 | `windows/app/src/lib/autopilot/TopicStart.svelte` | - | - | front + GUI | - |
| I6a | 출발 준비 1단계 원천 고르기 | UI | W29 | I1a I5 | M-703 C-115 | `windows/app/src/lib/autopilot/SourcePicker.svelte` | - | - | front + GUI | - |
| H2b | 세트 이어 쓰기(같은 경로 재출발·놓침 기반) | UI | W29 | H2a J8a | M-727 M-750 | `windows/app/src/lib/autopilot/setContinue.ts`<br>`windows/app/src/lib/autopilot/setContinue.test.ts` | - | - | front | - |
| U1b | 자율주행 중 화면과 보드 대체 보기 설정 | UI | W29 | U1a | M-752 C-107 C-074 C-154 | `windows/app/src/lib/autopilot/RunningView.svelte` | - | settings.rs 키 | front + GUI | - |
| U2a | 보드 카드의 자율주행 눈금·끝난 실행 줄 | UI | W29 | U1a | M-751 M-737 | `windows/app/src/lib/board/AutopilotLine.svelte` | - | - | front + GUI | - |
| T-420 | 나눈 탭의 상태 점·세션 줄 클릭 | UI | W30 | T-418 | M-420 | `windows/app/src/lib/terminal/sessionFlow.svelte.ts` | - | - | unit | - |
| D6b | 주제로 시작 2단계와 명세·스택 줄 | UI | W30 | D6a D5 | C-111 C-400 M-718 | `windows/app/src/lib/autopilot/topicFlow.ts`<br>`windows/app/src/lib/autopilot/topicFlow.test.ts` | - | - | front | - |
| I6b | 출발 준비 3단계 단위 제안 | UI | W30 | I6a | M-705 | `windows/app/src/lib/autopilot/UnitProposal.svelte`<br>`windows/app/src/lib/autopilot/proposal.ts` | - | - | front + GUI | - |
| I6c | 원천별 입력(바깥 목록·옛 자동화·할 일 문서) | UI | W30 | I6a I3 I2 I1b | - | `windows/app/src/lib/autopilot/SourceInputs.svelte` | - | - | front + GUI | - |
| U1c | 자율주행 작은 부품(칩·카드·진행 막대) | UI | W30 | U1b | C-105 | `windows/app/src/lib/autopilot/parts/` | - | - | GUI | - |
| U2b | 모두·기본·자율주행 보기 필터 | UI | W30 | U2a | M-041 | `windows/app/src/lib/board/autopilotView.ts`<br>`windows/app/src/lib/board/autopilotView.test.ts` | - | settings.rs 키 | front + GUI | - |
| U2c | 자율주행 경로에 새 세션을 열면 먼저 알림 | UI | W30 | S1a | M-785 | `windows/app/src/lib/autopilot/sessionGuard.ts`<br>`windows/app/src/lib/autopilot/sessionGuard.test.ts` | - | - | front | - |
| U3b | 지난 실행 화면·원문 지우기·증거 폴더 열기 | UI | W30 | U3a R-Purge | M-764 M-765 C-108 C-376 | `windows/app/src/lib/autopilot/History.svelte` | - | - | front + GUI | - |
| U4a | 방향을 바꿀 말 입력 | UI | W31 | U4b U1b | M-754 C-196 | `windows/app/src/lib/autopilot/Inbox.svelte` | - | - | front + GUI | - |
| U5 | 경로 카드 오른쪽 클릭 메뉴(새 자율주행·지난 실행) | UI | W31 | U3b | M-701 | `windows/app/src/lib/board/cardMenu.ts`<br>`windows/app/src/lib/board/cardMenu.test.ts` | - | - | front + GUI | - |
| U6a | 출발 준비 시트(닫아도 뒤에서 계속) | UI | W31 | I6b | M-702 C-109 | `windows/app/src-tauri/src/autopilot_prep.rs`<br>`windows/app/src/lib/autopilot/PrepSheet.svelte` | - | 명령 등록(board.rs·invoke_handler·action_arg) | front + GUI | - |
| DOC | 바깥으로 나가는 요청 고지 문안 | UI | W31 | X8 D3b D4b X7b | M-783 | `windows/docs/gap/outbound-requests.md` | - | 문서(SPEC·CHANGELOG·README·설치 가이드) | 문서 검토 | - |
| SITE | 홈페이지 Windows 절(D2 결정에 따름) | UI | W31 | - | M-538 | `site/index.html` | - | 문서(SPEC·CHANGELOG·README·설치 가이드) | 링크 확인 | - |
| UI-Z | 단축키 표·설정 표가 macOS 표와 모두 맞는지 점검 | UI | W31 | T-416 T-417 T-418 T-font-b B-05 B-12 T-408 | M-530 M-539 C-083 C-087 | `windows/app/src/lib/shortcuts/parity.test.ts` | Sources/BoardRules/Shortcuts.swift | - | unit(macOS 표 이름 전수 대조) | - |
| U6b | 출발 준비 2단계 보드가 준비 | UI | W32 | U6a J4a J2b | M-704 | `windows/app/src/lib/autopilot/PrepStep2.svelte` | - | - | front + GUI | - |
| U6c | 출발 준비 4단계 출발 확인 | UI | W33 | U6b H3a G2b T1a | M-706 | `windows/app/src/lib/autopilot/PrepConfirm.svelte` | - | - | front + GUI | - |
| U6d | 멈추고 다시 출발 | UI | W34 | U6c | M-755 | `windows/app/src/lib/autopilot/restartPrep.ts`<br>`windows/app/src/lib/autopilot/restartPrep.test.ts` | - | - | front | - |
| WZ-1 | 자율주행 전체 종단 점검(실행 기록 판 5·전용 파일 자리) | adapter | W35 | U6d J8b V3b X7b I4b | M-700 M-779 M-782 | `windows/crates/autopilot/tests/e2e_full.rs` | - | - | fake-claude 종단 + real-wsl 1회 | 재부팅 뒤 재시작·몇 시간 실행(자체 선언 27) |
| WZ-2 | 엔진 하위 명령 21종 전수 점검 | adapter | W36 | WZ-1 R4 J7b | C-215 C-351 | `windows/crates/autopilot/tests/cli_all.rs` | Sources/ClaudeAutopilot/main.swift:8242 | - | cli(21개 도움말·종료코드) | - |
| WZ-3 | 이식불가 행의 남은 실기 확인 묶음 | adapter | W37 | WZ-2 | - | `windows/docs/gap/realrun-checks.md` | - | 문서(SPEC·CHANGELOG·README·설치 가이드) | real(M-033·C-088·C-287·C-296·C-402) | C-178 은 실계정 필요 |

## 7. 행 → WP 대응표

부분·없음인 모든 행과 보충 분류(gap-summary §1.1)의 부분 4행이 정확히 한 WP 에 있다. 검사 명령은 §8.

| 행 | WP |
|---|---|
| C-003 | DEV |
| C-007 | B-01 |
| C-012 | W0-1 |
| C-013 | R-BoardGit |
| C-014 | R-Branches-b |
| C-015 | R-BuiltinVersions |
| C-016 | R-Carry |
| C-018 | R-Connections-b |
| C-020 | R-Critique-e |
| C-021 | R-Draft-d |
| C-023 | R-Evidence |
| C-024 | R-Formats-b |
| C-025 | R-Gitlinks |
| C-026 | R-Harness-c |
| C-027 | R-History |
| C-028 | R-Import-e |
| C-029 | R-Inbox-b |
| C-030 | R-Instruction |
| C-032 | R-Leftovers |
| C-033 | R-Links |
| C-034 | R-MCPRead-b |
| C-035 | R-Meta-d |
| C-036 | R-Misses-c |
| C-037 | R-Multirun-b |
| C-038 | R-NewRepo |
| C-039 | R-Notify-c |
| C-040 | R-Outbox-e |
| C-041 | R-Ports-b |
| C-042 | R-PrepGit-b |
| C-043 | R-Promotion |
| C-044 | R-Prose |
| C-045 | R-Purge |
| C-046 | R-Reading-d |
| C-048 | R-Report-d |
| C-049 | R-ReportGate |
| C-050 | R-Scenarios-b |
| C-051 | R-Sequence-b |
| C-052 | R-Skeleton-b |
| C-053 | R-SlotTable |
| C-054 | R-Stack-b |
| C-055 | R-StartSettings |
| C-057 | R-Takeover-d |
| C-058 | R-Tickets-d |
| C-059 | R-UnitCommits-b |
| C-060 | R-Versions-b |
| C-061 | W0-3 |
| C-062 | W0-3 |
| C-065 | B-04 |
| C-067 | W0-1 |
| C-074 | U1b |
| C-077 | W0-1 |
| C-083 | UI-Z |
| C-085 | T-anim-a |
| C-086 | T-theme-b1 |
| C-087 | UI-Z |
| C-091 | W0-3 |
| C-095 | T-split-c1 |
| C-096 | V1a |
| C-100 | T-theme-b1 |
| C-102 | U1a |
| C-103 | V2a |
| C-104 | U3a |
| C-105 | U1c |
| C-106 | U1a |
| C-107 | U1b |
| C-108 | U3b |
| C-109 | U6a |
| C-110 | H2a |
| C-111 | D6b |
| C-112 | J6a |
| C-113 | I4a |
| C-114 | G7b |
| C-115 | I6a |
| C-116 | X9 |
| C-117 | X2a |
| C-118 | X6a |
| C-119 | R3a |
| C-120 | D6a |
| C-126 | B-04 |
| C-135 | W1-8 |
| C-137 | T-font-a |
| C-138 | T-theme-a2 |
| C-139 | T-anim-a |
| C-154 | U1b |
| C-155 | G7d |
| C-156 | G7d |
| C-157 | X9 |
| C-158 | X9 |
| C-159 | X4 |
| C-160 | T1a |
| C-161 | D4b |
| C-162 | W1-8 |
| C-163 | V2a |
| C-164 | D3b |
| C-165 | X4 |
| C-181 | W0-1 |
| C-190 | W0-3 |
| C-192 | H3b |
| C-195 | V1b |
| C-196 | U4a |
| C-197 | X7a |
| C-198 | T2b |
| C-199 | T1a |
| C-200 | J4a |
| C-201 | R2b |
| C-203 | X2a |
| C-212 | W0-3 |
| C-213 | X9 |
| C-214 | G7c |
| C-215 | WZ-2 |
| C-219 | B-08 |
| C-221 | W0-2 |
| C-235 | B-11 |
| C-237 | T-split-c2 |
| C-238 | T-font-b |
| C-240 | B-10 |
| C-242 | B-12 |
| C-261 | B-12 |
| C-262 | B-12 |
| C-265 | T-split-b2 |
| C-266 | T-split-b2 |
| C-267 | T-416 |
| C-268 | T-416 |
| C-269 | T-416 |
| C-270 | T-416 |
| C-271 | T-416 |
| C-272 | T-416 |
| C-273 | T-417 |
| C-274 | T-417 |
| C-275 | T-417 |
| C-276 | T-417 |
| C-277 | T-417 |
| C-278 | T-418 |
| C-279 | T-font-b |
| C-280 | T-font-b |
| C-281 | T-font-b |
| C-282 | T-font-b |
| C-283 | B-05 |
| C-284 | B-05 |
| C-285 | B-05 |
| C-286 | B-05 |
| C-297 | W0-2 |
| C-301 | W0-2 |
| C-310 | W0-2 |
| C-317 | W0-1 |
| C-321 | W0-2 |
| C-327 | W0-4 |
| C-330 | W1-4 |
| C-333 | W1-3 |
| C-341 | H1a |
| C-342 | G2a |
| C-343 | G1a |
| C-344 | G3 |
| C-345 | S1a |
| C-346 | G3 |
| C-347 | G5b |
| C-348 | V1a |
| C-349 | S1b |
| C-350 | J1a |
| C-351 | WZ-2 |
| C-353 | V2b |
| C-354 | X5 |
| C-355 | X8 |
| C-356 | X3a |
| C-357 | J8a |
| C-358 | I4a |
| C-359 | H1a |
| C-361 | T-dbl-b |
| C-375 | R3a |
| C-376 | U3b |
| C-378 | G7a |
| C-385 | T-theme-b2 |
| C-386 | T-font-b |
| C-388 | I5 |
| C-389 | X5 |
| C-390 | H3a |
| C-391 | G2b |
| C-392 | H2a |
| C-393 | R-Ports-b |
| C-394 | D6a |
| C-395 | D5 |
| C-396 | D3a |
| C-397 | G1a |
| C-398 | D3b |
| C-399 | D4a |
| C-400 | D6b |
| M-010 | W1-5 |
| M-023 | W0-1 |
| M-030 | B-02 |
| M-032 | W1-6 |
| M-034 | W1-7 |
| M-038 | B-09 |
| M-041 | U2b |
| M-100 | W1-2 |
| M-107 | B-04 |
| M-155 | W0-2 |
| M-256 | W0-4 |
| M-304 | B-07 |
| M-308 | W1-4 |
| M-402 | T-dbl-a |
| M-404 | T-anim-b |
| M-407 | T-407 |
| M-408 | T-408 |
| M-409 | T-409 |
| M-410 | T-409 |
| M-411 | T-409 |
| M-415a | T-split-a2 |
| M-415b | T-split-b2 |
| M-415c | T-split-c2 |
| M-416 | T-416 |
| M-417 | T-417 |
| M-418 | T-418 |
| M-419 | T-split-b2 |
| M-420 | T-420 |
| M-421 | T-theme-a2 |
| M-422 | T-422 |
| M-423 | T-font-a |
| M-424a | T-theme-a2 |
| M-424b | T-theme-b1 |
| M-431 | B-03 |
| M-524 | T-anim-a |
| M-526 | T-font-b |
| M-527 | B-05 |
| M-528 | X2b |
| M-530 | UI-Z |
| M-537 | B-12 |
| M-538 | SITE |
| M-539 | UI-Z |
| M-700 | WZ-1 |
| M-701 | U5 |
| M-702 | U6a |
| M-703 | I6a |
| M-704 | U6b |
| M-705 | I6b |
| M-706 | U6c |
| M-707 | G4 |
| M-708 | G1a |
| M-709 | G1b |
| M-710 | D6a |
| M-711 | D4a |
| M-712 | D3a |
| M-713 | D3b |
| M-714 | D4b |
| M-715 | D2a |
| M-716 | D2b |
| M-717 | D5 |
| M-718 | D6b |
| M-719 | D5 |
| M-720 | I1a |
| M-721 | I1b |
| M-722 | I3 |
| M-723 | I2 |
| M-724 | I4b |
| M-725 | H1a |
| M-726 | H1b |
| M-727 | H2b |
| M-728 | H3b |
| M-729 | G5c |
| M-730 | G2a |
| M-731 | T1c |
| M-732 | T1a |
| M-733 | T1b |
| M-734 | T2a |
| M-735 | T3a |
| M-737 | U2a |
| M-739 | G5d |
| M-740 | J1a |
| M-741 | J2b |
| M-742 | J2a |
| M-743 | J4a |
| M-744 | J4b |
| M-745 | J5 |
| M-746 | J6a |
| M-747 | J7a |
| M-748 | J8a |
| M-749 | G3 |
| M-750 | H2b |
| M-751 | U2a |
| M-752 | U1b |
| M-754 | U4a |
| M-755 | U6d |
| M-756 | V2a |
| M-757 | V2b |
| M-758 | V1b |
| M-759 | V3a |
| M-760 | V2b |
| M-761 | S1a |
| M-762 | S1b |
| M-763 | G7b |
| M-764 | U3b |
| M-765 | U3b |
| M-766 | R2a |
| M-767 | R3a |
| M-768 | R4 |
| M-769 | X7b |
| M-770 | X2a |
| M-771 | X6a |
| M-772 | X7b |
| M-773 | X3a |
| M-774 | T3b |
| M-775 | X4 |
| M-776 | X8 |
| M-777 | X9 |
| M-778 | U8 |
| M-779 | WZ-1 |
| M-780 | DEV |
| M-781 | U7 |
| M-782 | WZ-1 |
| M-783 | DOC |
| M-784 | H3a |
| M-785 | U2c |

## 8. 누락·겹침 검사

행렬 여섯에서 부분·없음 행을 뽑아 §7 표와 맞춘다. 저장소 맨 위에서 Git Bash 로 돌린다.

```sh
cd windows/docs/gap
{ for f in matrix-s1.md matrix-s2.md matrix-s4.md matrix-s5.md; do
    grep -E '^\| [MC]-[0-9]+[a-z]? \|' $f | awk -F'|' '{s=$3; gsub(/ /,"",s); sub(/\*\*HIGH\*\*/,"",s); if(s=="부분"||s=="없음"){id=$2; gsub(/ /,"",id); print id}}'; done
  grep -E '^\| M-7[0-9]+ \|' matrix-s3.md | awk -F'|' '{s=$4; gsub(/ /,"",s); if(s=="부분"||s=="없음"){id=$2; gsub(/ /,"",id); print id}}'
  grep -E '^\| C-[0-9]+ \|' matrix-s6.md | awk -F'|' '{s=$4; gsub(/ /,"",s); sub(/\(.*/,"",s); if(s=="부분"||s=="없음"){id=$2; gsub(/ /,"",id); print id}}'
  printf '%s\n' C-003 C-007 C-012 M-308     # gap-summary §1.1 보충 분류의 부분 행
} | sort -u > /tmp/need.txt
sed -n '/^## 7\./,/^## 8\./p' plan.md | grep -oE '^\| [MC]-[0-9]+[a-z]? ' | tr -d '| ' | sort > /tmp/have.txt
echo "need=$(wc -l < /tmp/need.txt) covered=$(sort -u /tmp/have.txt | wc -l)"
echo "uncovered=$(comm -23 /tmp/need.txt <(sort -u /tmp/have.txt) | wc -l)"; comm -23 /tmp/need.txt <(sort -u /tmp/have.txt)
echo "duplicated=$(uniq -d /tmp/have.txt | wc -l)"
echo "extra(이식불가에 일이 남은 행)=$(comm -13 /tmp/need.txt <(sort -u /tmp/have.txt) | tr '\n' ' ')"
# 같은 웨이브 안 파일 겹침: §6 표의 웨이브·소유 파일 칸에서 같은 (웨이브, 파일) 이 두 번 나오면 겹침
sed -n '/^## 6\./,/^## 7\./p' plan.md | grep -E '^\| [A-Z]' | awk -F'|' '{w=$5; gsub(/ /,"",w); n=split($8,f,"<br>"); for(i=1;i<=n;i++){x=f[i]; gsub(/[ `]/,"",x); if(x!="") print w, x}}' | sort | uniq -d | wc -l   # 0 이어야 한다
```

결과(이 문서를 쓸 때 돌린 값):

```
need=309 covered=311
uncovered=0
duplicated=0
extra(이식불가에 일이 남은 행)=C-119 C-327
0
```

## 9. 브리프 표준

모든 일꾼 브리프는 아래 여섯 덩어리를 그대로 넣고 `<…>` 만 바꾼다. 브리프와 보고는 영어로 쓴다(사용자에게 보이는 문서·문자열만 한국어).

```text
WP <ID> — <목표 한 줄, §6 의 목표 칸>
HARD BUDGET: 25 minutes wall clock. Run `date +%s` first and again every ~10 tool calls; at 20 minutes stop and report what is green and what is missing.
Do not wait on CI, long builds or sleeps; if something must be waited for, name it in the report and return.
```

```text
FILES YOU OWN (create/edit only these; they are disjoint from every other WP in this wave):
- <§6 소유 파일 칸, 한 줄에 하나>
SHARED FILES (never commit them; put the exact lines under SHARED EDITS in your report, see plan.md §3):
SPEC.md, CHANGELOG.md, README.md, 설치 가이드.md, PORTED.json, lib.rs/main.rs mod lines, ports.rs, tests/fakes/mod.rs,
board.rs handler/action_arg, settings.rs, shortcuts/actions.ts, dispatch.ts, Cargo.toml, Cargo.lock, package.json, package-lock.json.
macOS sources at the repo root are read-only references: <§6 macOS 원본·시험 칸>.
```

```text
LAYER RULES: <rules|adapter|UI>. Rules are pure (no I/O, no clock, no env); OS and external systems sit behind a port.
Rule ports from Swift are 1:1: keep Swift test names as Rust test names; get the PORTED.json sha256 from the `ported` test output (plan.md §3.2).
```

```text
DONE WHEN (run each, exit code 0, never through a pipe):
<§2 의 해당 틀 명령>
<§6 시험 칸의 추가 명령>
```

```text
DO NOT commit, push, open PRs, or change settings/hooks/CLAUDE.md. Work only in your worktree.
```

```text
REPORT (under 15 lines, English):
1. DONE / PARTIAL / BLOCKED
2. commands run and exit codes
3. files changed (owned only)
4. SHARED EDITS (plan.md §3.3 format) or "none"
5. tests added: count and names of Swift tests without a Rust twin
6. unverified: <what could not be checked and why> — evidence ceiling from plan.md §6 goes here
7. next step if PARTIAL
```
