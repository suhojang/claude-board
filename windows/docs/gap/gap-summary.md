# Windows 격차 한 장 요약

macOS 기능을 Windows 로 모두 옮기기 위한 격차 조사 여섯 조각(`matrix-s1.md`~`matrix-s6.md`)을 한 장으로 모은 것이다.
행별 근거·구현 방법·시험은 각 조각이 소유한다. 이 문서는 개수·이식불가 목록·HIGH·사용자가 정할 일만 둔다. 작업 순서는 `plan.md` 가 소유한다.

## 1. 상태별 개수

세는 명령(저장소 맨 위에서, Git Bash):

```sh
cd windows/docs/gap
# s1·s2·s4·s5: 상태가 셋째 칸
for f in matrix-s1.md matrix-s2.md matrix-s4.md matrix-s5.md; do grep -E '^\| [MC]-[0-9]+' $f | awk -F'|' -v f=$f '{s=$3; gsub(/ /,"",s); sub(/\*\*HIGH\*\*/,"",s); c[s]++} END{for(k in c) print f, k, c[k]}'; done
# s3: 상태가 넷째 칸
grep -E '^\| M-7[0-9]+' matrix-s3.md | awk -F'|' '{s=$4; gsub(/ /,"",s); c[s]++} END{for(k in c) print "matrix-s3.md", k, c[k]}'
# s6: 상태가 넷째 칸, 괄호 꼬리는 뗀다, 같은 ID 가 두 번 나오는 줄은 한 번만
grep -E '^\| C-[0-9]+ \|' matrix-s6.md | awk -F'|' '!seen[$2]++{s=$4; gsub(/ /,"",s); sub(/\(.*/,"",s); sub(/→.*/,"",s); c[s]++} END{for(k in c) print "matrix-s6.md", k, c[k]}'
```

| 조각 | 영역 | 행 | 있음 | 부분 | 없음 | 이식불가 |
|---|---|---|---|---|---|---|
| s1 | 보드·카드 · 세션 메뉴 · 창 크기 · 알림 패널 · 계정·사용량 · 업데이트 · 설치·제거 (M) | 92 | 77 | 6 | 6 | 3 |
| s2 | 내장 터미널 · 메뉴·단축키·설정 · md-render · TUI·CLI·hook (M, M-415·M-424 를 쪼개 +3) | 72 | 42 | 17 | 12 | 1 |
| s3 | 자율주행 사용자 기능 (M) | 86 | 3 | 21 | 62 | 0 |
| s4 | 설정 키 · 분산 알림 · CLI 인자 · 메뉴 · 단축키 (C) | 129 | 74 | 6 | 46 | 3 |
| s5 | 보드 MARK 절 · 파일 약속 · hook · 패키징 · OS 통합 · 기타 (C) | 169 | 91 | 30 | 21 | 27 |
| s6 | 자율주행 규칙 · 보드 자율주행 · 엔진 (C) | 92 | 11 | 19 | 59 | 3 |
| **합계** | | **640** | **298** | **99** | **206** | **37** |

부분과 없음을 합한 **305행**이 할 일이다. s5 의 부분 30행 가운데 8행이 HIGH 다(§3).

### 1.1 어느 조각에도 없던 20행 (보충 분류)

원본 두 목록(`mac-user-features.md`·`mac-code-features.md`)에는 있는데 조각 여섯이 다루지 않은 행이 20개 있다. 세는 명령:

```sh
cd windows/docs/gap
grep -hoE '^\| (M|C)-[0-9]+' mac-user-features.md mac-code-features.md | sed 's/| //' | sort -u > /tmp/src.txt
grep -hoE '^\| (M|C)-[0-9]+' matrix-s*.md | sed 's/| //' | sort -u > /tmp/mat.txt
comm -23 /tmp/src.txt /tmp/mat.txt   # 아래 표의 20개가 나와야 한다
```

이 문서가 분류한다. 판정은 파일 이름과 줄을 읽고 한 것이다(코드를 돌려 보지 않았다).

| ID | 내용 | 상태 | 근거 · 맡는 곳 |
|---|---|---|---|
| C-001 | Accounts 규칙 | 있음 | `app/src-tauri/src/accounts.rs`, SPEC §5.5 |
| C-002 | AutoSwitch 규칙 | 있음 | `app/src-tauri/src/autoswitch.rs`, 공유 표 `rules-table/autoswitch.json`(65줄) |
| C-003 | BoardLog(시험 빌드 로그 자리 분리) | 부분 | 시험 빌드 뿌리 분리가 없다. `plan.md` 의 M-780 과 같은 작업 |
| C-004 | 보드 규칙 포트 25종 | 있음(구조 다름) | Windows 보드는 포트 대신 공유 규칙 표로 맞춘다(s5 「공유 약속 점검 결과」) |
| C-005 | SessionControl | 있음 | `app/src-tauri/src/session_action.rs`, SPEC §5.7 |
| C-006 | SessionScan | 있음 | `app/src-tauri/src/store/scan_table.rs`, `rules-table/session-scan.json` |
| C-007 | Sessions(숨김 `handedTo`·`parkedFrom`) | 부분 | 묶음·정렬은 있음. 숨김은 M-030 과 같은 작업 |
| C-008 | Shortcuts | 있음 | `app/src/lib/shortcuts/rules.ts`(예약 키 `reserved`), `rules.test.ts` |
| C-009 | TabPairing | 있음 | 공유 표 `rules-table/pairing.json`(25줄) |
| C-010 | Terminals(AppleScript 글자) | 이식불가 | 대체 있음: 콘솔 입력·UI Automation(`app/src-tauri/src/drive.rs`, SPEC §5.7) |
| C-011 | Updates | 있음 | `app/src-tauri/src/updater.rs`, SPEC §5.8 |
| C-012 | Usage | 부분 | HIGH-1 과 같은 작업 |
| M-110 | 위에 고정 | 있음 | 동작 `pin`(`app/src/lib/shortcuts/actions.ts:35`), 설정 `pinned`(C-121) |
| M-307 | 필요 환경 | 있음 | `windows/README.md` 「필요한 환경」(Windows 10 1809 이상) |
| M-308 | 제거 | 부분 | 남은 자율주행 작업 스케줄러 등록을 안 지운다. C-330 과 같은 작업 |
| M-309 | settings.json 복원 | 있음 | `windows/docs/설치 가이드.md` 「settings.json 을 원래대로 되돌리기」, `crates/core/src/hooks.rs:154` |
| M-310 | 라이선스·고지 | 있음 | `windows/packaging/THIRD_PARTY_NOTICES.txt` |
| M-311 | 앱 크기 안내 | 이식불가(해당 없음) | 엔진 크기 안내는 macOS 판 정보다 |
| M-312 | 3.0.0 처음 한 번 | 이식불가(해당 없음) | Windows 첫 판(2.12)부터 터미널이 있다 |
| M-313 | 문제 해결 안내 | 있음 | `windows/docs/설치 가이드.md` §6. 「알림 안 뜸 → 보드 실행 여부」 문장은 HIGH-2 작업 때 함께 고친다 |

보충 분류의 부분 4행(C-003·C-007·C-012·M-308)을 더하면 할 일은 **309행**이다.

### 1.2 같은 동작을 가리키는 C 행과 M 행

다음 묶음은 행이 여럿이지만 일은 하나다. `plan.md` 는 한 묶음을 작업 묶음(WP) 하나 또는 앞뒤로 이은 WP 몇 개에 둔다.

| 동작 | 행 |
|---|---|
| 사용량 `five_hour` 허용(HIGH-1) | M-023 · C-012 · C-067 · C-077 · C-181 · C-317 |
| 알림 패널은 보드가 떠 있을 때만(HIGH-2) | M-155 · C-221 · C-297 · C-301 · C-310 · C-321 |
| 보드 정상 종료 요청과 설치 스크립트 | M-256 · C-061 · C-062 · C-091 · C-190 · C-212 · C-327 |
| 이어받은 세션 숨기기(`continued-in`, `/bg`) | M-030 · M-431 · C-007 |
| 보드 글자 크기 배율 | M-107 · M-527 · C-065 · C-126 · C-283~C-286 |
| 터미널 글자 크기 | M-423 · M-526 · C-137 · C-238 · C-279~C-282 · C-386 |
| 터미널 테마 | M-421 · M-424a · M-424b · C-086 · C-100 · C-138 · C-385 |
| 펼치기·접기 애니메이션 | M-404 · M-524 · C-085 · C-139 |
| 제목 막대 두 번 누르기 60% 전환 | M-402 · C-361 |
| 화면 나누기 | M-415a·b·c · M-416~M-420 · C-095 · C-237 · C-265~C-278 |
| 보드 보기 키 | M-537 · C-242 |
| 제거 때 작업 스케줄러 정리 | M-308 · C-330 |
| 자율주행 규칙 파일 하나 | s6 의 C-013~C-060 한 행 · s5 의 C-388~C-399 · s3 의 M 행(그 규칙을 쓰는 기능) |

## 2. 이식불가 목록

37행(+보충 3행). 「대체」는 Windows 에서 같은 목적을 이루는 수단이다. 실기 확인이 남은 행은 `plan.md` 의 마지막 확인 묶음(WZ-3)이 맡는다.

| ID | macOS 기술 | Windows 대체 | 남은 확인 |
|---|---|---|---|
| M-033 · C-063 | AppKit `acceptsFirstMouse`·`NSHostingView` | 웹뷰는 첫 클릭을 그대로 받는다 | GUI 로 첫 클릭 전달 확인(S) |
| M-305 · C-324 · C-329 | pkg·dmg·Gatekeeper·`pkgbuild`·`hdiutil` | NSIS `setup.exe`·zip·SmartScreen·`.sha256` | 없음 |
| M-306 | TCC 자동화 권한 창 | 콘솔 입력·UI Automation 은 권한 창이 없다 | 없음 |
| M-536 · C-233 | 메뉴 막대·표준 편집 메뉴 | 트레이 메뉴 + 바꿀 수 있는 키 | 없음 |
| C-076 · C-101 · C-381 | `ps`·`sysctl`·`kill -0` | `crates/core/src/proc.rs`(NtQuery, `pid_ctime`) | 없음 |
| C-088 · C-191 · C-328 | LaunchAgent·zsh rc 블록 | HKCU `Run` 값, `setup --app`. zsh 블록의 「꺼진 보드 띄우기」는 M-304(PowerShell 프로필)로 옮긴다 | `Run` 값 실기(자체 선언 12, S) |
| C-090 | AppleScript 로 다른 터미널 조작 | 콘솔 입력·UI Automation(최선 노력) | 실제 Claude Code(자체 선언 7·8) |
| C-092 | libghostty·Ghostty 설정 읽기 | xterm.js + ConPTY. 글꼴·테마는 설정 화면으로(plan 의 터미널 묶음) | 없음 |
| C-178 · C-179 | 키체인 | `.credentials.json`, DPAPI 금고 | 실계정 필드 이름(자체 선언 11, 계정 필요) |
| C-187 · C-331 | python3 hook·사본 둘 | `claude-board-hook.exe` 하나, 표 시험 | 없음 |
| C-202 | launchd 표준 출력 리다이렉트 | 엔진이 `engine.log` 를 직접 쓴다 | 이름 맞춤 여부는 사용자 결정(§4 D9) |
| C-287 | `ps -o ppid,tty` | `proc.rs find_claude` | 실제 `--bg` 프로세스 모양(자체 선언 16, S) |
| C-296 | `/dev/<tty>` OSC 제목 | `crates/core/src/console.rs` 콘솔 제목 | 보드 탭·Windows Terminal 실기(S) |
| C-323 · C-325 | `swiftc`·`codesign`·`gh release`(Latest) | `cargo`·`npm run tauri build`·`windows.yml`(태그 `windows-v`, Latest 아님) | 없음 |
| C-326 | 자체 서명 인증서 | **대체 없음**: 코드 서명 없음, SmartScreen 경고. 인증서는 비용이 드는 사람 결정 | - |
| C-334 | `tools/split-board.py` 일회성 도구 | **필요 없음** | - |
| C-366 | `NSWorkspace` 번들 id 목록 | `terminal.rs DOCK`(Windows Terminal·PowerShell·cmd·Git Bash·WSL). Orca 항목 없음 | 없음 |
| C-370 | `NSCursor` 우회 | CSS `cursor: pointer` | 없음 |
| C-401 | `ClaudeStatus.swift`(빌드 안 하는 옛 앱) | **필요 없음**(트레이가 대신) | - |
| C-402 | `AppIcon.swift`·`iconutil` | `app/src-tauri/icons/` | `.ico` 만드는 절차 확인(S) |
| C-166 · C-167 | WKContentRuleList 컴파일 지연 시험 장치 | **대체 없음**: WebView2 에는 그 컴파일 단계가 없다 | - |
| C-031 | Seatbelt 판정 샌드박스 프로필 | WSL 은 Claude 샌드박스(`wsl_env.rs`), 네이티브는 「샌드박스 없이」 동의. 순수 부분 `apJudgeNet` 만 WSL 허용 목록에 쓴다(plan 의 J3) | - |
| C-119 | WKWebView 보고서 뷰어 | WebView2 + `WebResourceRequested` 로 바깥 요청 차단. **구현이 없어 plan 의 R3 묶음이 만든다** | - |
| C-336 | `sandbox-exec` 시험 한 번 | `ExecEnv::check_ready`(WSL 은 bwrap·socat) | 없음 |
| C-327 | 설치 스크립트가 보드를 정상 종료 요청 | 「이식불가」로 적혔지만 동작이 비어 있다. **plan 의 W0-4 가 만든다** | - |
| C-010 · M-311 · M-312 | 보충 분류(§1.1) | 위 §1.1 | - |

## 3. HIGH — macOS 와 Windows 가 지금 같은 약속에서 어긋난 것

정본은 `matrix-s5.md` 「HIGH 목록」이다. 여기는 요약이다.

| HIGH | 무엇이 어긋나나 | 사용자에게 보이는 것 | 맡는 WP |
|---|---|---|---|
| HIGH-1 (C-067·C-077·C-181·C-317, + M-023·C-012) | `usage.rs:160` 이 `five_hour` 가 없거나 null 이면 응답 전체를 실패로 본다. 공유 표 `rules-table/usage.json` 의 `only` 다섯 줄이 이 어긋남을 가려 시험이 초록이다 | 5시간 한도가 없는 요금제(Ultra)에서 한도 카드가 비고 「불러오지 못했습니다」 | W0-1 |
| HIGH-2 (C-297·C-301·C-310·C-321, + M-155·C-221) | macOS 는 보드가 안 떠 있으면 알림 패널을 띄우지 않는다. Windows hook 은 늘 띄운다. `hook-table` 이 `--activate` 를 표에서 빼서 표 시험이 못 잡는다 | 보드를 끈 동안에도 알림 패널이 뜬다 | W0-2 |

HIGH 가 아닌 큰 어긋남(MED): 설치 스크립트가 보드를 `Stop-Process -Force` 해 보드 탭 세션이 확인 없이 끊긴다(C-190·C-327·M-256 → W0-3·W0-4).

## 4. 사용자가 정할 일 (권고 포함)

| # | 정할 일 | 사정 | 권고 |
|---|---|---|---|
| D1 | 저장소 맨 위 공유 표(`rules-table/usage.json`, `hook-table/*`) 고치기 | Windows 규칙은 `windows/` 아래만 고치는 것이 원칙이다. 그런데 HIGH-1·HIGH-2 를 고치면 표의 `only windows` 줄이 실패하고, HIGH-2 의 「보드 안 떠 있음 → 패널 없음」 시나리오는 표에 더해야 양쪽이 함께 시험된다 | **고친다.** 표는 macOS 소스가 아니라 두 판이 공유하는 약속 데이터다. 바꾸는 줄은 macOS 의 지금 동작과 같아지는 방향뿐이라 macOS 시험도 초록으로 남는다. PR 설명에 맨 위 파일을 건드린 까닭을 적는다 |
| D2 | `.github/workflows/windows.yml` 경로 목록(C-333)과 `site/index.html` 의 Windows 절(M-538) | 둘 다 `windows/` 밖이다. `windows.yml` 은 Windows 전용 작업 흐름이고, `site/index.html` 은 macOS 홈페이지다 | `windows.yml` 은 **고친다**(Windows 가 소유한 파일). `site/index.html` 은 **고치지 않고** `windows/README.md` 로 가는 링크 한 줄만 청한다. 둘 다 못 고치게 하면 M-538 은 「저장소 소유자 몫」으로 PR 에 적는다 |
| D3 | M-100 미니 최소 높이 144 대 110 | macOS 는 300×110. Windows 는 144 이고 까닭이 문서에 없다. Windows 는 직접 그린 제목 막대 줄이 미니에도 있다 | **실측 뒤 정한다.** W1-2 가 110·128·144 세 값의 미니 스크린샷을 찍어 세션 줄 하나가 잘리지 않는 가장 작은 값을 고른다. 잘리면 144 를 두고 SPEC 에 「제목 막대 몫만큼 크다」를 적는다 |
| D4 | WSL 작업 폴더 안내 문구 | 시트 안내는 「`\\wsl.localhost\<배포판>\` 아래 경로여야 합니다」인데 실제 규칙은 Windows 폴더(`C:\…`)도 받아 `/mnt/c/…` 로 연다(SPEC §12.7, CHANGELOG 39줄) | 문구를 규칙에 맞춘다: 「bash 문법으로 씁니다. 작업 폴더는 `\\wsl.localhost\<배포판>\` 아래 경로나 Windows 폴더입니다(Windows 폴더는 WSL 안에서 `/mnt/c/…` 로 엽니다).」 규칙을 좁히는 쪽은 권하지 않는다(이미 시험으로 통과한 동작이다) |
| D5 | 터미널 글꼴·테마·애니메이션 설정 설계 | macOS 는 Ghostty 설정 파일을 읽고 테마 485개를 보인다. Windows 는 글꼴 고정, 테마 하나 | 설정 키 셋: `terminalFontSize`(8~40, 기본 14), `terminalTheme`(이름, 기본 지금 색), `terminalAnimation`(기본 꺼짐). 테마 목록은 공개 라이선스 색 구성(iTerm2-Color-Schemes, MIT)에서 빌드 스크립트로 xterm `ITheme` JSON 을 만들어 싣고 `THIRD_PARTY_NOTICES.txt` 에 적는다. 글꼴 이름 고르기는 이번 범위에서 뺀다(macOS 도 크기만 바꾼다) |
| D6 | 빠진 단축키 23개의 기본 키 | Ctrl+W·Ctrl+D 등은 셸이 쓰고, Windows 는 Win 조합을 예약 키로 막는다(`rules.ts`). 기본 키 후보는 실기에서 AltGr 배열과 겹치는지 봐야 한다 | 기본값은 **Ctrl+Alt 계열**로 둔다: 보드 보기 Ctrl+Alt+0, 오른쪽 나누기 Ctrl+Alt+D, 아래 나누기 Ctrl+Alt+Shift+D, 앞뒤 화면 Ctrl+Alt+[ / ], 방향 이동 Ctrl+Alt+방향키, 크기 Ctrl+Alt+Shift+방향키, 고르게 Ctrl+Alt+=, 줌 Ctrl+Alt+Enter, 터미널 글자 Ctrl+= / Ctrl+Shift+= / Ctrl+- / Ctrl+0 은 터미널 칸 포커스일 때만, 보드 글자 Ctrl+Alt+Shift+= / - / 0 과 둘째 키. 실기에서 겹치면 그 줄만 「기본 없음」으로 둔다(바꿀 수 있는 표라 사용자가 정한다) |
| D7 | 바깥 서비스 기능(Jira·Confluence·Notion·Figma·webhook)의 검증 수준 | 계정 없이 진짜 서비스로는 확인할 수 없다 | 세 단계로 나눈다: ① Swift 시험을 옮긴 규칙 시험(진짜 같은 근거) ② 가짜 HTTP 서버(`adapters/http.rs` 앞에 로컬 서버)로 요청 모양·재전송·401/403/429 처리를 보는 왕복 시험 ③ 진짜 서비스 게시는 **미확인**으로 PR 에 적는다. webhook 은 로컬 수신 서버로 실제 HTTP 까지 확인할 수 있다. 사용자가 시험용 Atlassian·Notion 토큰을 주면 ③을 한 번 돌린다 |
| D8 | `adapters/secrets.rs` 의 모양(DPAPI 금고 재사용) | 보드의 DPAPI 는 `app/src-tauri/src/win.rs` 에 있고 엔진(`crates/autopilot`)은 그 크레이트를 못 쓴다. 비 Windows 에서는 금고가 평문이다(개발용) | DPAPI 두 함수를 `crates/core/src/dpapi.rs` 로 옮기고 `win.rs` 는 그것을 다시 내보낸다. 엔진은 `Secrets` 포트(`get`·`put`·`delete`, `ports.rs:299`)를 그대로 두고 `adapters/secrets.rs` 가 `<자율주행 뿌리>\private\secrets\<이름의 sha256 앞 32자>.bin` 에 DPAPI(현재 사용자, 보조 엔트로피 `claude-board-autopilot`)로 쓴다. 이름은 `[a-z0-9._-]{1,64}` 만 받고, 임시 파일 뒤 이름 바꾸기로 쓰고, 없는 것을 지워도 성공이다. **비 Windows 에서는 평문으로 쓰지 않고 오류를 낸다**(시험만 메모리 가짜 포트) |
| D9 | 엔진 로그 이름 `output.log`(C-202) | macOS 는 launchd 가 `output.log` 를 쓴다. Windows 엔진은 `engine.log`·`events.jsonl` 을 쓴다. 두 판이 서로의 실행 폴더를 읽는 일은 없다 | **맞추지 않는다.** SPEC §12.3 에 의도된 차이로 이미 적혀 있다 |
| D10 | 크기 단위 | 조각마다 M 의 뜻이 다르다(s1·s2·s3: 2단위, s4: 약 2시간, s5: 반나절, s6: 약 40분) | `plan.md` 는 S=1·M=2·L=4 단위(1단위 = 일꾼 20분)로 통일하고, 한 WP 는 1단위(25분 안)로 쪼갠다. 단위 수는 판단이지 잰 값이 아니다 |

## 5. 정직한 한계

- 개수는 조각 여섯의 표를 위 명령으로 센 값이다. 각 조각의 판정이 맞는지는 다시 보지 않았다(조각의 「정직한 한계」를 따른다).
- 보충 분류 20행은 파일 이름과 몇 줄을 읽고 판정했다. 코드를 돌리지 않았다.
- s4 의 「없음」 46행 가운데 단축키·설정 키 행은 기능 행(s1·s2)과 겹친다. 겹침은 §1.2 의 묶음으로만 줄였고 숫자 합계에서는 빼지 않았다.
