# 격차 행렬 S6 — 자율주행 규칙(A02)·보드 자율주행(A04)·엔진(A10)

범위: `mac-code-features.md` 의 C-013~C-060(A02, 48행), C-102~C-120(A04, 19행), C-335~C-359(A10, 25행) = 92행.
근거 위치: `windows/crates/autopilot/PORTED.json`(옮긴 규칙 6개), `src/**`, `tests/ported.rs`, `windows/docs/SPEC.md` §12, `windows/docs/gap/win-self-declared-gaps.md` 항목 2·3·4·26.
상태 말: **있음**(지문으로 옮김 / 동작으로 옮김) · **부분** · **없음** · **이식불가**(까닭 + 대체). 크기: S ≤20분(코딩+시험), M ≈40분, L ≈1시간 이상(쪼갠 단위 수를 적는다). 일꾼 단위 1 = S.
세는 명령(재현): `grep -c '"swift"' windows/crates/autopilot/PORTED.json`(옮긴 원본 수) · `ls Sources/AutopilotRules | wc -l`(원본 48) · `grep -c '#\[test\]' windows/crates/autopilot/tests/*.rs`(Rust 시험 수).
공통 사실: 규칙 48개 모두 `import Foundation` 뿐이다(AppKit·WebKit·Keychain 임포트 0건, `grep -n '^import' Sources/AutopilotRules/*.swift`). 그래서 macOS 전용 입력은 코드가 아니라 **포트 뒤의 어댑터**(Seatbelt·Keychain·inode·launchd)에만 있다.

## 1. A02 — 규칙 파일별 행 (C-013 ~ C-060)

| ID | 파일 | 상태 | 근거 |
|---|---|---|---|
| C-013 | BoardGit | 없음 | `rules/` 에 board_git 없음. `cli/roots.rs` 는 경로 겹침만 본다(git 폴더 바꿔치기 감지 아님) |
| C-014 | Branches | 없음 | 합치기·승격 없음(SPEC §12.9). `engine/decide.rs` 는 `Finish` 만 알고 가지 운명은 모른다 |
| C-015 | BuiltinVersions | 없음 | 버전 목록 데이터 없음. `grep -ri catalog windows/crates/autopilot/src` 0건 |
| C-016 | Carry | 없음 | next_start 이어 가기 규칙 없음 |
| C-017 | Checks | 있음(지문) | `rules/checks.rs` + `PORTED.json` 항목, 시험 `rules_checks.rs`(13). 머리 주석이 `apAfterCheck`(Inbox)를 가리키나 그 규칙은 Windows 에 없다(아래 C-029) |
| C-018 | Connections | 없음 | connections.json 규칙 없음. `adapters/secrets.rs` 는 1줄 빈 파일, `Secrets` 포트만 있다 |
| C-019 | Control | 있음(지문) | `rules/control.rs`, 시험 `rules_control.rs`(12). 동작 이름 6개(takeover·giveback 포함)는 있으나 CLI 는 4개만 받는다(`cli.rs:66`) |
| C-020 | Critique | 없음 | 판정 비판·탐침 없음. `grep -ri critic windows/crates/autopilot` 0건 |
| C-021 | Draft | 없음 | 초안 세션 없음(SPEC §12.9 에 「Draft 경로 권한 규칙」으로 명시) |
| C-022 | EngineGit | 있음(지문) | `adapters/git.rs` `ENGINE_GIT_HARDEN_ENV`(fsmonitor·protocol.allow·NO_LAZY_FETCH 등). 시험 `git_hardening.rs`(8). `apEngineGitEnv` 가 부르는 `apPrepGitEnv`(PrepGit)는 git.rs 가 안으로 합쳤다 |
| C-023 | Evidence | 부분 | `rules/evidence.rs` 는 MANIFEST 꼴·이름 규칙만. `apAddEvidence`(비밀값 가려 기록) 안 옮김(SPEC §12.9). `PORTED.json` 의 `tests` 가 `[]` 라 지문이 시험 파일을 안 지킨다 |
| C-024 | Formats | 없음 | ADF·storage·Notion 변환 없음 |
| C-025 | Gitlinks | 부분 | `adapters/git.rs:96` 이 `diff.ignoreSubmodules=all` 로 막고 `perform.rs:242` 가 `--ignore-submodules=all` 을 쓴다. `apGitlinkExcludes`·`apHasSubmodule`·`apSubmoduleReason` 은 없음 |
| C-026 | Harness | 없음 | 확인 지점 읽기·카드 없음. `engine/run/guard.rs` 의 `HARNESS_TOP` 은 쓰기 거부 목록이지 Harness.swift 와 다른 것 |
| C-027 | History | 없음 | 보드 화면 규칙, 지난 실행 화면 없음 |
| C-028 | Import | 없음 | 가져오기 없음 |
| C-029 | Inbox | 없음 | `inbox/` 폴링·받음/봤음 상태 없음(`grep -ri inbox windows/crates/autopilot/src` 는 checks.rs 주석 1건). 엔진의 재시도 판단은 `decide.rs` 자체 구현이라 `apAfterCheck`·`apAfterTurn` 의 「사람 말 대기」 분기가 없다 |
| C-030 | Instruction | 없음 | 지시 편집·줄 diff 없음 |
| C-031 | JudgeSandbox | 이식불가 | Seatbelt(`sandbox-exec`·SBPL·mach 서비스)에 묶인 프로필 생성. 대체: WSL 은 Claude 자체 샌드박스(`wsl_env.rs`, `sandbox: true`), 네이티브는 샌드박스 없음 동의(`rules/env_policy.rs`). 순수 부분 `apJudgeNet`(localhost 포트 목록 해석)만 WSL 허용 목록 입력으로 재사용 가능 |
| C-032 | Leftovers | 부분 | `perform.rs:367 restore_branches` 가 단위 끝 dirty 목록을 `dirty_start` 와 견주고 어긋나면 사유를 남긴다. `apLeftover` 결정·`apStashMessage`·stash 보관은 없음(`grep -ri stash` 0건) |
| C-033 | Links | 없음 | 자료 링크 종류 판정 없음 |
| C-034 | MCPRead | 없음 | MCP 읽기 세션 없음. `evidence.rs`·`guard.rs` 의 mcp 는 다른 용도(거부 목록) |
| C-035 | Meta | 없음 | 바깥 읽기 메타 없음 |
| C-036 | Misses | 없음 | `rules/records.rs` 에 `judge_misses` **표 SQL** 만 있다. 놓침 행·digest 규칙 없음 |
| C-037 | Multirun | 없음 | `stopline_slots`·`path_claims` **표 SQL**(`RECORDS_SCHEMA_V3`)만 있다. 슬롯·점유·TTL 규칙 없음(SPEC §12.9 「여러 실행 자리」) |
| C-038 | NewRepo | 없음 | 새 폴더 만들기 없음 |
| C-039 | Notify | 없음 | webhook·요약 없음. `grep -ri webhook windows/crates/autopilot` 0건 |
| C-040 | Outbox | 없음 | 올릴 글 없음 |
| C-041 | Ports | 부분 | `ports.rs` 에 10개(Clock·RunFiles·ExecEnv·ChildProcess·Git·Records·Usage·Http·Supervisor·Secrets). macOS 25종 중 Folders·StackFiles·VersionFeeds/Cache·RawFiles·ReportSource/Sink·Waiter·OutboxStore·EvidenceStore·ToolProbe·JudgeRunner·HarnessSource·DraftFiles·SkeletonWork·ProbeWorkspace 14종이 없고, `Secrets` 는 어댑터가 비었다 |
| C-042 | PrepGit | 없음 | 출발 준비 git 자리 확인 없음(SPEC §12.9). `cli/roots.rs`(드라이브 뿌리·홈·시스템 폴더 거부)는 별개 규칙 |
| C-043 | Promotion | 없음 | 승격 차례 기본값 없음 |
| C-044 | Prose | 없음 | `apPlain`·`apEscapeHTML`·`apSafeLink` 없음 |
| C-045 | Purge | 없음 | 지난 실행 원문 지우기 없음 |
| C-046 | Reading | 없음 | Jira·Confluence·Notion·Figma 읽기 없음. `adapters/http.rs`(ureq) 만 준비돼 있다 |
| C-047 | Records | 있음(지문, 한 곳 다름) | `rules/records.rs` 판 5·`RECORDS_MIGRATIONS`, `adapters/records_sqlite.rs`, 시험 `rules_records.rs`(7)·`records_sqlite.rs`(12). 다른 점: `unit_commits` 표는 만들되 엔진이 안 쓴다(SPEC §12.3) |
| C-048 | Report | 없음 | HTML 보고서 틀 없음 |
| C-049 | ReportGate | 없음 | 보고서 창 자체가 없다. 대체 후보: Tauri WebView2 요청 가로채기(`WebResourceRequested`) — 규칙(준비 전·실패·재시도 단계)은 순수라 그대로 옮길 수 있다 |
| C-050 | Scenarios | 없음 | 시나리오·기준 파싱 없음. 엔진 `model.rs` 가 `scenario` 칸을 그대로 둘 뿐 |
| C-051 | Sequence | 없음 | mermaid 부분집합 → SVG 없음 |
| C-052 | Skeleton | 없음 | 뼈대·생성기 계획 없음 |
| C-053 | SlotTable | 없음 | 보드 표 없음(Multirun 선행) |
| C-054 | Stack | 없음 | 스택 감지 없음 |
| C-055 | StartSettings | 없음 | 출발 확인 설정 줄 없음. 시작 시트 `startForm.ts` 는 모델 이름 꼴만 본다(SPEC §12.7.1) |
| C-056 | Stopline | 있음(지문, 한 곳 다름) | `rules/stopline.rs`, 시험 `rules_checks`·`usage.rs`(13). 다른 점: 5시간 한도 없는 요금제 처리·`apShowFiveHour` 추가(SPEC §12.9) |
| C-057 | Takeover | 없음 | CLI 가 `takeover`·`giveback` 을 거부한다(`cli.rs:65`). 규칙 파일·`takeover-check` 없음 |
| C-058 | Tickets | 없음 | 티켓 나무 없음. `model.rs`·`prompt.rs` 의 ticket 은 단위 칸 통과용 |
| C-059 | UnitCommits | 없음 | `unit_commits` 표 SQL 만 있다. 되돌림 훑기 없음(SPEC §12.9) |
| C-060 | Versions | 없음 | 버전 목록 받기·캐시 없음 |

## 2. A04 — 보드 자율주행 (C-102 ~ C-120)

Windows 보드 쪽 자산: `app/src-tauri/src/autopilot.rs`(1초마다 `runs/` 훑기, `run.json`·`queue.json`·지금 단위 `engine.json` 셋만 읽음, 끝난 실행 600초 유지, `autopilot_control` 은 pause·resume·stop), `AutopilotLine.svelte`, 시작 준비 시트 `app/src/lib/autopilot/`(프로젝트 폴더·단위 1~30·실행 환경·모델)(SPEC §12.7).

| ID | 대상 | 상태 | 근거 / 빠진 것 |
|---|---|---|---|
| C-102 | 뿌리·모델 읽기 | 부분 | 뿌리는 `%LOCALAPPDATA%/Claude Board[ Dev]/autopilot`(SPEC §12.3), run·queue 읽음. `tickets.json` 은 안 읽는다 |
| C-103 | 이어받기·돌려주기 | 없음 | CLI 거부, 보드 탭 명령·`takeover-check` 없음(README L166) |
| C-104 | 기록 저장소 읽기 | 없음 | 엔진만 sqlite 에 쓴다(`records_sqlite.rs`). 보드는 읽지 않는다 |
| C-105 | 작은 부품(SwiftUI) | 부분 | SwiftUI 는 이식불가. 대체 Svelte: `AutopilotLine.svelte` 한 줄만 있고 칩·카드·진행 막대 부품 모음은 없다 |
| C-106 | AutopilotStore | 부분 | 1초 훑기·mtime+길이 캐시·`control.json` 쓰기는 같다. 합치기 나중에·끝난 줄·알림 연동 없음 |
| C-107 | 자율주행 중 화면 | 부분 | 줄(상태·단위 n/전체·시간·비용·풀리는 시각)과 일시정지·재개·중단만. 단위 목록·멈출 선 자리 표·inbox·다시 출발·이어받기 화면 없음. `restart_from_intake` 는 CLI 에만 있고 보드 단추는 없다 |
| C-108 | 지난 실행 | 없음 | 목록·원문 지우기·이어 가기·보고서 열기 없음 |
| C-109 | 출발 화면 | 부분 | 시트가 `claude-autopilot start` 를 부른다. 주제·스택·연결·게시 방식·멈출 선·승격 차례·티켓 계획 칸이 없다 |
| C-110 | 그 자리 바꾸기 | 없음 | Carry·StartSettings·Promotion·Instruction 이 먼저 필요 |
| C-111 | 주제로 시작 2단계 | 없음 | 링크 읽기·뼈대·초안 세션 모두 없음 |
| C-112 | 판정 비판 | 없음 | Critique 선행 |
| C-113 | 가져오기 7단계 | 없음 | Import 선행 |
| C-114 | 합치기·승격 | 없음 | `finish` 하위 명령 없음(SPEC §12.9) |
| C-115 | 가져오기 화면 | 없음 | 같음 |
| C-116 | 끝 알림(APNotices) | 없음 | 알림 패널 연동 없음. Windows 일반 알림은 `notify.rs`(app)에 있으나 자율주행 끝·합치기 대기 알림은 없다 |
| C-117 | 연결·Keychain | 없음 | 대체 DPAPI 파일 저장소 계획만 있고 어댑터가 비었다(`adapters/secrets.rs`) |
| C-118 | 올릴 글 검수 | 없음 | outbox 선행 |
| C-119 | 보고서 뷰어(WebKit) | 이식불가 → 대체 | WKWebView·WKContentRuleList 는 이식불가. 대체: Tauri WebView2 + `WebResourceRequested` 로 http/ws/ftp 차단. 구현은 없음 |
| C-120 | 주제로 시작 | 없음 | AutopilotTopic 전체 없음 |

## 3. A10 — 엔진 (C-335 ~ C-359)

엔진 Windows 판: `src/bin/claude-autopilot.rs`(명령줄)·`claude-autopilot-engine.rs`, `cli/{start,run,inspect,roots}.rs`, `engine/decide.rs`(상태 기계, 시험 104), `engine/run/{load,perform,turn,guard,prompt,rows}.rs`, `stream.rs`(claude stream-json 파서), 어댑터 `files·git·records_sqlite·usage·http·supervisor·winproc·native_env·wsl_env`.

| ID | 대상 | 상태 | 근거 / 빠진 것 |
|---|---|---|---|
| C-335 | 공통 도구 | 있음(동작) | `RunFiles`·`Clock` 포트와 `adapters/files.rs`(원자 쓰기·잠금), `cli/run.rs` `engine_log` → `<실행 폴더>/engine.log` |
| C-336 | 시험 실행기 샌드박스 가능 판정 | 이식불가 | `sandbox-exec` 시험 한 번. 대체: `ExecEnv::check_ready`(WSL 은 bwrap·socat 확인, 네이티브는 늘 `sandbox:false`) |
| C-337 | 자식 프로세스 | 있음(동작) | `adapters/winproc.rs`(Job Object, kill_tree, 인터럽트). 다른 점: launchd 프로세스 그룹 대신 작업 스케줄러 + 엔진 잠금, 재기동 최대 약 60초(macOS 10초)(SPEC §12.9) |
| C-338 | 로그인 셸 환경 | 있음(동작, 다름) | `zsh -l` 환경 읽기 대신 `native_env.rs`·`wsl_env.rs` 가 고정 설정(`pinned/frozen.json` `claude_env`)에서 환경을 짠다. 실 Windows 10·다른 셸 실기는 미확인(gap 9) |
| C-339 | 사용률 | 있음(동작) | `adapters/usage.rs`(캐시 → API, `.credentials.json`). `.credentials.json` 필드 이름이 공식 문서에 없어 실패하면 「모름」(gap 11) |
| C-340 | 모델에게 주는 글 | 있음(동작) | `engine/run/prompt.rs first_message`·`rules/checks.rs` 의 재시도 글. inbox 말·`apInboxNowText` 는 없음 |
| C-341 | 하네스 사본·지문 | 부분 | 쓰기 거부(`guard.rs`)와 `run.extra.harness.folders` 읽기만. 고정 사본·FNV 지문 감시(`apHarnessChanges`·baseline)는 없음 |
| C-342 | 가지 | 부분 | `start` 가 단위 cwd 저장소마다 `git switch -c autopilot/<실행 id>`, 끝에 `restore_branches`. 워크트리·스토리 가지·가지 합치기(`merged`·`nothing`) 없음 |
| C-343 | PrepGit 실행 | 없음 | 위 C-042 |
| C-344 | 기록 저장소 | 부분 | 판 5·WAL·busy 8회(`records_sqlite.rs`)로 `runs`·`units`·`projects` 행을 쓴다(`rows.rs`). sets·misses·unit_commits 쓰기 없음 |
| C-345 | 자리 표 | 없음 | 표 SQL 만 |
| C-346 | scan-reverts | 없음 | `records` 하위 명령 없음 |
| C-347 | 엔진 본체 | 부분 | start→working→paused→finished(done/stopped/error)·멈출 선·시간·비용 상한·판정 재시도·다시 출발은 `decide.rs`. 빠진 것: `taken_over` 진행, inbox, 시험 실행기(시나리오), 슬롯 대기 |
| C-348 | control.json·이어받기 | 부분 | `poll_control`·`control_new`·`control_seen`·`restart_from_intake`·`reopen_intake`(`rules/control.rs`)는 있다. takeover(SIGSTOP 대응)·giveback·방향 바꿀 말 처리는 없다 |
| C-349 | 시작·끝·멈출 선 | 부분 | 끝에 작업 스케줄러 등록 해제(`run.rs unregister`), 멈출 선(`stopline.rs`). 「멈출 선 자리 함께 보기」(슬롯) 없음 |
| C-350 | 단위·claude 한 턴·판정 | 부분 | `turn.rs`(stream-json·예산·시간·턴 상한), `job_check`(`ExecEnv::run_check`, 네 셸 실측). 시나리오 판정 시험 실행기·판정 샌드박스 없음 |
| C-351 | 하위 명령 21종 | 부분 | macOS 최상위 21개(`main.swift:8242`: report·start·run·control·takeover-check·status·records·prerun·finish·outbox·connection·read·tickets·notify·seed·draft·critic·misses·revise·import·harness) 중 **start·run·control·status 4개**만 있다. Windows 만 `unregister` 를 더했다. `prerun` 은 `checks.rs prerun_card` 규칙만 있고 명령 없음 |
| C-352 | start·run | 있음(동작) | `cli/start.rs`(10단계 차례)·`cli/run.rs`. launchd plist 대신 작업 스케줄러(`adapters/supervisor.rs`, 로그온 + 1분 반복, 인자 `run <폴더> <고정 설정 해시>`). 시험 `cli.rs`(43)·`supervisor.rs`(22). PATH 에 없음·제거해도 등록 남음(gap 4) |
| C-353 | control·status·takeover-check | 부분 | control 4동작(pause·resume·stop·restart_from_intake)·status 있음. `takeover`·`giveback`·`--accept <카드 id>`·`takeover-check` 없음 |
| C-354 | outbox·connection | 없음 | 위 C-018·C-040·C-046 |
| C-355 | tickets·notify | 없음 | 위 C-039·C-058 |
| C-356 | read·근거 묶음 | 부분 | `rules/evidence.rs`(MANIFEST 꼴)만. 읽기 본체·MCP 읽기 세션 없음 |
| C-357 | seed·draft·critic·misses·revise | 없음 | `grep -ri 'draft\|critic\|revise' windows/crates/autopilot/src` 0건 |
| C-358 | import gather | 없음 | Import 선행 |
| C-359 | harness 하위 명령 | 없음 | Harness 선행 |

## 4. 옮기지 않은 규칙 파일 42개 — 파일별 상세 (a~f)

(a) 공개 함수 한 줄 · (b) 소유 모듈 · (c) macOS 전용 입력 → Windows 대체 · (d) 순수/입출력 · (e) 크기·Swift 시험 → Rust 시험 · (f) 선행.
시험 수는 `grep -c 'func test\|@Test'`, 단언 수는 `grep -c 'XCTAssert\|#expect'` 로 센 값이다(`Tests/AutopilotRulesTests/*.swift`). 전용 시험 파일이 없는 파일은 「전용 시험 없음」으로 적고 쓰는 시험이 든 파일을 가리킨다. 옮길 때 지문 항목(`PORTED.json`)과 Swift 시험 sha256 을 같이 단다.

### 순수 · 작은 것 (S)

| 파일(줄) | (a) 규칙 | (b) 모듈 | (c) macOS 입력 → 대체 | (d) | (e) 크기·시험 | (f) 선행 |
|---|---|---|---|---|---|---|
| BoardGit(43) | `apBoardGitChanged`(run.json 의 git 폴더 자리·inode 와 지금 비교, 바뀌면 까닭), `apBoardRefsPin`(GIT_DIR·refs 박기 인자) | `rules/board_git.rs` | inode 문자열 → Windows 파일 ID(볼륨 일련번호+파일 인덱스, `GetFileInformationByHandle`)를 문자열로 넘긴다. 규칙은 문자열 비교라 그대로 | 순수 | S · BoardGitTests 2/4 | 없음 |
| Gitlinks(44) | `apGitlinkPaths`·`apGitlinkExcludes`(`ls-files -z` 출력에서 gitlink 뽑기), `apHasSubmodule`, `apSubmoduleReason` | `rules/gitlinks.rs`(+`adapters/git.rs` 가 호출) | git 출력 경로가 `/` 구분이라 Windows 에서도 같다 | 순수 | S · GitlinksTests 4/10 | 없음 |
| Leftovers(68) | `apLeftover`(dirty·시작 때 dirty·이야기 가지·실행이 만듦 → 처리 결정), `apStashPaths`, `apStashMessage`, `apStashUnit` | `rules/leftovers.rs`(+`perform.rs restore_branches` 에 끼움) | `git stash push` 는 Windows git 에서 같음 | 순수(stash 실행은 `Git` 포트) | S · LeftoversTests 4/5 | 없음 |
| History(18) | `apHistoryPick`(프로젝트별 최근 실행 고르기) | `rules/history.rs`(보드용이면 `app/src-tauri` 로 복사 대신 크레이트 공유) | 없음 | 순수 | S · HistoryTests 1/1 | 없음 |
| Carry(33) | `APCarryRow`, `apOpenParked`(이어 간 줄 밖의 열린 미룬 몫) | `rules/carry.rs` | 없음 | 순수 | S · 전용 시험 없음(StartTests 안 일부) → 의미를 읽어 새 시험 3~4개 | 없음 |
| Links(44) | `apLinkInfo`(Figma·Confluence·Notion·Jira·웹 구분), `apLinkAddProblem` | `rules/links.rs` | 없음 | 순수 | S · TopicTests(Links 9 참조) | 없음 |
| Instruction(56) | `apLineDiff`(줄 diff), `apDiffCount`, `apInstructionHead`, `apInstructionSaveProblem` | `rules/instruction.rs` | 없음 | 순수 | S · StartTests(Instruction 10 참조) | 없음 |
| StartSettings(59) | `apModelOptions`, `apStopOptions`, `apSettingsProblems`, `apStartSettings`, `apStartSettingsNote` | `rules/start_settings.rs`(시작 시트 `startForm.ts` 와 칸 목록을 맞춘다) | 없음 | 순수 | S · StartTests(StartSettings 9 참조) | 없음 |
| ReportGate(79) | `APRuleGate` 단계(준비 전·실패·다시 시도), `apRuleGateWhy`, 안내 글 | `rules/report_gate.rs` | WKContentRuleList 컴파일 → WebView2 `WebResourceRequested` 필터 등록(앱 쪽) | 순수(단계 기계) | S · ReportGateTests 2/9 | 없음 |
| Promotion(58) | `apBranchRoles`, `apDefaultPromotion`, `apPromotionProblems`, `apPromotionChoices` | `rules/promotion.rs` | 없음 | 순수 | S · PromotionTests 1/2(+StartTests 4 참조) | Branches(`APStep` 타입) |
| Purge(89) | `apPurgeCheck`(끝났나·합치기 대기·워크트리 남음), `apPurgeKept`, `apPurgeRaw` | `rules/purge.rs` + `RawFiles` 포트(`adapters/files.rs`) | 폴더 지우기 → Windows 읽기 전용 속성·열린 핸들 때문에 재시도 필요(어댑터) | 순수 + 입출력(`apPurgeRaw`) | S · StartTests(Purge 9 참조) | 없음 |
| Prose(53) | `apPlain`, `apEscapeHTML`, `apSafeLink` | `rules/prose.rs` | 없음 | 순수 | S · 전용 시험 없음(ReportTests 3 참조) → 직접 시험 추가 | 없음 |
| SlotTable(87) | `apSlotTable`, `apSlotStateText`, `apSlotPPText` | `rules/slot_table.rs` | 없음 | 순수 | S · SlotTableTests 3/9 | Multirun |
| NewRepo(106) | `apNewRepoCheck`(부모·이름·홈·경로 상태), `apNewRepoSteps`(git init·빈 커밋·가지), `apCreateRepo` | `rules/new_repo.rs` + `Folders`·`Git` 포트 | 이름 검사에 Windows 예약어(CON·NUL…)·드라이브 뿌리·`\\?\` 를 더해야 한다 | 순수 + 입출력(`apCreateRepo`) | S · TopicTests(NewRepo 10 참조) | Ports 의 `Folders` |
| BuiltinVersions(8) | `apBuiltinCatalogJSON`(앱에 든 버전 목록 데이터) | `rules/builtin_versions.rs`(`include_str!`) | 없음. 데이터 날짜가 박혀 있어 옮길 때 같은 값을 쓴다 | 데이터 | S · VersionsTests(2 참조) | Versions(타입) |

### 순수 · 중간 (M)

| 파일(줄) | (a) 규칙 | (b) 모듈 | (c) macOS 입력 → 대체 | (d) | (e) 크기·시험 | (f) 선행 |
|---|---|---|---|---|---|---|
| Branches(203) | `apStoryRepos`, `apPromotedRows`, `apFailedRows`, `apUnresolved`, `apStepDone`, `apMergeSources`, `apMergeOpen`, `apMergeMark`, `apDiscardRows`(가지 운명 `APRefFate`), `apCarriesBase`, `apFinishRoot` | `rules/branches.rs` | `apFinishRoot` 의 dev 표시는 `Claude Board Dev` 경로 규칙과 맞춘다 | 순수(JSON → `serde_json::Value`) | M · BranchesTests 6/12 | 없음 |
| PrepGit(240) | `apPrepGitCheck`(.git 꼴·gitdir 파일·config·gitlink 검사 → top·gitDir·commonDir·block), `apPrepGitBlockText`, `apPrepShortPath`, `apPrepGitEnv`, `apPrepGitReadEnv` | `rules/prep_git.rs` + `adapters/prep_git_world.rs`(`APPrepGitWorld`) | lstat·realpath·inode → `symlink_metadata`+`FILE_ATTRIBUTE_REPARSE_POINT`(junction·심볼릭 링크), `dunce::canonicalize`, 파일 ID. `~/` 줄임은 `%USERPROFILE%` 와 `\` 로 | 순수(규칙) + 입출력(world) | M · PrepGitTests 5/14 | BoardGit, Gitlinks. `git.rs` 의 환경 걸러내기와 한 곳으로 합치기 |
| Formats(248) | `APDoc` → `apADF`·`apStorage`·`apNotionBlocks`, `apDocClamp`·`apBatches`, `apDocParse`·`apDocJSON`, `apDocPlainLines` | `rules/formats.rs` | 없음 | 순수 | M · PublishTests(Formats 25 참조) | Prose |
| Sequence(381) | `apParseSequence`(mermaid 부분집합), `apSequenceSVG`, `apTextWidth` | `rules/sequence.rs` | 글 폭 계산이 글꼴 표 근사라 플랫폼 무관 | 순수 | M · ReportTests(Sequence 12 참조) | Prose |
| Inbox(276) | `apInboxCompose`·`apInboxParse`·`apInboxNameOK`, 상태 바인딩 `apInboxBind`·`apInboxNowFor`·`apInboxNextFor`, 문구 `apInboxNowText`·`apInboxNextText`, 흐름 판단 `apAfterTurn`·`apAfterCheck`, 닫기 `apInboxCloseUnit`·`apInboxCloseRun`, 받기 `apInboxReceive`(`APInboxFiles` 포트), 보내기 `apInboxSend` | `rules/inbox.rs` + `adapters/files.rs` 의 inbox 읽기 + `decide.rs` 에 `apAfterCheck` 분기 연결 | 파일 경로만. 시각 이름 `<시각>.md` 에서 `:` 를 안 쓰는지 확인(Windows 금지 문자) | 순수 + 입출력(`apInboxReceive`) | M · InboxTests 19/51 | 없음(Control 은 이미 옮김). 엔진 연결은 `decide.rs` 재시도 로직과 겹치니 같이 고친다 |
| Multirun(288) | `apUsageSteps`, 슬롯 `APSlot`·`apSlotLive`·`apSlotSize`·`apSlotDecide`·`apTakeSlot`·`apBeatSlot`·`apReleaseSlot`(`APSlotBook` 포트), 점유 `apPathOverlap`·`apClaimKeys`·`apClaimPaths`·`apReleaseClaims`(`APClaimBook`·`APClaimProbe`), 재시도 `apBusyRetryDelay` | `rules/multirun.rs` + `adapters/records_sqlite.rs` 확장(표는 이미 있음) | `kill(pid,0)` → `OpenProcess`+종료 코드(`winproc`). 경로 겹침 비교는 대소문자 무시·`\`·드라이브 문자 규칙으로 바꿔야 한다 | 순수 + 입출력(book 포트) | M · MultirunTests 13/60 | 없음. 점유 키는 `Critique.swift:77 apPathKey` 가 필요하니 그 한 함수를 먼저 뺀다 |
| Stack(288) | `apDetectStack`(파일 사전 / 포트), `apTopicHits`·`apTopicStack`, `apStackConflicts`, 후보 파일 목록 | `rules/stack.rs` + `StackFiles` 포트 | 경로 `/` 상대 이름이라 같다. 읽기는 `adapters/files.rs` | 순수 + 입출력(포트판) | M · TopicTests(Stack 9)·DraftTests(Stack 22 참조) | `StackFiles` 포트 |
| Scenarios(429) | `apParseScenarios`·`apParseCriteria`, `apScenarioPathOK`·`apCriterionIdOK`, `apScenarioCriterionProblems`·`apCriteriaGaps`, 카드 `apCriterionCard`·`apCriterionAnswer`, `apScenarioRun`·`apEnvCheck`(`APToolProbe`) | `rules/scenarios.rs` + `ToolProbe` 어댑터 | 도구 있는지 확인 `which` → `where.exe`/`CreateProcess` 탐색. 브라우저 드라이버(Playwright 등)는 Windows 경로 차이 | 순수 + 입출력(`apEnvCheck`) | M · ScenariosTests 16/75(그중 JudgeSandbox 참조 24는 이식불가라 제외) | `ToolProbe` 포트. 엔진 `Checks` 는 이미 있음 |
| Versions(230) | `apParseSpring`·`apParseEol`·`apParseNpmTags`·`apParsePyPI`, `apBuildCatalog`, `apLoadCatalog`(피드·캐시 포트), `apCatalogLabel` | `rules/versions.rs` + `VersionFeeds`·`VersionCache` 어댑터(`http.rs` 재사용) | 없음. 캐시 파일은 `%LOCALAPPDATA%` 아래 | 순수(파서) + 입출력(`apLoadCatalog`) | M · VersionsTests 7/23 | 없음. BuiltinVersions 가 이 타입을 쓴다 |
| Skeleton(319) | `apSkeletonPlan`(스택별 생성기 단계), `apFastAPITemplate`·`apComposeTemplate`, `apSkeletonToolProblems`, `apMakeSkeleton`(`APSkeletonWork`·`APToolProbe`), `apSeedParse`·`apSeedProblem`, `apScenarioCommitMessage` | `rules/skeleton.rs` + `SkeletonWork` 어댑터 | 외부 생성기(`npm create`·`gradle init`·`start.spring.io`)는 Windows 에서 `npm.cmd`·`gradlew.bat` 라 `.cmd` 를 `cmd.exe` 없이 못 띄운다(`native_env.rs` 머리가 `.cmd` 를 거부하는 것과 충돌) — 어댑터가 따로 정한다 | 순수(계획) + 입출력(실행) | M · DraftTests(Skeleton 32 참조) | Stack, Draft(타입 1개), `ToolProbe` |
| MCPRead(213) | `apMCPServers`(`~/.claude.json`·`.mcp.json` 에서 서버 찾기), `apMCPConfigJSON`, `apMCPAllowRules`·`apMCPDenyRules`·`apMCPToolAllowed`·`apGlob`, `apMCPReadArgs`, `apMCPPrompt`, `apMCPOutput`, `apMCPMeta` | `rules/mcp_read.rs` | `~/.claude.json` → `%USERPROFILE%/.claude.json`. claude 인자는 `native_env`/`wsl_env` 가 만든다 | 순수 | M · ReadingTests(MCPRead 20 참조) | Meta, Connections(1) |
| Connections(357) | `APService`·`APConnection`·`apParseConnections`·`apConnectionsJSON`, `apConnectionIDOK`, `apSecretService`, `apSiteCheck`·`apWebhookCheck`(https 만, 시험 빌드만 127.0.0.1), `apServiceBase`, `apExpiry`·`apExpiryLabel`, `APAuth`·`apAuthHeader`, `apCheckRequest`·`apCheckOutcome`·`apCheckConnection` | `rules/connections.rs` + `adapters/secrets.rs`(DPAPI 파일) | Keychain 서비스 `Claude Board-connection` → DPAPI 로 감싼 파일. 시각은 `chrono` | 순수 + 입출력(`apCheckConnection` 은 `Secrets`·`Http` 포트) | M · PublishTests(Connections 76 참조) | `Secrets`·`Http`·`Clock` 포트(이미 있음), 어댑터 `secrets.rs` 새로 |
| Ports(208) | 포트 25종 정의(위 C-041) | `ports.rs` | Keychain·Seatbelt 는 어댑터 자리 | 정의 | M · 시험 없음(트레이트) | 각 기능이 필요할 때 하나씩 더한다(미리 다 만들지 않는다) |
| UnitCommits(291) | `apFullSHA`·`apRevertSHA`·`apRefNameOK`, `apUnitCommitRows`·`apFinishCommitRows`, `apRevertTargets`·`apRevertRanges`, `apScanReverts`(`APRevertWorld`), `apRevertMisses` | `rules/unit_commits.rs` + `Git` 포트 호출 | `git log` 파싱만. 줄바꿈 CRLF 에 주의 | 순수 + 입출력(world) | M · UnitCommitsTests 16/47 | Misses(`APMiss` 타입), Takeover(1 심볼), Records(이미 있음) |

### 순수 · 큰 것 (L, 쪼갠다)

| 파일(줄) | (a) 규칙 | (b) 모듈 | (c) macOS 입력 → 대체 | (d) | (e) 크기·시험 | (f) 선행 |
|---|---|---|---|---|---|---|
| Meta(526) | 타입(목차·필드·링크·섹션·프레임), `apMetaJSON`·`apMetaCheck`·`apMetaClamp`, 믿지 않는 글 감싸기 `apMetaWrapUntrusted`·`apDefangMarkers`, 마크업 `apStripMarkup`·`apMarkupChunks`·`apChunked`, 비밀 가리기 `apRedact`·`apMetaRedact` | `rules/meta.rs` | 정규식 의미 차이(Swift `NSRegularExpression` ↔ Rust `regex`: 뒤보기·유니코드 클래스) 확인 | 순수 | L(2 단위: 형식·검사 / 마크업·가리기)=4 · ReadingTests(Meta 84 참조) | Formats, Prose |
| Takeover(451) | 터미널 이어받기: `apTakeoverBlock`·`apSessionIDOK`, 표지 `APTakeoverMark`·`apTakeoverMark`(`APTakeoverWorld`), 대화 기록 `apTranscriptSlug`·`apTranscriptPath`·`apTranscriptTurns`, `apTakeoverPath`·`apTakeoverGitBlock`·`apClaudeHolds`·`apTakeoverEnvPrefix`·`apShellQuote`, 돌려주기 카드 `APGivebackCard`·`APTakeoverDirective` | `rules/takeover.rs` + `adapters/takeover_world.rs` + CLI `takeover-check`·`control takeover|giveback` | SIGSTOP/SIGCONT → Job Object 정지(`NtSuspendProcess` 계열)·WSL 안은 `kill -STOP`. 대화 기록 경로 `~/.claude/projects/<slug>/<sid>.jsonl`: slug 규칙(영문·숫자 아닌 글자 → `-`)을 Windows 경로(`C:\…`)에 적용, lstat·`O_NOFOLLOW` → reparse point 거부. 프로세스 표 → 프로세스 열거(`winproc`). 셸 따옴표는 대상 셸(PowerShell·cmd·bash)별로 달라 `apShellQuote` 가 Windows 셸 분기를 가져야 한다 | 순수(규칙) + 입출력(world) | L(2 단위: 표지·대화 기록 / 이어받기 막는 조건·돌려주기)=4 · TakeoverTests 37/81 | Inbox(상태 3 심볼), Meta(비밀 가리기), Import 의 `apFNV64` 한 함수 |
| Draft(544) | 초안 세션: `apDraftPrompt`, 경로 권한 `apPathRule`·`apDraftAllowRules`·`apDraftDenyRules`·`apDraftSettingsJSON`·`apDraftArgs`, 명세 `apParseSpec`·`apForbiddenLines`, 단위·카드 파싱 `apDraftUnitParse`·`apDraftCardParse`, 검사 `apInstructionCheck`·`apDraftCheck`, `apDraftQueueUnit`, 청소 `apDraftSweepDecide` | `rules/draft.rs` + `DraftFiles` 포트 | `apPathRule` 의 절대 경로 꼴(`//path`)이 Windows 드라이브 경로·WSL 경로에서 다르다(SPEC §12.9 가 이미 열린 점으로 적음) | 순수 + 입출력(`DraftFiles`) | L(3 단위: 프롬프트·인자 / 파싱 / 검사·큐 단위)=4 · DraftTests 22/83 | Harness(4), Meta, Scenarios(9), Stack. Draft↔Harness 는 같이 만든다 |
| Harness(461) | `apHarnessFileWanted`, `apHarnessPoints`(CLAUDE.md·`.claude/` 에서 확인 지점 찾기), `apHarnessMissing`, `apInstructionClean`·`apInstructionForbiddenLines`, 카드 `apHarnessCard`·`apHarnessPolicyCard`, `apHarnessCollect`(걷기·크기 상한, `APHarnessSource`), `apHarnessChanges`·`apHarnessState`·baseline, `apFNV64Data`, 시나리오 경로 `apSeedScenarioPathOK`·`apPinnedScenarioPath` | `rules/harness.rs` + `HarnessSource` 어댑터 | 걷기 건너뜀 표(`.git`·`node_modules`…)·대소문자 구분(`deriveddata`)을 Windows 대소문자 무시와 맞춘다. junction 은 따라가지 않는다 | 순수 + 입출력(`apHarnessCollect`) | L(2~3 단위)=3 · HarnessTests 16/60 | Draft(1), Critique(1), Import(1: `apFNV64`), Scenarios(2). 한 번에 만든다 |
| Critique(782) | 판정 파일·보호 경로 `apJudgePaths`·`apProtectedJudgePath`·`apCasePathProblem`, 탐침 `apProbePlan`·`apRunProbes`(`APProbeWorkspace`), 비판 프롬프트 `apCriticPrompt`, 모델 고르기 `apCriticModelPick`, 결과 파싱 `apCriticParse`, 카드 `apProbeCard` | `rules/critique.rs` + `ProbeWorkspace` 어댑터 | 경로 키 `apPathKey` 가 대소문자 구분이라 Windows 에서 **소문자·`\`→`/`** 로 바꿔야 한다. 탐침 실행은 판정 명령을 부르니 `ExecEnv::run_check` 를 쓴다 | 순수 + 입출력(`apRunProbes`) | L(3 단위: 경로 규칙 / 탐침 / 비판 프롬프트·파싱)=5 · CritiqueTests 33/141 | Draft(5), Meta, Scenarios(6). `apPathKey` 는 Multirun 보다 먼저 별도로 |
| Misses(422) | 놓침 `APMissSignal`·`APMiss`·`apUnitMisses`·`apPrepMisses`, `apMissDigest`, `apSetRewrite`, 이어 쓰기 `apRevisePrompt`·`apReviseCheck`, `apJudgeChanges`·`apScenarioTextChanges` | `rules/misses.rs` | 없음 | 순수 | L(2 단위: 놓침 행·digest / 이어 쓰기)=3 · **전용 시험 파일 없음** — CritiqueTests(Misses 25 참조)·HarnessTests(14)에 섞여 있어 그 테스트를 가려 옮긴다 | Draft·Harness(타입), Meta |
| Report(568) | 결과 파싱 `apParseResult`, `apReportRun`(`APReportSource`), `apReportHTML`, `apDrawReports`(`APReportSink`), `apReportDur`, `apMissingUnitReports` | `rules/report.rs` + `ReportSource`·`ReportSink` 어댑터 | 보고서 HTML 은 순수. 보는 창은 WKWebView → WebView2(앱) | 순수 + 입출력(파일 읽기·쓰기) | L(2 단위: 파싱·집계 / HTML)=4 · ReportTests 23/56 | Prose, Sequence |
| Notify(326) | 형식 `APNotifyFormat`·`apNotifyClean`·`apNotifyEscape`, 글 `apNoticeText`·`apNotifyBody`, 알림 만들기 `apStartNotice`·`apWaitNotice`·`apEndNotice`·`apSummaryNotice`·`apTestNotice`, 때 판단 `apStateNotice`·`apSummaryDue`·`apEndNoticeDue`·`apMergeReminderDue`, 보내기 `apSendNotice`(`APHTTP`·`APSecrets`) | `rules/notify.rs` + 엔진 `notify` 하위 명령 | HTTP webhook 만(포트). 시험용 `127.0.0.1` 허용 조건은 `CLAUDE_BOARD_HOME` 과 같은 규칙 | 순수 + 입출력(`apSendNotice`) | L(2 단위)=3 · NotifyTests 16/53 | Connections, Branches(2), Formats(2), Outbox(2), Report(1), Meta(1) |
| Outbox(678) | 게시 방식 `apPublishParse`·`apPublishJSON`, 파일 꼴 `apOutboxJSON`·`apOutboxParse`·`apOutboxIDOK`, 글 만들기 `apReportDoc`·`apCommentDoc`·`apUnitOutbox`·`apRunOutbox`, 게시 판단 `APPostTrigger`·`APPostDecision`, 주의 `apPublishNotes` | `rules/outbox.rs` + `OutboxStore` 어댑터 | 비밀은 DPAPI(`Secrets`). 파일 이름 `<글 id>.json` 의 `:` 금지 문자 점검 | 순수 + 입출력(게시는 `Http`·`Secrets`) | L(3 단위: 파일 꼴 / 글 만들기 / 게시 판단)=5 · PublishTests 40/131(Connections·Formats 와 공유) | Connections(12), Formats(12), Report(3), Tickets(6). Outbox↔Tickets 순환이라 타입을 같이 만든다 |
| Tickets(528) | 계획 파일 `apTicketPlanJSON`·`apTicketPlanParse`, 책 `apTicketBookJSON`·`apTicketBookParse`·`apTicketKeys`, 자리표 `apTicketPlaceholder`, `apTicketsLeft`, Jira 요청 `apJiraProjectRequest`·`apJiraIssueTypes`·`apPickIssueType`, `apTicketDoc` | `rules/tickets.rs` | HTTP(Jira REST)만 | 순수 + 입출력(요청 보내기) | L(2 단위)=4 · TicketsTests 14/96 | Connections(9), Formats(7), Outbox(6), Notify(1), Report(1) |
| Reading(650) | 대상 판정 `apReadTarget`·`apNotionID`, 막힘 `apReadBlocker`·`apLinkState`, 요청 `apJiraIssueRequest`·`apConfluenceReadRequest`·`apNotionPageGetRequest`·`apFigmaReadRequest`, 이미지 `apImageURLOK`·`apIsPNG`, 변환 `apMetaFromJira`·`apMetaFromConfluence`·`apMetaFromNotion`·`apMetaFromFigma`, 읽기 `apReadLink`(`Http`) | `rules/reading.rs` | HTTP 만. 이미지 호스트 허용 목록은 그대로 | 순수 + 입출력(`apReadLink`) | L(3 단위: 요청·대상 / 변환 4종 / 읽기 흐름)=4 · ReadingTests 29/111(Meta·MCPRead 와 공유) | Connections(12), Links(2), MCPRead(1), Meta(16), Outbox(3) |
| Import(947) | 원천 `APImportSource`·`APImportItem`, `apTodoHeadings`·`apTodoItems`·`apListItems`(할 일 문서 파서), `apFNV64`·`apNorm`·`apSlug`, 바깥 목록 `apListQuery`·`apJiraSearchRequest`·`apNotionDBRequest`·`apJiraListItem`·`apNotionDBItems`, `apReadList`(포트 여럿) | `rules/import.rs`(Rust 예약어라 `import_items.rs` 같은 이름 권장) | 없음. 큰 파일 읽기 상한(512 KiB)은 그대로 | 순수 + 입출력(`apReadList`) | L(3 단위: 문서 파서 / 목록 질의 / 읽기)=5 · ImportTests 20/90 | Connections(10), Draft(8), Meta(11), Reading(4), Outbox(2), Scenarios(4), Harness(3), Instruction(1), Control. 후반 파일 |

### 이식불가

| 파일(줄) | 까닭 | 대체 |
|---|---|---|
| JudgeSandbox(169) | `apJudgeProfile` 이 SBPL(Seatbelt) 텍스트를 만든다. mach 서비스·`lsopen`·AppleEvent 규칙은 Windows 에 대응이 없다 | WSL: Claude 자체 샌드박스(`wsl_env.rs`). 네이티브: 샌드박스 없음 동의(`rules/env_policy.rs`). `apJudgeNet`·`apJudgeNetText` 의 localhost 포트 해석만 WSL 허용 목록용으로 옮길 수 있다(S). Swift 시험은 ScenariosTests 에 24 참조가 섞여 있어 그 부분만 가려 옮긴다 |

## 5. 순서 있는 만들기 목록 (순수 먼저)

크기 단위: S=1, M=2, L=3~5(쪼갠 단위 수). 합계는 91단위 + Evidence 나머지 1 = 92단위(≈ 30 일꾼 시간, 한 단위 20분 기준). 전체 파일 수: S 15 · M 14 · L 12 = 41 (+ 이식불가 JudgeSandbox 1 = 42).
공통: 새 규칙 파일마다 `PORTED.json` 항목(Swift·시험 sha256·`chunk`)과 Rust 시험(Swift 시험 이름을 따라)을 같이 단다. 안 달면 `tests/ported.rs` 가 「구현됐는데 PORTED.json 에 없다」로 실패한다.

**0단계 — 작은 공용 함수 먼저 빼기 (S, 선행 없음)**
1. Prose(S) — `apPlain`·`apEscapeHTML`·`apSafeLink`. 선행 없음. Formats·Meta·Report·Sequence 가 쓴다
2. BoardGit(S) · 3. Gitlinks(S) · 4. Leftovers(S) · 5. History(S) · 6. Carry(S) · 7. Links(S) · 8. Instruction(S) · 9. StartSettings(S) · 10. ReportGate(S) — 모두 선행 없음, 서로 독립이라 병렬 가능
- 별도 메모: `apPathKey`(Critique.swift:77)와 `apFNV64`(Import.swift:56)는 각각 Multirun·Harness·Takeover 가 먼저 필요로 한다. 큰 파일을 통째로 기다리지 않게 한 함수씩 소유 파일에 먼저 공개한다

**1단계 — 순수 규칙 (M)**
11. Branches(M) — 선행 없음
12. Promotion(S) — Branches
13. Purge(S) — 선행 없음(`RawFiles` 포트)
14. PrepGit(M) — BoardGit, Gitlinks (+`git.rs` 환경 걸러내기와 합치기)
15. Formats(M) — Prose
16. Sequence(M) — Prose
17. Inbox(M) — 선행 없음, 엔진 `decide.rs` 재시도 로직에 연결(`apAfterCheck`)
18. Multirun(M) — `apPathKey`
19. SlotTable(S) — Multirun
20. Stack(M) — `StackFiles` 포트
21. Scenarios(M) — `ToolProbe` 포트
22. Versions(M) → 23. BuiltinVersions(S) — Versions 타입
24. NewRepo(S) — `Folders` 포트
25. Meta(L=4) — Formats, Prose

**2단계 — 얽힌 묶음 (L, 같이 만든다)**
26. Report(L=4) — Prose, Sequence
27. Draft+Harness(L=4+3) — Meta, Scenarios, Stack, `apFNV64`. 서로 참조하니 한 묶음
28. Skeleton(M) — Stack, Draft(1 심볼)
29. Critique(L=5) — Draft, Meta, Scenarios
30. Misses(L=3) — Draft, Harness, Meta
31. Takeover(L=4) — Inbox, Meta, `apFNV64`. 이 단계에서 CLI `takeover-check`·`control takeover|giveback` 도 열린다(`cli.rs:66` 의 4동작 → 6동작)
32. UnitCommits(M) — Misses, Takeover(1)

**3단계 — 바깥 연결 묶음 (입출력 큼, 마지막)**
33. Connections(M) — `Secrets` 어댑터(DPAPI) 새로. 이 단계 전체의 첫 관문
34. Outbox+Tickets(L=5+4) — Connections, Formats, Report. 서로 순환이라 타입을 먼저 같이 만든다
35. Notify(L=3) — Connections, Outbox, Report
36. MCPRead(M) — Meta, Connections
37. Reading(L=4) — Connections, Links, MCPRead, Meta, Outbox
38. Import(L=5) — 거의 전부(Connections·Draft·Meta·Reading·Outbox·Harness·Scenarios·Instruction)
39. Ports(M) — 위 각 단계에서 필요한 포트만 그때그때 더한다(마지막에 정리)
40. Evidence 나머지 `apAddEvidence`(S) — Meta(비밀 가리기) 뒤
- JudgeSandbox — 이식불가. 만들지 않는다(`apJudgeNet` 목록 해석 S 한 개만 선택)

**엔진·CLI 쪽 연결 순서(규칙이 끝난 뒤)** — `inbox` 폴링(17 뒤) → `takeover`·`giveback` 동작(31 뒤) → `records`(import·scan-reverts, 32 뒤) → `finish`(merge·promote·discard·cleanup, 11·12·13 뒤) → `outbox`·`connection`·`read`·`tickets`·`notify`(33~38 뒤) → `seed`·`draft`·`critic`·`misses`·`revise`·`import`·`harness`(27~30·38 뒤) → `report`·`prerun`(26 뒤).

## 6. 정직한 한계

- 소스 읽기는 공개 선언(`^public`)과 줄 수·시험 수 세기, 의존 간선 계산(주석·문자열을 뺀 단어 겹침)으로 했다. 함수 본문을 한 줄씩 읽은 것은 JudgeSandbox 머리·PrepGit·Takeover 의 포트 정의뿐이라 (a)(c) 칸은 선언과 머리 주석에서 읽은 것이고, 본문의 숨은 플랫폼 의존(예: `Date`·`TimeZone` 서식, 정규식 방언)은 옮길 때 다시 본다.
- 의존 간선은 단어 겹침이라 한 심볼만 겹쳐도 간선으로 센다(예: UnitCommits→Takeover 1개, Harness→Critique 1개). 순환(Draft↔Harness, Outbox↔Tickets)은 이 계산에서 나온 것이고 타입만 겹치는지 함수를 부르는지는 가리지 않았다.
- 크기(S/M/L)는 줄 수·시험 수·단언 수로 어림한 값이다. 실제 소요를 잰 것이 아니다.
- Rust 쪽 「있음」은 파일·시험 이름과 SPEC 서술로 확인했다. `cargo test` 는 돌리지 않았다(읽기 전용 조사).
- macOS 소스(`Sources/AutopilotRules`·`ClaudeBoard`·`ClaudeAutopilot`)는 이 작업트리의 사본이고, `main.swift` 본문(8264줄)은 하위 명령 분기 줄만 읽었다. A10 의 「macOS 에 무엇이 있다」는 `mac-code-features.md` 행 서술에 기댄다.
