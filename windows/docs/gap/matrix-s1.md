# Windows 격차 행렬: 조각 1 (보드·카드 · 세션 메뉴 · 창 크기 · 알림 패널 · 계정·사용량 · 업데이트 · 설치·제거)

입력은 `windows/docs/gap/mac-user-features.md` 의 M-001~M-041, M-060~M-066, M-100~M-109, M-150~M-157, M-200~M-210, M-250~M-257, M-300~M-306 이다.
상태: 있음 = Windows 가 같은 일을 한다(코드 `파일:줄` 또는 SPEC 절을 인용) / 부분 = 일부만 같다 / 없음 / 이식불가 = macOS 기술에만 묶임, Windows 대체를 함께 적는다.
크기(일꾼 단위): S ≤ 20분(코딩+시험) · M ≈ 2 단위 · L ≈ 4 단위 이상. 시험: unit(`cargo test`·`node --test`) · real(실제 프로세스·실기) · GUI(`windows/ci/gui`).
SPEC = `windows/docs/SPEC.md`. 있음 행의 "미확인" 표기는 `win-self-declared-gaps.md` 번호다. 있음 행에는 구현 방법·크기·시험 칸을 `-` 로 둔다.
경로는 `windows/` 기준이다: app = `windows/app/src/lib`, tauri = `windows/app/src-tauri/src`, core = `windows/crates/core/src`, hook = `windows/crates/hook/src`.

## 보드·카드 (M-001~M-041)

| ID | 상태 | 근거 | 구현 방법 | 크기 | 시험 |
|---|---|---|---|---|---|
| M-001 | 있음 | tauri/store.rs 그룹은 `project_dir`(없으면 cwd) 별(SPEC §5.1 L304), 시험 `groups_by_project_dir` store.rs:817 | - | - | - |
| M-002 | 있음 | SPEC §5.1 L304 rank(waiting 0, working 1, paused·idle 2, ended 3), §7 L897 | - | - | - |
| M-003 | 있음 | SPEC §7 L894 상태 칩(누르면 그 상태만, 다시 누르면 모두), app/board/Header.svelte | - | - | - |
| M-004 | 있음 | SPEC §7 L897 세션 줄(경과·모델·effort·컨텍스트·승인 대기 ✋ 메시지), app/board/SessionRow.svelte·ModelLabel.svelte·ContextLabel.svelte | - | - | - |
| M-005 | 있음 | SPEC §5.12.7 L570 위치 칩 표(`CB`·`CB -p`·`$ claude -p`·`$ claude --bg`·앱 이름), app/board/PlaceChip.svelte·placeChip.ts. 실제 `--bg` 프로세스 모양은 미확인(#16) | - | - | - |
| M-006 | 있음 | app/board/KindSection.svelte, 설정 키 `kindCollapsed`(SPEC §5.9 L412) | - | - | - |
| M-007 | 있음 | SPEC §7 L898 이름 라벨(24 코드포인트 줄임·힌트), U3 행, app/board/NameLabel.svelte. pid 없는 세션의 백그라운드 셸 수는 못 셈(#6) | - | - | - |
| M-008 | 있음 | SPEC §7 L897(Opus·Sonnet·Haiku·Fable 색, effort 5칸), §5.2, app/board/ModelLabel.svelte | - | - | - |
| M-009 | 있음 | SPEC §5.1 L298(시작 hook 을 못 본 서브에이전트 숨김), tauri/store.rs `parse_subs`:100, 시험 `subagents_without_start_record_are_hidden` store.rs:722, app/board/SubagentRow.svelte | - | - | - |
| M-010 | 부분 | app/board/SubagentRow.svelte:24 가 `StateIcon` 을 그대로 쓴다. 작업 중이면 도는 호 애니메이션(StateIcon.svelte:13-15). mac 3.2.1 은 서브에이전트 줄에 멈춘 아이콘 | app `StateIcon.svelte` 에 `still` 속성을 더하고 SubagentRow 가 `working` 일 때 멈춘 진행 중 아이콘(점 셋 든 원, `Icon.svelte` 에 SVG 추가)을 쓴다(UI 만) | S | GUI(ci/gui 스크린샷으로 서브에이전트 줄 정적 확인) + 보드 CPU 비교 |
| M-011 | 있음 | SPEC §7 L896·L897 ⓧ·"종료된 세션 n개"·휴지통, §5.1 L293 ended 2일 지나면 파일 삭제 | - | - | - |
| M-012 | 있음 | SPEC §5.1 L307, tauri/store.rs `fold_quiet`:397, 시험 `sorting_pins_hidden_and_folding` store.rs:773 | - | - | - |
| M-013 | 있음 | SPEC §7 L891(도는 호·파문·Shimmer), L896(접히면 "<상태> · <하는 일>" +n, 대표 세션 상태 아이콘), app/board/GroupCard.svelte·StateIcon.svelte | - | - | - |
| M-014 | 있음 | app/routes/+page.svelte:332 "아래에 경로 n개 더[ · 승인 대기 있음]", SPEC §7 L900 | - | - | - |
| M-015 | 있음 | app/board/Header.svelte:21·116(모두 접기 = 카드 접고 한도 간략), SPEC §7 L894(full 에서만) | - | - | - |
| M-016 | 있음 | tauri/settings.rs 키 `pinnedGroups`·`collapsed`(SPEC §5.9 L412), 그룹 id = 프로젝트 폴더 | - | - | - |
| M-017 | 있음 | SPEC §7 L894 버전 캡슐 + "활성 세션 n개 · Claude Code <v>", tauri/board.rs:155-187 `claude_version`(1분 캐시) | - | - | - |
| M-018 | 있음 | app/board/hint.svelte.ts·HintLayer.svelte, SPEC §7 L901(0.35초, 누르거나 스크롤하면 사라짐) | - | - | - |
| M-019 | 있음 | app/mascot/Bubble.svelte·quips.ts(`foremanQuips` 그대로, quips.ts:58 의 30분 규칙), SPEC §7.1 | - | - | - |
| M-020 | 있음 | app/mascot/mascots.ts·settings/MascotGrid.svelte, 설정 키 `mascot`(기본 tralalero), SPEC §7.1·§5.14.2 | - | - | - |
| M-021 | 있음 | SPEC §7.1(mini 0.75배), §7 L892(mini 맨 위 캐릭터 줄), app/board/MiniBoard.svelte | - | - | - |
| M-022 | 있음 | SPEC §5.11, app/board/EdgeDock.svelte: Windows Terminal·PowerShell 7·Windows PowerShell·cmd·Git Bash·WSL 로 목록이 다를 뿐 같은 기능(설치 여부·실행 중 점·힌트). Orca 항목 없음은 Windows 에 해당 없음 | - | - | - |
| M-023 | 부분 | tauri/usage.rs:160 `let five = obj(j.get("five_hour"))?;` 가 five_hour 가 null 이면 응답 전체를 실패로 처리한다. mac Sources/BoardRules/Usage.swift:37 은 5시간 칸만 뺀다. 상세·간략 전환(`usageCompact`)과 모델별 주간 한도는 있음(SPEC §5.4) | tauri `usage.rs` `parse` 에서 `five` 를 `Option` 으로 바꿔 있을 때만 "5시간" 항목을 넣는다(규칙은 순수 함수 `parse` 한 곳). 같은 처리가 crates/autopilot/src/rules/stopline.rs:35 에는 이미 있다 | S | unit(`usage::tests` 에 five_hour null·키 없음·객체 아님 3종 + 주간만 있는 응답, 빈 응답은 여전히 None) |
| M-024 | 있음 | SPEC §5.4 L324-326(미래 시각·깨진 캐시는 즉시 새로 받기, 푼 한도 없는 응답은 기존 표시 유지, 같은 이름 모델별 `-2`), 캐시 위치 tauri/board.rs:92 `%TEMP%\.claude-usage-cache.json`. 상태줄 스크립트는 저장소 밖이라 같은 경로를 쓰는지 미확인 | - | - | - |
| M-025 | 있음 | SPEC §5.5 L334(비지 않은 조각만 빈칸으로 이어 `5x`·`Max 5x`·`Pro`) | - | - | - |
| M-026 | 있음 | SPEC §3.6 1(승인 계열만 알림·상태, `idle_prompt` 등 제외), L228, §3.2 1 | - | - | - |
| M-027 | 있음 | SPEC §3.9(Esc 중단·status 로 상태 덮기, core/claude_live.rs), L1 행, 알림 요약·TUI·보드가 같은 `live_state` 사용 | - | - | - |
| M-028 | 있음 | core/state.rs:343 주석(서브에이전트가 물은 승인 알림은 되돌릴 상태를 지우지 않음), SPEC §3.2·H2. 복귀 단위 시험의 정확한 이름은 확인하지 못했다 | - | - | - |
| M-029 | 있음 | SPEC §5.1 L291-292(pid 없는 세션은 `~/.claude/sessions/*.json` 의 pid 로 종료 판정), 시험 `pidless_judged_by_claude_session_file` store.rs:852 | - | - | - |
| M-030 | 없음 | windows 전체에서 `continued-in` 0건. mac 은 Sources/ClaudeBoard/BoardData.swift:97-130 `HandoffReader`(대화 기록 꼬리의 `{"type":"continued-in","continuedInSessionId"}`)로 원래 세션을 숨기고 개수에서 뺀다 | core `claude_live.rs` 옆에 순수 함수 `handed_off_to(tail) -> Option<(id, at)>`(256KB 꼬리, 따옴표까지 넣어 `"continued-in"` 찾기, 뒤에 대화 줄이 있으면 다시 이어 쓴 것) 추가. tauri `readers.rs` 가 mtime 캐시로 읽고 `store.rs reload` 가 그 세션을 목록·상태별 개수·트레이 개수·`notify` 요약(core `notify.rs session_summary`)에서 뺀다. 보드 탭 세션은 탭 상태 점이 이어받은 세션 상태를 보이게 `terms/pairing.rs` 에 id 치환 | M | unit(가짜 대화 기록 4종: 넘김만·넘긴 뒤 이어 씀·글 속 문자열·잘린 첫 줄) + real(실제 Claude Code `/bg` 한 번, mac 2.1.312 실측이라 Windows 도 같은 줄이 남는지 확인) |
| M-031 | 있음 | tauri/store.rs `display_path`:74(홈만 `~`), SPEC §5.1 L295(세션 id 는 파일 이름으로 대신) | - | - | - |
| M-032 | 부분 | app/mascot/clock.svelte.ts:1-26 은 캐릭터 공유 시계를 초당 30번으로 묶고 `document.hidden` 이면 멈춘다. SPEC §7 L891 은 창이 가려지면 애니메이션 멈춤. "작업 중·승인 대기가 없으면 초당 5번" 낮춤과 "경과 시간만 바뀐 줄은 재측정 안 함"(Fit.svelte 의 측정용 사본)은 코드·SPEC 에서 찾지 못했다 | app `mascot/clock.svelte.ts` 가 보드 상태 개수를 받아 working·waiting 이 0 이면 5fps 로 낮춘다(순수 함수 `frameInterval(counts)`). `Fit.svelte` 는 경과 시간 글자만 바뀐 줄의 측정을 건너뛴다 | S | unit(`frameInterval`) + real(보드 유휴 CPU 점유를 `Get-Process` 로 30초 표본, 변경 전후 비교) |
| M-033 | 이식불가 | mac 의 `acceptsFirstMouse` 는 AppKit 창 동작이다. Windows 에는 같은 설정이 없고 비활성 창의 첫 클릭은 기본적으로 앱에 전달된다(코드·SPEC 에서 확인하지 못했고 실기 확인이 없다) | 대체: Windows 기본 동작. 구현 없음 | S | GUI(ci/gui: 다른 창을 앞에 두고 보드 단추 첫 클릭이 전달되는지) |
| M-034 | 부분 | app/board/Fit.svelte 는 ViewThatFits 식으로 단계 0~3 에서 라벨을 빼 가며 한 줄에 맞춘다(SPEC §7 L897 "3단계로 줄임"). SessionRow.svelte 에 `flex-wrap` 이 없고 `nowrap`+`ellipsis` 뿐이라 mac 3.1.0 의 "가장 좁을 때 다음 줄로 넘김"이 없다 | app `SessionRow.svelte` 마지막 단계(가장 좁음)에서 정보 라벨 묶음을 둘째 줄로 `flex-wrap` 하고 이름·제목만 `…` 로 줄인다(UI 만) | S | GUI(보드를 300 폭으로 줄여 스크린샷, ci/gui) |
| M-035 | 있음 | SPEC §5.7 L377-386 클릭 표(보드 탭=그 탭·reveal, 다른 터미널=앱 앞으로, 종료=reopen, 백그라운드=6초 안내, 끝난 백그라운드=무반응), app/board/openSession.ts·openSession.test.ts, 처음 옵션·마지막 권한 모드는 `resume_args`(§5.7 L391) | - | - | - |
| M-036 | 있음 | SPEC §5.7 L387 `focus`(콘솔 창, Windows Terminal 이면 UI Automation 으로 탭 선택). Windows Terminal 탭 고르기·창 앞으로는 미확인(#8) | - | - | - |
| M-037 | 있음 | SPEC §7.2 L934, app/board/GroupCard.svelte:118(기본 명령으로 새 탭) | - | - | - |
| M-038 | 없음 | app/board/GroupCard.svelte:84 의 머리 클릭은 `toggle` 뿐이고 `showWorkspace`(경로 고르기 함수)는 app/routes·app/board 에서 부르지 않는다. 폴더 아이콘의 터미널 표지도 없다 | app `board/GroupCard.svelte` 머리 클릭이 접고 펴면서 그 경로에 탭이 있고 터미널이 펼쳐져 있으면 `hub.showWorkspace(path)` 를 부르고(접혀 있으면 다음에 펼칠 때 그 경로: 허브에 `pendingPath`), 지금 터미널 경로의 카드 폴더 아이콘에 표지를 단다(UI + 허브 규칙) | S | unit(허브 규칙: 접힘·펼침·탭 없음 3분기) + GUI |
| M-039 | 있음 | core/state.rs:356 `limit_hit` 기록, SPEC §5.1 L304 rank(waiting→working→paused·idle→ended), 설치 가이드·README 의 급한 순서 문장, `paused` 표지(SPEC §2.2) | - | - | - |
| M-040 | 있음 | app/board/MuteSwitch.svelte, tauri/board.rs:141·629 `mute-all`, 세션별 `<sid>.mute`(SPEC §2.2, §7 L894·L897) | - | - | - |
| M-041 | 없음 | app/board/Header.svelte:121 는 자율주행 시작 단추뿐이다. `autopilotView`(모두·기본·자율주행) 설정과 필터가 없다. mac 은 Sources/ClaudeBoard/BoardViews.swift:1321·1427 | tauri `settings.rs` 에 키 `autopilotView`(`all`, `basic`, `autopilot` 셋 중 하나, 모르는 값은 `all`)\|`basic`\|`autopilot`, 모르는 값은 `all`), app `board/autopilotView.ts` 에 순수 함수 `visibleSessions(view, runs, sessions)`(자율주행 실행이 있을 때만 필터 줄을 보임), Header 아래 줄에 분절 단추. 자율주행 규칙 쪽 짝짓기는 `runsForGroup`·`orphanRuns` 를 그대로 쓴다 | S | unit(`autopilotView.test.ts` 에 3분기) + GUI(가짜 실행 파일 2개) |

## 세션 메뉴 (M-060~M-066)

| ID | 상태 | 근거 | 구현 방법 | 크기 | 시험 |
|---|---|---|---|---|---|
| M-060 | 있음 | app/board/MenuLayer.svelte·MenuList.svelte(`disabled`·구분선)·menu.svelte.ts, 이유 문구 "대기 중이라 멈출 응답이 없습니다" 시험 app/board/sessionActions.test.ts:110, SPEC §7 L897 | - | - | - |
| M-061 | 있음 | SPEC §5.7 L361-374(`drive_target` 표, 보드 탭은 `TermHub::write` 원시 바이트, 다른 콘솔은 콘솔 입력), tauri/drive.rs. 실제 Claude Code 에서는 미확인(#7) | - | - | - |
| M-062 | 있음 | SPEC §5.7 L374 `resume_plan`·`CARRY_ON_PROMPT`, 키를 못 넣으면 새로 열지 않고 알림 | - | - | - |
| M-063 | 있음 | SPEC §5.7 L375(확인 → 다시 읽기 → 표지 삭제 → Esc·/exit·Enter, 실패 시 claude pid 종료, `still_same_session` 생성 시각 확인) | - | - | - |
| M-064 | 있음 | SPEC §5.12.12 L651, app/board/moveToBoard.ts·moveToBoard.test.ts. Windows Terminal 안의 세션·`/exit` 가 막히는 경우는 미확인(#18) | - | - | - |
| M-065 | 있음 | app/board/sessionActions.ts:34-41("세션 재개 (이어서 진행)"·"세션 다시 열기"), 도는 백그라운드 세션은 … 메뉴 없음(SPEC §7 L897) | - | - | - |
| M-066 | 있음 | SPEC §5.7 L396-397, tauri/session_action.rs `SessionAction::parse`(pause·resume·stop·reopen·focus + Windows 전용 activate) | - | - | - |

## 창 크기·미니·투명도 (M-100~M-109)

| ID | 상태 | 근거 | 구현 방법 | 크기 | 시험 |
|---|---|---|---|---|---|
| M-100 | 부분 | 단계 로직은 있다(SPEC §7 L892, app/board/store.svelte.ts `Tier`). 최소 크기가 다르다: tauri/window.rs:22-23 `MINI_WIDTH 300`·`MINI_MIN_HEIGHT 144` 이고 mac 은 300×110. 144 가 Windows 제목 막대 높이를 반영한 의도인지는 문서에 없다 | tauri `window.rs` 의 `MINI_MIN_HEIGHT` 와 `tauri.windows.conf.json` 의 `minHeight` 를 110 으로 낮출 수 있는지 미니 줄 1개가 잘리지 않는지 실측해 정한다(결정은 사용자). 값만 바꾸는 일 | S | unit(`window::tests` 프레임 시험) + GUI(미니 최소 크기 스크린샷) |
| M-101 | 있음 | SPEC §7 L892(medium: 한도 한 줄, 카드 접힌 한 줄, 눌러서 그 카드만 펼침·저장 접기 상태는 그대로) | - | - | - |
| M-102 | 있음 | SPEC §7 L892, app/board/MiniBoard.svelte, 줄 클릭은 §5.7 클릭 표 | - | - | - |
| M-103 | 있음 | SPEC §7 L893·§5.10 L439(보드 쪽 모서리 기준 폭 300, 높이 = 144 + (min(max(그룹,2),6)−2)×26), tauri/window.rs:163, `miniFromExpanded`, ⤢ 복원 | - | - | - |
| M-104 | 있음 | SPEC §5.10 L428-429, app/board/opacity.ts `boardOpaque`·opacity.test.ts, OpacitySlider.svelte(최소 30%). 모니터 여럿·배율 차이는 미확인(#20) | - | - | - |
| M-105 | 있음 | SPEC §5.10 L425-427 `on_top(pinned, 펼침, 덮음)`, tauri/window.rs `covers_work_area`·`refresh_on_top` | - | - | - |
| M-106 | 있음 | SPEC §5.10 L430, tauri/hotkeys.rs(기본 Ctrl+Alt+B, 설정 > 단축키에서 변경) | - | - | - |
| M-107 | 없음 | SPEC §11.7 L1348 "보드 글자 크기 배율: 없음". mac 은 Sources/ClaudeBoard/BoardFontScale.swift | tauri `settings.rs` 에 `boardFontScale`(0.8~1.5, 0.1 단위, 기본 1.0). core 가 아니라 app 규칙 `board/fontScale.ts`(clamp·단계 순수 함수), 보드 칸 루트에 CSS 변수 `--board-scale` 로 `zoom` 적용(제목 막대 단추·알림 패널은 제외), 탭 줄·새 세션 창 글자도 함께. 단축키 3개(크게·작게·원래)는 app/shortcuts/actions.ts 에 항목 추가, 바뀌면 보드 아래에 비율을 잠깐 표시 | M | unit(clamp·단계·모르는 값 `node --test`) + GUI(150% 에서 미니·전체 레이아웃 깨짐) |
| M-108 | 있음 | tauri/tray.rs:121-122(툴팁 "Claude Board — 승인 대기 n · 작업 중 n" + 점 붙은 아이콘 `icon_for`), SPEC §5.10 L440. 숫자 글자 대신 툴팁·점으로 표시. 트레이 이벤트는 미확인(#21) | - | - | - |
| M-109 | 있음 | tauri/tray.rs `icon_for(counts)`(승인 대기 주황 점·작업 중 파란 점), `windows/app/src-tauri/icons/`, SPEC §5.10 L440 | - | - | - |

## 알림 패널 (M-150~M-157)

| ID | 상태 | 근거 | 구현 방법 | 크기 | 시험 |
|---|---|---|---|---|---|
| M-150 | 있음 | SPEC §4 L278(`WS_EX_NOACTIVATE`·`SW_SHOWNOACTIVATE`, 포그라운드 창이 같음 §11.1 실기), L280 상태별 개수 | - | - | - |
| M-151 | 있음 | SPEC §3.6 L230-231(`last_assistant_message`·첫 문장 `first_sentence`), §4 L280 | - | - | - |
| M-152 | 있음 | SPEC §4 L282(10초, 마우스 올리면 멈춤, 누르면 `--action focus <세션 id>` 또는 `--show`), §5.12.12 | - | - | - |
| M-153 | 있음 | SPEC §4 L279·§3.6 5(`notify-position`), app/settings/ScreenPicker.svelte·screenPick.ts, 시험 G11 행 6. 둘째 모니터는 미확인(#18) | - | - | - |
| M-154 | 있음 | SPEC §4 L279 슬롯 파일 `%TEMP%\claude-notifier-slots\<0..4>`(`CreateNew`, 120초 넘으면 버림, `lock` 파일) | - | - | - |
| M-155 | 없음 | hook/main.rs:94-99 `run_notify` 는 보드가 떠 있는지 보지 않고 `spawn::detached` 로 패널을 띄운다. mac 3.2.8 은 보드가 꺼져 있으면 안 띄운다 | core `notify.rs prepare` 에 포트 `board_running() -> bool` 을 더하고(규칙: 꺼져 있으면 `None`), hook 어댑터가 core `proc` 의 프로세스 표로 `ClaudeBoard.exe`(인자에 `--notify` 가 없는 것) 존재를 확인해 넘긴다. TUI 만 쓰는 경우도 같다 | S | unit(가짜 포트 켬·끔 2분기, core `notify::tests`) + real(보드 종료 후 `claude-board-hook.exe notify stop` 에 패널 안 뜸) |
| M-156 | 있음 | SPEC §3.6 1(`notification_type` 이 승인 계열이 아니면 끝, `idle_prompt` 포함) | - | - | - |
| M-157 | 있음 | SPEC §4 L276·L282, §6.3(`notify_clicked`), core/notify.rs `panel_args`(`--session`) | - | - | - |

## 계정·사용량 (M-200~M-210)

| ID | 상태 | 근거 | 구현 방법 | 크기 | 시험 |
|---|---|---|---|---|---|
| M-200 | 있음 | SPEC §5.5 L336-341(`.storage-write.lock` 안에서 `.credentials.json`·`oauthAccount` 교체, 작업 중 세션 확인 창), app/board/AccountChip.svelte. 실제 계정 전환은 미확인(#10) | - | - | - |
| M-201 | 있음 | SPEC §5.14.6, tauri/account_login.rs·account_login/·login_output.rs, app/settings/groups/Account.svelte(계정 추가·인증 코드 칸·다른 브라우저에서 열기·15분). 진짜 `claude auth login`·로그인 창은 미확인(#10) | - | - | - |
| M-202 | 있음 | SPEC §5.5 L333: 토큰은 DPAPI 파일 `notifier\accounts\vault\*.bin`, 표시 정보만 `accounts.json`. 키체인 대신 DPAPI(README 비교 표) | - | - | - |
| M-203 | 있음 | SPEC §5.5 L334(`refreshTokenExpiresAt` 지나면 "다시 로그인 필요"), 설치 가이드의 안내 문장 | - | - | - |
| M-204 | 있음 | SPEC §5.5 L338·L340(지우기 확인 대화상자, 금고·목록 실패 문구, 금고 실패 시 목록에 그대로). 실제 지우기는 미확인(SPEC §11.7 L1359) | - | - | - |
| M-205 | 있음 | docs/설치 가이드.md:275-276(`/logout` 안내). 사용자 안내 글이라 코드 없음 | - | - | - |
| M-206 | 있음 | SPEC §5.6, tauri/autoswitch.rs(3초 주기·settle 40초·recent 6시간·`auto-switch.log`, PROMPT autoswitch.rs:24). 실제 이어 가기는 미확인(#7) | - | - | - |
| M-207 | 있음 | SPEC §5.6 L349-350(지금 계정 모름·전환할 계정 없음·1시간 쉬기·쓰기 잠금 30초 쉬기) | - | - | - |
| M-208 | 있음 | SPEC §5.5 L335(`accounts.json.broken-<yyyyMMdd-HHmmss>`로 옮기고 새로 씀) | - | - | - |
| M-209 | 있음 | tauri/accounts.rs:311 `LOCK_BUSY` "Claude Code 가 로그인 정보를 쓰는 중입니다. 잠시 뒤 다시 시도해 주세요" | - | - | - |
| M-210 | 있음 | app/settings/groups/boardItems.ts:6("사용 한도 간략히 보기"), Account.svelte, SPEC §5.14.2 | - | - | - |

## 업데이트 (M-250~M-257)

| ID | 상태 | 근거 | 구현 방법 | 크기 | 시험 |
|---|---|---|---|---|---|
| M-250 | 있음 | app/board/UpdateBanner.svelte:77-78(변경 내용·업데이트 단추), tauri/updater.rs:20 `CHANGELOG_URL`, SPEC §5.8 L405-406(실패 시 다시 시도, `update.log`). 미니에서 숨김 여부는 코드로 확인하지 못했다 | - | - | - |
| M-251 | 있음 | SPEC §5.8 L404(켤 때와 1시간마다, 릴리스 목록에서 `windows-v` 태그 고르기) | - | - | - |
| M-252 | 있음 | app/board/Header.svelte 의 ⟳ 단추, 트레이 "업데이트 확인…"(SPEC §5.10 L440), "최신 버전입니다 (<v>)" 4초(L405) | - | - | - |
| M-253 | 있음 | app/settings/groups/Update.svelte·updateItems.ts, 설정 키 `autoUpdateCheck`(SPEC §5.9 L415, tauri/updater.rs:171) | - | - | - |
| M-254 | 있음 | SPEC §5.8 L408·§5.12.10(작업 중·승인 대기·서브에이전트·셸 도는 세션 목록, 취소하면 업데이트 안 함, 계속하면 `.paused` 표지), tauri/shutdown.rs | - | - | - |
| M-255 | 있음 | SPEC §5.12.9 L600-617, app/terminal/restore.ts·lifecycle.svelte.ts(고른 탭은 즉시 `--resume`, 나머지는 들어갈 때) | - | - | - |
| M-256 | 없음 | packaging/install.ps1:152-155 가 `Get-Process ClaudeBoard` 를 무조건 `Stop-Process -Force` 한다. 보드 탭 셸 안에서 돌린 설치를 알아보는 표시도, 다른 터미널일 때 보드에 종료 확인을 청하는 길도 없다. mac 은 3.1.1·3.2.5 | tauri `pty/mod.rs` 환경 블록에 `CLAUDE_BOARD_TAB=1` 표시를 넣고, install.ps1 이 그 표시를 보면 Stop-Process 를 건너뛰고 파일만 바꿔 끼운다(실행 중 exe 도 이름 바꾸기는 되므로 기존 `.old-` 방식 그대로) "닫았다 다시 열면 새 버전" 안내를 낸다. 표시가 없으면 `ClaudeBoard.exe --action quit` 요청(`session_action.rs` 에 `quit` 추가 → `shutdown.rs` 확인 창 이유 `install`)을 보내 확인에서 취소되면 설치를 중단한다 | M | unit(`SessionAction::parse` quit, 환경 블록 표시) + real(보드 탭에서 install.ps1 실행해 보드 유지, 다른 PowerShell 에서 실행해 확인 창·취소) + `ci/install-checks.ps1` 확장 |
| M-257 | 있음 | SPEC §5.8 L406(태그 기준 install.ps1 을 받아 `-Version <v> -Update` 로 분리 실행), packaging/install.ps1:152 가 실행 중인 `ClaudeBoard` 를 찾아 종료(알림 패널 포함) | - | - | - |

## 설치·제거 (M-300~M-306)

| ID | 상태 | 근거 | 구현 방법 | 크기 | 시험 |
|---|---|---|---|---|---|
| M-300 | 있음 | README `irm … install.ps1 \| iex`(PowerShell 한 줄), packaging/install.ps1:113-117 SHA256 확인. mac 의 인증서 SHA1 고정 대신 SHA256+SmartScreen(코드 서명 없음, #22) | - | - | - |
| M-301 | 있음 | packaging/install.ps1:9·74 `Read-Host '계속할까요? [Y/n]'`(처음 설치만, `-Update` 면 안 물음), hook 등록·백업·중복 없음은 core/hooks.rs(I1 행, 단위 시험) | - | - | - |
| M-302 | 있음 | SPEC §1.2·§3.7(`notifier\` 에 hook exe·`app-path`, `%USERPROFILE%\.local\bin\claude-board.cmd`·`claude-board-tui.cmd`), hook/setup.rs:15-16. 구 1.x 판 삭제는 Windows 에 해당 없음 | - | - | - |
| M-303 | 있음 | tauri/login_item.rs(HKCU `Run` 값 `ClaudeBoard`, 끄면 표지 `login-launch-off`), hook/setup.rs, 설정 > 일반(app/settings/groups/loginLaunch.ts). 진짜 Run 값 쓰기는 미확인(#12) | - | - | - |
| M-304 | 부분 | tauri/board.rs:339-348 `watch_windows_terminal` 은 Windows Terminal 이 새로 뜨면 이미 떠 있는(숨은) 보드를 보인다. mac 의 `~/.zshrc` 줄은 보드가 꺼져 있으면 띄우기까지 한다. Windows 는 꺼진 보드를 띄우지 않고 PowerShell·cmd·Git Bash 시작은 보지 않는다 | hook/setup.rs 에 PowerShell 프로필(`$PROFILE.CurrentUserAllHosts`, pwsh 7·Windows PowerShell 둘) 블록 `# >>> claude-board >>>` 을 넣고 빼는 규칙(hooks.rs 식 멱등 삽입·제거 순수 함수)을 더한다. 블록 내용: 보드 탭 셸(`CLAUDE_BOARD_TAB`)이 아니고 `ClaudeBoard.exe` 가 없으면 `claude-board.cmd --background`. uninstall 이 블록을 지운다 | M | unit(블록 삽입·제거·중복·사용자 줄 보존) + real(pwsh·Windows PowerShell 새 창에서 보드 기동) |
| M-305 | 이식불가 | pkg postinstall·Gatekeeper "그래도 열기"·dmg 공증은 macOS 설치 방식이다. 대체가 이미 있다: NSIS `setup.exe`(`ClaudeBoard-<버전>-setup.exe`, windows/packaging/nsis-hooks.nsh 가 설치 뒤 `setup`·제거 전 `uninstall` 실행), SmartScreen 경고, `.sha256` 확인 | 대체 있음, 구현 없음 | - | - |
| M-306 | 이식불가 | TCC 자동화(AppleEvents) 권한 창은 macOS 보안 모델이다. Windows 는 콘솔 입력(`AttachConsole`+`WriteConsoleInputW`)·UI Automation 을 쓰고 권한 창이 없다(SPEC §5.7 L357·L387). 대체 없음(필요 없음) | - | - | - |

## 합계

```sh
# 상태별 행 수 (이 파일의 표 행만 센다)
grep -E '^\| M-[0-9]+ \|' windows/docs/gap/matrix-s1.md | awk -F'|' '{gsub(/ /,"",$3); c[$3]++} END{for(k in c) print k, c[k]}'
# 크기별 부분·없음 행
grep -E '^\| M-[0-9]+ \| (부분|없음) \|' windows/docs/gap/matrix-s1.md | awk -F'|' '{gsub(/ /,"",$6); c[$6]++} END{for(k in c) print k, c[k]}'
```

### 상태별 행 수 (92행)

| 상태 | 행 수 |
|---|---|
| 있음 | 77 |
| 부분 | 6 |
| 없음 | 6 |
| 이식불가 | 3 |

크기별 부분·없음 12행: S 8 · M 4 · L 0. 이식불가 M-033 은 구현이 없고 확인만 S 1건이다.

### 부분·없음 행, 크기 순

| 크기 | ID | 상태 | 요지 |
|---|---|---|---|
| S | M-010 | 부분 | 서브에이전트 줄 아이콘을 멈춘 진행 중 아이콘으로 |
| S | M-023 | 부분 | 5시간 한도가 없는 요금제(Ultra)의 사용량 파싱 실패(usage.rs:160) |
| S | M-032 | 부분 | 유휴 때 애니메이션 프레임 낮추기 |
| S | M-034 | 부분 | 가장 좁을 때 정보 라벨을 다음 줄로 넘기기 |
| S | M-038 | 없음 | 카드 머리 클릭이 터미널 경로를 바꾸기 |
| S | M-041 | 없음 | 모두·기본·자율주행 보기 필터 |
| S | M-100 | 부분 | 미니 최소 높이 144 대 110 |
| S | M-155 | 없음 | 보드가 꺼져 있으면 알림 패널을 안 띄우기 |
| M | M-030 | 없음 | 백그라운드로 보낸 세션의 원래 카드 숨기기(`continued-in`) |
| M | M-107 | 없음 | 보드 글자 크기 배율 |
| M | M-256 | 없음 | 보드 탭 안 설치·다른 터미널 설치의 종료 확인 |
| M | M-304 | 부분 | PowerShell 프로필로 꺼진 보드 띄우기 |
