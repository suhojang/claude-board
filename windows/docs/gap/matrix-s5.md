# 격차 행렬 — 조각 5 (A03 · A06 · A08 · A09 · A11 · A12 의 C 행 169개)

입력은 `windows/docs/gap/mac-code-features.md` 의 C 행, `mac-user-features.md` 의 M 행(중복해 쓰지 않고 번호로만 가리킨다), `win-self-declared-gaps.md`, `windows/docs/SPEC.md`, `windows/` 코드다.
macOS 쪽 원본은 저장소 맨 위(읽기 전용)다. 근거 열의 `SPEC §` 는 `windows/docs/SPEC.md` 의 절, 경로는 `windows/` 아래다.

## 읽는 법

- 상태: **있음** = Windows 에 같은 동작이 있다(다른 수단이어도) · **부분** = 일부만 있다 · **없음** = 없다 · **이식불가** = macOS 전용 수단이라 그대로 못 옮긴다. 이식불가 행은 이유와 Windows 대체(있음/없음)를 적는다.
- **HIGH** = macOS 와 Windows 가 지금 같은 약속(파일·표·동작)에서 어긋난다. 본문 아래 「HIGH 목록」에 근거와 고치는 길이 있다.
- 크기: S = 코딩+시험 20분 이내 · M = 반나절 안팎 · L = 하루 이상(설계 포함).
- 시험 열은 고친 뒤 무엇으로 확인하는지다. `cargo test` 는 `cd windows && cargo test`, `npm test` 는 `cd windows/app && npm test`.
- 근거를 못 읽은 곳은 「정직한 한계」에 적었다.

## 공유 약속 점검 결과 (쓰기 전에 잰 것)

- 규칙 표 다섯 가족(`rules-table/*.json`)은 Windows 가 모두 읽는다: usage → `app/src-tauri/src/usage/table.rs:19` · autoswitch → `app/src-tauri/src/autoswitch/table.rs` · sessions-group → `app/src-tauri/src/store/group_table.rs` · session-scan → `app/src-tauri/src/store/scan_table.rs` · pairing → `app/src/lib/terminal/pairing.table.test.ts:169`. 읽는 틀은 `app/src-tauri/src/rules_table.rs`(`only` 가 자기 판이 아니면 건너뜀).
- 표 줄 수(세는 명령 `python -c "import json,glob;[print(f,len(json.load(open(f,encoding='utf-8'))['cases'])) for f in sorted(glob.glob('rules-table/*.json'))]"`): autoswitch 65 · pairing 25 · session-scan 18 · sessions-group 8 · usage 35. `mac-code-features.md` 의 C-315~C-319 줄 수(26·18·69·127·73)는 이 값과 다르다 — 그 목록의 숫자가 틀렸다.
- 표에서 한 판에만 도는 줄은 usage 다섯뿐이다: `windows` 둘(`usage.parse.five-hour-missing-fails`, `usage.cache.five-hour-missing-fetch`), `mac` 셋(`usage.parse.five-hour-missing-week-ok`, `usage.parse.five-hour-null-sample`, `usage.cache.five-hour-missing-week-applied`). 나머지 가족은 모든 줄이 양쪽에서 돈다. 이 다섯이 HIGH-1 이다.
- hook 표(`hook-table/state.json` 33 · `notify.json` 35 · `hooks.json` 이벤트 11)는 `crates/core/tests/hook_table.rs`(`state_matches_python_table` · `notify_matches_python_table` · `hooks_match_python_table:372`)가 모두 읽는다. 이벤트 11개와 env `CLAUDE_CODE_DISABLE_TERMINAL_TITLE` 은 `hooks.py HOOKS` 와 같다. 표가 일부러 뺀 것(`excluded` 8항목)에 `--activate` 가 있고, 이것이 HIGH-2 를 가린다.
- `sessions/<sid>.json` 필드: `state.py` 가 쓰는 모든 필드(pid·tty·headless·started·args·transcript_path·permission_mode·model·cwd·project·project_dir·topic·state·since·last_message·resume_cmd·limit_hit·subagents·state_before_sub_wait)를 Windows 가 같은 이름으로 쓴다(SPEC §2.1). Windows 만 더하는 필드는 `pid_ctime`·`resume_args` 둘이고 macOS 읽는 쪽이 모르는 키를 무시하므로 어긋남이 아니다.
- 새 hook 이벤트·새 파일: macOS 쪽 `upstream/main`(`c248662`)이 이 브랜치가 합친 지점과 같다(`git ls-remote upstream main` = `git rev-parse upstream/main`). 그 뒤로 늘어난 이벤트·파일은 없다.

## 행렬

| ID | 상태 | 근거 | Windows 접근(부분·없음·이식불가) | 크기 | 시험 방법 |
|---|---|---|---|---|---|
| C-061 | 부분 | 단일 실행 `app/src-tauri/src/board.rs:1001`(`tauri_plugin_single_instance`), 두 번째 실행 `second_instance:886`, `--show`·`--background`·`--action` SPEC §5.10 | `--action quit`·`autopilot-open`·`autopilot-merge` 가 없다(C-062). 환경변수 청소는 C-382 로 대신한다. 분산 알림 대신 단일 실행 플러그인의 인자 전달 | S | `cargo test -p` 보드 단위 시험, GUI 는 `ci/gui` 격리 실행기로 `--action` 한 줄 |
| C-062 | 부분 | `app/src-tauri/src/session_action.rs:26`(`pause·resume·stop·reopen·focus·activate`), SPEC §5.7 L396 | `quit`(설치 스크립트가 청하는 정상 종료)·`autopilot-open`·`autopilot-merge` 추가. quit 는 C-190 과 같은 일감 | S(quit) / L(autopilot-*, 합치기 화면 선행) | `session_action.rs` 의 `parse` 표 시험에 이름 추가 |
| C-063 | 이식불가 | AppKit `NSHostingView`·`NSWindowDelegate`. Windows 대체 있음: 웹뷰는 첫 클릭이 그대로 전달, 최소 크기는 Tauri 창 설정(SPEC §5.10 접힘 300×144·펼침 848×300) | 해당 없음(대체로 충분) | - | `window.rs` 프레임 단위 시험(있음) |
| C-064 | 있음 | SPEC §7(`BoardTier`), `app/src/lib/board/MiniBoard.svelte`·`Fit.svelte`, `window.rs enter_mini/leave_mini`(SPEC §5.10), 키 `miniFromExpanded`(SPEC §5.9) | - | - | `npm test` 단계 판정, `cargo test` 프레임 |
| C-065 | 없음 | SPEC §11.7 「보드 글자 크기 배율 — 없음」 | `boardFontScale`(0.8~1.5) 키를 `board-settings.json` 에 더하고 프론트가 루트 글자 크기 변수에 곱한다. 설정 > 보드 항목 1줄과 단축키 3개(C-283~286 은 A07 몫)와 함께 | M | `npm test`(순수 함수 clamp), 화면은 `screen-checks.ps1` |
| C-066 | 있음 | `app/src/lib/board/GroupCard.svelte`·`SessionRow.svelte`·`SubagentRow.svelte`·`KindSection.svelte`·`PlaceChip.svelte`·`ContextLabel.svelte`·`ModelLabel.svelte`·`NameLabel.svelte`·`MuteSwitch.svelte`, SPEC §7 | NSMenu 앵커는 이식불가(대체 `MenuLayer.svelte`). 모델·effort 라벨 사양은 M-004·M-008 | - | `npm test`(`placeChip.test.ts`), 화면 `ci/screen-checks.ps1` |
| C-067 | 부분 **HIGH** | `app/src/lib/board/UsagePanel.svelte`·`CompactLimit.svelte`·`AccountChip.svelte`, 파싱 `app/src-tauri/src/usage.rs:160` | 화면은 같다. 5시간 한도가 없는 요금제(Ultra)는 `five_hour` 가 null 인데 Windows 는 파싱이 실패해 한도 카드가 비고 「불러오지 못했습니다」가 뜬다(HIGH-1). C-077 에서 고친다 | S | `rules-table/usage.json` 갱신 뒤 `cd windows && cargo test -p claude-board usage` |
| C-068 | 있음 | `app/src/lib/board/menu.svelte.ts`·`MenuLayer.svelte`·`MenuList.svelte`·`sessionActions.ts`, SPEC §5.7(동작 이름은 mac `performAction` 과 같음) | - | - | `npm test`(`sessionActions.ts`), `drive/tests.rs` |
| C-069 | 있음 | 접기 키 `collapsed`·`kindCollapsed`·`subCollapsed`·`endedOpen`(SPEC §5.9), 끝난 세션 치우기·자동 접기 SPEC §5.1 | - | - | `store.rs` 단위 시험(자동 접기 30분) |
| C-070 | 있음 | `app/src/lib/board/StateIcon.svelte`, SPEC §7 | 도는 링·파문·점 세 개 원은 CSS 애니메이션(SwiftUI TimelineView 대체) | - | 화면 `screen-checks.ps1` |
| C-071 | 있음 | `app/src/lib/board/hint.svelte.ts`·`HintLayer.svelte`, 말풍선 `app/src/lib/mascot/quips.ts`·`Bubble.svelte`·`Foreman.svelte`, Claude Code 버전 표시 SPEC §5.10 마지막 줄 | NSPanel 대체 = 웹뷰 안 레이어 | - | `npm test`(`quips.ts`) |
| C-072 | 있음 | `app/src/lib/mascot/figures/*.svelte`(Tralalero·Bombardiro·Tungtung·Lirili·Patapim·Boneca·Cappuccino·ForemanBody 와 부품), `mascots.ts`, 키 `mascot`(SPEC §5.9) | - | - | `routes/dev/mascots` 화면 |
| C-073 | 있음 | 도킹 `app/src/lib/board/EdgeDock.svelte`(SPEC §5.11), 마우스 추적 `pointer.svelte.ts`, `OpacitySlider.svelte`·`opacity.ts` | 런처 목록이 다르다: mac 은 Ghostty·iTerm2·터미널·Orca(`NSWorkspace`), Windows 는 Windows Terminal·PowerShell 7·Windows PowerShell·cmd·Git Bash(`terminal.rs DOCK`). 이식불가 부분은 대체가 있다. Windows 에서 Orca 를 띄우는 항목은 없다 | S(Orca 항목, 설치 위치 확인) | `terminal.rs` 시험 |
| C-074 | 부분 | 머리(제목·캐릭터·핀·사용량·계정) `TitleBar.svelte`·`Header.svelte`, 자율주행 줄 `app/src/lib/board/AutopilotLine.svelte`·`autopilotView.ts` | `autopilotView` 켜기(보드 대신 자율주행 중 화면)와 그 화면이 없다(C-107). 카드 안 한 줄만 있다 | L | `npm test`(`autopilotView.ts`) |
| C-075 | 있음 | `app/src-tauri/src/readers.rs`(ModelReader·ContextReader·InterruptReader·ClaudeNames 대응), SPEC §2.3·§3.9·§5.2·§5.3 | - | - | `readers.rs` 단위 시험(CRLF·BOM·256,000 경계) |
| C-076 | 이식불가 | mac 은 `ps`·`sysctl`·`kill -0`. Windows 대체 있음: `crates/core/src/proc.rs`(NtQuery·생성 시각 `pid_ctime`)·`app/src-tauri/src/proc_wait.rs:20-57`(`alive_among`·`wait_gone`), 세션 읽기 SPEC §5.1, 판정 표 `store/scan_table.rs` | 같은 규칙을 표(`session-scan.json` 18줄)로 양쪽이 맞춘다. 기능은 대응됨 | - | `cargo test -p claude-board scan_table`, `windows_proc.rs` 실기(CI Windows 러너) |
| C-077 | 부분 **HIGH** | 파싱 `app/src-tauri/src/usage.rs:151-160`(`obj(j.get("five_hour"))?` — 없으면 `None`), 어댑터 SPEC §5.4(L322-327), macOS 쪽 `Sources/BoardRules/Usage.swift:5,37-55`(3.2.7: `five_hour` 없음·null·비객체여도 실패가 아님) | `parse` 를 macOS 와 같게: 5시간 항목만 빼고 나머지를 푼다. `usage.parse.five-hour-missing-fails`·`usage.cache.five-hour-missing-fetch`(only windows)를 지우고 `only mac` 셋의 `only` 를 뗀다. 캐시 신뢰(`cache`)도 같은 규칙. 키체인 대신 `~/.claude/.credentials.json` 의 필드 이름은 미확인(SPEC L327) | S | `rules-table/usage.json` 의 5줄을 양쪽 판이 돌린다: `cargo test -p claude-board usage` + Swift `swift test` 는 맥 쪽 |
| C-078 | 있음 | `app/src-tauri/src/autoswitch.rs:201`(`tick`), 표 `autoswitch/table.rs`(65줄 모두), SPEC §5.6, 로그 `util.rs:55` | 계정 전환의 Keychain 부분은 DPAPI 금고(C-179)로 대체 | - | `cargo test -p claude-board autoswitch` |
| C-079 | 있음 | `app/src-tauri/src/store.rs:159`(`reload`)·`:304`(백그라운드 셸 수), 고정·접기·숨김 SPEC §5.1·§5.9, `group_table.rs`(sessions-group 8줄) | 백그라운드 셸 수는 Windows 가 자식 프로세스 명령줄의 `shell-snapshots` 로 센다(SPEC §5.1 L299). 세션 파일에 pid 가 없는 세션은 못 센다(자체 선언 6) | - | `store.rs` 단위 시험(`subagents_shells_paused_muted:680`) |
| C-080 | 있음 | `app/src-tauri/src/accounts.rs`, SPEC §5.5: Keychain 은 DPAPI 금고(`notifier\accounts\vault\<sha256 앞 16자>.bin`), `~/.claude.json` 의 `oauthAccount`, `.storage-write.lock`(mkdir 잠금), 깨진 `accounts.json` 옮기기 | Keychain·`security`·`flock` 은 이식불가(대체: DPAPI·폴더 잠금). 실제 계정 전환은 미확인(자체 선언 10) | - | `accounts.rs` 단위 시험, 실계정은 미시험 |
| C-081 | 있음 | `app/src-tauri/src/account_login/login_window.rs`·`account_login.rs`·`login_output.rs`, SPEC §5.14.6(Tauri 웹뷰 창 520×720, incognito) | WKWebView 대신 WebView2. 로그인 창 자체는 한 번도 열어 보지 못했다(자체 선언 10) | - | `account_login/tests.rs`(가짜 로그인 `ci/fake-claude-login.cjs`) |
| C-082 | 있음 | `app/src-tauri/src/updater.rs`, SPEC §5.8(릴리스 목록에서 `windows-v` 태그 선택·`install.ps1`), `update.log` | `install.sh`·인증서 SHA1 고정은 이식불가: 대체 `install.ps1`+SHA256(코드 서명 없음, SmartScreen 경고 — 자체 선언 22). Latest 를 쓰지 않는 이유 SPEC §0.1 | - | `updater.rs` 단위 시험, `ci/ps51-install.ps1` |
| C-083 | 부분 | 동작 표 `app/src/lib/shortcuts/actions.ts:33-44`(snap·terminal·pin·newSession·rename·tab1~9·prevTab·nextTab·prevTab2·nextTab2·prevWorkspace·nextWorkspace), 전역 `app/src-tauri/src/hotkeys.rs`, SPEC §5.14.3 | Carbon·`CopySymbolicHotKeys`·TIS 는 이식불가(대체: `KeyboardEvent.code`+전역 단축키 플러그인, 겹침·예약 키 검사). 빠진 동작: showBoard·prevTab3·nextTab3·화면 나누기 계열 14·글자 크기 계열 8 — 화면 나누기·글자 크기 기능이 생길 때 표에 더한다(SPEC §5.14.3 「3단계에서 더한다」). showBoard·prevTab3·nextTab3 는 지금 더할 수 있다 | S(showBoard 등 셋) / L(나머지는 C-095·C-065 선행) | `npm test`(`shortcuts/*.test.ts`), `hotkeys.rs` 단위 |
| C-084 | 있음 | `app/src/lib/settings/SettingsView.svelte`·`SettingsSidebar.svelte`·`screen.svelte.ts`·`motion.ts`, SPEC §5.14.1(Ctrl+, · 묶음 여덟 · 검색 · 전환), M-520~M-526 | 터미널 영역을 덮는 구조·`settingsTransition` 모두 같다 | - | `npm test`(`screenRules`·`search`·`motion`) |
| C-085 | 부분 | 항목 `generalItems.ts`·`windowItems.ts`(pin·login·mascot·side·opacity·transition), SPEC §5.14.2 | `animation`(터미널 펼치기·접기 애니메이션, 키 `terminalAnimation` C-139)이 없다(SPEC §11.7) | S | `npm test`(`items.ts` 표 시험) + 화면 |
| C-086 | 부분 | 항목 `notifyItems.ts`·`terminalItems.ts`·`boardItems.ts`(allMute·position·sessionCommand·sessionMd·usageCompact) | `terminalFont`·`theme`(C-137·C-138)·`boardFont`(C-065)가 없다. 터미널 글꼴은 고정 `Cascadia Mono, Consolas, D2Coding, monospace`(SPEC §11.7) | M(terminalFont·theme) | `npm test` + 화면 |
| C-087 | 부분 | `accountItems.ts`·`shortcutsItems.ts`·`updateItems.ts`(accounts·autoSwitch·key.<id>·version·autoUpdate) | 단축키 줄은 Windows 가 가진 동작만(C-083). 나머지는 같다 | S(C-083 에 포함) | `npm test` |
| C-088 | 이식불가 | `LaunchAgent`·`launchctl`(`SettingsScreen.swift:183`). Windows 대체 있음: `app/src-tauri/src/login_item.rs:15`(`HKCU\...\Run` 값 `ClaudeBoard`, `--background`), 끈 표지 `login-launch-off`, SPEC §5.14.5 | 진짜 Run 값 쓰기·지우기는 미확인(자체 선언 12) | S(실기 확인) | `login_item.rs` 가짜 Run 키 시험, 실레지스트리는 `ci/install-checks.ps1` |
| C-089 | 있음 | `notify-position` 파일 SPEC §2.2, 고르는 화면 `settings/ScreenPicker.svelte`·`screenPick.ts`(`pickPosition`) | - | - | `npm test`(`screenPick`) |
| C-090 | 이식불가 | AppleScript(`osascript`)·NSAppleScript·`/bin/ps`·signal. Windows 대체 있음(최선 노력): `app/src-tauri/src/terms/`·`drive/`(콘솔 입력·UI Automation)·`terms/pairing/`, SPEC §5.7 | 실제 Claude Code 로 일시중지·재개·중단·이어 열기·`/rename` 은 미확인(자체 선언 7), Windows Terminal 탭 고르기 미확인(8) | - | `drive/tests.rs`·`terms/tests.rs`, 실기는 `ci/gui` |
| C-091 | 부분 | 창 구성 SPEC §5.10(장식 없는 창·Mica·직접 그린 제목 막대), 트레이 `app/src-tauri/src/tray.rs:44`(세션 보드 보기·터미널 펼치기·항상 위·설정…·업데이트 확인…·종료), 종료 확인 `shutdown.rs`, 분산 알림은 단일 실행 인자 전달(C-061) | `NSStatusItem` 요약 문구(승인 대기·작업 중 수)는 툴팁으로 있다. 표준 앱 메뉴(편집·윈도우)는 Windows 에 없다(C-233~C-238 은 A07 몫). `.quit` 표지(C-190)와 `--action quit` 가 없다 | S(quit 동작) | `shutdown.rs` 시험 + `ci/gui` |
| C-092 | 이식불가 | libghostty-spm·NSEvent·pty. Windows 대체 있음: xterm.js(웹) + ConPTY(`app/src-tauri/src/pty/conpty.rs`·`terminal.rs`), 한글 조합 중 Return·Esc `app/src/lib/terminal/ime.ts`·`keyGuards.ts`, SPEC §5.12 | Ghostty 설정 파일 읽기(`ghosttyConfigValue`·글꼴·테마)는 대체가 없다: Windows 는 고정 글꼴·테마 | M(설정 > 터미널 글꼴·테마, C-086·C-137·C-138 과 같은 일감) | `ime.test.ts`·`keyGuards.test.ts`, 렌더는 `screen-checks.ps1` |
| C-093 | 있음 | `app/src/lib/terminal/hub.svelte.ts`·`launch.ts`·`sessionCommand.ts`·`sessionName.ts`·`renamePlan.ts`·`renameFlow.svelte.ts`, SPEC §5.12 | claude 명령은 탭의 셸에 붙여넣기+Enter(`typeCommand.ts`), `--session-id`·`--name` 부여는 같다. WSL 탭에서 손으로 친 claude 는 카드가 안 생긴다(자체 선언 5) | - | `sessionCommand.test.ts`·`sessionName.test.ts`·`renamePlan.test.ts` |
| C-094 | 있음 | `app/src/lib/terminal/restore.ts`(`terminalTabs` 키 SPEC §5.9) | 분할 트리 저장은 잎 하나뿐(C-095). 웹뷰 새로 고침 때 못 들어간 탭이 화면에서 사라진다(자체 선언 15) | - | `restore.test.ts`·`restoreGuards.test.ts` |
| C-095 | 부분 | `app/src/lib/terminal/split.ts`(`SplitNode` 순수 함수)·`paneLayout.ts`, `stepTab`·`beginRename` 은 `hub.svelte.ts`. 화면은 탭마다 잎 하나만 그린다(SPEC §11.7 「화면 나누기」) | 나누기·화면 고르기·경계 옮기기·크기 고르게·줌 GUI 가 없다. `PaneView.svelte` 가 잎 하나만 그리는 것을 트리 재귀로 바꾸고 단축키 14개(C-265~C-278)를 더한다 | L | `npm test`(`split`·`paneLayout`), 화면 `screen-checks.ps1` |
| C-096 | 없음 | 자율주행 이어받기 없음(SPEC §12.9 「터미널로 이어받기」), 명령줄에 `takeover-check` 없음(SPEC §12.2) | 엔진 `takeover`·`giveback`(Windows 는 SIGSTOP 대신 프로세스 일시정지 수단 필요)과 보드 탭 띄우기·`GIT_DIR` 박기(WSL 환경이면 UNC 경로 변환) | L | `crates/autopilot/tests/e2e_fake.rs` 에 이어받기 단계 추가 + 보드 `npm test` |
| C-097 | 있음 | `app/src-tauri/src/shutdown.rs`·`app/src/lib/terminal/ShutdownList.svelte`·`shutdownList.ts`, SPEC §5.12.10(끝낼 때 확인·`.paused` 표지·다시 뜰 때 이어 열기) | NSAlert 는 네이티브 대화상자·웹뷰 목록. 설치 스크립트는 이 확인을 거치지 않고 `Stop-Process -Force` 한다(C-327) | - | `shutdown.rs` 단위 시험, `shutdownList.ts` |
| C-098 | 있음 | `app/src-tauri/src/mdrender.rs`·`app/src/lib/terminal/mdRender.ts`·`mdRenderLoad.ts`, 키 `newSessionMdRender`·`mdRenderOff`(SPEC §5.9) | npm `claude.cmd` 중계의 `&` 경로 처리는 미확인(자체 선언 17) | - | `mdRender.test.ts`·`mdRender.cmd.test.ts` |
| C-099 | 있음 | `app/src/lib/terminal/TerminalAreaView.svelte`·`PaneDivider.svelte`·`paneLayout.ts`, SPEC §5.10·§7.2(보드 위치 `boardSide`, 폭 `boardPaneWidth`) | `SplitDividerView` 는 화면 나누기 GUI 와 함께(C-095) | - | `paneLayout.test.ts`·`resizeRules.test.ts` |
| C-100 | 부분 | `TerminalTabBar.svelte`·`TerminalWorkspaceBar.svelte`·`TerminalTabButton.svelte`·`TabNameField.svelte`·`NewSessionSheet.svelte`·`TerminalNotice.svelte`·`TerminalEmptyView.svelte` | `ThemeListView`(엔진 내장 테마 485개 검색 목록, M-424)가 없다 — 터미널 테마 기능 자체가 없다(C-138). xterm 테마 표를 넣고 설정 > 터미널에 목록을 더한다 | M | `npm test`(테마 이름 검색 순수 함수) + 화면 |
| C-101 | 이식불가 | `sysctl KERN_PROCARGS2`·`ps`(`EmbeddedTerminal.swift:1445`). Windows 대체 있음: `crates/core/src/proc.rs`(`NtQueryInformationProcess`로 부모 pid·명령줄)와 `quote.rs`(`CommandLineToArgvW`), SPEC §3.4 | - | - | `crates/core/tests/windows_proc.rs`(CI Windows 러너) |
| C-168 | 있음 | SPEC §2.1(필드 표), `hook-table/state.json` 33줄을 `crates/core/tests/hook_table.rs` 가 `state::run` 으로 견줌 | `tty` 는 Windows 에 없어 늘 `null`(이식불가 부분, 대체 없음: 짝짓기는 pid 조상으로). Windows 전용 `pid_ctime`·`resume_args` 추가(macOS 는 무시) | - | `cargo test -p claude-board-core hook_table` |
| C-169 | 있음 | SPEC §2.1 마지막 줄, `crates/core/src/state.rs:494-513`(`OpenOptions` 로 연 `.<sid>.lock` 에 `File::lock()` — Windows 표준 라이브러리가 `LockFileEx` 로 구현) | `fcntl.flock` 은 이식불가(대체 `LockFileEx`) | - | `state_sequence.rs`·`hook_table.rs` |
| C-170 | 있음 | SPEC §2.2(`sessions/<sid>.mute`), `crates/core/src/notify.rs` 가 확인, 보드 쪽 `app/src-tauri/src/notify.rs`·`store.rs` | - | - | `hook_table.rs notify_matches_python_table`(mute 시나리오) |
| C-171 | 있음 | SPEC §2.2(`mute-all`, 세션별 표지보다 먼저) | - | - | 같음 |
| C-172 | 있음 | SPEC §2.2(`notify-position`, `center` 를 고르면 파일 삭제) | - | - | `notify.json` position 시나리오 |
| C-173 | 있음 | SPEC §2.2(`<sid>.paused` 내용 `{"paused_at","topic"}`, `UserPromptSubmit` 이 지움), `state.rs` | - | - | `state_sequence.rs`·`hook_table.rs` |
| C-174 | 있음 | SPEC §2.2(`context/<sid>.json`), `app/src-tauri/src/readers.rs`, SPEC §5.3 | 사용자 상태줄 스크립트는 저장소에 없다(macOS 와 같음) | - | `readers.rs` 단위 시험 |
| C-175 | 있음 | `app/src-tauri/src/readers.rs:246`(`learn` → `context-windows.json` 원자 쓰기)·`:415`(읽기), SPEC §5.3. 기본 크기 표(`[1m]`·`claude-opus-5`·`claude-sonnet-5`·`claude-haiku-5`·`claude-fable-5` → 100만, 그 밖 20만)가 `BoardData.swift:251-253` 와 같다 | - | - | `readers.rs` 단위 시험 |
| C-176 | 있음 | SPEC §2.3(`~/.claude/sessions/<pid>.json` — `sessionId`·`status`·`statusUpdatedAt`·`name`, 읽기 전용), `crates/core/src/claude_live.rs` | pid 가 파일 이름이므로 pid 재사용은 `pid_ctime`(Windows 전용 필드)으로 가린다 | - | `claude_live.rs` 단위 시험, 실측 SPEC §11.1(`pid_ctime` ↔ `procStart` 차 0) |
| C-177 | 있음 | SPEC §5.5(`notifier\accounts.json` 표시 정보 + 깨지면 `accounts.json.broken-<시각>`), `app/src-tauri/src/accounts.rs`(`writable_meta`) | 토큰이 Keychain 이 아니라 DPAPI 금고 파일(C-179)에 있다는 점이 다르다(JSON 필드는 같다) | - | `accounts.rs` 단위 시험 |
| C-178 | 이식불가 | macOS Keychain `Claude Code-credentials`·`security`. Windows 대체 있음: `~/.claude/.credentials.json`(`claudeAiOauth` 와 그 밖 키 보존, SPEC §5.5) | `.credentials.json` 의 사용량용 필드 이름이 공식 문서에 없다(자체 선언 11, SPEC L327) — 없으면 조용히 「불러오지 못했습니다」 | S(실계정에서 필드 확인) | 실계정 확인은 사람 몫(`unchecked`) |
| C-179 | 이식불가 | Keychain `Claude Board-account`. Windows 대체 있음: DPAPI(`CryptProtectData`, 현재 사용자) `notifier\accounts\vault\<계정 id sha256 앞 16자>.bin`(SPEC §5.5) | 같은 사용자 아닌 PC 로 옮기면 복호화 실패(DPAPI 성질) — 계정을 다시 추가한다 | - | `accounts.rs` 단위 시험 |
| C-180 | 있음 | SPEC §5.5(`~/.claude.json` 의 `oauthAccount` 바꿔 끼움·캐시 키 지움, 3초마다 수정 시각 확인) | - | - | `accounts.rs` 단위 시험 |
| C-181 | 부분 **HIGH** | `%TEMP%\.claude-usage-cache.json` SPEC §2.2. 캐시 신뢰 규칙 `usage/table.rs:19` `cache` 가족 | 상태줄 스크립트와 공유하는 이 파일에서 5시간 항목이 없는 캐시를 Windows 는 「못 푼 캐시」로 보고 다시 받고(`usage.cache.five-hour-missing-fetch`), macOS 는 30분 안이면 그대로 적용한다(`usage.cache.five-hour-missing-week-applied`). HIGH-1 과 같은 고침 | S(C-077 에 포함) | 같은 표 줄 |
| C-182 | 있음 | `app/src-tauri/src/autoswitch.rs`·`util.rs:55`(`<지역 시각> <내용>` 한 줄 덧붙임) | - | - | `autoswitch.rs` 단위 시험 |
| C-183 | 있음 | `app/src-tauri/src/updater.rs`·`util.rs:55`, install.ps1 출력은 UTF-8 로 `update.log`(`updater.rs:141-156`) | - | - | `updater.rs` 단위 시험 |
| C-184 | 있음 | `app/src-tauri/src/util.rs:73`(`notifier/board.log` — 단축키 등록 실패 등) | macOS 의 시험 빌드 로그 분리(`Sources/BoardRules/BoardLog.swift`)는 Windows 에 시험 빌드 구분이 없어 해당 없음 | - | - |
| C-185 | 있음 | `login_item.rs`·`crates/core/src/paths.rs`·`crates/hook/src/setup.rs`, SPEC §2.2·§5.14.5 | LaunchAgent 대신 Run 값(C-088) | - | `login_item.rs` 가짜 Run 키 |
| C-186 | 있음 | SPEC §3.7(`uninstall` 이 `plugins\` 삭제, junction 이면 링크만 뗌)·§5.12.11·§11.6, `app/src-tauri/src/mdrender.rs` | - | - | `mdRender.test.ts`, `ci/packaging-contract.test.cjs` |
| C-187 | 이식불가 | `python3` 스크립트·Mach-O `claude-notifier`. Windows 대체 있음: `notifier\claude-board-hook.exe`(Rust, SPEC §1.1·§1.2·§3.7 `setup --app`)와 알림 패널은 `ClaudeBoard.exe --notify`(SPEC §4) | `claude-board-tui` 는 `claude-board-hook.exe tui` 를 부르는 `.cmd`(SPEC §3.7) | - | `crates/hook` 시험, `ci/install-checks.ps1` |
| C-188 | 있음 | `crates/core/src/hooks.rs`(`add`·`strip`), 표 `hook-table/hooks.json`(이벤트 11개·matcher `*` 는 도구 이벤트만·timeout 5·env `CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1`), 백업 `settings.json.bak-claude-board-<시각>` SPEC §3.1 | 명령 꼴만 다르다(`exe` + `args` exec 형태, 경로는 슬래시). 자기 hook 표시 `.claude/notifier/` 는 같다 | - | `hook_table.rs:372 hooks_match_python_table` |
| C-189 | 있음 | 단일 실행 `board.rs:1001`(`tauri_plugin_single_instance`) | `$TMPDIR/claude-board.lock` flock 은 이식불가(대체 플러그인의 이름 있는 뮤텍스). 시험 빌드 `-dev` 짝은 Windows 에 없다 | - | - |
| C-190 | 없음 | `Sources/ClaudeBoard/SettingsScreen.swift:1992`. Windows 에는 `.quit` 표지·`--action quit` 이 없다(`session_action.rs` 의 동작 집합에 quit 없음, `packaging/install.ps1:154` 는 `Stop-Process -Force`) | `--action quit -` 를 더하고 `%TEMP%\claude-board.quit` 표지(asking·cancel)를 같은 틀로 쓴다. 그러면 `install.ps1` 이 먼저 정상 종료를 청해 끌 때 확인(C-097)과 `.paused` 표지를 거친다 | M | `session_action.rs` 시험 + `ci/ps51-install.ps1` 에 실행 중 보드가 있을 때의 경로 |
| C-191 | 이식불가 | `~/Library/LaunchAgents/<번들 id>.plist`·launchd. Windows 대체 있음: Run 값(C-088) | - | - | C-088 과 같음 |
| C-192 | 부분 | 뿌리 `%LOCALAPPDATA%\Claude Board[ Dev]\autopilot`(SPEC §12.3), `runs\<id>\`·`private\records.sqlite`·`private\<id>\`·`pinned\` 있음 | `projects\<프로젝트>.json`(승격 차례)·`private\projects\<p>\set\autopilot.md`·`connections.json`·`cache\stack-versions.json` 가 없다 — 승격(Promotion)·지시 고치기(Instruction)·연결(Connections)·버전 목록(Versions)이 안 옮겨졌기 때문. 규칙 이식 때 파일을 같은 이름으로 만든다 | L(여러 규칙 선행) | `crates/autopilot/tests/roots.rs`·`files.rs`, `ported.rs`(해시 지문) |
| C-193 | 있음 | `run.json`(`crates/autopilot/src/model.rs`·`engine/run.rs`), SPEC §12.3 — 칸 이름은 macOS 와 같고 Windows 가 `exec_env` 를 더한다(macOS 쪽 읽기는 모르는 칸을 무시) | `launchd_label` 칸에 작업 스케줄러 이름을 넣는다(`com.claude.board[.dev].autopilot.<id>.<해시>`) | - | `crates/autopilot/tests/model.rs`·`run_engine.rs` |
| C-194 | 있음 | `queue.json`(SPEC §12.3), `engine/decide.rs:76`(상태 글자 pending·running·done·failed·capped·skipped·stopped) | - | - | `crates/autopilot/tests/decide.rs` |
| C-195 | 부분 | 규칙 `crates/autopilot/src/rules/control.rs:27`(`CONTROL_ACTIONS` 6개: pause·resume·stop·restart_from_intake·takeover·giveback — macOS `Control.swift` 와 같은 줄, 포팅 해시 `PORTED.json` 일치), 쓰기 `claude-autopilot control`(SPEC §12.2) | 명령줄은 `takeover`·`giveback` 을 받지 않고(SPEC §12.2 「…이어받기는 없다」) 엔진도 그 동작을 실행하지 않는다. 파일 약속의 이름 집합은 같고 동작만 비어 있다. C-096 과 같은 일감 | L | `crates/autopilot/tests/rules_control.rs`(규칙), `cli.rs`(명령줄) |
| C-196 | 없음 | `inbox/<시각>.md` 처리가 Windows 코드에 없다(`rg inbox crates app` 빈 결과). `rules/` 에 `Inbox` 대응 없음 | 보드의 「방향을 바꿀 말」 입력(쓰기)과 엔진의 읽기·상태 바인딩(받음·봤음·처리)을 옮긴다: `Inbox.swift` 규칙을 `crates/autopilot/src/rules/inbox.rs` 로 손으로 옮기고 `PORTED.json` 에 등록 | M | `crates/autopilot/tests` 에 규칙 시험 + `e2e_fake.rs` 에서 단위 중간에 `to: now` 말 하나 |
| C-197 | 없음 | outbox·게시 어댑터 없다(SPEC §12.9 「Jira·Notion·Figma 연결·비밀 어댑터」). `adapters/secrets.rs` 는 자리뿐 | Jira·Confluence·Notion 게시와 검수 화면(C-117·C-118) 전체. 비밀은 DPAPI 로(C-179 방식) | L | 가짜 HTTP 서버(`crates/autopilot/tests/http.rs` 틀) |
| C-198 | 없음 | `tickets.json` 없음(`Tickets` 규칙 미이식, SPEC §12.9) | 티켓 책 기록·보기. C-199 와 같이 | L | 규칙 표 + 가짜 Jira 응답 |
| C-199 | 없음 | `tickets-plan.json` 없음 | 출발 때 Jira 티켓 나무 계획(Tickets 규칙 이식) | L | 규칙 시험 |
| C-200 | 부분 | `prerun.json` 꼬리 글만 있다(`rules/checks.rs:68-81` `prerun_card`). `import`·`import-queue`·`harness`·`topic`·`cards`·`answers` 파일은 없다(`rg` 빈 결과) | 판정 미리 돌리기(prerun)는 엔진 쪽이 쓰는지 확인이 필요하다. 가져오기·하네스·주제·카드·답은 해당 기능(C-113·C-026 등)과 함께 | M(prerun 확인) / L(나머지) | `crates/autopilot/tests/rules_checks.rs` |
| C-201 | 부분 | Windows 엔진은 판단용 진행을 모델이 못 쓰는 `private\<id>\unit-<n>.json` 에 쓰고, `units\<n>\engine.json` 은 보드가 그리는 사본으로만 복사한다(`crates/autopilot/src/engine/run.rs:444-455,578`, SPEC §12.3). macOS 는 `units/<n>/engine.json` 하나를 엔진이 읽고 쓴다 | 어긋남은 의도된 보안 설계다(모델이 고칠 수 있는 파일을 엔진이 믿지 않음). `report.html`(단위 보고서)은 없다(C-048·C-201 보고서 이식 때 같은 이름으로). macOS 보드가 Windows 실행 폴더를 읽는 일은 없으므로 상호 읽기 어긋남은 아니다 | M(report.html, 보고서 규칙 선행 L) | `crates/autopilot/tests/run_engine_private.rs` |
| C-202 | 이식불가 | launchd 의 표준 출력 리다이렉트. Windows 대체 있음: 엔진이 `<실행 폴더>\engine.log` 를 직접 쓴다(SPEC §12.2) | `output.log`(모델 출력 로그) 이름은 Windows 에서 `events.jsonl` 등으로 갈라 쓴다(SPEC §12.3) — 같은 이름을 맞출지 결정 필요 | S | - |
| C-203 | 없음 | `connections.json` 없음(`Connections` 규칙 미이식, 사이트 주소 규칙·검사 기록) | 바깥 연결 목록(비밀 없음)과 설정 > 연결 화면. 비밀은 DPAPI. C-117 과 같은 일감 | L | 규칙 시험 + `npm test` |
| C-204 | 있음 | `crates/autopilot/src/rules/records.rs:26-46`(`RECORDS_SCHEMA_V1` — 표 projects·runs·units·queue_items·cards·carry·sets·tickets·imports…, 판 5), 어댑터 `adapters/records_sqlite.rs`, SPEC §12.3(판 번호·표 목록을 macOS 와 맞춤) | `unit_commits` 표는 만들되 Windows 엔진이 쓰지 않는다(UnitCommits 미이식). 보다 새로운 판은 내리지 않고 거절 | - | `crates/autopilot/tests/rules_records.rs`·`records_sqlite.rs` |
| C-287 | 이식불가 | `ps -o ppid,tty,comm`·tty. Windows 대체 있음: `crates/core/src/proc.rs find_claude`(조상 `claude.exe` 또는 명령줄에 `@anthropic-ai/claude-code` 가 든 `node.exe`/`bun.exe`), SPEC §3.4 | 백그라운드 데몬·pty 호스트·bg-spare 이름 처리(macOS 5e83d24)는 Windows 에 같은 프로세스 모양이 없다 — 실제 `--bg` 프로세스 모양은 미확인(자체 선언 16) | S(실기 확인) | `hook_table.rs`(가짜 claude 표시 `@LIVE_PID`), `windows_proc.rs` |
| C-288 | 있음 | SPEC §3.3(`carry_args`·중복 제거), `crates/core/src/state.rs` | 명령줄은 `NtQueryInformationProcess` → `CommandLineToArgvW` | - | `hook_table.rs`(`state.json`), `state_sequence.rs` |
| C-289 | 있음 | SPEC §3.3(`resume_cmd` — Windows 명령줄 인용·표시용), `resume_args` 배열 추가 | `shlex.join` 은 POSIX 인용이라 그대로 못 쓴다(이식불가, 대체 `quote.rs`) | - | `hook_table.rs`(resume_cmd 토큰 견줌), `crates/core/tests/python_expected.rs` |
| C-290 | 있음 | SPEC §3.2·§3.6(`idle_prompt`→idle, `WAIT_NOTIFICATIONS` 밖 알림은 기록·알림 없음) | - | - | `hook_table.rs`(notification 시나리오) |
| C-291 | 있음 | SPEC §3.2, `state.rs`(기록 키 순서까지 `state.py` 와 같게) | `pid_ctime`·`resume_args` 추가 | - | `hook_table.rs state_matches_python_table`(33줄) |
| C-292 | 있음 | SPEC §3.2(`track_subagent`·`started_seen`·`state_before_sub_wait`·메타 파일), §11 H2·H7 | - | - | `hook_table.rs`·`state_sequence.rs` |
| C-293 | 있음 | SPEC §2.1(`limit_hit` `{at,message}`), `state.rs:406-407`(정규식 「hit your」 또는 「usage limit」) | - | - | `hook_table.rs`(limit 시나리오) |
| C-294 | 있음 | SPEC §2.2(`UserPromptSubmit` 이 `.paused` 지움) | - | - | `state_sequence.rs` |
| C-295 | 있음 | SPEC §3.5, `state.rs:438-490`(`prune`: 짝 없는 `.lock`·`.paused`·`.mute`, 종료 2일 넘고 pid 죽은 세션 파일) | - | - | `state.rs` 단위 시험 |
| C-296 | 이식불가 | `/dev/<tty>` 쓰기·OSC 제목. Windows 대체 있음(최선 노력): `crates/core/src/console.rs`(콘솔 제목 설정, H5), 상태 아이콘 이모지는 같다 | 제목 아이콘 표시는 보드 탭(ConPTY)·Windows Terminal 에서만 의미가 있다. 실기 확인 필요 | S | `crates/core/tests/windows_console.rs` |
| C-297 | 부분 **HIGH** | macOS `notify.py:196-202` 는 `--activate com.claude.board` 를 넘기고 `ClaudeNotifier.swift` 가 그 앱이 안 떠 있으면 창 없이 끝낸다(e0e7fab, 이슈 #48). Windows `crates/core/src/notify.rs` 는 `app-path` 의 `ClaudeBoard.exe --notify …` 를 늘 띄운다(SPEC §3.6 6항) | 보드가 안 떠 있을 때는 패널을 띄우지 않는 같은 규칙을 넣는다: 보드 단일 실행 뮤텍스(또는 `app-path` 프로세스 이름)로 실행 여부를 보고, 없으면 `notify` 가 종료한다. `hook-table/README.md:62` 와 `gen.py:64,273` 가 `--activate` 를 표에서 뺀 탓에 어떤 표 시험도 이를 못 잡는다 | S | 표에 「보드 안 떠 있음 → panel null」 시나리오를 더하고(`hook-table/gen.py`) `hook_table.rs notify_matches_python_table` 가 읽게 한다 |
| C-298 | 있음 | SPEC §3.6(transcript 끝 400KB 에서 마지막 assistant 텍스트) | - | - | `hook_table.rs`(transcript 시나리오) |
| C-299 | 있음 | SPEC §3.9(`claude_live::live_state`, `interrupted_at_in`·`status_change`), `crates/core/src/claude_live.rs` | 중단 표지 파싱은 CRLF·BOM·256,000 경계까지 단위 시험 | - | `claude_live.rs` 단위, `rules-table/session-scan.json` 18줄 |
| C-300 | 있음 | SPEC §3.6 4항(`waiting=<n>,working=<n>,idle=<n>`, 다른 세션만 덮음), `crates/core/src/notify.rs` | - | - | `notify.json` summary 시나리오 |
| C-301 | 부분 **HIGH** | `crates/hook/src/spawn.rs`(`CREATE_BREAKAWAY_FROM_JOB`·`DETACHED_PROCESS`·`CREATE_NEW_PROCESS_GROUP` 플래그로 분리 실행), SPEC §3.6 6항 | C-297 과 같다: 분리 실행은 있으나 「보드가 떠 있을 때만」 조건이 없다 | S(C-297 에 포함) | C-297 의 표 시험 |
| C-302 | 있음 | `crates/core/src/hooks.rs`, SPEC §3.1(이벤트 표 11줄, macOS `HOOKS` 와 같은 순서·묶음) | 명령은 `exe`+`args`(exec 형태). 표 `hooks.json` 의 `hooks` 키 11개가 Windows 결과와 같다 | - | `hook_table.rs:372` |
| C-303 | 있음 | SPEC §3.1 `install-hooks`·`uninstall-hooks`(읽기→백업→strip→추가→env→원자적 쓰기) | - | - | `hook_table.rs`, `crates/hook` 시험 |
| C-304 | 있음 | `crates/hook/src/tui.rs`(crossterm), SPEC §3.8(1초 읽기·0.12초 그리기·30분 지난 ended 삭제·한글 폭 2칸) | termios·tty cbreak 은 이식불가(대체 crossterm 원시 모드) | - | `tui.rs` 단위 시험(읽기·덮기) |
| C-305 | 있음 | SPEC §3.8(테마 4종, `t` 키 순환, `board-theme` 저장) | - | - | `tui.rs` 단위 시험 |
| C-306 | 있음 | SPEC §3.8(`q`·`t`, 제목 설정·커서 숨김·대체 화면) | - | - | 사람 확인 |
| C-307 | 있음 | `crates/core/src/paths.rs`(`board-theme`), `crates/core/API.md` | - | - | `tui.rs` 단위 시험 |
| C-308 | 있음 | SPEC §4(`ClaudeBoard.exe --notify`: 포커스 안 가져감 `WS_EX_NOACTIVATE`·`WS_EX_TOOLWINDOW`·`WS_EX_TOPMOST`, 0.28초 오름·마우스 올리면 유지·누르면 `--action focus`), `app/src-tauri/src/notify.rs:276`(`show_no_activate`), 프론트 `app/src/routes/notify/+page.svelte` | NSPanel·CALayer 는 이식불가(대체 투명 웹뷰 창+CSS). 둘째 모니터의 패널 위치는 미확인(자체 선언 18) | - | `app/src-tauri/src/notify.rs` 단위, `ci/screen-checks.ps1` 스크린샷 |
| C-309 | 있음 | SPEC §4(`%TEMP%\claude-notifier-slots\<0..4>`, `CreateNew` 로 잡음, 120초 넘게 갱신 없으면 버림) | `flock` 은 이식불가(대체 `CreateNew` 파일) | - | `notify.rs` 슬롯 단위 시험 |
| C-310 | 부분 **HIGH** | 소리: SPEC §4(`PlaySoundW` 별칭, 실패 무시) 있음. `--activate`(그 앱이 안 떠 있으면 창 없이 종료)는 없음 | `NSSound`·`NSRunningApplication` 은 이식불가, 소리는 대체 있음(알림 소리 실제 재생은 미확인, 자체 선언 21). 활성 검사는 C-297 | S(C-297) | C-297 |
| C-311 | 있음 | SPEC §5.10 「`--background` 면 창을 보이되 포커스를 가져가지 않는다」, 자동 실행 값이 `--background` 를 붙인다(`login_item.rs`, C-088) | Ghostty 의 `~/.zshrc` 블록(`open -g -a … --args --background`)은 이식불가: 대체는 Windows Terminal 이 뜨면 보드를 보이는 3초 주기 확인(C-360) | - | `ci/gui` 격리 실행기로 `--background` 한 번 |
| C-312 | 있음 | `plugins/md-render/hooks/register.tsx` 를 그대로 쓴다(Claude Code mod, OS 무관). 보드 쪽 `app/src-tauri/src/mdrender.rs`·`app/src/lib/terminal/mdRender.ts`, CI `windows.yml` 「md-render 검사 (저장소 경로)·(한글·공백 경로 사본)」 | 실제 Claude Code 가 플러그인으로 답변을 다시 그리는 것은 미확인(자체 선언 17) | - | `claude plugin validate plugins/md-render --strict && claude plugin test plugins/md-render`(windows.yml 이 돌림) |
| C-313 | 있음 | 같은 파일을 쓴다(`windows.yml` 「md-render 검사」가 plugin.json·hooks.json 검증) | - | - | 같음 |
| C-314 | 있음 | SPEC §5.12.11·§11.6(앱 리소스의 다섯 파일을 `notifier\plugins\md-render` 로 바뀐 것만 복사), `ci/packaging-contract.test.cjs`(배포물 목록 일치) | `plugins\` 가 junction 이면 `uninstall` 이 링크만 뗀다(SPEC §3.7) | - | `ci/packaging-contract.test.cjs`(windows.yml 「배포물 목록 일치 시험」) |
| C-315 | 있음 | `rules-table/sessions-group.json`(실제 8줄) ← `app/src-tauri/src/store/group_table.rs`, 규칙 틀 `rules_table.rs` | 줄 수가 `mac-code-features.md` 의 26 과 다르다(위 점검) | - | `cd windows && cargo test -p claude-board group_table` |
| C-316 | 있음 | `rules-table/session-scan.json`(18줄) ← `store/scan_table.rs` | - | - | `cargo test -p claude-board scan_table` |
| C-317 | 부분 **HIGH** | `rules-table/usage.json`(35줄) ← `usage/table.rs:19`. 한 판에만 도는 줄 5개(windows 2·mac 3) | HIGH-1: Windows 가 macOS 3.2.7 의 `five_hour` 없음 허용 규칙을 따라가면 5줄 모두 `only` 가 사라지고 35줄이 양쪽에서 돈다 | S(C-077 에 포함) | `cargo test -p claude-board usage` + Swift 쪽 `swift test` |
| C-318 | 있음 | `rules-table/autoswitch.json`(65줄: decide 62·failed 3) ← `autoswitch/table.rs` | - | - | `cargo test -p claude-board autoswitch` |
| C-319 | 있음 | `rules-table/pairing.json`(25줄: screen-session 9·place 9·workspace-dot 7) ← `app/src/lib/terminal/pairing.table.test.ts:169`(Svelte 쪽 짝짓기 규칙), `app/src/lib/rulesTable.ts` | - | - | `cd windows/app && npm test` |
| C-320 | 있음 | `hook-table/state.json`(33줄) ← `crates/core/tests/hook_table.rs state_matches_python_table:267`. 뺀 것 8항목(표의 `excluded`): 프로세스 찾기·headless·resume 인용·`resume_args`·`pid_ctime`·`--session` 문자열 등 플랫폼이 다른 것 | `excluded` 목록이 곧 Windows 와 macOS 의 의도된 차이 목록이다 | - | `cargo test -p claude-board-core hook_table`(rules.yml 이 unix 에서도 돌림) |
| C-321 | 부분 **HIGH** | `hook-table/notify.json`(35줄) ← `hook_table.rs notify_matches_python_table:332`. 표는 패널 인자의 `--activate` 를 뺀다(`hook-table/README.md:62`, `gen.py:64,273`) | 그래서 macOS 가 「보드가 떠 있을 때만」(e0e7fab) 으로 바꾼 동작을 이 표는 Windows 에 강제하지 못한다(HIGH-2). 표에 「보드 안 떠 있음 → 패널 null」 시나리오를 더하면 양쪽이 함께 시험된다 | S | `python3 -I hook-table/gen.py` 로 표 재생성 → `cargo test -p claude-board-core hook_table` |
| C-322 | 있음 | `hook-table/hooks.json`(이벤트 11 + env 1) ← `hook_table.rs:372 hooks_match_python_table` | - | - | 같음 |
| C-323 | 이식불가 | `swift`·`swiftc`·`codesign`·`plutil`·`open`(`build-board.sh`). Windows 대체 있음: `cargo build`·`npm run tauri build`(`windows.yml` 「자율주행 빌드」「앱·설치 프로그램(NSIS) 빌드」), 시험 빌드 대체는 `CLAUDE_BOARD_HOME` 격리(SPEC §5.13) | - | - | CI `windows.yml` |
| C-324 | 이식불가 | `lipo`·`pkgbuild`·`hdiutil`(`packaging/make-dmg.sh`). Windows 대체 있음: NSIS `setup.exe`·zip(SPEC §8.1, `windows/packaging/nsis-hooks.nsh`) | ARM64 Windows 는 미확인(자체 선언 9) | - | `windows.yml`, `ci/os-build-check.ps1` |
| C-325 | 이식불가 | `gh release`·macOS 빌드(`packaging/release.sh`, Latest 로 표시). Windows 대체 있음: `windows/packaging/release.sh`+`windows.yml`(태그 `windows-v<버전>`, **Latest 로 표시하지 않음**, SPEC §0.1·§8.3) | - | - | `gh workflow run windows.yml --ref <브랜치> -f dry_run=true` |
| C-326 | 이식불가 | 자체 서명 인증서(`security`·LibreSSL). Windows 대체 없음: 코드 서명이 없어 SmartScreen 경고(자체 선언 22), 무결성은 SHA256 | 코드 서명 인증서 도입은 사람 결정(비용) | - | - |
| C-327 | 이식불가 | `bash`·`curl`·`codesign`·`launchctl`·SHA1 고정(`packaging/install.sh`). Windows 대체 있음: `windows/packaging/install.ps1`(PowerShell 5.1 호환, zip+SHA256) | 보드 정상 종료 요청(`--action quit`+`.quit` 표지, M-254·M-256)이 없고 `install.ps1:154` 가 실행 중 보드를 `Stop-Process -Force` 한다 → 보드 탭 세션이 확인·`.paused` 표지 없이 끊긴다. 보드 안 터미널에서 설치하면 그 보드는 끄지 않는 경로(M-256)도 없다 | M(C-190 과 같은 일감) | `ci/ps51-install.ps1`(실행 중 보드 있는 경로 추가) |
| C-328 | 이식불가 | `zsh` rc 블록·Ghostty·LaunchAgent(`user-setup.sh`). Windows 대체 있음: `claude-board-hook setup --app`(SPEC §3.7: notifier 폴더·hook exe 복사·`app-path`·hook 등록·`.local\bin` cmd 두 개·Run 값) | `login-launch-off` 가 있으면 Run 값을 쓰지 않는 규칙은 같다 | - | `ci/install-checks.ps1` |
| C-329 | 이식불가 | macOS Installer(pkg·Distribution.xml). Windows 대체 있음: NSIS `setup.exe`(`nsis-hooks.nsh`: 설치 후 `setup`, 제거 전 `uninstall`) | - | - | `ci/install-checks.ps1` |
| C-330 | 부분 | `windows/packaging/uninstall.ps1`·`claude-board-hook uninstall`(SPEC §3.7: hook·Run 값·notifier 파일·`accounts\`·`plugins\`·실행 중 `ClaudeBoard.exe` 정리) | macOS `Uninstall.command` 는 자율주행 LaunchAgent(`com.claude.board.autopilot.<실행 id>`)와 작업 트리까지 정리하지만 Windows 제거는 작업 스케줄러 등록을 지우지 않는다(자체 선언 4, 먼저 `claude-autopilot unregister --all` 필요). 키체인 저장 계정 삭제는 `accounts\` 삭제로 대응 | S | `windows/packaging` 시험(`ci/packaging-contract.test.cjs`)에 「제거 뒤 작업 스케줄러 항목 없음」 확인 추가 |
| C-331 | 이식불가 | 같은 내용 사본 둘(`hooks.py`·`packaging/hooks.py`)은 mac 패키징 사정. Windows 대체 있음: hook 규칙 사본이 하나(`crates/core/src/hooks.rs`)이고 표 시험이 macOS `hooks.py` 와 견준다 | 해당 없음 | - | `hook_table.rs:372` |
| C-332 | 있음 | `windows/packaging/THIRD_PARTY_NOTICES.txt`, `windows/docs/설치 가이드.md`, `windows/README.md` | 사용자에게 보이는 기능이 바뀌면 `windows/CHANGELOG.md`·README·설치 가이드를 함께 고치는 규칙은 CLAUDE.md 가 소유 | - | - |
| C-333 | 부분 | `.github/workflows/windows.yml`(빌드·`cargo test --workspace`·`npm test`·smoke·릴리스, 경로 `windows/**`·`plugins/md-render/**`·`rules-table/**`), `rules.yml`(hook 표 재생성 + Windows 코어 시험을 unix 에서) | 경로 목록에 `hook-table/**`·`state.py`·`notify.py`·`hooks.py`·`board-tui.py`·`ClaudeNotifier.swift` 가 없어 macOS 쪽 hook·TUI·알림 패널만 바꾼 PR 에는 windows.yml 이 안 돈다(hook 은 rules.yml 이 unix 에서 대신 돌지만 `app/src-tauri` 시험은 안 돈다). TUI(`board-tui.py`)와 알림 패널(`ClaudeNotifier.swift`)에는 공유 표가 없어 Windows 이식과 어긋나도 아무 시험이 못 잡는다 | S(경로 추가) / M(TUI·패널 표) | `windows.yml` 경로에 `hook-table/**` 추가 후 hook 표만 바꾼 PR 로 Windows 러너가 도는지 확인 |
| C-334 | 이식불가 | `tools/split-board.py` 는 `ClaudeBoard.swift` 를 MARK 별로 나눈 일회성 도구. Windows 대체 없음(필요 없음) | - | - | - |
| C-360 | 있음 | SPEC §5.10 「Windows Terminal(`WindowsTerminal.exe`)이 새로 실행되면 보드를 보이게(포커스는 그대로) — 3초 주기 프로세스 확인」 | `NSWorkspace.didLaunchApplication`·번들 id 는 이식불가(대체 3초 폴링). 보드가 보이는데 포커스가 다른 창일 때의 동작은 미확인(자체 선언 13) | - | `ci/gui` 에서 `wt.exe` 띄우기 |
| C-361 | 없음 | `app/src/lib/board/TitleBar.svelte`·`TerminalTabBar.svelte` 에 더블 클릭 처리가 없다(`rg dblclick` 결과: `HeaderButton.svelte` 의 전파 차단뿐). M-402 | 터미널을 펼친 동안 제목 막대·경로 줄·탭 줄 빈 곳 더블 클릭으로 창 크기를 「작업 영역 전체 ↔ 60%」로 바꾸고 클릭은 삼킨다: 프론트 `ondblclick` → 기존 프레임 명령(`window.rs`) 호출. 더블 클릭 시간은 `backend.ts:280` 의 `double_click_time` 을 쓴다 | S | `npm test`(순수 판정 함수) + `ci/gui` 더블 클릭 |
| C-362 | 있음 | `app/src/lib/terminal/hub.svelte.ts:67`(수정키를 누르는 동안 true)·`TerminalTabButton.svelte:3`(× 자리에 탭 번호·이름 바꾸기 안내) | 수정키는 ⌘ 대신 Ctrl+Alt(SPEC §5.14.3 기본 키). 앱이 비활성이면 끄는 처리(`didResignActive`)는 코드로만 확인 | - | `npm test`(`gate.test.ts`) |
| C-363 | 있음 | `app/src/lib/shortcuts/dispatch.ts`(앱 안 키 판단 순서: IME 조합·AltGraph 거름 등, SPEC §5.14.3)·`gate.ts`·`run.ts`, 전역은 `hotkeys.rs`(C-083) | `NSEvent` 로컬 모니터 대신 웹뷰 `keydown`. AltGr 배열은 코드로만 막아 두었고 실제 배열 확인은 없다(SPEC §11.7) | - | `dispatch.test.ts`·`gate.test.ts` |
| C-364 | 있음 | `app/src-tauri/src/window.rs`(프레임 저장·복원은 보이는 모니터와 겹칠 때만, 최소 크기 848×300·300×144, SPEC §5.10) | 모니터가 여럿이거나 배율이 다른 실기 확인은 없다(자체 선언 20, 단위 시험은 모니터 둘 가정) | S(실기 확인) | `window.rs` 프레임 단위 시험 |
| C-365 | 있음 | SPEC §5.10(장식 없는 창·투명 배경+Mica/아크릴 `window-vibrancy`·직접 그린 제목 막대), 다크 고정은 화면 CSS | `NSAppearance darkAqua` 대신 CSS 고정. Mica 는 미확인(자체 선언 21) | - | `ci/screen-checks.ps1` 스크린샷 |
| C-366 | 이식불가 | `NSWorkspace`·번들 id(Ghostty·iTerm2·터미널·Orca). Windows 대체 있음: `app/src-tauri/src/terminal.rs DOCK`(Windows Terminal·PowerShell 7·Windows PowerShell·cmd·Git Bash)와 `app/src/lib/board/EdgeDock.svelte`(SPEC §5.11) | 목록이 다르다(C-073). Windows 는 Orca 항목이 없다 | S(Orca 항목) | `terminal.rs` 시험 |
| C-367 | 있음 | `app/src-tauri/src/terminal.rs:30`(`find_claude`: PATH, 없으면 `~/.local/bin/claude.exe`, `claude.cmd` 는 일부러 고르지 않음) | `/opt/homebrew/bin` 등 유닉스 경로는 이식불가(대체 위 규칙). git 등 다른 도구 위치 탐색은 실행 환경 목록(`crates/core/src/envs.rs`) | - | `terminal.rs` 단위 시험 |
| C-368 | 있음 | `app/src/lib/board/MenuLayer.svelte`·`menu.svelte.ts`(화면 안으로 위치 보정·바깥 클릭에 닫힘) | 전역 마우스 모니터 대신 웹뷰 포커스·`pointerdown` | - | `npm test`(`menu.svelte.ts` 위치 계산) |
| C-369 | 있음 | `app/src/lib/board/HintLayer.svelte`·`hint.svelte.ts` | - | - | 화면 확인 |
| C-370 | 이식불가 | `NSCursor.set` 이 20Hz 다시 그리기에 덮이는 macOS 15 우회(`HandPointer`). Windows 대체 있음: CSS `cursor: pointer`(웹뷰는 이 문제가 없다) | 해당 없음 | - | - |
| C-371 | 있음 | `account_login/login_window.rs`·`account_login.rs`(`open_login_url`: 출력에서 온 https 주소만 연다·링크 복사), SPEC §5.14.6 | `NSPasteboard`·`NSWorkspace.open` 대신 Tauri 클립보드·열기 플러그인. 로그인 창(Google 로그인 포함)은 한 번도 열어 보지 못했다(자체 선언 10) | S(실기 확인) | `account_login/tests.rs`, 실기는 사람 몫 |
| C-372 | 있음 | `app/src-tauri/src/board.rs:283`(`confirm` 네이티브 대화상자, 제목 「<이메일> 계정을 지울까요?」), SPEC §5.14.6 | 확인 취소만 시험, 실제 지우기는 미시험(SPEC §11.7) | S(실기 확인) | `accounts.rs` 단위 시험 |
| C-373 | 있음 | `board.rs:283` 의 `confirm`, 끝낼 때 확인 `shutdown.rs`·`ShutdownList.svelte`(SPEC §5.12.10), 세션 중단 확인은 `session_action.rs`·`terminal.rs perform`(`confirm` 인자) | 취소 키 Esc 는 웹뷰 대화상자 규칙 | - | `shutdown.rs`·`session_action.rs` 단위 |
| C-374 | 있음 | `app/src/lib/terminal/NewSessionSheet.svelte:44-45`(`@tauri-apps/plugin-dialog` `open({directory:true})`), 자율주행은 `app/src/lib/autopilot/pickFolder.ts` | `NSOpenPanel` 대신 네이티브 폴더 선택. 시작 준비 화면의 실제 폴더 선택 창은 미확인(자체 선언 27) | S(실기 확인) | `ci/gui` |
| C-375 | 없음 | 보고서 뷰어·내보내기 없다(`Report`·`ReportGate` 미이식, SPEC §12.9) | 보고서 규칙(Report.swift) 이식 + 저장 대화상자(`plugin-dialog` `save`)와 바깥 링크는 확인 뒤 열기. C-119 와 한 일감 | L | 규칙 해시 시험(`ported.rs`) + 보고서 HTML 스냅샷 |
| C-376 | 없음 | 증거 폴더·변경 내용 링크 열기 없다(증거 묶음은 `rules/evidence.rs` 규칙뿐, 화면 없음) | Windows 탐색기 `explorer.exe /select,<경로>` 로 대체. 변경 내용 링크는 `windows/CHANGELOG.md` URL 을 열기 플러그인으로 | S | `npm test`(경로 만들기 순수 함수) |
| C-377 | 있음 | `app/src-tauri/src/autopilot.rs`(`claude-autopilot.exe` 를 보드가 자식 프로세스로 호출 — 설치 폴더 최상위, SPEC §8.1·§12.2), 명령줄 `crates/autopilot/src/bin/claude-autopilot.rs` | `Bundle.main` 대신 실행 파일 옆 경로. 서브명령은 start·run·control·status·unregister 다섯뿐이다(SPEC §12.2). macOS 의 `takeover-check`·`records`·`prerun`·`report`·`outbox`·`connection`·`finish`·`read`·`tickets`·`notify`·`seed`·`draft`·`critic`·`misses`·`revise`·`import`·`harness` 는 없다(A10 몫) | M(서브명령 이식은 기능별) | `crates/autopilot/tests/cli.rs` |
| C-378 | 없음 | 보드의 git 호출(`apGitRun`, 합치기 시트의 `merge-tree`·`status`) 없다 — 합치기 화면 자체가 없다(SPEC §12.9). 엔진 쪽 git 보호는 있음(`adapters/git.rs`, EngineGit 규칙 포팅) | 합치기·승격 시트(C-114)와 함께 `git` 호출 어댑터(보호 인자 `apGitHardenC` 대응, `GIT_*` 제거)를 보드에 둔다 | L | `crates/autopilot/tests/git.rs`·`git_hardening.rs` 틀 |
| C-379 | 있음 | `store.rs:304`(idle 이고 자식 셸이 있으면 working), SPEC §5.1 L299(자식 프로세스 명령줄의 `shell-snapshots`, 3초마다) | `/bin/ps` 는 이식불가(대체 `crates/core/src/proc.rs` 열거). pid 가 세션 파일에 없는 세션은 못 센다(자체 선언 6) | S(pid 없는 세션까지) | `store.rs:680` 단위 시험 |
| C-380 | 있음 | `app/src-tauri/src/updater.rs`(`install.ps1` 을 받아 실행, 출력은 `update.log` UTF-8) | `bash`·`pipefail` 은 이식불가(대체 PowerShell 5.1 스크립트). 스크립트가 보드를 끄는 방식은 C-190·C-327 의 격차를 따른다 | - | `updater.rs` 단위, `ci/ps51-install.ps1` |
| C-381 | 이식불가 | `sysctl KERN_PROC·KERN_PROCARGS2`. Windows 대체 있음: `crates/core/src/proc.rs`(C-101 과 같음) | - | - | `windows_proc.rs` |
| C-382 | 있음 | macOS `main.swift:82-86`(`CLAUDE*`·`AI_AGENT`·`CODEX_COMPANION_*` 를 `unsetenv`). Windows 는 보드 환경을 물려주지 않고 레지스트리의 사용자·시스템 환경으로 새 블록을 만든다(`app/src-tauri/src/pty/env.rs:1-4`, `CreateEnvironmentBlock`). 시험 `pty/env.rs:122-130`(`CLAUDECODE`·`CLAUDE_CODE_CHILD_SESSION` 이 안 샌다) | 효과는 같다: 사용자가 레지스트리에 둔 `CLAUDE_*` 만 들어간다. 단 시험은 두 변수만 확인하고 `AI_AGENT`·`CODEX_COMPANION_*` 는 확인하지 않는다 | S(시험에 두 이름 더하기) | `cargo test -p claude-board pty::env` |
| C-383 | 있음 | `app/src/lib/settings/SettingsSidebar.svelte`·`search.ts`·`screenRules.ts`(`escapeStep`: 키 받기 취소 → 검색어 지우기 → 닫기), SPEC §5.14.1 | - | - | `search.test.ts`·`screenRules.test.ts` |
| C-384 | 있음 | `SettingsView.svelte`·`SettingsCard.svelte`·`controls/CardSection.svelte`(검색 결과 카드로 스크롤·1200ms 윤곽) | - | - | `screenRules.test.ts`, 화면 `screen-checks.ps1` |
| C-385 | 부분 | 항목 표 `settings/items.ts`·`groups/*Items.ts`(일반 3·창 3·알림 2·터미널 2·보드 1·계정 2·업데이트 2, 단축키는 동작마다 `key.<id>`) | macOS 항목 중 `animation`·`terminalFont`·`theme`·`boardFont` 가 없다(C-085·C-086) — 해당 기능이 생길 때 한 줄씩 더한다 | S(항목당) | `sections.test.ts` 가 묶음·항목 순서를 확인 |
| C-386 | 부분 | `settings/controls/SwitchControl.svelte`·`ButtonControl.svelte`·`SegmentsControl.svelte`·`CardSection.svelte`, `ScreenPicker.svelte`(알림 위치 5곳)·`MascotGrid.svelte`·`groups/Account.svelte`(계정 목록)·`groups/Shortcuts.svelte`(키 받기) | `SettingsStepper`(글자 크기 +/- 조절)가 없다 — 글자 크기 기능(C-065·C-137)이 생길 때 같이 만든다. `SettingsLinkButton` 은 업데이트 「바뀐 점」 링크로 대응 | S | 화면 확인 |
| C-387 | 있음 | `app/src/lib/mascot/mascots.ts`(7종 + 현장 감독), `figures/*.svelte`(벡터), 이름·대사 `quips.ts`, SPEC §6.4·§7.1 | - | - | `routes/dev/mascots` |
| C-388 | 없음 | `Carry` 규칙 미이식(`rules/` 에 없음, SPEC §12.9 「이월」), 시작 준비 화면에 지난 실행 이어 가기·미룬 몫 고르기 없음(SPEC §12.7.1 칸 목록) | `Carry.swift`(`apOpenParked`)를 규칙으로 옮기고 시작 화면에 미룬 몫 목록·체크를 더한다 | M | 규칙 시험 + `startForm.test.ts` |
| C-389 | 없음 | 게시 방식·`apPublishParse` 없음(Outbox 미이식) | Outbox 규칙(C-040)과 함께 시작 화면에 게시 방식 줄 | M(Outbox 선행 L) | 규칙 시험 |
| C-390 | 부분 | 시작 화면에 모델 칸이 있다(SPEC §12.7.1 「모델 이름 꼴」). 멈출 선(주간 0.80·5시간 0.95) 칸은 없다(SPEC §12.9 「화면에는 주간 사용 한도 칸이 없다(기본값 그대로)」), `StartSettings` 규칙 미이식 | `StartSettings.swift`(모델 선택지·멈출 선 선택지·문제 검사)를 옮기고 칸 둘을 더한다. 사용률은 `adapters/usage.rs` 가 이미 읽는다 | M | 규칙 시험 + `startForm.test.ts` |
| C-391 | 없음 | `Promotion` 규칙 미이식(합치기·승격 화면 없음, SPEC §12.9) | `Promotion.swift`(차례 기본값·문제 검사·선택지) 이식 + 시작 확인의 승격 차례 줄 | M | 규칙 시험 |
| C-392 | 없음 | `rg autopilot.md` 결과 없음, `Instruction` 규칙 미이식 | `Instruction.swift`(그 자리 고치기·줄 diff `apLineDiff`·저장 문제 검사)와 `private\projects\<p>\set\autopilot.md` 파일(C-192) | M | 규칙 시험(diff 표) + 화면 |
| C-393 | 부분 | 어댑터 `crates/autopilot/src/adapters/files.rs`·`git.rs`·`http.rs`·`native_env.rs`·`wsl_env.rs`·`records_sqlite.rs`·`usage.rs`·`supervisor.rs`·`winproc.rs`(`secrets.rs` 는 자리뿐) | macOS 어댑터 중 버전 피드(`APVersionFeeds`·캐시)·스택 파일(`APStackFiles`)·원본 파일(`APRawFiles`)·하네스 원본(`APHarnessSource`)·비밀(`APSecrets`) 대응이 없다. 해당 규칙(Versions·Stack·Purge·Harness·Connections)과 함께 | L | `crates/autopilot/tests/files.rs`·`http.rs` 틀 |
| C-394 | 없음 | 「주제로 시작」 준비 상태 모델 없다(`Draft`·`Stack`·`Links`·`NewRepo`·`Skeleton`·`MCPRead` 규칙 미이식) | 주제로 시작 전체(2단계 준비·초안 세션·뼈대)는 별도 계획이 필요한 큰 일감이다 | L | - |
| C-395 | 없음 | 자료 링크 줄 없음(`Links`·`Reading` 규칙 미이식) | 링크 종류 판정(Figma·Confluence·Notion·Jira·웹)과 읽기 상태. 내장 읽기는 HTTP 어댑터(있음)를 쓴다 | L | 규칙 시험 + 가짜 HTTP |
| C-396 | 없음 | 낱말 대조(`apTopicStack`) 없음(`Stack` 규칙 미이식) | `Stack.swift` 이식(순수 규칙이라 가장 싸다) | M | 규칙 시험 |
| C-397 | 부분 | 작업 폴더 고르기는 있다(`pickFolder.ts`, 폴더가 든 저장소 확인은 엔진 `start` 의 git 자리 검사), 출발 준비의 보드 쪽 git 자리 확인(`PrepGit`)은 없다(SPEC §12.9) | `PrepGit.swift`(top·gitDir·commonDir·block·pin 읽기 환경) 이식. Windows 는 경로·inode 가 달라 `inode` 비교를 파일 ID(`GetFileInformationByHandle`)로 바꿔야 한다 | M | `crates/autopilot/tests/git.rs`·`git_hardening.rs` 틀 + 규칙 시험 |
| C-398 | 없음 | 기술 스택 버전 목록(`Versions`·`BuiltinVersions`·하루 캐시) 없음 | 규칙 이식 + HTTP 어댑터로 start.spring.io·endoflife.date·npm·PyPI. 캐시 `cache\stack-versions.json`(C-192) | M | 규칙 시험(파싱) + 가짜 HTTP |
| C-399 | 없음 | 새 폴더 + `git init` + 빈 첫 커밋 + 승격 가지 만들기 없음(`NewRepo` 미이식) | `NewRepo.swift` 이식 + Windows git 호출(`adapters/git.rs`, 보호 환경은 `rules/` EngineGit 포팅분) | M | `crates/autopilot/tests/git.rs` 틀(임시 저장소) |
| C-400 | 부분 | 시작 준비 화면은 있으나 입력 칸이 다르다: 프로젝트 폴더·단위 1~30개·실행 환경·모델(SPEC §12.7.1). 주제 글·링크·스택 칸은 없다 | 위 C-394~C-398 이 생기면 입력 판 1단계에 얹는다 | L | `startForm.test.ts` |
| C-401 | 이식불가 | `ClaudeStatus.swift` 는 어떤 빌드 스크립트도 빌드하지 않는 옛 메뉴 막대 앱이고 이식 대상이 아니다. Windows 대체 있음: 트레이(`tray.rs`, C-091) | 해당 없음 | - | - |
| C-402 | 이식불가 | `AppIcon.swift`(AppKit 그리기·`iconutil`). Windows 대체 있음: `app/src-tauri/icons/`(png·icns, 설치 프로그램 아이콘) + 상태 점이 붙은 트레이 아이콘(SPEC §5.10) | 아이콘 그림 원본(벡터)을 Windows 용 `.ico` 로 만드는 절차는 이 조사에서 확인하지 못했다 | S(`.ico` 확인) | `ci/packaging-contract.test.cjs` |

## 상태별 개수

세는 명령: `grep -c "^| C-" windows/docs/gap/matrix-s5.md`(169). 상태 열은 `^| C-NNN | <상태>` 의 둘째 칸이다.

| 영역 | 행 | 있음 | 부분 | 없음 | 이식불가 |
|---|---|---|---|---|---|
| A03 ClaudeBoard MARK 절 | 41 | 21 | 12 | 2 | 6 |
| A06 notifier 파일 약속 | 37 | 21 | 5 | 6 | 5 |
| A08 state·notify·hooks·tui·알림 패널 | 24 | 19 | 3 | 0 | 2 |
| A09 md-render·표·패키징·CI | 24 | 11 | 4 | 0 | 9 |
| A11 macOS UI·OS 통합 | 23 | 16 | 0 | 4 | 3 |
| A12 하위 MARK·기타 | 20 | 3 | 6 | 9 | 2 |
| **합계** | **169** | **91** | **30** | **21** | **27** |

이식불가 27행은 모두 Windows 대체를 적었다. 대체가 없는 것은 코드 서명 인증서(C-326)와 일회성 도구·이식 대상이 아닌 파일 셋(C-334·C-370·C-401 은 필요 없음) 뿐이다.
빈 곳(부분 30 + 없음 21 = 51행)의 크기: S 20 · M 16 · L 15(둘 이상 크기가 적힌 행은 앞의 것으로 셌다).

## HIGH 목록 (macOS 와 Windows 가 지금 같은 약속에서 어긋남)

**HIGH-1 사용량: `five_hour` 가 없거나 null 인 응답** — 행 C-067·C-077·C-181·C-317
- macOS: `Sources/BoardRules/Usage.swift:5,37-55`(3.2.7) 가 `five_hour` 없음·null·비객체여도 실패하지 않고 5시간 항목만 뺀다. 5시간 한도가 없는 요금제(Ultra)가 이 모양이다.
- Windows: `app/src-tauri/src/usage.rs:160` 이 `five_hour` 가 없으면 `None`(전체 실패)이고, 캐시도 못 푼 캐시로 보고 다시 받는다. 한도 카드가 비고 「불러오지 못했습니다」가 뜬다.
- 근거: `rules-table/usage.json` 의 한 판에만 도는 5줄(`windows` 2: `usage.parse.five-hour-missing-fails`·`usage.cache.five-hour-missing-fetch`, `mac` 3: `usage.parse.five-hour-missing-week-ok`·`usage.parse.five-hour-null-sample`·`usage.cache.five-hour-missing-week-applied`). 표가 Windows 의 낡은 동작을 `only` 로 가려 시험이 초록이다.
- 고침: `usage.rs` 의 `parse` 를 macOS 와 같게 하고 5줄의 `only` 를 지운다(S).

**HIGH-2 알림 패널은 보드가 떠 있을 때만 뜬다** — 행 C-297·C-301·C-310·C-321
- macOS: `notify.py:196-202` 가 `--activate com.claude.board` 를 넘기고 `ClaudeNotifier.swift` 가 그 앱이 안 떠 있으면 창 없이 끝낸다(e0e7fab, 이슈 #48).
- Windows: `crates/core/src/notify.rs` 가 `app-path` 의 `ClaudeBoard.exe --notify …` 를 늘 띄운다(SPEC §3.6 6항). 보드를 끈 동안에도 패널이 뜬다.
- 가려진 이유: `hook-table/README.md:62`·`gen.py:64,273` 가 `--activate` 를 표에서 뺐다. 이것은 파일 약속이 아니라 동작 약속이라 HIGH 의 정의에서 한 걸음 바깥이다(어긋남은 사실이고 사용자에게 보인다).
- 고침: 보드 실행 여부를 보고 없으면 `notify` 가 종료하게 하고, 표에 「보드 안 떠 있음 → 패널 null」 시나리오를 더한다(S).

HIGH 로 두지 않은 어긋남(MED, 의도된 차이이거나 기능이 없어서 생긴 것):
- C-190·C-327: `--action quit`·`.quit` 표지·정상 종료 요청이 없고 `packaging/install.ps1:154` 가 실행 중 보드를 `Stop-Process -Force` 한다(M).
- C-201: 단위 진행 파일 위치가 다르다(Windows 엔진 전용 `private\<id>\unit-<n>.json` + 보드용 사본 `units\<n>\engine.json`). 보안을 위한 의도된 차이이고 두 OS 의 실행 폴더를 서로 읽는 길은 없다.
- C-192·C-195: 자율주행 뿌리의 `projects\`·`connections.json`·`cache\stack-versions.json`·`set\autopilot.md` 가 없고, `control.json` 의 `takeover`·`giveback` 은 이름만 같고 엔진이 실행하지 않는다.
- C-333: `windows.yml` 의 경로 목록에 `hook-table/**`·`state.py`·`board-tui.py`·`ClaudeNotifier.swift` 가 없다. TUI·알림 패널에는 공유 표가 없어 이식이 어긋나도 못 잡는다.

## 빈 곳, 크기 순

**S (20분 이내)**
- 사용량 `five_hour` 허용 — C-067·C-077·C-181·C-317 (HIGH-1)
- 알림 패널 「보드 떠 있을 때만」 — C-297·C-301·C-310·C-321 (HIGH-2)
- 단축키 showBoard·prevTab3·nextTab3 추가 — C-083, C-087
- `--action quit` 동작 추가 — C-061·C-062·C-091
- 설정 항목 `animation`·조절기 stepper — C-085·C-385·C-386
- 창 크기 더블 클릭 전환 — C-361
- 증거 폴더를 탐색기에서 열기 — C-376
- 제거할 때 작업 스케줄러 정리 확인 — C-330
- `windows.yml` 경로에 `hook-table/**` 등 추가 — C-333

**M (반나절 안팎)**
- 보드 글자 크기 배율 — C-065
- 터미널 글꼴·테마 설정과 테마 목록 — C-086·C-100 (C-092 의 Ghostty 설정 대체도 같은 일감)
- 보드 정상 종료 요청과 설치 스크립트의 먼저 끄기 — C-190(C-327 과 한 일감)
- 방향을 바꿀 말(inbox) — C-196
- 판정 미리 돌리기 확인·단위 보고서 사본 — C-200·C-201
- 자율주행 규칙 이식 아홉: Carry(C-388)·Outbox 줄(C-389)·StartSettings(C-390)·Promotion(C-391)·Instruction(C-392)·Stack(C-396)·PrepGit(C-397)·Versions(C-398)·NewRepo(C-399)

**L (하루 이상)**
- 화면 나누기 GUI — C-095 (단축키 14개 C-265~C-278 이 뒤따른다)
- 터미널로 이어받기·돌려주기 — C-096·C-195
- 자율주행 중 화면(보드 대체 화면) — C-074
- 올릴 글(Outbox)·티켓 나무·바깥 연결 — C-197·C-198·C-199·C-203
- 보고서 뷰어와 내보내기 — C-375
- 합치기·승격용 보드 git 호출 — C-378
- 자율주행 뿌리 파일 약속 전체 — C-192
- 주제로 시작(링크·스택·초안 세션·입력 판)과 어댑터 — C-393·C-394·C-395·C-400

## 정직한 한계

- 행의 Windows 근거는 SPEC 의 절과 파일 머리·함수 이름, 몇 군데의 줄 번호다. Windows 코드를 줄 단위로 읽지 않았다. 줄 번호를 단 근거(예: `usage.rs:160`, `hotkeys`·`login_item.rs:16`, `pty/env.rs:122-130`, `state.rs:494-513`, `board.rs:1001`, `install.ps1:154`)만 열어 보았다.
- 이 조사에서 `cargo test`·`npm test`·Swift 시험을 돌리지 않았다. 「표를 모두 읽는다」는 `grep` 으로 소비하는 파일을 찾고 표 안 `only` 줄과 규칙 이름을 센 결과이고, 시험이 지금 초록인지는 확인하지 않았다.
- 규칙 표·hook 표의 줄 수는 JSON 을 읽어 센 값이다. `mac-code-features.md` 의 C-315~C-319 줄 수와 다르다(그쪽이 틀렸다).
- `hook-table` 의 `excluded` 8항목은 인코딩이 깨져 읽혔고 일부만 풀었다(`--activate`·`--sound`·`--notify`·패널 `--session`·`resume_cmd` 인용·`pid_ctime`·`resume_args`·BOM). 항목 전부의 대조는 하지 않았다.
- macOS 쪽은 `upstream/main`(`c248662`)과 이 브랜치가 합친 지점이 같은 것까지만 확인했다. 그 뒤 macOS 변경은 없다고 본다. 이 확인은 `git ls-remote` 한 번이다.
- A07(분산 알림·CLI 인자·메뉴·단축키 행)은 이 조각의 몫이 아니다. C-083·C-361 등에서 번호만 가리켰다.
- 크기(S/M/L)는 판단이고 측정이 아니다.
