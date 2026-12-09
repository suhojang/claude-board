# 격차 행렬 S4 — A05(UserDefaults 키)·A07(분산 알림·CLI 인자·메뉴·단축키 45종)

대상: `mac-code-features.md` 의 C-121~C-167(A05, 47행)과 C-205~C-286(A07, 82행). 모두 129행, 건너뛴 행 없음.
읽은 것: `windows/app/src-tauri/src/{settings,board,session_action,tray,notify,hotkeys,shutdown,win}.rs`, `windows/app/src/lib/shortcuts/{actions,run}.ts`, `windows/crates/hook/src/{main,tui}.rs`, `windows/crates/core/src/{hooks,notify,state}.rs`, `windows/packaging/install.ps1`, SPEC §5.9·§5.10·§5.14·§11.7·§12.
Windows 설정 이름은 모두 `windows/app/src-tauri/src/settings.rs` 의 `Settings` 필드(저장 파일 `board-settings.json`, 이름은 camelCase)다. 줄 번호는 `settings.rs` 기준.
사용자 기능 목록(`mac-user-features.md`)과 겹치는 행은 M 행을 가리킨다.

상태: 있음 = Windows 에 같은 동작이 있다(방식이 달라도) / 부분 = 일부만 / 없음 = 구현 없음 / 이식불가 = macOS 전용이고 Windows 대체가 없거나 따로 둔다(사유와 대체를 같이 적는다).
크기: S = 코딩+시험 20분 이하 / M = 약 2시간 이하 / L = 그 이상(여러 파일·새 화면·실기 확인). 선행 기능이 따로 행으로 잡혀 있으면 그 행에서만 크기를 세고 이 행은 "자기 몫"만 센다(이중 집계 방지).
시험 열: 단위 = 순수 함수 시험(`node --test`/`cargo test`), 왕복 = `settings.rs` save→load 시험, 화면 = 개발 화면·GUI 확인(`ci/gui`), 실기 = 사람이 Windows 에서 확인.

## A05 — UserDefaults 키 (C-121 ~ C-167)

| ID | 상태 | 근거 (Windows 설정 이름 · 파일:줄 · SPEC) | Windows 방식 (부분·없음·이식불가) | 크기 | 시험 |
|---|---|---|---|---|---|
| C-121 | 있음 | `pinned` settings.rs:36, `window.rs on_top`, SPEC §5.10 | - | - | 단위(on_top)·화면. M-105 |
| C-122 | 있음 | `mascot` settings.rs:37 (기본 tralalero), SPEC §5.9 | - | - | 왕복 |
| C-123 | 있음 | `autoUpdateCheck` settings.rs:67, SPEC §5.14.5, 설정 > 업데이트 | - | - | 왕복·화면(G11) |
| C-124 | 있음 | `newSessionMdRender` settings.rs:65, SPEC §5.14.4 | - | - | 왕복·단위(newSessionDefaults.test.ts) |
| C-125 | 있음 | `mdRenderOff` settings.rs:56, SPEC §5.12.11 | - | - | 왕복 |
| C-126 | 없음 | 대응 키 없음. SPEC §11.7 "보드 글자 크기 배율 없음" | `boardFontScale`(f64, 0.8~1.5, 기본 1, 10% 단위) 를 `Settings` 에 더하고 프런트 루트에 CSS 변수(`zoom`/`--scale`)로 적용. 창 크기 단계(전체·중간·미니) 문턱은 배율을 곱한 값으로 비교. 설정 > 보드 에 슬라이더. 단축키는 C-283~C-286 | M | 단위(clamp·단계 규칙, opacity.test.ts 꼴)·왕복·화면(배율별 줄 깨짐) |
| C-127 | 있음 | `opacity` settings.rs:38 (30~100%, `clamp_opacity`), SPEC §5.10 | - | - | 단위(opacity.test.ts)·왕복. M-104 |
| C-128 | 있음 | `boardSide` settings.rs:50 ("right"/"left"), SPEC §5.10 | - | - | 왕복·단위(window.rs) |
| C-129 | 있음 | `boardPaneWidth` settings.rs:48 (논리 px, 기본 454), SPEC §5.10 | - | - | 왕복·단위(paneLayout.test.ts) |
| C-130 | 있음 | `boardMini` settings.rs:42 | - | - | 왕복·단위(window.rs launch_frame) |
| C-131 | 있음 | `miniFromExpanded` settings.rs:52 | - | - | 왕복 |
| C-132 | 있음 | `boardRestoreFrame` settings.rs:43 (`Frame{x,y,w,h}` — AppKit 프레임 문자열 대신) | - | - | 왕복 |
| C-133 | 있음 | 대응 키 `windowFrame` settings.rs:44, `save_frame_if_settled`(0.7초 멎은 뒤 저장, 펼친 동안은 저장 안 함), SPEC §5.10 | AppKit 의 `setFrameAutosaveName` 은 이식불가이고 Tauri 창 프레임을 직접 저장하는 방식으로 대체돼 있다 | - | 단위(window.rs 프레임 시험)·실기(모니터 여럿은 미확인, 자체 격차 #20) |
| C-134 | 있음 | `usageCompact` settings.rs:35, 설정 > 보드 | - | - | 왕복·화면 |
| C-135 | 없음 | 대응 키·환경변수 없음(usage.rs 에 오프라인 표지 없음) | 시험 전용. `CLAUDE_BOARD_HOME` 이 있을 때만 켜지는 환경변수 `CLAUDE_BOARD_USAGE_OFFLINE`(=1 이면 사용량 조회 안 함)를 usage.rs 에 더한다(SPEC §5.13 의 시험 게이트 규칙과 같게) | S | 단위(게이트: HOME 없으면 무시) |
| C-136 | 있음 | `terminalExpanded` settings.rs:46, SPEC §5.9·§5.10 | - | - | 왕복·화면 |
| C-137 | 없음 | 대응 키 없음. 글자 크기 14 고정(`app/src/lib/terminal/term.ts:157`), SPEC §11.7 | `terminalFontSize`(f64, 8~40, 없으면 14)를 더하고 xterm `options.fontSize` 를 바꾼 뒤 `fit()` 으로 열·줄을 다시 재서 pty 에 알린다(크기 바꾸기 장벽 §5.12.12 를 거쳐야 줄이 안 깨진다). 설정 > 터미널 입력 칸. 단축키는 C-279~C-282 | M | 단위(clamp·재측정 순서)·왕복·화면(글자 크기별 열 수)·실기(실제 claude 화면) |
| C-138 | 없음 | 대응 키 없음. 테마 고정(`term.ts` 의 xterm theme), SPEC §11.7 | Ghostty 설정 파일 읽기(`GhosttyTheme`)는 Windows 에 Ghostty 가 없어 이식불가. 대체: `terminalTheme`(문자열, 없으면 기본)와 내장 테마 표(작은 집합 10~20종, 이름·바탕·기본 8색)를 두고 설정 > 터미널 에서 검색·고르기. mac 의 엔진 내장 485종 전체는 가져오지 않는다 | M | 단위(테마 표 검증·이름 검색)·왕복·화면 |
| C-139 | 없음 | 대응 키 없음. 펼침·접힘은 즉시(SPEC §5.10) | `terminalAnimation`(bool, 기본 false)를 더하고 창 프레임을 약 0.55초 동안 이징으로 나눠 `set_position`/`set_size` 한다(Tauri 에는 창 보간이 없어 타이머로). 움직임 줄이기 설정이면 끈다 | M | 단위(이징·프레임 열 순수 함수)·화면·실기(깜빡임) |
| C-140 | 있음 | `terminalTabs` settings.rs:54, SPEC §5.12.9, 복원 `restore.ts` | - | - | 왕복·단위(restore.test.ts) |
| C-141 | 있음 | `newSessionCommand` settings.rs:63, SPEC §5.14.4 (검사 `validateDefaultCommand`) | - | - | 단위(newSessionDefaults.test.ts)·왕복 |
| C-142 | 있음 | `settingsTransition` settings.rs:61, SPEC §5.14.1 | - | - | 단위(motion.test.ts)·왕복 |
| C-143 | 있음 | `shortcuts` settings.rs:59 (`{동작 id:[코드,수정키 비트]}`, 모양 검사 `sanitize_shortcuts` :209). 저장소는 완성이고 표에 든 동작이 20개뿐이다 — 없는 25개는 C-242~C-286 행 | Carbon 키 코드 대신 `KeyboardEvent.code` 문자열을 저장한다(키 코드 호환 불필요) | - | 왕복·단위(rules.test.ts·recording.test.ts) |
| C-144 | 있음 | `collapsed` settings.rs:26 | - | - | 왕복 |
| C-145 | 있음 | `kindCollapsed` settings.rs:33 ("<그룹 id>\|term"·"\|bg") | - | - | 왕복 |
| C-146 | 있음 | `subCollapsed` settings.rs:34 | - | - | 왕복 |
| C-147 | 있음 | `endedOpen` settings.rs:27 | - | - | 왕복 |
| C-148 | 있음 | `autoFolded` settings.rs:32 | - | - | 왕복 |
| C-149 | 있음 | `pinnedGroups` settings.rs:28 | - | - | 왕복 |
| C-150 | 있음 | `hiddenGroups` settings.rs:30 | - | - | 왕복 |
| C-151 | 있음 | `autoSwitch` settings.rs:39, SPEC §5.9 | - | - | 왕복·단위(autoswitch/table.rs) |
| C-152 | 있음 | `autoSwitchLast` settings.rs:40 | - | - | 왕복 |
| C-153 | 있음 | `autoSwitchFull` settings.rs:41 | - | - | 왕복 |
| C-154 | 없음 | 대응 키 없음. 자율주행은 카드 안 한 줄(`AutopilotLine.svelte`)과 시작 화면뿐(SPEC §12.7), "자율주행 중 화면" 없음 | `autopilotView`(bool)를 더하고, 보드 영역을 지금 단위·다음 단위·단위별 기록·계정 사용률·지키는 것 화면으로 바꾸는 `AutopilotScreen.svelte` 를 만든다(mac M-752). 읽는 파일은 이미 `autopilot.rs` 스냅샷에 있다 | L | 단위(autopilotView.ts 확장)·화면·실기 |
| C-155 | 없음 | 대응 키 없음. 합치기·승격 화면 자체가 없음(자체 격차 #2) | `autopilotMergeLater`(`{실행 id:다시 보일 시각}`)를 더한다. 합치기·승격 시트(C-214)가 선행 | S | 왕복·단위(하루 뒤 재노출) |
| C-156 | 없음 | 대응 키 없음(합치기 화면 없음) | `autopilotMergeReminded` 를 더하고 `autopilot.rs` 스냅샷 루프에서 합치기가 남은 실행의 하루 뒤 알림을 `ClaudeBoard.exe --notify` 로 띄운다. C-214 선행 | S | 왕복·단위(재알림 판정) |
| C-157 | 없음 | 대응 키 없음. Windows 자율주행은 끝 알림 자체가 없다(`autopilot.rs` 에 알림 호출 없음) | `autopilotEndSeeded`(처음 본 시각)를 더해 그 전에 끝난 실행은 알리지 않게 한 뒤, 스냅샷 루프가 상태가 끝으로 바뀌는 것을 보고 알림 패널을 띄운다(C-213 의 `autopilot-open` 과 짝) | M | 단위(끝 판정·첫 실행 억제)·실기(알림 패널) |
| C-158 | 없음 | 대응 키 없음 | `autopilotEndNotified`(실행 id 목록)를 더한다. C-157 과 한 변경 | S | 왕복·단위(중복 알림 안 함) |
| C-159 | 없음 | 대응 환경변수 없음. 읽기 세션 자체가 Windows 명령줄에 없다(§12.2 는 start·run·control·status·unregister) | 시험 전용 환경변수(`CLAUDE_BOARD_HOME` 이 있을 때만). 읽기 세션(`read` 서브명령, A10)이 선행 | S | 단위(게이트) |
| C-160 | 없음 | 대응 환경변수 없음. 외부 도구(티켓 등)가 Windows 에 없다(자체 격차 #3 `Tickets`) | 시험 전용 `CLAUDE_BOARD_TOOL_PATH`. 외부 연결·티켓이 선행 | S | 단위(게이트) |
| C-161 | 없음 | 대응 없음. 외부 생성기(draft·critic 등)가 Windows 에 없다 | 시험 전용 환경변수. `draft`·`critic` 서브명령이 선행 | S | 단위(게이트) |
| C-162 | 없음 | 대응 없음. 사용량 대체 길은 있으나(`crates/autopilot/src/adapters/usage.rs`) 경로를 바꾸는 시험 게이트가 없다 | 시험 전용 `CLAUDE_BOARD_USAGE_PATH`(`CLAUDE_BOARD_HOME` 이 있을 때만)를 `adapters/usage.rs` 에 더하고 보드·엔진이 같은 값을 읽게 한다 | S | 단위(어댑터 경로)·통합(엔진·보드 한 값) |
| C-163 | 없음 | 대응 없음. 터미널로 이어받기가 Windows 에 없다(§12.2 "takeover·giveback 은 받지 않는다") | 시험 전용 환경변수. takeover 가 선행 | S | 단위(게이트) |
| C-164 | 없음 | 대응 없음. 기술 스택 공식 목록 내려받기 기능이 Windows 에 없다 | 시험 전용 환경변수. `seed`·`import`(주제로 시작) 가 선행 | S | 단위(게이트) |
| C-165 | 없음 | 대응 없음. MCP 서버 설정 읽기가 Windows 에 없다 | 시험 전용 환경변수. 연결(`connection`) 서브명령이 선행 | S | 단위(게이트) |
| C-166 | 이식불가 | 대응 없음. 사유: WKContentRuleList(WebKit) 컴파일을 늦추는 시험 장치다. 대체 없음(WebView2 에는 같은 컴파일 단계가 없다) | 보고서 창을 옮길 때 WebView2 용 지연·실패 흉내가 필요한지 따로 정한다. 지금은 필요 없다 | - | - |
| C-167 | 이식불가 | 위와 같음(컴파일 실패 흉내, WebKit 전용) | 위와 같음 | - | - |

## A07 — 분산 알림 · CLI 인자 · 메뉴 · 단축키 (C-205 ~ C-286)

Windows 에는 프로세스 간 분산 알림이 없다. 대체는 둘이다: ① 단일 실행 플러그인(`tauri_plugin_single_instance`, board.rs:1001) — 같은 보드를 다시 실행하면 새 프로세스의 명령줄이 떠 있는 보드로 넘어간다(`second_instance`, board.rs:886). ② 파일(`~/.claude/notifier/` 의 `mute-all`·`notify-position`·세션 파일). 그래서 아래 "분산 알림" 행은 명령줄 `ClaudeBoard.exe --show`/`--action …` 로 같은 일을 한다.

| ID | 상태 | 근거 | Windows 방식 (부분·없음·이식불가) | 크기 | 시험 |
|---|---|---|---|---|---|
| C-205 | 있음 | 대체: 단일 실행 플러그인. `second_instance` 가 `--show`(또는 인자 없음)면 `window::show` (board.rs:886-899, `--background` 면 포커스 안 줌). SPEC §5.10 "단일 실행" | DistributedNotificationCenter 는 이식불가이고 위 대체로 이미 옮겨져 있다 | - | 실기(B9 단일 실행 확인), 단위(`action_arg`) |
| C-206 | 있음 | 대체: 같은 단일 실행 길. `action_arg` 가 `--action <동작> <id>` 를 읽고 `queue_action` 이 세션을 아직 모르면 `pending_action` 으로 둔다 (board.rs:876-912) | 알림 패널 클릭이 이 길로 `--action focus <sid>` 를 건다(notify.rs:296). 분산 알림 이름은 이식불가, 대체 있음 | - | 단위(board.rs:1131-1152)·실기 |
| C-207 | 있음 | `--action pause <id>` board.rs:876, `SessionAction::Pause` session_action.rs:41. 보드 탭 세션은 콘솔 입력으로 Esc | 신호 대신 콘솔 입력(최선 노력, 자체 격차 #7 실기 미확인) | - | 단위·실기(실제 Claude Code 미확인) |
| C-208 | 있음 | `--action resume` board.rs:876, session_action.rs:42 | 위와 같음 | - | 단위·실기 미확인 |
| C-209 | 있음 | `--action stop` board.rs:876, 확인 없이 실행(board.rs:885 주석) | 위와 같음 | - | 단위·실기 미확인 |
| C-210 | 있음 | `--action reopen` board.rs:876, `board://open-session` 로 허브에 요청(`open_session.rs`) | 위와 같음 | - | 단위(open_session.rs:99)·실기 미확인 |
| C-211 | 있음 | `--action focus` board.rs:876·902 (알림 클릭이 거는 길, 보드를 먼저 보이되 포커스는 안 가져감). 다른 터미널은 그 창으로(AppleScript 대신 Win32/UI Automation) | AppleScript(Ghostty·iTerm2·Terminal)는 이식불가, Windows Terminal·콘솔 창 앞으로 가져오기가 대체(자체 격차 #8 실기 미확인) | - | 단위(shows_board_for)·실기 미확인 |
| C-212 | 없음 | `action_arg` 허용 목록에 `quit` 이 없다(board.rs:876). 설치·제거는 `Stop-Process -Force` 로 끈다(install.ps1:154, uninstall.ps1:96) — 도는 세션 확인·`.paused` 표지 없이 끊는다 | `quit` 을 허용 목록에 더하고 `shutdown::quit`(확인 창 포함, shutdown.rs:234)이 아니라 확인 없는 정상 종료 길(`app.exit(0)`)을 만든다. install.ps1·uninstall.ps1 은 `ClaudeBoard.exe --action quit -` 를 먼저 보내고 몇 초 기다린 뒤에만 `Stop-Process` 로 폴백한다 | M | 단위(`action_arg`)·실기(설치·제거·업데이트 세 길, 자체 격차 #24 와 같이) |
| C-213 | 없음 | 허용 목록에 없음. 자율주행 끝 알림 자체가 없고 검수·합치기 화면도 없다(자체 격차 #2) | `autopilot-open <실행 id>` 를 허용 목록에 더해 실행 id 모양 검사(mac `apRunIDOK`: 영숫자·`-`·`_`, 64자 이하)를 거친 뒤 `board://autopilot-open` 이벤트로 프런트를 연다. 화면은 지금 카드 줄로 이동까지만 하고 검수·합치기 쪽은 C-154·C-214 에 맡긴다 | M | 단위(id 검사·허용 목록)·화면 |
| C-214 | 없음 | 허용 목록에 없음. 합치기·승격 시트 없음(자체 격차 #2 PrepGit·UnitCommits) | `autopilot-merge <실행 id>` 허용 + 합치기·승격 시트(브랜치 `autopilot/<실행 id>` 합치기 미리 보기·실행)를 새로 만든다. 규칙 쪽(`PrepGit`·`UnitCommits`)을 먼저 `crates/autopilot` 로 옮겨야 한다(A02 행) | L | 단위(규칙)·화면·실기(실제 git 저장소) |
| C-215 | 부분 | Windows 는 5개: `start`·`run`·`control`·`status`·`unregister`(crates/autopilot/src/cli.rs:72-75, SPEC §12.2). mac 21개 가운데 start·run·control·status 4개만 대응하고 `unregister`(작업 스케줄러 등록 지우기)는 Windows 만 있다 | 나머지 17개(takeover-check·records·prerun·report·outbox·connection·finish·read·tickets·notify·seed·draft·critic·misses·revise·import·harness)는 A10 행이 소유한다. launchd·Seatbelt 는 이식불가이고 작업 스케줄러·실행 환경 어댑터(WSL 샌드박스)가 대체다. `claude-autopilot` 은 PATH 에도 없다(자체 격차 #4) | L | 단위(서브명령별)·통합(가짜 claude)·실기 |
| C-216 | 있음 | `--title/--subtitle/--body` notify.rs:80-82 (title 기본 `Claude Code`, :63) | - | - | 단위(notify.rs:392-396) |
| C-217 | 있음 | `--kind` notify.rs:83 (`wait` 아니면 `done`). 색·아이콘은 Windows 패널 화면이 그린다(SF Symbols 대신 자체 그림) | SF Symbols 는 이식불가이고 자체 아이콘이 대체 | - | 단위(notify.rs:401)·화면 |
| C-218 | 있음 | `--summary waiting=1,working=2,idle=3` notify.rs:88-97 (깨진 쌍은 건너뜀) | - | - | 단위(notify.rs:393) |
| C-219 | 부분 | 인자는 읽지만(notify.rs:84) 값을 소리 종류(`done`/`wait`)로만 쓰고 시스템 별칭에 잇는다(win.rs:118-123: `done`→SystemNotification, `wait`→SystemExclamation). hook 이 `--sound <kind>` 로 거는 것도 종류다(core/notify.rs:214). `Glass` 같은 이름이나 별칭 이름을 주면 소리가 안 난다(`_ => []`) | NSSound 이름은 이식불가. 대체: `--sound` 값이 종류가 아니면 Windows 소리 별칭(`SystemAsterisk` 등)이나 `.wav` 경로로 직접 읽고, 알 수 없으면 종류별 기본으로 폴백한다. 알림 소리 끄기 설정은 없다(mac 도 `mute` 만) | S | 단위(이름→별칭 표)·실기(소리, 자체 격차 #21) |
| C-220 | 있음 | `--duration` notify.rs:85 (0 이하·NaN 은 기본 10) | - | - | 단위(notify.rs:401) |
| C-221 | 없음 | `--activate` 는 알 수 없는 키라 무시된다(notify.rs 의 `_ => {}`, :96). hook 도 보드가 떠 있는지 보지 않고 패널을 띄운다(core/notify.rs 에 실행 중 확인 없음) | `--activate <표지>` 를 받아 보드(단일 실행 이름 있는 뮤텍스)가 떠 있을 때만 패널을 띄우고 아니면 창 없이 끝낸다. 동작을 mac 과 맞출지(보드를 끄면 알림이 사라진다)는 제품 결정이 필요하다 | S | 단위(인자 해석·보드 없음 → 종료) |
| C-222 | 있음 | `--session` notify.rs:86, 클릭 `click_args` notify.rs:296 (`--action focus <sid>`, 없으면 `--show`) | - | - | 단위(notify.rs:407-415) |
| C-223 | 있음 | `--position` notify.rs:87 (다섯 자리 + `center`, 모르면 center), 슬롯 `%TEMP%\claude-notifier-slots` notify.rs:105-128, `place` :249·257. `notify-position` 파일 core/notify.rs:192 | - | - | 단위(notify.rs:401·448 슬롯)·실기(둘째 모니터 미확인, 자체 격차 #18·#20) |
| C-224 | 있음 | `claude-board-hook.exe install-hooks`/`uninstall-hooks` crates/hook/src/main.rs:43-45, 백업·HOOKS 표 core/hooks.rs:206-217 | python3 스크립트 대신 hook exe(설계 차이) | - | 단위(hooks.rs:265-293) |
| C-225 | 있음 | `claude-board-hook.exe state <event>` main.rs:35-38, `state::run`, 제목 아이콘 core/state.rs:385-392(콘솔이 있는 세션만, tty 대신 콘솔) | `ps`·tty·fcntl 은 이식불가이고 프로세스 조회·파일 잠금·콘솔 제목이 대체 | - | 단위(state.rs)·실기(실제 hook 분류는 자체 격차 #16) |
| C-226 | 있음 | `claude-board-hook.exe notify <stop\|notification>` main.rs:39-42 (`run_notify` → `spawn::detached`) | claude-notifier 바이너리 대신 `ClaudeBoard.exe --notify` | - | 단위(main.rs 시험) |
| C-227 | 있음 | `claude-board-hook.exe tui` main.rs:46, 키 q·t crates/hook/src/tui.rs:431-432, 테마 파일 `board-theme` (tui.rs:357). 이름이 `claude-board-tui` 가 아니라 `claude-board-hook.exe tui` 다 | termios·cbreak 는 이식불가이고 crossterm 이 대체. PATH 에 `claude-board-tui` 별칭이 없는 것은 자체 격차 #4(autopilot)와 같은 꼴 | - | 단위·실기(콘솔 대체 화면) |
| C-228 | 있음 | 트레이 메뉴 "세션 보드 보기" tray.rs:51 → `window::show`. 단축키 `showBoard` 는 없다(C-242) | NSMenu 는 이식불가이고 트레이가 대체. 창에는 메뉴 막대가 없다 | - | 실기(트레이 이벤트 미확인, 자체 격차 #21) |
| C-229 | 있음 | 트레이 체크 항목 "항상 위에 고정" tray.rs:45·94-97 + 단축키 `pin`(actions.ts:35, 기본 키 없음) | - | - | 단위(tray 상태)·실기 |
| C-230 | 있음 | 트레이 "설정…" tray.rs:54 + 고정 키 Ctrl+, (`SETTINGS_KEY`, actions.ts:27, SPEC §5.14.1) | ⌘, 는 Ctrl+, 로 | - | 단위(dispatch.test.ts)·화면(G11) |
| C-231 | 있음 | 트레이 "업데이트 확인…" tray.rs:55 → `updater::check(&board, true)`, 설정 > 업데이트 | - | - | 단위(updater)·실기(실제 릴리스 확인) |
| C-232 | 있음 | 종료: 트레이 "종료" tray.rs:57 → `shutdown::quit`(도는 세션 확인, shutdown.rs:234). 가리기: 창 X 단추 = 숨기기(`hide_board` board.rs:854, SPEC §5.10) | ⌘H(앱 가리기)는 macOS 전용이라 이식불가. 대체는 제목 막대 X(숨기기)·최소화 | - | 단위(shutdown.rs)·실기 |
| C-233 | 이식불가 | 사유: NSText 응답자 체인 위의 표준 편집 메뉴(⌘Z 등)는 macOS 전용. Windows 에는 메뉴 막대가 없다 | 대체: WebView2 입력칸의 기본 편집 키(Ctrl+Z·X·C·V·A)를 그대로 쓰고 단축키 거절 목록 `RESERVED` 가 이 키를 지킨다(SPEC §5.14.3). 터미널 안 복사·붙여넣기는 이 행 범위 밖(내장 터미널 행) | - | - |
| C-234 | 있음 | 창 닫기(=숨기기)·최소화는 제목 막대 단추(`hide_board`·`minimize_board`, board.rs:854-866, TitleBar.svelte). 키(⌘W·⌘M)에 대응하는 Windows 키는 두지 않았다 | Ctrl+W 는 셸 단어 지우기라 가로채지 않는 것이 맞다. 최소화 키가 필요하면 `Win+↓` 을 쓴다 | - | 실기 |
| C-235 | 부분 | 동작 있음: `snap_right`(board.rs:849, `boardSide` 쪽에 붙임)와 제목 막대 단추(TitleBar.svelte:24). 단추 안내 글자가 "화면 오른쪽에 붙이기" 로 고정이라 `boardSide` 가 왼쪽이어도 안 바뀐다 | 안내 글자를 `side` 에 따라 "오른쪽/왼쪽"으로 바꾼다(TitleBar.svelte 가 `side` 를 이미 받는다) | S | 단위(글자 선택 함수)·화면 |
| C-236 | 있음 | 메뉴는 없고 같은 동작이 키로 있다: 탭 1~9·이전/다음 탭·이전/다음 경로(actions.ts:38-44, run.ts:19-28, SPEC §5.14.3). 탭 줄 클릭도 있음 | NSMenu 는 이식불가이고 키·탭 줄이 대체 | - | 단위(dispatch.test.ts) |
| C-237 | 없음 | 화면 나누기 GUI 없음. `SplitNode` 와 `split.ts` 의 `leaves`·`replaceLeaf`·`removeLeaf`·`clampRatio` 만 있고 탭마다 잎 하나만 그린다(SPEC §11.7, 자체 격차 #1) | 트리를 그리는 `PaneTree.svelte`(경계 끌기·잎마다 xterm), 새 화면 만들기·닫기, 저장·복원(`SavedNode` 는 이미 있다)을 만든다. 메뉴 막대가 없으므로 탭 줄 오른쪽 클릭 메뉴와 단축키(C-265~C-278)로 낸다 | L | 단위(split.ts 확장)·화면·실기(실제 claude 크기 장벽) |
| C-238 | 없음 | 글자 크기 메뉴·동작 없음(C-126·C-137) | 위 두 행의 설정을 만든 뒤 설정 > 터미널·보드 의 입력 칸과 단축키(C-279~C-286)로 낸다. 메뉴 막대 없음 | S | 단위(단계 규칙)·화면 |
| C-239 | 있음 | 트레이 아이콘 tray.rs(툴팁 "승인 대기 n · 작업 중 n", 주황·파랑 점 아이콘, 왼쪽 클릭 = 보드 열기·닫기), SPEC §5.10 | NSStatusItem 글자 대신 툴팁·점 아이콘. 트레이 이벤트는 실기 미확인(자체 격차 #21) | - | 단위(tooltip·icon_for)·실기 미확인 |
| C-240 | 부분 | 세션 줄 메뉴: 일시중지·세션 재개·세션 다시 열기·보드로 옮기기·세션 중단(`sessionActions.ts:21-56`). "세션 id 복사" 항목이 없다(복사 호출 없음) | 항목 "세션 id 복사"(`navigator.clipboard.writeText`)를 `sessionActions.ts` 에 더한다 | S | 단위(sessionActions.test.ts)·화면 |
| C-241 | 있음 | 계정 칩 메뉴 AccountChip.svelte(저장한 계정 고르기·"저장한 계정 지우기" :54), 계정 추가는 설정 > 계정(SPEC §5.14.6) | - | - | 단위·화면(G11)·실기(실제 계정 전환 미확인, 자체 격차 #10) |

### 단축키 45종 (C-242 ~ C-286)

Windows 의 바꿀 수 있는 동작 표는 `app/src/lib/shortcuts/actions.ts:32-45` 에 20개다(`snap`·`terminal`·`pin`·`newSession`·`rename`·`tab1`~`tab9`·`prevTab`·`nextTab`·`prevTab2`·`nextTab2`·`prevWorkspace`·`nextWorkspace`). 실행은 `run.ts:13-28`. 전역(앱 밖에서도 듣는) 동작은 `snap`·`terminal` 둘이고 `hotkeys.rs` 가 등록한다(SPEC §5.14.3). 표에 없는 id 는 `set_shortcut` 이 저장은 하되 실행할 곳이 없다.
키 기본값은 ⌘ 대신 Ctrl, ⌃⌥ 대신 Ctrl+Alt 로 옮겼다. 한국어 키보드에서는 왼쪽 Ctrl+Alt 로 누르고, AltGr 은 `dispatch` 가 가로채지 않는다. 새 동작을 더할 때는 `actions.ts` 표와 `run.ts` `ACTIONS` 두 곳과 설정 > 단축키 줄(표에서 자동으로 나온다)만 고치면 되고 저장 모양은 그대로다.

| ID | 상태 | 근거 (Windows 키) | Windows 방식 (부분·없음) | 크기 | 시험 |
|---|---|---|---|---|---|
| C-242 | 없음 | 동작 id `showBoard` 없음. 같은 일은 트레이 "세션 보드 보기"(tray.rs:51)만 있다 | `showBoard` 를 표에 더하고 실행은 `window::show(focus)` + 활성 터미널에서 포커스를 빼 보드 칸으로 옮긴다(M-537: 터미널에 포커스가 있어도 보드 보기). 기본 키 제안 Ctrl+0 이 아니라 겹침 적은 Ctrl+Alt+0 (Ctrl+0 은 글자 원래 크기용으로 둘 수 있다) | S | 단위(dispatch.test.ts 표 행)·화면 |
| C-243 | 있음 | `pin` actions.ts:35, run.ts:16. 기본 키는 mac ⌘P 와 달리 없음(사용자 지정). Ctrl+P 는 셸 이전 기록이라 비워 둔 것 | - | - | 단위·화면(G11) |
| C-244 | 있음 | `snap` Ctrl+Alt+B 전역, actions.ts:33, hotkeys.rs | - | - | 단위(hotkeys::tests)·실기(다른 창 포커스는 미확인, 자체 격차 #13) |
| C-245 | 있음 | `terminal` Ctrl+Alt+T 전역, actions.ts:34, hotkeys.rs | - | - | 단위·실기(JetBrains 충돌·AltGr, 자체 격차 #13) |
| C-246 | 있음 | `newSession` Ctrl+T, actions.ts:36 | - | - | 단위·화면(G11 행 8) |
| C-247 | 있음 | `rename` Ctrl+Shift+R, actions.ts:37 | - | - | 단위 |
| C-248 | 있음 | `tab1` Ctrl+Alt+1, actions.ts:38 | - | - | 단위(dispatch.test.ts) |
| C-249 | 있음 | `tab2` Ctrl+Alt+2, actions.ts:38 | - | - | 단위 |
| C-250 | 있음 | `tab3` Ctrl+Alt+3, actions.ts:38 | - | - | 단위 |
| C-251 | 있음 | `tab4` Ctrl+Alt+4, actions.ts:38 | - | - | 단위 |
| C-252 | 있음 | `tab5` Ctrl+Alt+5, actions.ts:38 | - | - | 단위 |
| C-253 | 있음 | `tab6` Ctrl+Alt+6, actions.ts:38 | - | - | 단위 |
| C-254 | 있음 | `tab7` Ctrl+Alt+7, actions.ts:38 | - | - | 단위 |
| C-255 | 있음 | `tab8` Ctrl+Alt+8, actions.ts:38 | - | - | 단위 |
| C-256 | 있음 | `tab9` Ctrl+Alt+9, actions.ts:38 | - | - | 단위 |
| C-257 | 있음 | `prevTab` Ctrl+Alt+←, actions.ts:39 | - | - | 단위 |
| C-258 | 있음 | `nextTab` Ctrl+Alt+→, actions.ts:40 | - | - | 단위 |
| C-259 | 있음 | `prevTab2` Ctrl+Shift+Tab, actions.ts:41 (mac 은 ⇧⌘[ — Windows Terminal 키로 바꿨다) | - | - | 단위 |
| C-260 | 있음 | `nextTab2` Ctrl+Tab, actions.ts:42 (mac 은 ⇧⌘]) | - | - | 단위 |
| C-261 | 부분 | 같은 효과는 있다(Ctrl+Shift+Tab 이 `prevTab2`, actions.ts:41). 별도 id `prevTab3` 은 없다. mac 은 Ghostty 의 ⌃⇧⇥ 를 세 번째 보조로 따로 둔 것이라 Windows 에서는 `prevTab2` 와 키가 같아져 보조 하나로 합쳐졌다 | 제품 결정: 합친 채 두는 것이 맞다(같은 키 두 동작은 충돌 표시만 만든다). 맞추려면 id 만 더하고 기본 키 없음(비움)으로 | S | 단위(표 행) |
| C-262 | 부분 | 위와 같음(`nextTab3` = Ctrl+Tab 은 `nextTab2`) | 위와 같음 | S | 단위 |
| C-263 | 있음 | `prevWorkspace` Ctrl+Alt+↑, actions.ts:43 | - | - | 단위 |
| C-264 | 있음 | `nextWorkspace` Ctrl+Alt+↓, actions.ts:44 | - | - | 단위 |
| C-265 | 없음 | `splitRight` 없음(화면 나누기 GUI 없음, C-237) | 표에 더하고 `hub.splitSurface(right)` 실행. 기본 키 제안 Alt+Shift+= (Windows Terminal 과 같음, actions.ts 주석). 새 화면은 지금 화면 셸이 있는 폴더에서 연다. C-237 선행 | S | 단위(split.ts 확장)·화면 |
| C-266 | 없음 | `splitDown` 없음 | 위와 같음. 기본 키 제안 Alt+Shift+- | S | 단위·화면 |
| C-267 | 없음 | `prevSurface` 없음 | 탭 안 화면 순서(트리 `leaves` 순)로 이전 화면. 기본 키 제안 Ctrl+Alt+[ 또는 지정 없음. C-237 선행 | S | 단위(leaves 순환) |
| C-268 | 없음 | `nextSurface` 없음 | 위와 같음 | S | 단위 |
| C-269 | 없음 | `focusUp` 없음 | 화면 사각형 좌표로 위쪽 이웃을 고르는 순수 함수(`neighbor(root, rects, dir)`)를 새로 만든다(이 행이 알고리즘 몫). 기본 키 제안 Alt+↑ — 단 Alt+방향키는 셸·claude 의 단어 이동과 겹치므로 설정 > 단축키 충돌 표시와 실기 확인 필요 | M | 단위(방향별 이웃 표 시험)·실기(키 겹침) |
| C-270 | 없음 | `focusDown` 없음 | C-269 의 함수를 쓴다. Alt+↓ | S | 단위 |
| C-271 | 없음 | `focusLeft` 없음 | 위와 같음. Alt+← | S | 단위 |
| C-272 | 없음 | `focusRight` 없음 | 위와 같음. Alt+→ | S | 단위 |
| C-273 | 없음 | `resizeUp` 없음. `clampRatio`(split.ts:34)만 있다 | 가장 가까운 가로 경계의 `ratio` 를 고정 폭(예 5%)만큼 옮기고 `MIN_PANE_PX` 로 자르는 순수 함수를 만든다(이 행이 알고리즘 몫). 기본 키 제안 Alt+Shift+↑ | M | 단위(비율·최소 폭 경계)·화면(크기 바꾸기 장벽과 함께) |
| C-274 | 없음 | `resizeDown` 없음 | C-273 의 함수. Alt+Shift+↓ | S | 단위 |
| C-275 | 없음 | `resizeLeft` 없음 | 위와 같음. Alt+Shift+← | S | 단위 |
| C-276 | 없음 | `resizeRight` 없음 | 위와 같음. Alt+Shift+→ | S | 단위 |
| C-277 | 없음 | `equalize` 없음 | 트리의 모든 `ratio` 를 잎 수에 비례한 값으로 바꾸는 순수 함수. 키 지정 없음(mac 은 ⌘⌃=) | S | 단위 |
| C-278 | 없음 | `zoom` 없음 | 활성 화면만 크게 보이고 나머지는 숨기는 `zoomed` 상태(저장 안 함)와 다시 누르면 복원. 기본 키 제안 Ctrl+Shift+Enter 는 claude 입력 줄바꿈(Shift+Enter)과 겹칠 수 있어 Ctrl+Alt+Enter 쪽이 안전 | M | 단위(복원 규칙)·화면 |
| C-279 | 없음 | `terminalBigger` 없음(글자 크기 설정 없음, C-137) | 표에 더하고 `terminalFontSize` 를 1pt 올린다. 기본 키 제안 Ctrl+Shift+= (mac ⌘⇧= 의 짝). C-137 선행 | S | 단위(1pt·8~40 자르기) |
| C-280 | 없음 | `terminalBigger2` 없음 | 보조 키. 기본 Ctrl+= (Windows Terminal 과 같음) | S | 단위 |
| C-281 | 없음 | `terminalSmaller` 없음 | 1pt 내림. 기본 Ctrl+- — 단 Ctrl+- 는 터미널에 0x1f 로 닿는 키라 claude 입력과 겹치는지 실기 확인 | S | 단위·실기(키 겹침) |
| C-282 | 없음 | `terminalReset` 없음 | 원래 크기(14)로. mac 기본은 키 없음이라 같게 비워 둔다. Ctrl+0 으로 둘지는 제품 결정 | S | 단위 |
| C-283 | 없음 | `boardBigger` 없음(보드 글자 크기 없음, C-126) | `boardFontScale` 을 0.1 올린다(최대 1.5). 기본 키 제안 Ctrl+Alt+Shift+= . C-126 선행 | S | 단위(0.1 단계·0.8~1.5) |
| C-284 | 없음 | `boardBigger2` 없음 | 보조 키 Ctrl+Alt+= | S | 단위 |
| C-285 | 없음 | `boardSmaller` 없음 | 0.1 내림. Ctrl+Alt+- | S | 단위 |
| C-286 | 없음 | `boardReset` 없음 | 1.0 으로. 기본 키 제안 Ctrl+Alt+0 (C-242 와 겹치므로 둘 중 하나는 다른 키) | S | 단위 |

## 집계

센 명령: `grep -c -E '^\| C-[0-9]+ \|' matrix-s4.md`(행 수 129) 와 상태·크기 열을 `awk -F'|'` 로 센 값이다.

| 상태 | 행 수 |
|---|---|
| 있음 | 74 |
| 부분 | 6 |
| 없음 | 46 |
| 이식불가 | 3 (C-166·C-167 WebKit 시험 장치, C-233 표준 편집 메뉴) |
| 합계 | 129 |

격차(부분 + 없음) 52행의 크기: L 4 · M 10 · S 38.

핵심 판독:
- 단축키 45종: 있음 20(표에 든 동작 전부, 전역 둘 포함), 부분 2(C-261·C-262: 같은 키 효과는 `prevTab2`·`nextTab2` 가 이미 낸다), 없음 23(`showBoard` 1 · 화면 나누기 14 · 글자 크기 8). 화면 나누기 14개는 화면 나누기 GUI(C-237)가, 글자 크기 8개는 C-126·C-137 이 선행이다.
- `--action` 7종: pause·resume·stop·reopen·focus 5종은 있음(board.rs:876 허용 목록), `quit`·`autopilot-open`·`autopilot-merge` 3종은 없음.
- 분산 알림 2종(show·action)은 단일 실행 플러그인의 명령줄 전달로 이미 대체돼 있다(board.rs:1001).
- UserDefaults 47키: 대응 설정 있음 28(보드·터미널 키 대부분), 없음 17(boardFontScale·usageOffline·terminalFontSize·terminalTheme·terminalAnimation 5 + 자율주행 12), 이식불가 2.

### 격차 목록 (크기순 — L → M → S)

L (4)
- C-154 자율주행 중 화면(`autopilotView`)
- C-214 합치기·승격 시트 열기(`--action autopilot-merge`)
- C-215 `claude-autopilot` 서브명령 17종 빠짐(A10 행이 소유)
- C-237 화면 나누기 GUI(메뉴 항목)

M (10)
- C-126 보드 글자 배율(`boardFontScale`)
- C-137 터미널 글자 크기(`terminalFontSize`)
- C-138 터미널 테마(`terminalTheme`)
- C-139 터미널 펼치기·접기 애니메이션(`terminalAnimation`)
- C-157 자율주행 끝 알림 기준 시각(`autopilotEndSeeded`, 끝 알림 자체)
- C-212 `--action quit`(설치·제거·업데이트가 정상 종료를 청하게)
- C-213 `--action autopilot-open`
- C-269 `focusUp`(화면 이웃 고르기 알고리즘)
- C-273 `resizeUp`(경계 옮기기 알고리즘)
- C-278 `zoom`(화면 하나 크게)

S (38)
- 부분 6: C-219(`--sound` 이름), C-235(붙이기 안내 글자가 보드 위치를 안 따름), C-240(세션 id 복사 항목), C-261·C-262(보조 탭 키 id)
- 설정·시험 게이트 12: C-135 · C-155 · C-156 · C-158 · C-159 · C-160 · C-161 · C-162 · C-163 · C-164 · C-165 · C-221(`--activate`)
- 동작 id 추가 20: C-242 `showBoard` · C-265~C-268 · C-270~C-272 · C-274~C-277 · C-279~C-286 (선행이 있는 것은 C-237·C-126·C-137)
- C-238 글자 크기 메뉴 항목

### 정직한 한계
- 확인한 것은 코드 읽기와 `grep` 뿐이다. Windows 실기·빌드·시험 실행은 하지 않았다. 있음 행의 "시험" 열은 파일이 있는지까지만 봤고 통과 여부는 보지 않았다.
- C-217(종류별 아이콘)·C-241(계정 칩 항목 전부)·C-236(탭 메뉴 대응)은 화면 코드를 다 읽지 않고 SPEC 서술과 파일 이름으로 있음 판정했다.
- 자율주행 시험 전용 키(C-159~C-165)는 각 기능이 Windows 에 없어서 "없음, 선행 기능 뒤에 S" 로 적었다. 선행 기능의 크기는 A02·A04·A10 행이 소유한다.
- 단축키 기본 키 제안(Alt+방향키 등)은 판단이고 측정한 것이 아니다. 셸·claude 입력과 겹치는지는 실기 확인이 필요하다.
- 크기(S·M·L)는 코드를 읽고 어림한 값이다(실제 코딩 시간을 잰 것이 아니다).

