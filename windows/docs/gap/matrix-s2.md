# 격차 행렬 S2 — 내장 터미널 · 메뉴·단축키·설정 · md-render · TUI·CLI·hook

범위: `mac-user-features.md` 의 영역 4개(내장 터미널 M-400~434, 메뉴·단축키·설정 M-520~540, md-render M-600~603, TUI·CLI·hook M-650~658). 행 69개.
기준 문서는 `windows/docs/SPEC.md`(§ 번호) 하나이고, 있음 판정은 코드 줄이나 SPEC 문장을 찾은 경우만 한다. 코드 경로는 `windows/` 기준이다(`app/src/lib` = 프론트, `app/src-tauri/src` = 백엔드, `crates/core|hook` = 공용).

읽는 법
- 상태: 있음 / 부분 / 없음 / 이식불가(macOS 전용인 기술 이유와 이미 있는 Windows 대체를 함께 적는다).
- 층: **규칙** = 순수 함수(`crates/core` 또는 프론트 `*.ts`), **어댑터** = Tauri 백엔드·Windows API, **UI** = Svelte 화면.
- 크기: S ≤20분(코딩+시험), M ≈ 2단위, L ≈ 4+ 단위(L 은 M 여러 개로 쪼갠 행으로 적는다). 「포함(→ ID)」은 다른 행의 구현에 그 몫이 들어 있어 따로 세지 않는다는 뜻이다.
- 시험: unit = `node --test src/lib/**` 또는 `cargo test`, real run = 실제 보드·실제 Windows 호출, GUI = `windows/ci/gui`(격리 보드 + CDP).
- 실기 미확인 꼬리표는 `win-self-declared-gaps.md` 번호(예: 자기선언 #7)로 가리킨다.

| ID | 상태 | 근거 | 이식 방안(부분·없음) | 크기 | 시험 |
|---|---|---|---|---|---|
| M-400 | 있음 | SPEC §5.12 머리말(L449-460), §5.12.6. 엔진은 libghostty 대신 xterm.js + ConPTY(`terms.rs`, `pty/`). 보드 탭 = 셸, Windows Terminal 등 밖 터미널은 그대로(§5.12.7 위치 칩 `terminal`) | - | - | - |
| M-401 | 있음 | 제목 막대 단추 `TerminalToggleButton.svelte`, 전역 Ctrl+Alt+T `hotkeys.rs`, 트레이 항목 `tray.rs:47`(SPEC §5.10 L430-436). 접힘/펼침 `terminalExpanded` 기본 true·재실행 유지(§5.9). 다른 앱 앞일 때 접지 않고 앞으로(L432). 메뉴 윈도우 항목은 트레이 메뉴가 대신함 | - | - | - |
| M-402 | 없음 | 제목 막대·경로 줄·탭 줄에 두 번 누르기 처리가 없다. `grep dblclick app/src` 는 `SessionRow`·`HeaderButton`·`MuteSwitch` 의 `stopPropagation` 뿐. `TerminalAreaView.svelte:101,105` 는 `data-tauri-drag-region` 만 쓴다(Tauri 기본 끌기 영역은 더블 클릭이 최대화로 가는지 미확인, 60% 전환은 아님). SPEC §5.10 의 60% 언급은 사용자가 손으로 줄인 창 이야기뿐 | 규칙: `window.rs` 에 `toggle_expanded_size` 순수 함수(작업 영역 전체 ↔ 가로·세로 60% 가운데, `covers_work_area` 옆). 어댑터: 같은 파일의 명령 + `refresh_on_top`. UI: `TerminalAreaView` 띠(`band`)·`TerminalTabBar`·`TerminalWorkspaceBar` 빈 곳에 `ondblclick`, 단추 위는 `stopPropagation`. 끌기 영역이 가로채는 더블 클릭은 `data-tauri-drag-region` 대신 `startDragging` 로 바꿔 막는다. 60% 에서는 위에 고정(mac 3.1.9)이라 `pinned` 규칙은 이미 맞다(§5.10 L425) | M | unit(`cargo test window::`) + GUI(CDP 로 dblclick 후 `outerWidth` 비율) |
| M-403 | 있음 | `boardSide` 기본 right(§5.9 L413), §5.10 L424·L436(`snap_right` 가 `boardSide` 쪽에 붙임), 설정 > 창 > `side`(§5.14.2). 즉시 이동은 설정 변경 시 접힘/미니 프레임 재배치 동작을 코드로 확인하지 못함 | - | - | GUI 로 한 번 확인 필요(자기선언 #20 모니터 여럿 미확인) |
| M-404 | 없음 | SPEC §11.7 「터미널 글꼴 크기·테마·애니메이션 설정」 미구현 줄, §5.12 L457. 설정 > 창 항목은 `side`·`opacity`·`transition` 셋뿐(§5.14.2 L736) | 설정 키 `expandAnimation`(bool, 기본 false)을 `settings.rs`·`SettingsView` 에 추가. 어댑터: `window.rs` 에 약 550ms 이징 단계 이동(백그라운드 스레드에서 `set_position`/`set_size` 를 프레임마다. 이징 곡선은 순수 함수). 움직이는 동안 터미널을 다시 맞추지 않으려고 `resizeBarrier` 의 fit 억제를 같은 신호로 건다(§5.12.5 경계 끌기 때와 같은 길). UI: 설정 > 창 에 스위치 한 줄 | M | unit(이징·단계 수) + GUI(프레임 캡처로 중간 크기 확인) + real run(Windows 합성 비율 확인) |
| M-405 | 있음 | `PaneDivider.svelte`, `set_board_width` → `boardPaneWidth`(SPEC §5.10 L437, §7.2) | - | - | - |
| M-406 | 있음 | `TerminalWorkspaceBar.svelte`, SPEC §7.2 표 「경로 줄」, §5.12.13(가로 밀기·지금 경로 따라감), §5.12.7 L565(상태 점 순위 대기 0·작업 중 1·일시중지 2·대기 3, mac 3.2.3 규칙) | - | - | - |
| M-407 | 부분 | 있음: 경로 클릭·Ctrl+Alt+↑↓(SPEC §7.2 키 표), 경로별 마지막 탭 `lastTab`(`hub.svelte.ts:66,319`). 다름: ① 재실행 뒤 경로별 마지막 탭은 저장하지 않는다(저장 항목은 탭마다 `selected` 하나, `restore.ts:111`, §5.12.9 L604) ② 접힘일 때 키를 무시한다(§5.14.3 L777) ③ 메뉴 윈도우 > 탭으로 가기는 트레이 메뉴에 없다(이식불가: M-536) | ①: 규칙 `restore.ts` 의 `TabEntry` 에 선택 필드 `lastOfWorkspace?: boolean` 추가(옛 저장과 호환, `parseEntries` 가 모르는 값은 무시), `restorePlan` 이 `lastTab` 을 채운다. ②는 M-409 에 포함 | S | unit(`restore.test.ts`) |
| M-408 | 부분 | 있음: 상태 점·이름·하는 일, 가로 밀기, **+ Ctrl+T** 오른쪽 끝(SPEC §5.12.13, §7.2 표), × 닫기와 확인 창(§5.12.6 L541), 빈 상태 문구(§7.2). 없음: ① 고른 화면을 닫는 키(⌘W 대응)가 키 표에 없다(§5.14.3 L753-765) ② 닫기 확인은 짝 세션이 있을 때만 묻고(L541), mac 처럼 「프로그램이 도는 셸」은 묻지 않는다 ③ 나눈 탭의 × 처리(화면 나누기 없음) | 규칙: `shortcuts/actions.ts` 에 `closeSurface`(기본 Ctrl+Alt+W, Ctrl+W 는 셸이 쓰므로 피함) + `tabLogic.ts` 의 닫기 판정에 「프롬프트가 아니고 claude 도 아닌 프로그램이 도는 화면」(`shutdownList.ts` 가 이미 가리는 조건, §5.12.10 L632)을 더한다. UI: `requestClose` 재사용. 나눈 탭 ×는 M-415 뒤에 | S | unit(`tabLogic.test.ts`) + GUI |
| M-409 | 부분 | 있음: Ctrl+Alt+1~9, 지금 경로의 탭 순서(§7.2 표, §5.14.3 `tab1`~`tab9`). 다름: 터미널이 접혀 있으면 「앱 안 동작」을 모두 무시한다(§5.14.3 L777, `gate.ts`) — mac 은 접혀 있으면 펼치고 이동 | 규칙: `shortcuts/gate.ts` 에서 탭·경로 이동·이름 바꾸기·(뒤에 생길) 나누기 동작은 접힘 상태면 `expand` 를 먼저 부르고 이어서 실행으로 바꾼다(Ctrl+, 와 설정 Esc 는 지금대로). M-410·M-411·M-407② 가 같은 변경을 쓴다 | S | unit(`gate` 판정 표) + GUI(접은 채 Ctrl+Alt+2) |
| M-410 | 부분 | 있음: Ctrl+Alt+←/→, 보조 Ctrl+Shift+Tab·Ctrl+Tab(SPEC §5.14.3 L763-764), 끝에서 반대쪽 끝(§7.2). 접힘 펼침은 없음 | 포함(→ M-409). 메뉴 항목은 이식불가(M-536) | 포함(→ M-409) | - |
| M-411 | 부분 | 있음: Ctrl+Shift+R, Enter 저장·Esc 취소·포커스 잃으면 저장·비우면 폴더 이름(§5.12.6 L540, `TabNameField.svelte`, `renameFlow.svelte.ts`). 접힘 펼침은 없음 | 포함(→ M-409) | 포함(→ M-409) | - |
| M-412 | 있음 | `--name` 연동 §5.12.6 L537-539(`sessionCommand.ts`·`sessionName.ts`·`renamePlan.ts`), 같은 이름 `-2`·`-3`, 탭 이름 변경 → `/rename`. 실제 Claude Code 에서 `/rename` 이 먹는지는 미확인(자기선언 #7). 나눈 탭 화면의 -2 규칙은 화면 나누기 뒤 | - | - | real run(실제 claude 로 `/rename`) 필요 |
| M-413 | 있음 | `TerminalTabButton.svelte:3,47`(수정키 Ctrl+Alt 동안 × 자리에 번호 배지 1~9, 고른 탭에 이름 바꾸기 안내), SPEC §7.2 마지막 단락, AltGr 는 배지 제외. 즉시 표시. 탭 번호 키를 바꿔도 배지가 따라가는지는 확인 못 함(수정키가 Ctrl+Alt 고정이라 추정) | - | - | - |
| M-414 | 있음 | 글자 선택·복사는 xterm.js 기본 + 선택이 있을 때만 Ctrl+C 복사(`term.ts:223`, SPEC §5.12.5 L525). 두 번 눌러 단어 선택은 xterm 기본 동작이며 이 저장소 시험은 없음. 창 끌림 문제는 해당 없음 | - | - | GUI 로 더블 클릭 단어 선택 한 번 확인하면 충분 |
| M-415a | 없음 | 화면 나누기 연산 부재. `split.ts` 는 `leaves`·`hasLeaf`·`replaceLeaf`·`removeLeaf`·`clampRatio` 다섯뿐(`split.ts:8-34`). SPEC §11.7 첫 줄 「화면 나누기: SplitNode 와 split.ts 순수 함수만 있다」 | 규칙(`split.ts` + `split.test.ts`): `splitLeaf(node, id, dir)`(right/down, ratio 0.5), `neighbor(node, id, dir)`·`cycle(node, id, ±1)`(앞뒤는 왼쪽·위가 앞, 끝에서 반대쪽 끝), `equalize`, `nudge(node, id, dir, px)`(고른 화면에서 가장 가까운 그 방향 경계를 10px, 최소 `MIN_PANE_PX`). M-416·M-417·M-418 의 판단이 모두 여기서 나온다 | M | unit(`split.test.ts`, 방향별 이웃·끝 순환·경계 최소 크기) |
| M-415b | 없음 | 허브가 탭마다 서피스 하나만 만든다(SPEC §5.12.5 L515 「지금은 탭마다 서피스 하나만 그린다」). 새 화면의 폴더는 `view.terms[termId].cwd`(= 셸을 띄울 때 폴더, `restore.ts:47`)라 셸에서 `cd` 한 곳을 모른다 | 어댑터: `terms/` 에 셸 pid 의 현재 폴더 읽기(`NtQueryInformationProcess` + PEB `CurrentDirectory`, `crates/core/src/proc.rs` 옆, 실패 시 탭 workspace 로 폴백). 규칙: `hub.svelte.ts` 에 `splitSurface(tabId, dir)`(새 서피스 = 지금 화면 폴더의 셸, claude 는 안 띄움, 새 화면에 포커스, 접힘이면 펼침 = M-409 방식) + 키 `splitRight`·`splitDown`(기본 Ctrl+Alt+D · Ctrl+Alt+Shift+D, §5.14.3 표에 더한다 — SPEC L767 이 이미 「3단계에서 표에 더한다」고 적음). mac ⌘D 는 Windows 에서 충돌 키가 많아 기본 키는 시험 뒤 확정 | M | unit(`hub` 순수부, 폴더 폴백) + cargo test(PEB 읽기, 자기 프로세스로) + real run |
| M-415c | 없음 | `PaneView.svelte` 36줄·`paneLayout.ts` 44줄이 잎 하나만 그린다(wc 로 잼). `PaneDivider.svelte`(87줄)는 보드/터미널 경계용 | UI: `PaneView.svelte` 를 재귀로(`{split, ratio, first, second}` 를 flex 두 칸 + `PaneDivider` 재사용) 바꾸고 xterm 컨트롤러의 host div 를 옮기는 구조(§5.12.5 L518 이 이미 대비)를 쓴다. 칸 크기가 바뀌면 `resizeBarrier` 를 화면마다 건다(서피스별 장벽 한 개씩). 저장·복원 트리는 이미 있음(`restore.ts SavedNode`, 단위 시험만 §5.12.9 L617) | M | unit(`paneLayout.test.ts` 에 재귀 배치) + GUI(칸 두 개 + 경계 끌기 후 cols 확인) |
| M-416 | 없음 | 화면 고르기 키·흐리게·경계 색 모두 없음(화면이 하나뿐). Ghostty 설정 `unfocused-split-opacity`·`split-divider-color` 를 따르는 부분은 이식불가(Ghostty 설정 파일이 없고 xterm.js 에 같은 설정이 없다. 대체: 상수 0.7 과 보드 테마색) | UI: 안 고른 화면 `opacity: .7`(고정 상수, M-424 테마가 생기면 경계색은 테마에서), 화면 클릭으로 `focused` 바꾸기. 규칙: 키 `prevSurface`·`nextSurface`·`focusLeft|Right|Up|Down`(M-415a 의 `cycle`·`neighbor` 사용). 기본 키 후보 Ctrl+Alt+[ ]·Ctrl+Alt+Shift+방향(AltGr 배열 충돌은 §5.14.3 dispatch ②가 이미 거른다, 실제 배열 확인은 자기선언 #13) | S | unit(키 표 충돌 검사 `actions.test`) + GUI |
| M-417 | 없음 | 화면 크기 키·고르게 맞춤 없음. 경계 끌기는 보드/터미널 경계만(`PaneDivider`) | UI: 화면 사이 경계의 `PaneDivider` 재사용(최소 `MIN_PANE_PX`=80, `split.ts:5`). 규칙: 키 `resizeLeft|Right|Up|Down`(`nudge` 10px)·`equalize` | S | unit(`split.test.ts` nudge·equalize) |
| M-418 | 부분 | `BoardTab.zoomed` 필드와 저장 모양만 있다(`hub.svelte.ts:211`, SPEC §5.12.5 L514). 키·표시·풀림 규칙·탭 이름 옆 표시 없음 | 규칙: `hub` 에 `toggleZoom`(다른 화면으로 옮기거나 나누면 풀림 — M-415b·M-416 의 이동 함수가 `zoomed=false` 를 낸다). UI: `PaneView` 가 `zoomed` 면 그 잎만 그린다, 탭 버튼에 `⤢` 표시. 키 `zoom`(기본 Ctrl+Alt+Enter 후보) | S | unit(`hub`/`tabLogic`) + GUI |
| M-419 | 부분 | 한 화면 탭에서는 셸 exit 로 탭이 닫힌다(§5.12.6 L536). 나눈 화면에서 옆 화면으로 포커스하고 마지막 화면이면 탭 닫기는 없다. 닫는 키는 M-408 | 포함(→ M-415b·M-408) | 포함(→ M-415b) | - |
| M-420 | 부분 | 있음: 화면별 세션 단위 처리(`shutdownList.ts`·`.paused` 가 「화면의 주 세션」, SPEC §5.12.10 L631-633), 트리 저장·복원(`restore.ts`, §5.12.9 L604). 없음: 나눈 탭 상태 점의 「화면들 중 가장 급한 상태」, 세션 줄 클릭이 그 화면으로 가고 줌을 푸는 것, 화면별 경로 복원 GUI | 규칙: `tabLogic.ts` 의 탭 상태 계산이 잎 전체를 보게 하고(순위는 §5.12.7 L565 그대로), `sessionFlow.svelte.ts` 의 이동이 서피스 id 로 가며 `zoomed=false`. | S | unit(`tabLogic.test.ts`, `place.test.ts`) |
| M-421 | 부분 | 있음: Shift+Enter 줄바꿈(`\n`, SPEC §5.12.5 L525), 한글 조합 중 Return·Esc 등(`ime.ts`, L526), 새 세션 Ctrl+T·탭 이름 Ctrl+Shift+R, 보드 종료 때 확인(트레이 종료 §5.12.10). 이식불가: Ghostty 설정 파일을 따르는 글꼴·색(Ghostty 가 Windows 에 없고 설정 파일이 없음, 대체 = 자체 설정 M-423·M-424). 보드 종료 단축키(⌘Q 대응)는 만들지 않았다(Alt+F4 는 숨기기, §5.10 L424) | 추가 구현 없음 — 글꼴·테마는 M-423·M-424 로 흡수 | 포함(→ M-423·M-424) | - |
| M-422 | 없음 | 붙여넣기 확인 창 없음. `grep -E "bracketed|readText" app/src/lib/terminal` 0건. Ctrl+V 는 브라우저 붙여넣기에 맡기고(`term.ts:228`) 확인 없이 `onData` 로 간다. xterm.js 는 붙여넣기 모드를 켠 프로그램에는 괄호를 씌워 주지만 여러 줄 확인은 하지 않는다. 프로그램이 클립보드를 읽는 쪽(OSC 52 읽기)은 xterm.js 가 기본으로 응답하지 않아 해당 위험이 없음 | 규칙: `terminal/keyGuards.ts` 옆에 `shouldConfirmPaste(text, term.modes.bracketedPasteMode)`(줄바꿈이 있고 모드가 꺼져 있으면 참). UI: `term.ts` 의 paste 캡처에서 참이면 이벤트를 막고 닫기 확인 창(§7.2 「닫기 확인 창」)과 같은 모달을 띄워 확인하면 `term.paste(text)` | S | unit(`keyGuards.test.ts`) + GUI |
| M-423 | 없음 | 글꼴 고정: `term.ts:157-158` `fontSize: 14`·`fontFamily: "Cascadia Mono, Consolas, D2Coding, monospace"`. SPEC §11.7 「터미널 글꼴 크기…설정 고정」 | 설정 키 `terminalFontSize`(8~40, 없으면 14)를 `settings.rs`·`SettingsView` 에 추가(미지정이면 기본값 = Ghostty font-size 대응은 없음, 이식불가 부분). 규칙: `terminal/fontRules.ts` 순수 함수 `clampFont`·`step`. 어댑터 없음. UI: `term.ts` 가 모든 컨트롤러의 `term.options.fontSize` 를 바꾸고 `fit` → `resizeBarrier` 로 다시 맞춘다(§5.12.8, 글자 크기가 바뀌면 cols/rows 가 바뀌므로 장벽 경로를 반드시 탄다). 키 `fontUp`·`fontDown`·`fontReset`(Ctrl+= · Ctrl+- · 「터미널 글자 원래 크기」 Ctrl+Alt+0 후보, Ctrl+0 은 mac 과 같이 세션 보드 보기로 쓰지 않는다 — 그쪽은 M-537), 설정 > 터미널 −·+·되돌리기, 보드 아래 현재 크기 토스트(`TerminalNotice.svelte` 재사용) | M | unit(`fontRules`) + GUI(CDP 로 `term.options.fontSize`·cols 변화, 크기 변경 뒤 줄 어긋남 확인은 §11.5 장벽 시험 재사용) |
| M-424a | 없음 | 테마 데이터·적용 경로 없음. `term.ts:159` `theme: THEME` 상수 하나. Ghostty 내장 테마 485개에 해당하는 것이 저장소에 없다 | 규칙: `terminal/themes/` 에 xterm `ITheme`(background·foreground·cursor·selection·palette 16)로 변환한 테마 JSON 과 변환 스크립트 `scripts/build-themes.mjs`(공개 색 구성 목록, 라이선스는 `THIRD_PARTY_NOTICES` 에 적음), 기본 테마(Afterglow). 어댑터: 설정 키 `terminalTheme`(이름 또는 null) 저장. 적용: 모든 컨트롤러 `term.options.theme`(WebGL 렌더러는 다시 그려야 하는지 확인 필요, `webglBlink.ts` 가 애드온 0.19.0 에 묶여 있음). 「Ghostty 설정 따르기」는 이식불가(Ghostty 없음, 대체 없음 — 항목을 만들지 않는다) | M | unit(변환·이름 검색 순수 함수) + GUI(테마를 바꾸고 `term.options.theme.background` 읽기) |
| M-424b | 없음 | 위 UI 없음. 설정 > 터미널 에 항목이 `sessionCommand`·`sessionMd` 둘뿐(§5.14.2 L738) | UI: `settings/groups/Terminal.svelte` 에 테마 항목(이름 일부 대소문자 무시 검색, 줄마다 이름 + 색 띠, 옆에 견본 터미널, 클릭 즉시 적용, 현재 테마 체크). 밝은 테마일 때 탭·경로 줄의 대비를 `--term-bar` 변수를 바꿔 맞춘다(§7.2 의 `--term-bar` #1a1a21 고정) | M | GUI(검색·클릭 적용 CDP) + 눈으로 밝은 테마 대비 확인 |
| M-425 | 있음 | `NewSessionSheet.svelte`, SPEC §7.2 표 「새 세션 창」(작업 폴더 목록·다른 폴더 고르기…·실행 명령·답변 마크다운 꾸미기·새 탭에서 시작/취소, Esc·Enter), Ctrl+T, 탭 줄 **+**, 접힘이면 펼침(§5.12.6 L537). 이미 떠 있으면 무시 | - | - | - |
| M-426 | 있음 | SPEC §5.12.6 L533-539(`typeCommand`: 셸 출력이 300ms 조용하면 명령을 쓰고 100ms 뒤 Enter, `--session-id` 자동, `sessionName.ts` 허용 목록). 입력 칸 편집 단축키는 브라우저 입력 칸 기본 동작. 처음 여는 폴더 신뢰 질문은 claude 가 탭에 직접 띄움 | - | - | - |
| M-427 | 있음 | SPEC §5.12.4 L477·L505: 탭 = pwsh/powershell(`-NoLogo`, 프로필 읽음)·cmd·Git Bash·WSL, 환경 블록은 `CreateEnvironmentBlock` 으로 새로 만들어 새 탭마다 최신 PATH 반영. 로그인 셸 = 사용자 프로필(§5.12.14 `terminalShell`). cmd 는 프로필이 없어 PATH 외 설정은 못 얻는다(구조 차이) | - | - | - |
| M-428 | 있음 | `/exit` 하면 같은 탭이 셸 프롬프트로 남고 셸이 끝나면 탭이 닫힘(§5.12.6 L536). 끝난 세션 클릭은 같은 폴더의 프롬프트 화면에 이어 열고 없으면 새 탭(§5.7 L390, `reopenGuard.ts`) | - | - | - |
| M-429 | 있음 | §5.12.9 전체: 탭 목록 저장(300ms 모아 `save_tabs`), 시작 결과 4종, 되살리기(고른 탭만 즉시 `resumeNow`, 나머지는 고를 때 `resumeHeld`), 앞 보드 세션 기다리기 `pids_alive`, 작업 폴더 확인. 한계는 §5.12.9 L617(웹뷰 새로 고침 시 복원 탭 사라짐, 지워진 폴더 `.paused` 잔존: 자기선언 #15) | - | - | - |
| M-430 | 있음 | §5.12.10(`shutdown.rs`·`ShutdownList.svelte`): 끌 때 확인 창, `.paused` 표시, 다시 뜬 보드의 「세션 재개」(§5.7 L374). 실기 확인 일부 미확인(자기선언 #7) | - | - | - |
| M-431 | 부분 | 있음: `--bg`·`--background`·`--bg-pty-host` 를 `mode=--bg` 로 읽고 위치 칩 `$ claude --bg` 로 보이며 탭 짝에서 뺀다(§5.12.7 L557-559·L570-573, `place.ts:113`, mac 쪽은 `EmbeddedTerminal.swift:1026,1162`). 없음: 탭에서 /bg 로 보낸 세션이 이어받은 카드로 바뀌며 원래 카드가 목록·세션 수에서 빠지는 규칙, 탭이 끝나지 않고 작업을 붙여 보일 때 상태 점·CB 카드가 이어받은 작업을 따르는 규칙, 그때 ⋯ 메뉴·이름 바꾸기 미룸. `grep -rn "successor|이어받은" windows` 0건 | 규칙(`crates/core/src/place.rs` + 프론트 `place.ts` 테이블): 같은 탭 콘솔에서 시작한 세션의 후속 `--bg` 세션(세션 id 연결 근거는 mac 구현을 읽어 정해야 함 — mac 소스 해석이 필요한 모호한 행) 을 「이어받음」으로 보고 원래 카드를 숨김. UI: 탭 상태 점이 이어받은 작업 상태를 따르게 `tabLogic.ts`. 실제 Windows 에서 `claude --bg` 프로세스 모양이 미확인(자기선언 #16)이라 먼저 실측이 필요 | M | unit(`pairing.table.test.ts` 에 후속 세션 행) + real run(실제 `claude --bg`) |
| M-432 | 있음 | §5.12.7 L555-564(같은 콘솔 호스트로 짝, 가장 최근에 움직인 세션이 주 세션 `(updated, since, sid)`, 다른 터미널에서 이어 연 세션은 `held` 규칙으로 보드 탭 세션으로 안 보임). 실기 일부 미확인(자기선언 #16) | - | - | - |
| M-433 | 있음 | hook 은 같은 exe(`claude-board-hook.exe state/notify`, SPEC §3), `CB`·`CB -p` 칩(§5.12.7 L570), 탭 안 `claude -p` 는 `tabAncestor` 로 짝(R3 L557) | - | - | - |
| M-434 | 있음 | `util.rs:74 board_log` → `notifier/board.log`(단축키 등록 실패 §5.10 L430, 복원 안 함 §5.12.9 L612 등 기록). 설치 가이드 §6 도 이 파일을 안내 | - | - | - |
| M-520 | 있음 | SPEC §5.14.1(Ctrl+, 로 열기, 터미널 칸을 덮고 보드는 그대로, 왼쪽 목록·검색·묶음·오른쪽 카드, 바로 적용·저장 단추 없음), `settings/SettingsView.svelte`. 묶음은 여덟(일반·창·알림·터미널·보드·계정·단축키·업데이트, §5.14.2). mac 의 「연결」 묶음은 없다 → M-528 | - | - | GUI 확인 있음(§11.2.2 표) |
| M-521 | 있음 | §5.14.1 L719-724: Esc 차례(키 받는 중 → 검색어 → 닫기), **터미널로 돌아가기**, Ctrl+, 한 번 더. 접혀 있었으면 펼쳤다가 닫을 때 접음, 탭을 다루는 동작은 설정을 닫고 수행(L720), Ctrl+Alt+T 로 접으면 설정도 내려감(L724). ⌘W 대응 닫기 키는 없음(키 자체가 없음, M-408 의 `closeSurface` 가 생기면 설정 화면도 닫도록 연결하면 됨) | - | - | - |
| M-522 | 있음 | `settingsTransition` slide(340ms)·fade(200ms)·none, 움직임 줄이기는 none(§5.14.1 L725, §5.9 L415). 보드 왼쪽일 때의 전환은 단위 시험뿐 GUI 미확인(§11.7) | - | - | GUI 확인 남음(보드 왼쪽) |
| M-523 | 있음 | §5.14.2 L735: 일반 = `pin` 항상 위에 고정 · `login` 로그인할 때 열기(HKCU Run 값, §5.14.5) · `mascot` 제목 옆 캐릭터. 진짜 Run 값 쓰기는 미확인(자기선언 #12) | - | - | real run(Run 값 쓰기·지우기) 남음 |
| M-524 | 부분 | 있음: 보드 위치 `side`, 투명도 `opacity`, 설정 화면 전환 `transition`(§5.14.2 L736). 없음: 펼치기·접기 애니메이션 항목(SPEC §11.7) | 포함(→ M-404 의 설정 스위치) | 포함(→ M-404) | - |
| M-525 | 있음 | §5.14.2 L737: `allMute`(`mute-all` 표지), `position`(`notify-position` 파일, 다섯 자리 선택 `pickPosition` L744) | - | - | - |
| M-526 | 부분 | 있음: 새 세션 기본 명령 `sessionCommand`·답변 마크다운 꾸미기 `sessionMd`(§5.14.2 L738, §5.14.4). 없음: 터미널 글자 크기·터미널 테마 항목 | 포함(→ M-423 의 UI 줄, M-424b) | 포함(→ M-423·M-424b) | - |
| M-527 | 부분 | 있음: 사용 한도 간략히 보기 `usageCompact`(§5.14.2 L739). 없음: 보드 글자 크기. `grep -rnE "boardScale|fontScale|zoom_factor|setZoom" app` 0건, SPEC §11.7 「보드 글자 크기 배율: 없음」 | 설정 키 `boardFontScale`(예 0.8~1.5 단계). UI: 보드 칸 루트(`app/src/lib/board/` 최상위 래퍼)에 CSS `zoom`(WebView2 전체 확대 `set_zoom` 은 터미널까지 커져서 쓰지 않는다). 규칙: 보드 단계(full·medium·mini)는 보드 칸 폭으로 고르므로(§7.2 둘째 항목) 판정에 쓰는 폭을 `width / scale` 로 보정한다. 키 `boardFontUp`·`boardFontDown`·`boardFontReset`(§5.14.3 표에 더한다). 설정 > 보드 에 −·+·되돌리기 | M | unit(단계 판정 `width/scale`) + GUI(CDP 로 `zoom` 값과 단계 전환) |
| M-528 | 부분 | 있음: 계정(저장한 계정·자동 전환, §5.14.2 L740·§5.14.6), 업데이트(버전·확인·자동 확인, L742). 없음: 「연결」 묶음(자율주행 Jira·Notion·Figma 연결) — 자율주행 연결 자체가 아직 없다(SPEC §11.7 자율주행 줄, 자기선언 #2) | 자율주행 연결 화면이 생길 때 `SECTION_ORDER` 에 `connections` 묶음 + `*Items.ts` 한 파일을 더한다. 이 조각(S2)의 몫은 묶음 틀뿐 | 포함(→ 자율주행 연결 행) | - |
| M-529 | 있음 | §5.14.3 L775: 키 칸 클릭 → 「새 키를 누르세요…」, Esc 취소·Backspace 비움, 바꾼 키가 안내 글자에 반영(L784 `keyLabel`). 받는 동안 전역 단축키를 풀어 둠(L779 `sync_hotkeys(paused)`). 안내 글자 반영은 탭 줄 **+**·터미널 토글만 읽었고 제목 막대·메뉴·트레이는 코드로만(§11.7 마지막 줄 근처) | - | - | GUI 로 제목 막대·트레이 글자 확인 남음 |
| M-530 | 부분 | 있음: `snap`·`terminal`·`pin`·`newSession`·`rename`·`tab1~9`·`prevTab/nextTab`(+보조)·`prevWorkspace/nextWorkspace`(§5.14.3 L755-765). 없음: 화면 나누기 모든 키, 터미널·보드 글자 크기 키 및 원래 크기, 세션 보드 보기 키(SPEC L767 「화면 나누기·글꼴 크기 동작은 3단계에서 표에 더한다」) | 포함(→ M-415b·M-416·M-417·M-418·M-423·M-527·M-537 이 각자 `actions.ts` 에 행을 더함) | 포함(→ 각 행) | - |
| M-531 | 있음 | §5.14.3 L769-771: Ctrl·Alt 중 하나 필수(F1~F12 단독 가능, Win 키 거절), `RESERVED` 목록(Alt+F4·Alt+Tab·Ctrl+C·V·X·A·Z·Y·Ctrl+, 등 **판단 목록**, 실측 아님)과 거절 사유 문구. 키는 `KeyboardEvent.code`(자판 위치)라 한글 입력에서도 동일(L751). mac 의 ⌘ 목록 대신 Windows 판 목록 | - | - | - |
| M-532 | 있음 | 같은 키 충돌: 양쪽 줄에 「"<이름>" 항목과 같은 키입니다」 + **그쪽 비우기**(§5.14.3 L773). 전역 단축키 등록 실패는 `board.log` + 설정 줄 문구 + 이벤트 `board://hotkeys`(L779). 이식불가 부분: macOS 시스템 키보드 단축키 목록과의 겹침 알림 — Windows 에는 다른 앱의 전역 단축키를 읽는 공개 API 가 없다(대체: `RegisterHotKey` 실패 알림이 이미 있음) | - | - | - |
| M-533 | 있음 | 바꾼 줄 ↺ 와 **모두 기본값으로**(`Shortcuts.svelte:23,30,42-53`, §5.14.3 L775), 재실행 유지(`shortcuts` §5.9). 앱 안 키는 xterm 이 받기 전 캡처 단계에서 가로채 터미널에 가지 않음(§7.2). 「바꾼 키를 노란 글자로」 색은 SPEC·코드에서 확인하지 못함(`changed` 표시가 있으나 색은 미확인) | - | - | GUI 로 색 한 번 확인 |
| M-534 | 있음 | §5.9 L416, §5.14.3 L782: `shortcuts` 는 항목마다 모양을 거르고 틀린 것만 버림. `set_shortcut` 은 틀린 값을 저장하지 않고 `board.log` | - | - | unit 있음(`settings.rs` 시험) |
| M-535 | 있음 | §5.9 L415: `settingsTransition`·`newSessionCommand`·`newSessionMdRender`·`autoUpdateCheck`, 로그인할 때 열기(Run 값 + `login-launch-off`, L417) | - | - | - |
| M-536 | 이식불가 | macOS 메뉴 막대(NSMenu 윈도우·Claude Board·편집)는 Windows 에 없다(창은 장식 없음 `tauri.conf.json decorations:false`, 직접 그린 제목 막대 §5.10). 대체가 이미 있음: 트레이 오른쪽 클릭 메뉴(세션 보드 보기·터미널 펼치기 체크·항상 위에 고정·설정…·업데이트 확인…·종료, `tray.rs:45-55`, §5.14.5)와 같은 동작의 키(Ctrl+T·Ctrl+Alt+1~9·화살표 등 §7.2). 편집 메뉴(실행 취소·복사 등)는 브라우저 입력 칸·xterm 기본 키가 대신함. 글자 크기·화면 나누기 메뉴는 해당 기능 행이 책임 | - | - | - |
| M-537 | 부분 | 있음: 트레이 항목 「세션 보드 보기」(`tray.rs:51`, §5.10 L440). 없음: 터미널에 포커스가 있을 때 보드를 앞에 꺼내는 앱 안 키(⌘0 대응). `grep "세션 보드 보기" app/src/lib` 0건, 키 표에도 없음(§5.14.3 L755-765) | 규칙: `shortcuts/actions.ts` 에 `showBoard`(기본 Ctrl+Alt+0 후보, Ctrl+0 은 xterm·셸이 쓸 수 있어 피함). UI: 접혀 있으면 아무 것도 안 하거나 보드를 앞으로(`showBoard` 백엔드 명령 재사용), 펼쳐 있으면 보드 칸으로 포커스 | S | unit(`gate`·키 표 충돌) + GUI |
| M-538 | 없음 | 홈페이지 `site/index.html` 에 Windows 설치·사용 설명이 없다(`grep -i windows site/index.html` 0건). Windows 쪽 설명은 `windows/README.md`·`windows/docs/설치 가이드.md` 에만 있음 | 문서: `site/index.html` 에 Windows 절(설치 명령 `install.ps1`·Windows 단축키 표·알려진 한계 링크)을 더한다. 코드 아님. 단축키 표는 SPEC §7.2·§5.14.3 에서 옮긴다(두 번 적으면 드리프트이므로 생성하거나 링크로 갈음) | S | link check + 눈으로 확인 |
| M-539 | 부분 | 있음: 전역 Ctrl+Alt+T·Ctrl+Alt+B, Ctrl+,(설정, 바꿀 수 없음), 탭 번호·좌우·경로 이동, 새 세션 창 Enter/Esc(§7.2 키 표, §5.14.3), Shift+Enter, 일하는 세션이 있으면 끄기 전 확인(§5.12.10). 다름: `pin`(⌘P 대응)은 기본 키 없음(L759). 없음: 화면 나누기·화면 크기·줌 키(M-415~418), 글자 크기 키(M-423·M-527), 닫기 키(M-408) | 포함(→ 각 행) | 포함(→ 각 행) | - |
| M-540 | 있음 | `docs/설치 가이드.md:462` 「6. 문제가 생겼을 때」(알림 안 뜸·세션 안 보임·Ctrl+Alt+T 안 먹음·더블 클릭 이동 안 됨·마크다운 꾸미기 안 됨·설치 실패·settings.json 되돌리기 + `board.log` 안내). mac 의 창 정리 앱 충돌 항목은 JetBrains 충돌 안내로 대신함 | - | - | - |
| M-600 | 있음 | 플러그인 사본이 같은 다섯 파일(`tauri.conf.json` resources L47-52, SPEC §5.12.11 L642). 보드 탭 claude 에만 `--plugin-dir`(L639-646). 실제 Claude Code 가 플러그인으로 답변을 다시 그리는 것은 확인하지 못함(SPEC L649, 자기선언 #17) | - | - | real run(진짜 claude 에서 렌더 확인) 남음 |
| M-601 | 있음 | 적용 범위: 보드가 띄우거나 이어 연 claude 만, 다른 터미널·백그라운드에는 안 붙음(§5.12.11 L645 `mdRenderCommand`, `mdRender.ts`, `--plugin-dir` 중복 제거로 한 번만) | - | - | unit 있음(`mdRender.test.ts`·`mdRender.cmd.test.ts`) |
| M-602 | 있음 | 새 세션 창 체크 → `mdRenderOff`(§5.12.11 L647, §5.9 L414), 이어 열기에도 끈 채, 옮기지 못하면 체크 잠김(L644), 기본값은 설정 > 터미널 > `sessionMd`(§5.14.4) | - | - | - |
| M-603 | 있음 | 보드가 뜰 때마다 `%USERPROFILE%\.claude\notifier\plugins\md-render\` 로 다섯 파일만 sha256 이 다를 때 복사(§5.12.11 L641-643, `mdrender.rs`), 제거 시 같이 삭제(§3.7), 원본 고지 LICENSE 동봉 | - | - | - |
| M-650 | 있음 | `claude-board-hook.exe tui`(`crates/hook/src/tui.rs`, SPEC §3.8): 프로젝트 경로 카드·상태 표시(스피너 `tui.rs:24`·0.12초 `tui.rs:21`)·1초 다시 읽기·한글 폭. 알림 패널과 같은 상태 판정은 `rules-table` 으로 견줌(§3) | - | - | unit 있음(`tui.rs` 시험) |
| M-651 | 있음 | `tui.rs:431-434` q 종료, t 테마 순환 + `notifier/board-theme` 저장(테마 4종, `tui.rs:39-56`) | - | - | unit 있음 |
| M-652 | 있음 | `claude-board.cmd` = `@start "" "<app>" %*`(`setup.rs:15`, SPEC §3.7), 단일 실행은 두 번째 실행이 첫 보드를 앞으로(§5.10 L441, flock 대신). `%USERPROFILE%\.local\bin` 이 PATH 에 있는지는 설치 가이드 안내에 의존 | - | - | real run(PowerShell 에서 `claude-board` 실행) |
| M-653 | 있음 | `board.rs:877-903` `--action pause|resume|stop|reopen|focus <sid>`, 시험 `board.rs:1133-1152`. 일시중지·재개의 실제 Claude Code 확인은 미확인(자기선언 #7) | - | - | real run 남음 |
| M-654 | 있음 | `hooks.rs:27-37` 11개 이벤트(SessionStart·UserPromptSubmit·PreToolUse·PostToolUse·PermissionRequest·Notification·Stop·StopFailure·SessionEnd·SubagentStart·SubagentStop) → `state`/`notify` 서브명령, `timeout` 5(`hooks.rs:123`), 자기 hook 표시 `.claude/notifier/`(§3.1). mac 의 python3 대신 exe 로 연결(설계 차이, README L200-215) | - | - | unit 있음(`hook-table` 기준 시험 `crates/core/tests/hook_table.rs`) |
| M-655 | 있음 | 세션 파일 필드·서브에이전트는 `subagents` 에만: SPEC §2.1·§3.2, 동시 hook 직렬화는 `.<sid>.lock` 파일 잠금(`state.rs:494-497`, 정리 `state.rs:438-446`) | - | - | unit 있음 |
| M-656 | 있음 | 부가 파일 `mute`·`mute-all`·`notify-position`·`paused`·`context/<sid>.json`·`~/.claude/sessions/<pid>.json`: SPEC §2.2·§2.3(표 L35-41 근처). 같은 이름·JSON 필드(§2 머리말 「macOS 와 같게」) | - | - | - |
| M-657 | 있음 | `hooks.rs:20` `ENV_KEY = "CLAUDE_CODE_DISABLE_TERMINAL_TITLE"` 를 설정 파일에 추가(hook 설치 때) | - | - | unit 있음 |
| M-658 | 있음 | `notify.rs:18-20` `MAX_BODY=140`·`TAIL_BYTES=400_000`, `first_sentence`(`notify.rs:49`)와 마지막 assistant 텍스트, 승인 대기는 알림 메시지(§3.6) | - | - | unit 있음 |

## 집계

상태별 행 수(원본 69행 + 쪼갠 행: M-415 → a·b·c, M-424 → a·b 로 3행 늘어 72행). 세는 명령: `awk -F'|' '/^\| M-/{gsub(/ /,"",$3); c[$3]++} END{for(k in c) print k, c[k]}' windows/docs/gap/matrix-s2.md`

| 상태 | 행 수 |
|---|---|
| 있음 | 42 |
| 부분 | 17 |
| 없음 | 12 |
| 이식불가 | 1 (M-536 메뉴 막대, 대체 = 트레이 메뉴 + 키) |

부분·없음 29행을 크기순으로 적는다. 쪼개지 않은 L 은 없고, 화면 나누기(M-415)는 a·b·c 세 M 으로, 테마(M-424)는 a·b 두 M 으로 쪼갰다.

**S (10행, 각 ≤20분)**
- 없음: M-416(화면 고르기·흐리게), M-417(화면 크기 키), M-422(붙여넣기 확인), M-538(홈페이지 Windows 절)
- 부분: M-407(경로별 마지막 탭 저장), M-408(닫기 키·닫기 확인 조건), M-409(접힌 때 펼치고 이동), M-418(줌), M-420(나눈 탭 상태 점·세션 줄 클릭), M-537(세션 보드 보기 키)

**M (10행, 각 ≈ 2단위)**
- 없음: M-402(제목 막대 두 번 누르기 60% 전환), M-404(펼치기·접기 애니메이션), M-415a(나누기 순수 연산), M-415b(허브 다중 화면 + 셸 현재 폴더 읽기), M-415c(`PaneView` 재귀 배치), M-423(터미널 글자 크기), M-424a(테마 데이터·적용), M-424b(테마 설정 화면)
- 부분: M-431(/bg 이어받기 카드 규칙, 먼저 실제 `claude --bg` 실측 필요), M-527(보드 글자 크기 배율)

**포함(따로 세지 않음, 9행)**: M-410·M-411 → M-409 / M-419 → M-415b / M-421 → M-423·M-424 / M-524 → M-404 / M-526 → M-423·M-424b / M-528 → 자율주행 연결 행 / M-530·M-539 → 각 기능 행

묶음 순서 제안(의존): M-415a → M-415b → M-415c → (M-416·M-417·M-418·M-419·M-420), M-409 는 M-415b 보다 먼저, M-423 → M-424a → M-424b, M-404 와 M-402 는 `window.rs` 를 같이 건드리므로 한 사람이.

## 확인한 근거의 한계

- 있음 42행 가운데 실제 Windows·실제 Claude Code 에서 돌려 본 것은 §11.2·§11.4·§11.5 의 표에 있는 것뿐이다. 나머지는 SPEC 문장 또는 코드 줄을 읽어 판정했다. 실기 미확인 꼬리표(자기선언 #7·#12·#13·#15·#16·#17·#20)가 걸린 행은 근거 칸에 번호를 적었다.
- M-403·M-413·M-414·M-533 의 세부(보드 위치 즉시 이동, 번호 배지의 키 추종, 더블 클릭 단어 선택, 노란 글자)는 코드에서 확인하지 못해 근거 칸에 「미확인」으로 적었다.
- M-431 은 mac 쪽 `/bg` 감지 방식(`Sources/ClaudeBoard/EmbeddedTerminal.swift:1026,1162`)을 줄 단위로 끝까지 읽지 않았다. 이식 방안에 「mac 소스 해석 필요」로 표시했다.
- M-402 의 Tauri 끌기 영역 더블 클릭 기본 동작(최대화 여부)은 실행해 보지 않았다.
- 화면 나누기 기본 키 후보(Ctrl+Alt+D 등)와 글자 크기 키 후보는 제안이며 충돌은 실기(AltGr 배열 포함)에서 가려야 한다.
