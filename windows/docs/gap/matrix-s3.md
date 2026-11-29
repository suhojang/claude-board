# 자율주행 격차 매트릭스 (조각 3: M-700 ~ M-785, 86행)

입력은 `windows/docs/gap/mac-user-features.md` 의 영역 "자율주행" 86행(M-700~M-785)이다. 각 행을 Windows 판 코드와 대조했다.
Windows 쪽 근거는 `windows/docs/SPEC.md` §12(자율주행), `windows/crates/autopilot/**`, `windows/app/src-tauri/src/autopilot.rs`, `windows/app/src/lib/autopilot/**`, `windows/app/src/lib/board/Autopilot*`다.
macOS 쪽 규칙 원본은 `Sources/AutopilotRules/*.swift`(읽기 전용 참조)다.

## 0. 읽는 법

- 상태: 있음 = Windows 에서 같은 동작이 돈다 · 부분 = 일부만 있다(없는 부분을 근거 칸에 적음) · 없음 = 구현이 없다 · 이식불가 = macOS 전용 기술이라 같은 방식은 못 옮긴다(Windows 대체 또는 "대체 없음"을 적음).
  이식불가는 행 전체가 아니라 행의 일부일 때가 있어 그 행은 "부분"으로 두고 근거 칸에 "이식불가:" 로 적었다(M-739, M-742).
- 크기: S ≤ 20분(코딩+시험) = 1단위 · M ≈ 2단위 · L ≈ 4단위 이상. L 은 작업 묶음(WP, §2)으로 쪼개 적었다. 크기는 해당 행을 닫는 데 새로 드는 일이고, 이미 다른 WP 가 가져가는 몫은 "WP 이름 포함"으로 적었다.
- 규칙 이식 여부: `windows/crates/autopilot/PORTED.json` 은 규칙 원본 여섯만 옮겼다고 적는다 — `Control`·`Stopline`·`Records`(표 정의만)·`Checks`·`Evidence`·`EngineGit`(어댑터 `adapters/git.rs`). 나머지 `Sources/AutopilotRules` 파일 42개는 전부 미이식이다.
  세는 명령: `grep -c '"swift"' windows/crates/autopilot/PORTED.json`(원본 파일 수, 시험 파일 포함 줄은 별도)와 `ls Sources/AutopilotRules | wc -l`.
- 시험 어휘: `fakes` = `tests/fakes` 가짜 포트로 엔진 시험 · `ported` = `tests/ported.rs` 의 PORTED.json 지문 · `real-git` = 임시 저장소에 진짜 `git.exe`(`tests/git_hardening.rs` 꼴) · `fake-claude` = `ci/fake-claude-stream.cjs` · `cli` = 실제 `claude-autopilot.exe`(`tests/cli.rs`) · `front` = `node --test`(`startForm.test.ts` 꼴) · `win-only` = `#[cfg(windows)]` · `real-wsl` = `#[ignore]` 실기.
- 의존 칸의 WP 이름은 §2 의 작업 묶음이다. 다른 행 ID 는 그 행이 닫혀야 한다는 뜻이다.
- 정직한 한계: 이 표는 코드·문서를 읽어 낸 것이고 Windows 실기로 돌려 본 것이 아니다. "있음"은 SPEC §12.8 의 시험 결과를 근거로 삼았다. M-738·M-753 의 배포 환경 실기(재부팅 뒤 재시작, 몇 시간 도는 실행)는 SPEC §12.9 `untested:` 에 남아 있다.

## 1. 행별 매트릭스

| ID | 기능 | 상태 | 근거 | Windows 구현 방법(층 · 필요한 mac 규칙 · 이식 여부) | 크기 | 시험 | 의존 |
|---|---|---|---|---|---|---|---|
| M-700 | 자율주행 전체(단위 하나씩, 판정, 엔진이 따로 돌아 보드를 꺼도 이어 감) | 부분 | SPEC §12 머리말·§12.6(LaunchAgent 대신 작업 스케줄러 `schtasks`), `crates/autopilot/src/engine/run.rs`, `adapters/supervisor.rs`. 합치기·보고서·원천 등은 SPEC §12.9 | 우산 행이라 하위 행이 닫히면 닫힌다. 이식불가: LaunchAgent → 작업 스케줄러(1분 반복, 대체 있음) | - | 하위 행 | 모든 WP |
| M-701 | 들어가기(새 자율주행·지난 실행 줄, 경로 카드 오른쪽 클릭 메뉴) | 부분 | 보드 머리 단추 `Header.svelte:121`(시작 준비 화면 열기). 카드 메뉴 항목·"지난 실행" 줄은 없음(SPEC §12.9) | UI: `GroupCard.svelte` 컨텍스트 메뉴(`menu.svelte`)에 항목 추가 → `openAutopilotStart({folder})` 로 폴더 미리 채움. 지난 실행이 있으면 이어 가기로 여는 분기는 지난 실행 목록이 필요 | S(메뉴·미리 채움) + 지난 실행 분기는 U3 | front(메뉴 항목 조건), 화면 열기 시험 | U5, 분기는 M-764(U3) |
| M-702 | 출발 준비 시트(닫아도 뒤에서 준비 계속, 머리 아래 "출발 준비 중") | 부분 | 시작 준비 시트는 모달(`lib/autopilot/AutopilotStartSheet.svelte`, SPEC §12.7.1). 준비 단계 자체가 없어 뒤에서 계속할 것이 없음 | 백엔드 `autopilot.rs` 에 준비 작업 관리자(준비 id → 단계 상태, 메모리만, 보드를 끄면 사라짐) + `AutopilotLine` 옆 준비 줄. 규칙 없음(보드 UI) | M | Rust(준비 상태 전이), front | U6(준비 줄) · M-703~M-704 단계가 있어야 의미 |
| M-703 | 출발 준비 1단계 원천 고르기(다섯 원천, 이어 갈 실행, 가져올 것) | 없음 | 시작 준비 화면은 단위를 손으로 적는 폼 하나(SPEC §12.7.1 ①②). 원천 고르기 없음 | UI: 원천 선택(5개) + 원천별 입력. 규칙 `Import.swift`(947줄)·`Carry.swift`(33)·`History.swift`(18)·`Harness.swift` 일부, 모두 미이식. 직접 입력 폼은 여섯째 원천 "직접"으로 둔다 | L(I6 안에서: 선택기 S + 원천별 입력은 각 원천 행) | front, ported | I1·I2·I3·I5, D6 |
| M-704 | 출발 준비 2단계 "보드가 준비"(단계별 줄·기계 검사·출발 전 확인·판정 미리 돌리기·탐침·비판) | 부분 | `claude-autopilot start` 가 ①~⑩ 확인을 하고 걸리면 `problems` 목록으로만 보임(SPEC §12.2, §12.7.1). 단계별 화면·판정 미리 돌리기·탐침·비판 없음. `rules/checks.rs:79` 에 `prerun_card` 만 있음 | `start --check-only`(쓰기 없이 `problems` 와 통과 줄 반환)를 추가하고 UI 단계 목록으로 그린다(S+M). 판정 미리 돌리기·탐침·비판은 각 행 | M | cli(`--check-only`), front | U6, J2(환경 확인), J4, J5, J6, G5(작업 트리 확인) |
| M-705 | 출발 준비 3단계 단위 제안(멈출 선 안에서 묶기, 예상 %p·시간·비용, 원천 본문 차이, 가린 항목 되살림) | 없음 | 단위는 사람이 직접 적음. 예상값 표본이 없음(엔진은 `projects`·`runs`·`units` 표만 씀, `engine/run.rs:657-682`) | 규칙 `Import.swift`(본문 차이)·Records 표본 읽기. 새로 쓸 것: 남은 주간 사용량 안 묶기(`adapters/usage` 재사용, S), 표본 읽기 쿼리(S), UI 목록·체크·순서 경고(M). 엔진이 단위 `est_pp/실제` 를 기록 저장소에 써야 표본이 쌓임(S) | L(WP I6 일부: 묶기 S + 표본 S + UI M) | Rust(묶기 순수 함수), front | I1(원천 키), M-779(표본 기록), U6 |
| M-706 | 출발 준비 4단계 출발 확인(어디서·가지·승격 차례·카드·티켓·설정·지시) | 부분 | 시작 시트는 환경·모델·샌드박스 확인 한 단계(SPEC §12.7.1). 출발 가지·승격 차례·카드·설정·지시 칸 없음. `queue.json` 동결(`pinned/frozen.json`)은 있음(§12.2 ⑨) | UI 확인 화면 확장. 규칙 `Branches.swift`·`Promotion.swift`·`StartSettings.swift`·`Instruction.swift` 이식(G2·H3·H2). 카드는 `cards` 표(스키마만 있음, `rules/records.rs:9`) | L | front, cli(동결 해시), ported | G2, H3, H2, M-726, M-734, M-744, U6 |
| M-707 | 준비를 버리거나 다시 하면 자율주행 가지를 지움(준비가 커밋한 그대로이고 작업 트리에 걸려 있지 않을 때만) | 부분 | `start` 실패 때 이미 만든 `autopilot/<실행 id>` 가지를 되돌림(SPEC §12.2 `start` 차례, git 어댑터에 `branch -D`, §12.1). "준비 버리기"가 없어 호출되는 곳이 없음 | 규칙 `Branches.swift`(가지를 지워도 되는 판정)·`Leftovers.swift` 이식. 엔진 git 어댑터는 이미 `branch -D` 와 `switch` 가 있음 | S | real-git(작업 트리에 걸린 가지는 안 지움) | G2, G4, M-702 |
| M-708 | 출발 준비·엔진 git 보안 확인(중첩 git·`.git` 바로 가기·commondir·git 설정 명령·include·하위 모듈) | 부분 | 엔진 git 보호는 있음(`adapters/git.rs`, `EngineGit.swift` 이식, `tests/git_hardening.rs`). 읽기 전 구조 검사(`PrepGit`)·시작 시 설정 검사는 미이식(SPEC §12.9) | 규칙 `PrepGit.swift`(240)·`Gitlinks.swift`(44)·`BoardGit.swift`(43) 이식 → `cli/roots` 옆 `cli/prep_git` 로 `start` 에 연결, 보드는 읽기 전에 같은 함수. Windows 함정: `.git` 파일의 `gitdir:` 가 `\\?\`·8.3 짧은 이름·junction 으로 우회, 대소문자 무시, 상대 경로 `..\` | M(G1) | real-git(중첩 git·junction·`.git` 파일 시나리오 하나씩), ported(PORTED.json 에 3파일 추가) | G1 |
| M-709 | 하위 모듈이 있는 저장소는 지원 안 함(출발 때 막고 실행 중 생기면 단위 정지·알림) | 없음 | `diff.ignoreSubmodules=all` 로 읽기만 막음(SPEC §12.1). 출발 거부·실행 중 정지 없음 | 규칙 `Gitlinks.swift`(44) 이식. 엔진 단위 끝 검사에서 gitlink 를 찾으면 단위를 `stopped` 로 두고 `events.jsonl` 에 까닭. 출발은 `start` 거부(problems) | S(G1 포함) + 엔진 정지 S | real-git(gitlink 추가한 작업 트리), fakes | G1 |
| M-710 | 주제로 시작(주제·링크·경로·스택 → 준비 → 출발) | 없음 | 해당 입력이 없음(SPEC §12.9 초안 세션·`Draft` 미이식) | 클러스터 "주제로 시작": 규칙 `Draft.swift`·`Skeleton.swift`·`NewRepo.swift`·`Stack.swift`·`Versions.swift`·`Links.swift`·`Scenarios.swift` | L(D1~D6 합) | 하위 행 | D1~D6 |
| M-711 | 주제로 시작 새 폴더(git init, 빈 첫 커밋 dev·live·master, 시나리오 커밋) | 없음 | 엔진 git 어댑터는 `init`·`commit` 을 부르지 않음(SPEC §12.1 부르는 git 목록) | 규칙 `NewRepo.swift`(106)·`Promotion.swift`(58)·`Ports.swift`(규칙 포트) 이식. 어댑터에 `init`·`commit --allow-empty`·`branch` 추가(엔진 git 보호 환경 그대로) | M | real-git(새 폴더 → 가지 3개), ported | G2, D4 |
| M-712 | 기술 스택 선택(프론트·백엔드·DB, 목록·직접 입력, 기존 저장소는 "감지됨") | 없음 | 없음 | 규칙 `Stack.swift`(288) 이식(감지는 읽기 전용 파일 탐색, 순수) + UI 세 칸. Windows 함정: `build.gradle` 의 CRLF, `package.json` BOM | M | ported, front, 감지는 임시 폴더 | D3 |
| M-713 | 스택 버전 목록(공개 주소 4곳, 하루 캐시, 앱 내장 목록) | 없음 | `adapters/http.rs`(ureq + 운영체제 인증서)가 있어 받기는 재사용 가능 | 규칙 `Versions.swift`(230)·`BuiltinVersions.swift`(8) 이식 + 캐시 파일 `cache/stack-versions.json`(`autopilot_root` 아래). 포트 `Http` 재사용 | S | fakes(가짜 Http), ported | D3 |
| M-714 | 뼈대 생성(내장 틀 + start.spring.io·npx 생성기, 도구 없으면 안내) | 없음 | 없음 | 규칙 `Skeleton.swift`(319) 이식. Windows 대체: `unzip` → `tar -xf`/PowerShell `Expand-Archive`, `npx`·`npm` → `npx.cmd`·`npm.cmd`, Docker Desktop. 실행 환경이 WSL 이면 생성 도구를 배포판 안에서 돌릴지 정해야 함 | M | fakes(가짜 생성기), win-only(`.cmd` 호출) | D4, G2 |
| M-715 | 초안 세션(모델 비용, 읽기 도구+결과 폴더 쓰기만, Bash·웹·MCP 없음, 하네스 안 읽음) | 없음 | `engine/run/turn.rs` 의 claude 호출은 단위 전용. 초안용 읽기 전용 세션 실행기 없음 | 먼저 K0f 세션 러너(WP D1)를 만든다 — `engine/run/turn.rs` 의 호출·`ExecEnv::render_settings` 재사용, 단위가 아닌 세션 하나 + 비용·시간 상한. 규칙 `Draft.swift`(544, 경로 권한 규칙 절대 경로 꼴은 SPEC §12.9 에 미이식으로 적힘)는 Windows 경로 꼴(`permission_path`)로 옮김 | L(D1 M + D2 일부 M) | fake-claude(세션 입출력), fakes | D1, D2 |
| M-716 | 초안 기계 검사(칸·상한·HTML·비밀 꼴·금지 줄·수용 기준 짝·지시 첫 줄) | 없음 | 없음 | 규칙 `Draft.swift`·`Prose.swift`(53)·`Instruction.swift`(56) 이식, 순수 함수 | M | ported, 표 기반 시험(금지 줄·비밀 꼴 예시) | D2 |
| M-717 | 판정 시나리오 커밋·미리 돌리기(자율주행 가지 `.autopilot/scenarios/`, 새 폴더는 모두 실패해야 맞음) | 없음 | `QueueUnit.scenarios` 칸은 모델에만 있음(`model.rs:293-312`), 실행 코드 없음 | 규칙 `Scenarios.swift`·`Skeleton.swift` 의 커밋 부분. git 어댑터에 `add`·`commit` 필요(엔진 git 보호 환경) | M | real-git, fakes | J1, J4, D5 |
| M-718 | 주제로 시작 출발 확인의 명세·기술 스택 줄, 프로젝트 자율주행 세트(spec.md·stack.json·autopilot.md) 기록 | 없음 | 세트 저장 자리 없음. 엔진은 고정 설정 `set.instruction` 만 읽음(`engine/run/turn.rs:221-228`) | 규칙 `Instruction.swift`·`Meta.swift` 일부. 저장 자리는 `private\projects\<프로젝트>\set\` 과 `set-backup\` 로 macOS 와 같은 구조 | M | cli(`pinned` 에 set 고정), 파일 왕복 | H2, H3, D2 |
| M-719 | 자료 링크(연결됨·연결 필요·읽을 수 없음, 다시 읽기·빼고 계속) | 없음 | 없음 | 규칙 `Links.swift`(44)·`Reading.swift` 이식 + UI 줄 | M | ported, front | X3, X1, D5 |
| M-720 | 가져오기(원천 항목을 같은 꼴로, 가져오기 세션, 기계 검사) | 없음 | 없음 | 규칙 `Import.swift`(947) 이식 + 가져오기 세션(K0f 사용) + 기계 검사. 이식 크기는 mac 최대 규칙 파일 | L(I1 코어 L + I4 세션·검사 L) | ported, fake-claude, 가짜 원천 | I1, I4, D1 |
| M-721 | 저장소 할 일 문서 원천(md·txt·org, 체크박스, 끝남·진행 가림, 저장소 밖 경로·바로 가기·512 KB 초과 안 읽음) | 없음 | 없음 | 규칙 `Import.swift` 의 문서 파서 부분. Windows 함정: reparse point(바로 가기·junction)를 따라가지 않기(`FILE_ATTRIBUTE_REPARSE_POINT`), 경로 대소문자·`\\?\` 접두 정규화로 저장소 밖 판정 | M(I1 일부) | ported, 임시 폴더(reparse point 는 `win-only`) | I1 |
| M-722 | 바깥 목록 원천(Jira 에픽·필터·JQL, Notion 데이터베이스) | 없음 | 비밀 어댑터가 한 줄 자리(`adapters/secrets.rs` 1줄)뿐. 연결 없음 | 규칙 `Connections.swift`(357)·`Reading.swift`(650)·`Meta.swift`(526)·`Import.swift`. 어댑터: REST 읽기(`http.rs`) + 토큰 읽기는 DPAPI 비밀 어댑터(X1) | L(I3 M + X3 L 중 일부) | fakes(가짜 Http 응답), ported | X1, X3, I1 |
| M-723 | 옛 자동화 옮기기(글 파일만, 깊이 3·40개·256 KB·2 MB, 비밀 이름 안 읽음, 홈·`~/.ssh`·자율주행 뿌리 겹침 불가) | 없음 | 없음 | 규칙 `Import.swift`(옛 자동화 부분)·`Evidence.swift`(이식됨, 비밀 꼴 가림 재사용 가능). Windows 대응: 비밀 이름 목록에 `.credentials.json`·`*.pfx`·`id_rsa*` 추가, 홈 `%USERPROFILE%` 와 `~\.ssh`·`%APPDATA%` 겹침 거부 | M(I2) | ported, 임시 폴더 | I1, M-725 |
| M-724 | 다시 가져오기(끝난 항목 빠짐, 모델 비용 0, 원천 본문 변경 표시, 프로젝트 대기열 보관) | 없음 | `queue_items`·`projects` 표는 스키마만(`rules/records.rs:9`) | 규칙 `Import.swift`·`Records`(표 이미 있음). 엔진이 출발 때 `queue_items` 에 키·지문을 씀(S) + 가져오기 재사용 판정 | M | fakes, Rust(sqlite 임시 파일) | I1, I4, M-779 |
| M-725 | 하네스 읽기(CLAUDE.md·.claude/ 에서 확인 지점을 파일:줄로 기계 탐색) | 없음 | 엔진은 하네스 쓰기를 막기만 함(`engine/run/guard.rs:143`), 읽어 분석하지 않음 | 규칙 `Harness.swift`(461) 이식(순수, 파일 목록·글을 값으로 받음). 파일 읽기는 어댑터(깊이 4·256 KB·300개·4 MB 상한). Windows: `.claude\` 아래 CRLF·BOM 처리 | M | ported, 임시 폴더 | H1 |
| M-726 | 하네스 확인 지점 카드(보류·그대로·범위에서 뺌, `policy_answers` 기억) | 없음 | `cards` 표는 스키마만 | 규칙 `Harness.swift`·`StartSettings.swift` + UI 카드. 프로젝트 설정 저장(H3) | M | front, ported | H1, H3, U6 |
| M-727 | 세트 이어 쓰기(같은 경로 재출발, 하네스 바뀌면 세션이 지시 고침, 시나리오 고침) | 없음 | 없음 | 규칙 `Instruction.swift`·`Draft.swift`·`Harness.swift` + 읽기 전용 세션(D1). 변경 하네스 파일의 읽기 전용 사본 만들기(Windows: 사본 폴더 속성 읽기 전용 + 거부 규칙) | L(H2) | fake-claude, ported | H1, H2, D1, M-718 |
| M-728 | 출발 확인 "자율주행 지시" 줄(지난 판 차이, 확인 지점 n곳 중 m곳, 세션에만 얹음, 출발 때·끝에 비교) | 부분 | 엔진이 고정 설정 `set.instruction` 을 시스템 프롬프트에 붙임(`engine/run/turn.rs:221-234`). 줄 UI·차이·비교 없음 | 규칙 `Instruction.swift`(56)·`Harness.swift` 이식 + UI 접힌 칸. 끝 비교는 엔진 마감에 하네스 지문 재계산(S) | M | ported, front, fakes | H1, H2, U6 |
| M-729 | 어디서 도는가(단일 저장소 따로 작업 트리, 여럿은 원래 폴더, 경로 알림, 끝나면 되돌림) | 없음 | 엔진은 원래 작업 폴더에서 `git switch -c autopilot/<id>` 로 돔(SPEC §12.2 ⑧). 작업 트리 없음 | G5 세 조각: (a) git 어댑터에 `worktree add/remove` (엔진 git 보호 환경, S) (b) 엔진 `cwd` 를 작업 트리 경로로 매핑·`write_roots`·`guard` 가 작업 트리 `.git` 파일을 인식하게 함(M) (c) 알림·정리·되돌림(`Leftovers.swift` 이식) (S). 자리는 `%USERPROFILE%\.claude-board\worktrees\<실행 id>\<저장소>`. Windows 함정: 긴 경로(260자)·`.git` 파일의 절대 경로·junction·WSL 환경에서는 작업 트리를 배포판 안 경로에 두어야 함(`wsl_cd_arg`) | L(G5) | real-git, win-only(긴 경로), fakes | G1, G4, G2 |
| M-730 | 가지·승격 차례(`autopilot/<실행 id>` 에만 커밋, 출발 가지 선택, 승격 차례 설정) | 부분 | `start` 가 단위 `cwd` 저장소마다 `autopilot/<실행 id>` 를 만들고 기존 가지는 안 건드림(SPEC §12.2 ⑧, §12.5 `git push` 거부). 출발 가지 선택·승격 차례 없음 | 규칙 `Branches.swift`(203)·`Promotion.swift`(58) 이식 + `projects/<프로젝트>.json` 설정 | M(G2) | real-git, ported | G2, H3 |
| M-731 | Jira 꼴 가지(스토리 가지 위 작업 가지, 통과한 작업만 병합 커밋, `{type}/{story}/{task}` 이름) | 없음 | git 어댑터가 `merge` 를 부르지 않음(SPEC §12.1 목록) | 규칙 `Branches.swift`·`Tickets.swift` 이식 + git 어댑터 `merge --no-ff -m`·충돌 시 `merge --abort`. 엔진 판정 통과 뒤 병합 단계 추가(decide 상태 기계 확장) | L | real-git, fakes, decide 표 시험 | G2, G6, T1 |
| M-732 | Jira 티켓 나무(출발 때 에픽 아래 스토리·작업 생성, 번호를 대기열·가지 이름에 넣음) | 없음 | 없음(SPEC §12.9 `Tickets` 미이식) | 규칙 `Tickets.swift`(528)·`Connections.swift`(357) 이식 + 어댑터 Jira REST 쓰기(`http.rs`) + 토큰은 DPAPI 비밀 어댑터 | L(T1) | fakes(가짜 Http), ported | X1, T1, M-770 |
| M-733 | 티켓 만들기 실패·재개(만든 것 번호·확인 필요, "그래도 만들기", 연결 없으면 출발 잠김) | 없음 | 없음 | 규칙 `Tickets.swift` + `tickets.json` 상태 파일 | M | fakes(중간에 끊는 가짜 Http), ported | T1 |
| M-734 | 실행 중 필요해진 티켓 카드(임시 번호 TMP-… 진행·보류, 올릴 글에 쌓임) | 없음 | 없음 | 규칙 `Tickets.swift`(임시 번호)·`Outbox.swift`. 모델 `result.json` 의 새 티켓 요청 읽기(엔진), 카드 UI | M(T2) | fakes, ported | T1, X5, M-706 |
| M-735 | 에픽 칸(번호로 에픽 제목·상태 표시, 아니면 출발 잠금) | 없음 | 없음 | 규칙 `Reading.swift` 의 Atlassian 읽기 + UI 한 칸 | S(T3) | fakes, front | X3 |
| M-736 | 단위 상한(시간·비용·%p)과 판정(명령 종료코드 0, 시간 상한, 실패 시 같은 세션에 끝부분 넣어 재시도 2번) | 있음 | `engine/decide.rs`(Caps/CapKind, 판정 재시도), `engine/run/perform.rs:552-600`(`check_timeout_sec` 기본 10분), `rules/checks.rs`(`ported`), SPEC §12.1·§12.8. 종료 단계: 작업 단위가 Job Object 로 끝남(`adapters/winproc.rs` `TerminateJobObject`; 원본 SIGINT 20초 뒤 SIGTERM 에 해당하는 단계적 종료는 확인 못 함) | - | `tests/decide.rs`, `tests/run_engine.rs`, `tests/rules_checks.rs`, 가짜 claude 종단 | - |
| M-737 | 멈출 선과 한도 대기(주간 80%·5시간 95%, 초기화 뒤 이어 감, 한도 막힘은 `--resume`, 사용률 모름이면 10분마다 재확인, 막대 눈금) | 부분 | `engine/decide.rs`(WaitingStopline·WaitingLimit·WaitingPrecheck), `rules/stopline.rs`(`ported`), `adapters/usage.rs`. 사용 한도 막대의 멈출 선 눈금·Ultra 에서 5시간 선 숨김 UI 는 없음(보드 UI 검색에서 `autopilotView` 외 없음). 사용률 읽기는 `.credentials.json` 필드 이름이 문서에 없어 미확인(win-self-declared-gaps 11번) | UI: 보드 사용 한도 막대 컴포넌트에 선 눈금(도는 실행의 가장 낮은 선) 한 줄 | S | front(눈금 위치 계산 순수 함수) | U2 |
| M-738 | 엔진 복구(죽으면 되살려 `--resume`, 10분 안 비정상 시작 3번이면 error, 사람이 멈추면 안 띄움, 고정 해시 불일치 정지) | 있음 | `engine/run/load.rs:190-210`(starts.log abnormal 집계), `engine/decide.rs` Boot, SPEC §12.2·§12.6. 차이: 재기동 간격 최대 약 60초(작업 스케줄러 반복, macOS 10초). 재부팅·로그오프 뒤 재시작은 `untested:`(SPEC §12.9) | - | `tests/run_engine.rs`, `tests/supervisor.rs`, 실기 WSL 강제 종료(SPEC §12.8) | - |
| M-739 | 격리(쓰기 범위를 좁힌 샌드박스, 하네스·.git 설정 쓰기 금지, 허용 도구·거부 목록, 네트워크 허용 목록, 사용자 설정 안 읽음) | 부분 | WSL: 샌드박스(bubblewrap) 걸림 + 거부 목록(`engine/run/guard.rs:143`, SPEC §12.4~12.5, 실기 `tests/wsl_env.rs`). 네이티브: 거부 규칙만, 샌드박스 없음(SPEC §12.4, §12.9). 이식불가: macOS Seatbelt/Claude Code Bash 샌드박스 — 네이티브 Windows 는 공식 지원 없음, 대체는 WSL2 한정. 네트워크 허용 목록(Maven·Gradle 저장소)을 WSL 샌드박스 설정에 넣었는지는 확인 못 함 | WSL 설정에 허용 목록이 실제로 들어가는지 `ExecEnv::render_settings` 확인·시험(S) | S | `tests/wsl_env.rs`(가짜 이음매), real-wsl | - |
| M-740 | 판정 시나리오(셸·브라우저 시나리오, 판정 명령과 병행, 증거 폴더) | 없음 | `QueueUnit.scenarios` 모델만(`model.rs:293-312`). 실행기 없음. 증거 폴더 쓰기와 `CLAUDE_BOARD_EVIDENCE_DIR` 는 판정 명령에 이미 있음(`perform.rs:564-575`) | 규칙 `Scenarios.swift`(429) 이식(순수: 해석기 판정·실행 계획) + 어댑터 시나리오 실행기(`ExecEnv` 판정 호출 `check_invocation` 확장). Windows 함정: 첫 줄 `#!` 는 Windows 가 해석하지 못해 `python`·`node`·`bash`(Git Bash/WSL) 로 매핑, CRLF 시나리오, 브라우저는 Edge 가 기본 설치라 `msedge.exe` 경로 탐색(Program Files·x86), Playwright 드라이버는 node 모듈 | L(J1: 규칙 M + 실행기 M) | ported, fakes, win-only(해석기 탐색), 셸마다(cmd·PowerShell·Git Bash) 시험 | J1, J2 |
| M-741 | 시험 실행기 환경 확인(해석기·브라우저·node 모듈 없으면 출발 잠금) | 없음 | `ExecEnv::check_ready`(`adapters/native_env.rs`, `wsl_env.rs`)는 claude 와 샌드박스만 봄. 시나리오 해석기 확인 없음 | `Scenarios.swift` 의 환경 판정 이식 + `check_ready` 에 시나리오 해석기 탐침 추가(WSL 은 배포판 안 탐침 한 번에 묶기: 탐침만이 VM 을 깨움) | S | fakes, real-wsl | J1 |
| M-742 | 판정 고정본·샌드박스·증거(시나리오 고정본 복사, 달라지면 미통과, 판정 샌드박스, 증거 `summary.json`) | 부분 | 증거 폴더·`summary.json`·`output.log` 는 있음(`perform.rs:564-600`, `rules/evidence.rs` 이식). 고정본(`pinned/checks`)·판정 샌드박스는 없음(`perform.rs` 의 `"sandbox": false` 고정). 이식불가: `sandbox-exec` 판정 샌드박스 — 네이티브는 대체 없음, WSL 은 판정을 배포판 안 bubblewrap 로 돌리는 방식으로 대체 가능 | 고정본(M): 출발 때 시나리오를 `pinned\checks\scenarios\` 로 복사·해시, 판정 때 비교. 판정 샌드박스(M): `JudgeSandbox.swift`(169, Seatbelt 프로필 생성)는 그대로 못 옮기고 WSL 용 bwrap 인자 생성 규칙을 새로 씀, 네이티브는 "샌드박스 밖" 표시만 | M + M | ported(고정본 해시), real-wsl(판정 샌드박스 쓰기 거부), fakes | J2, J3, J1 |
| M-743 | 판정 미리 돌리기(출발 전 일하기 전 통과하는 단위 찾기, 카드: 판정 고치기·그대로·빼기) | 없음 | `rules/checks.rs:79` 에 `prerun_card` 카드 생성만 이식됨. `claude-autopilot prerun` 명령 없음(SPEC §12.2 명령 목록) | `prerun` 하위 명령 + 판정 한 번 실행(판정 실행기 재사용, 같은 고정본·샌드박스) + 증거 `prerun\<n>\` | M(J4) | cli, fakes | J2, J3, M-704 |
| M-744 | 실행 파일 없는 수용 기준 카드(범위에서 빼기·모델 판정으로 두기) | 없음 | 없음 | 규칙 `Scenarios.swift`/`Draft.swift` 의 수용 기준 짝짓기 + UI 카드(`cards` 표) | S | ported, front | D2, M-706 |
| M-745 | 반대 탐침(판정 글이 가리키는 파일을 기계로 망쳐 판정이 통과하면 카드) | 없음 | 없음 | 규칙 `Critique.swift`(782)의 탐침 부분(순수). 어댑터: 버리는 작업 트리 `.probe-…`(G5 의 worktree 어댑터 재사용). Windows 함정: 가짜 서버(빈 본문 200)는 localhost 포트 바인딩, 잘린 파일은 CRLF 영향 | M(J5) | real-git, fakes | G5(worktree 어댑터), J2, M-743 |
| M-746 | 판정 비판 세션(다른 모델, 2 USD·15분, 반례를 버리는 작업 트리에 넣어 판정 돌림) | 없음 | 없음 | 규칙 `Critique.swift`(782) 이식 + 읽기 전용 세션(D1) + 반례 적용(G5 worktree 어댑터). 규칙 파일이 mac 에서 둘째로 크므로 이식만 M | L(J6) | fake-claude, ported, real-git | D1, G5, J5, J2 |
| M-747 | 판정 고치기(확인된 지적 카드 → 초안 세션이 판정 고침, 최대 2번, 약해진 고침 카드) | 없음 | 없음 | 규칙 `Critique.swift`·`Draft.swift`·`Scenarios.swift`. 초안 세션(D1) + 시나리오 재커밋(M-717) + 재확인 | M(J7) | fake-claude, ported | J6, D2, M-717 |
| M-748 | 판정 놓침 기록(통과했지만 버림·미룬 몫 남음·확인된 지적·권한 거부·물으려 한 자리, 프로젝트마다 500줄, 세션에는 30줄) | 없음 | `judge_misses` 표는 스키마만(`rules/records.rs:9`, V2). 엔진은 안 씀(`engine/run.rs:657-682` 는 세 표) | 규칙 `Misses.swift`(422) 이식 + 엔진 단위 끝 기록(S) + 세션 입력 줄이기 | L(J8: 규칙 M + 엔진 기록 M) | ported, fakes(sqlite 임시 파일) | M-779, J6, M-763(버림 기록 시점) |
| M-749 | 승격 뒤 되돌림(단위 커밋·병합 커밋 기록, `This reverts commit` 짝짓기, `records scan-reverts`) | 없음 | `unit_commits` 표는 스키마만, 엔진은 `git log` 를 부르지 않음(SPEC §12.1·§12.3) | 규칙 `UnitCommits.swift`(291) 이식 + git 어댑터에 `log`·`rev-list` 읽기 + 엔진이 단위 커밋을 표에 기록 + CLI `records scan-reverts`. 병합 커밋 기록은 G6 | M(G3) | real-git(revert 커밋), ported, cli | G3, G6 |
| M-750 | 세트 이어 쓰기(판정 놓침 기반, 통과했지만 버린 단위 다시 이어 감) | 없음 | 없음 | 규칙 `Misses.swift`·`Instruction.swift` + 읽기 전용 세션 | M | fake-claude, ported | J8, H2, D1 |
| M-751 | 보드 본체의 자율주행 표시(카드 안 한 줄, 머리 아래 모두·기본·자율주행 보기, 축약, 끝난 실행 줄, 올릴 글 단추, 눈금) | 부분 | 카드 한 줄은 있음(`AutopilotLine.svelte`, `autopilotView.ts`, SPEC §12.7: 상태·환경·샌드박스 없음 칩·단위 n/전체·시간·이번 단위 비용·풀리는 시각·통과/미통과/상한). 끝난 실행은 600초만 목록에 둠. 보기 선택·올릴 글 단추·사용률·눈금 없음 | UI: 머리 아래 줄(보기 선택·끝난 실행 줄·올릴 글 n), 계정 사용률 한 줄, 중간·미니 축약. 스냅샷에 끝난 실행을 600초 이상 남기는 정책은 지난 실행 화면(U3)이 정함 | M(U2) | front(`autopilotView.test.ts` 에 보기 선택 추가) | U2, U3, X6 |
| M-752 | 자율주행 중 화면(지금 단위 단계·판정 명령·시도·상한, 다음 단위, 진행 기록, 사용률, 지키는 것, 실행 전환) | 없음 | 보드는 한 줄뿐(SPEC §12.7). 화면에 필요한 데이터(`engine.json`·`events.jsonl`·`queue.json`)는 엔진이 이미 씀 | UI + 백엔드 읽기 명령 `autopilot_detail(runId)`(`autopilot.rs` 읽기기에 `events.jsonl` 꼬리와 단위별 `engine.json`). 규칙 새로 필요 없음(읽기 전용 표시) | L(U1: 백엔드 M + 화면 M) | Rust(스냅샷 읽기), front | 없음(바로 시작 가능) |
| M-753 | 일시정지·재개·중단(`control.json`, `--resume`, 사람이 멈춘 실행은 다시 안 띄움) | 있음 | `rules/control.rs`(`ported`), `autopilot.rs` `autopilot_control`(pause·resume·stop, SPEC §12.7), CLI `control`(§12.2), 실기 WSL 일시정지→재개 같은 세션 이어짐(§12.8). `takeover`·`giveback`·`restart_from_intake` UI 는 각 행 | - | `tests/rules_control.rs`, `tests/run_engine.rs`, real-wsl | - |
| M-754 | 방향을 바꿀 말(지금 단위에·다음 단위부터, 거둘 수 없음) | 없음 | `directions` 칸은 `UnitProgress` 모델에만 있음(`model.rs:320-`). 받는 코드 없음 | 규칙 `Inbox.swift`(276) 이식 + 엔진이 `inbox\<시각>.md` 를 읽어 다음 입력에 붙임(files 어댑터) + 중 화면 입력 상자(U1). Windows 함정: 파일명에 `:` 금지(시각 표기) | M(U4) | ported, fakes, front | U1 |
| M-755 | 멈추고 다시 출발(지금 단위를 마치고 멈춘 뒤 준비를 다시 엶) | 부분 | `rules/control.rs:160-211` 에 `restart_plan`·`reopen_intake`·`RESTART_REASON` 이식, CLI `control restart_from_intake` 받음(SPEC §12.2). 보드 `autopilot_control` 은 pause·resume·stop 만(§12.7), 준비를 다시 여는 화면 없음 | UI: 단추 + 이어 가기 원천 준비 열기(I5, U6) | S | front, Rust(`board_can_control`) | I5, U6, M-702 |
| M-756 | 터미널로 이어받기(지금 단위에서 보드 탭이 `claude --resume <세션 id>` 를 엶, 판정·새 단위 없음) | 없음 | `engine/decide.rs:1071` 이 `Takeover` 를 "Windows 판은 아직 터미널로 이어받기를 하지 않아 넘깁니다" 로 넘김. `rules/control.rs:11` 에 `TAKEN_OVER_STATE` 만 있음. CLI 는 `takeover`·`giveback` 을 받지 않음(SPEC §12.2) | 규칙 `Takeover.swift`(451) 이식 → 엔진 상태 `taken_over`·claude 정지·세션 id 보관(M) + 보드 탭 열기: 환경별 명령 — 네이티브는 보드 탭(ConPTY)에서 작업 폴더로 `claude --resume`, WSL 환경은 보드가 WSL 탭에 claude 를 치지 않는 한계(win-self-declared-gaps 5번)라 `wsl.exe -d <배포판> --cd <경로> -e claude --resume` 형태 필요(M) + UI 단추·잠금 까닭(S). 이식불가 없음(libghostty 대신 Windows 내장 터미널이 대체) | L(V1 L + V2 일부) | ported, fakes, fake-claude(`--resume` 인자 확인), 실기 | V1, V2, U1 |
| M-757 | 이어받기 git 보호(작업 트리 다시 확인, 보드가 탭 열기 직전 `takeover-check`, 탭 claude 명령에 git 보호 설정) | 없음 | 없음(SPEC §12.9) | 규칙 `Takeover.swift`·`PrepGit.swift`·`BoardGit.swift`·`Gitlinks.swift` + CLI `takeover-check`. 탭에 붙이는 `git -c core.fsmonitor=false …` 는 PowerShell·cmd·Git Bash 마다 따옴표 규칙이 다름. Windows 셸 프롬프트(posh-git 등)의 git 은 못 막는 한계는 mac 과 같음 | M(V2) | real-git, ported, win-only(셸 따옴표) | G1, V1 |
| M-758 | 자율주행에 돌려주기(탭 claude 끝낸 뒤 같은 대화로 마저 하고 판정, 하네스 바뀌면 카드) | 없음 | `ControlStep::Giveback` 은 빈 분기(`engine/decide.rs:1076`) | 규칙 `Takeover.swift` + 엔진 돌려받기 단계(M) + 카드 UI(`cards` 표). 탭 claude 가 아직 도는지 보기는 Windows 프로세스 조회(`winproc`) | M(V1 일부) | fakes, fake-claude | V1, V2 |
| M-759 | 이어받기 지시(사람이 친 요청·바꾼 파일을 모아 진행 기록·다음 입력에 전달) | 없음 | 없음 | 규칙 `Takeover.swift`(대화 기록 늘어난 차례 읽기)·`UnitCommits.swift`(커밋 수·파일 목록). 대화 기록 경로는 Windows `~\.claude\projects\…`, WSL 이면 배포판 안 경로 | M(V3) | fakes, ported | V1, G3 |
| M-760 | 이어받기 지속(탭을 닫아도 이어받은 상태, 보드·엔진이 다시 떠도 유지, 탭 되살림) | 없음 | 보드는 탭 목록을 저장·복원함(SPEC §6·§11.2, `restoreTabs` 대응)이지만 이어받기 탭 식별은 없음 | 이어받기 탭 이름 규칙·복원 시 `claude --resume`(보드 쪽 `TerminalHub` 대응 코드) + `control takeover/giveback [--accept]` CLI | M(V2) | front, Rust, 실기 | V1, V2 |
| M-761 | 여러 실행 함께(다른 경로는 함께, 같은 경로 두 번째 출발 거부, 동시에 눌러도 하나) | 부분 | 실행마다 작업 스케줄러 항목·잠금 `.engine.lock` 이 따로라 다른 경로 실행은 함께 돈다(SPEC §12.3, §12.6). 같은 경로 거부는 없음: `start ⑥` 은 같은 이름 실행만 봄, `path_claims` 표는 스키마만 | 규칙 `Multirun.swift`(288) 이식(순수: 경로 정규화·겹침·잔여 정리). Windows 함정: 대소문자 무시·`\\?\` 접두·8.3 짧은 이름·junction·네트워크 경로, WSL 경로(`\\wsl.localhost\…`) 정규화. `start` 와 엔진 부팅에서 `path_claims` 에 `INSERT` 한 번(sqlite 유니크 키로 동시 시작 하나만) | M(S1) | real-sqlite(동시 두 프로세스 `start`), ported, win-only(경로 정규화) | S1 |
| M-762 | 멈출 선 자리(단위 시작 전 %p 자리, 다른 실행 잡은 자리, 죽은 엔진 자리 15분 뒤 풀림, 접힌 줄) | 없음 | `stopline_slots` 표는 스키마만(`rules/records.rs:9`) | 규칙 `Multirun.swift`(자리 계산)·`SlotTable.swift`(87, 표) 이식 + 엔진 단위 시작·종료·일시정지에서 자리 잡기·풀기 + 보드 접힌 줄(U1 안) + `status` 줄 | M(S1 일부) + S(표 UI) | real-sqlite, fakes(시계 포트), ported | S1, U1, M-761 |
| M-763 | 합치기·승격 화면(바뀐 파일·충돌 미리보기·하네스 같음·단계마다 누름·버림·스토리별) | 없음 | 없음(SPEC §12.9). CLI 에 `finish` 없음 | 엔진 `finish merge\|promote\|discard\|cleanup`(G6, 규칙 `Promotion.swift`·`Branches.swift`·`BoardGit.swift`·`PrepGit.swift`·`Leftovers.swift`·`Purge.swift` 일부) + 보드 창 전체 시트(G7). 충돌 미리보기는 `git merge-tree --write-tree`(git 2.38 이상; 엔진 git 보호 환경에서 읽기 전용). 작업 트리 지우기는 G5. 보고서 보기 링크는 R3 | L(G6 M + G7 L: 시트 M + 충돌·하네스 비교 M) | real-git(충돌 있는/없는), fakes, front, ported | G1, G2, G3, G4, G5, G6, G7, R3 |
| M-764 | 지난 실행 화면(프로젝트별 묶음, 결과·시간·비용·예상과 실제, 다음 출발로 넘어갈 몫, 이어 가기·보고서·올릴 글) | 없음 | 보드는 도는 실행과 끝난 실행 600초만 읽음(SPEC §12.7). 지난 실행 목록 없음 | 규칙 `History.swift`(18)·`Carry.swift`(33) 이식 + 백엔드가 `runs\` 와 `records.sqlite` 의 `runs`·`units` 표를 읽음 + 화면(M). Windows 대응: 경로가 `%LOCALAPPDATA%` | M(U3 일부) | ported, front, Rust(스냅샷) | U3, I5 |
| M-765 | 원문 지우기(확인 뒤 실행 폴더만 지우고 결과 기록은 남김, 합치기 남으면 못 지움, `purged\<id>.json`) | 없음 | 없음 | 규칙 `Purge.swift`(89) 이식 + 명령 + 확인 UI. Windows 함정: 읽기 전용·열린 파일 삭제 실패(`remove_dir_all` 재시도), 긴 경로 | S + UI S | ported, win-only(열린 파일) | U3, G7(합치기 남은 판정), M-764 |
| M-766 | 실행 보고서 `report.html`·단위별 `report.html`(모델 호출 없음, 엔진이 단위 뒤·끝에 그림, 빠진 것만 다시) | 없음 | 없음(SPEC §12.9 `Report`·`ReportGate` 미이식) | R1 규칙 `Report.swift`(568)·`Sequence.swift`(381, 흐름 그림 SVG)·`Prose.swift`(53) 이식(순수, 값→HTML) · R2 엔진 훅(단위 판정 뒤·건너뜀 뒤·끝, 재개 때 빠진 것) · 파일 하나 완결·CSP 메타. Windows 함정: HTML 파일 쓰기 UTF-8 BOM 없이, 파일 경로 `file:///C:/` 링크, 밝은·어두운은 `prefers-color-scheme` 로 같음 | L(R1 M + R2 M) | ported, fakes, 골든 HTML 비교 | R1, R2 |
| M-767 | 보고서 보기 창(JS 끔, 바깥 요청 차단 규칙, "파일로 저장…", https 링크 확인 뒤 열기) | 없음 | 없음. 이식불가: WKWebView 의 JS 끔·`WKContentRuleList`. Windows 대체: Tauri `WebviewWindow` 에 별도 창 + WebView2 `ICoreWebView2Settings.IsScriptEnabled=false`·`WebResourceRequested` 로 http(s) 요청 차단 + HTML 의 CSP 메타. `ReportGate.swift`(79)의 "차단 규칙이 붙은 뒤에만 보고서를 싣는다" 차례는 그대로 옮김 | 규칙 `ReportGate.swift` 이식 + Tauri 창·차단 훅(M). 차단이 실제로 걸렸는지 확인하는 시험이 핵심 | M(R3) | front, Rust(차단 규칙 준비 차례), 실기 WebView2(요청 차단 확인) | R1, R2, M-763·M-764 의 링크 |
| M-768 | 다시 그리기 명령(`claude-autopilot report <실행 폴더> [--out]`) | 없음 | CLI 에 `report` 없음(SPEC §12.2) | R1 규칙을 부르는 CLI 하위 명령 | S(R4) | cli | R1 |
| M-769 | 게시 방식(검수 뒤 올림/자동, 받을 곳 값 꼴 검사, Jira 댓글) | 없음 | 없음 | 규칙 `StartSettings.swift`·`Outbox.swift`(678, 게시 방식)·`Formats.swift` + 출발 확인 설정 줄 UI + 프로젝트 설정 저장 | M(H3 일부 + X5 일부) | ported, front | H3, X5, X1, M-706 |
| M-770 | 설정 > 연결(Atlassian·Notion·Figma·webhook, 토큰·만료일·범위, 연결 확인, 시험 글) | 없음 | 비밀 어댑터가 한 줄 자리(`adapters/secrets.rs` 1줄), `Secrets` 포트만(`ports.rs:301`). 설정 화면 자체는 다른 작업 가지에 있음(`feature/windows-settings-screen`) | 규칙 `Connections.swift`(357) 이식 + 어댑터 `adapters/secrets`: DPAPI(`CryptProtectData`) 로 `%LOCALAPPDATA%\Claude Board\…\connections\<서비스>.bin` 에 토큰 저장(키체인 대체, 파일 ACL 사용자만, 모델 세션 `Read` 거부 목록에 이 폴더 추가) + `connections.json`(비밀 없음) + 설정 > 연결 UI. https 만·리다이렉트 안 따라감은 `http.rs` 에서 확인 | L(X1 M + X2 M) | ported, fakes, win-only(DPAPI 왕복), front | X1, X2, G(설정 화면 가지) |
| M-771 | 올릴 글 검수(outbox 에 단위 Jira 댓글·보고서 글, 미리보기, 올리기·올리지 않기·나중에·모두, 중복 방지) | 없음 | 없음 | 규칙 `Outbox.swift`(678)·`Formats.swift`(248) 이식 + 엔진이 `outbox\<id>.json` 쓰기(첫 줄 "오토파일럿 작성") + 보드 검수 화면. Windows: 모델 세션이 outbox·비밀 파일을 읽고 쓰지 못하게 `guard.rs` 거부 목록 추가 | L(X5 M + X6 M) | ported, fakes, front | X5, X6, X1 |
| M-772 | 자동으로 올림(연결 있으면 엔진이 바로, 없거나 만료면 쌓음, 429 재전송, 401·403 올리지 못함) | 없음 | 없음 | 규칙 `Outbox.swift` + 어댑터 게시(Jira 댓글·Confluence 요약+첨부·Notion, `http.rs`). 토큰은 X1 | M(X7) | fakes(상태 코드별 가짜 Http) | X1, X5, X7 |
| M-773 | 바깥 읽기(연결 범위 "읽기", GET 만, 메타 형식, 비밀 꼴 가림, 근거 묶음+MANIFEST.json) | 없음 | `rules/evidence.rs`(MANIFEST·근거 묶음, `ported`) 이식됨. 읽기 쪽 `Reading`·`Meta` 미이식 | 규칙 `Reading.swift`(650)·`Meta.swift`(526) 이식 + REST 읽기 어댑터(Jira·Confluence·Notion·Figma 이미지 한 장). 토큰은 X1 | L(X3: Meta M + Reading M) | ported, fakes(가짜 응답, 비밀 꼴 포함) | X1, X3 |
| M-774 | 단위 시작 전 티켓 읽기(티켓이 정해진 단위는 엔진이 읽어 `units/<n>/context/` 에 넣음) | 없음 | 없음 | 엔진 단위 시작 직전 단계(decide 에 `Precheck` 와 별개 읽기 단계) + X3 읽기 | S(T3) | fakes, decide 표 시험 | X3, T1 |
| M-775 | MCP 읽기 세션(사용자 MCP 설정의 서버 하나, 읽기 동사만, 180초·0.30 USD) | 없음 | 없음 | 규칙 `MCPRead.swift`(213) 이식 + 읽기 전용 세션(D1: `--mcp-config` 인자). Windows 경로: `~\.claude.json`·작업 경로 `.mcp.json`, 서버 실행 명령이 `npx.cmd` 등 `.cmd` 일 수 있음 | M(X4) | fake-claude, ported | D1, X3(Meta) |
| M-776 | 자율주행 알림(webhook: 출발·대기·끝·3시간 요약, 비밀 꼴 가림·멘션 무력화·꼴 이스케이프) | 없음 | 없음 | 규칙 `Notify.swift`(326)·`Formats.swift` 이식 + 엔진이 `http.rs` 로 보냄(보드를 꺼도 감). 3시간 요약은 잠금을 잡은 엔진 하나가 보냄(`.engine.lock` 대응 `notify-summary.json` 잠금) | M(X8) | fakes, ported | X1, X2 |
| M-777 | 자율주행 끝 알림 판(오른쪽 위 작은 판, 보드가 꺼져 있던 동안 끝난 실행은 다음에) | 없음 | 알림 패널 창은 있음(Windows 알림 패널, SPEC §5). 자율주행 끝 트리거 없음 | 규칙 없음(순수 라우팅: 올릴 글 → 합치기 → 지난 실행) + 알림 패널 재사용 + "이미 알림" 표식 파일. 라우팅 대상 화면이 생겨야 의미 | S(X9) | front, Rust | X6, G7, U3 |
| M-778 | 엔진 명령줄 전체(start·run·control·prerun·import·finish·records·takeover-check·status·report·seed·harness·critic·draft·revise·misses) | 부분 | 있는 것: `start`·`run`·`control`·`status`·`unregister`(SPEC §12.2). 두 exe 는 PATH 에 없음(SPEC §12.9, win-self-declared-gaps 4번) | 하위 명령은 각 기능 행이 닫을 때 같이 추가(표: prerun→J4, finish→G6, records scan-reverts→G3, takeover-check→V2, report→R4, import/seed/harness/critic/draft/revise/misses→각 클러스터). PATH 문제는 `.cmd` 껍데기나 설치 폴더를 PATH 에 넣는 설치 변경(U8) | S(U8) + 각 행 | cli(명령별 종료코드·`--json`) | U8, 각 WP |
| M-779 | 실행 기록 저장소 판 5(지난 실행·원천 키·카드 답·대기열·판정 놓침·경로·자리·단위 커밋) | 부분 | 스키마 판 1~5 와 이관은 있음(`rules/records.rs:6-89`, `adapters/records_sqlite.rs`, SPEC §12.3: 판 5, WAL, busy 8회). 엔진이 쓰는 표는 `projects`·`runs`·`units` 셋뿐(`engine/run.rs:657-682`) | 표별로 쓰는 쪽이 생길 때마다 추가: `queue_items`→I4, `cards`→U6, `judge_misses`→J8, `path_claims`·`stopline_slots`→S1, `unit_commits`→G3, `tickets`→T1, `sets`→H2, `imports`→I1, `carry`→I5. 판 5 보다 새 판은 읽기만(이미 구현) | 각 행에 포함 | records_sqlite(임시 파일) | 각 WP |
| M-780 | 시험 빌드 Claude Board Dev(번들 id `com.claude.board.dev`, 자율주행 뿌리 따로) | 부분 | CLI 가 `--dev` 를 받고 `autopilot_root(dev)` 로 뿌리를 가름(SPEC §12.2·§12.1). 보드는 `autopilot_root(false)` 고정(`app/src-tauri/src/board.rs:98`)이라 Dev 보드가 Dev 뿌리를 못 봄 | 보드 Dev 빌드가 있으면 `AutopilotReader::new(autopilot_root(dev))` 로 인자화(S). Dev 앱 번들 식별은 Windows 판 빌드 구성 확인 필요 | S | Rust(경로 선택) | - |
| M-781 | 제거 동작(남은 자율주행 작업 등록 끄기, 따로 작업 트리·연결 비밀 지움, 가지·실행 기록은 유지) | 부분 | 제거는 앱 폴더만 지우고 작업 스케줄러 등록을 지우지 않음. 사용자가 `unregister --all` 을 먼저 돌려야 함(SPEC §12.9, README L169·L196). 작업 트리·연결 비밀은 아직 없음 | `uninstall.ps1`·`nsis-hooks.nsh` 에서 `claude-autopilot unregister --all` 호출(실패해도 제거는 진행) + G5·X1 이 생기면 작업 트리·DPAPI 연결 폴더 지우기. Windows 함정: 제거 중 실행 중인 `ClaudeBoard.exe` 정리와 순서(SPEC 24번) | S(U7) | 설치 배치 시험(CI `ci/`), 실기 | U7, G5, X1 |
| M-782 | 자율주행 전용 파일 자리(connections.json, runs\, private\records.sqlite, tickets-plan.json, notify-summary.json, 작업 트리, drafts\ 근거 묶음) | 부분 | `runs\<id>\`·`private\records.sqlite`·`pinned\`·`units\<n>\`·`events.jsonl`·`control.json` 은 있음(SPEC §12.3). 나머지는 해당 기능이 없어 없음. 작업 스케줄러 항목이 plist 대신(§12.3) | 기능이 생길 때 `core::paths` 에 자리 함수를 추가(`autopilot_root` 아래 같은 구조). SPEC §12.3 표에 한 줄씩 | 각 행에 포함 | 경로 순수 함수 시험 | 각 WP |
| M-783 | 바깥으로 나가는 요청 고지(스택 목록·생성기·연결 서비스·webhook·MCP 읽기) | 없음 | 지금 Windows 엔진이 보내는 요청은 모델과 사용량 API 뿐이라 고지 문서가 없음. README·가이드는 "합치기·보고서 없음"만 적음 | 기능이 들어갈 때마다 `windows/docs/설치 가이드.md`·`README` 의 바깥 요청 표에 한 줄(문서) | S(문서, 기능마다) | 문서 검토 | X*, D3, D4 |
| M-784 | 모델 선택·실행 설정(출발 확인에서 모델·멈출 선·게시 방식, 프로젝트마다 기억, 이어 가기는 지난 설정을 이음) | 부분 | 시작 시트에 모델 칸(기본 `claude-sonnet-5-5`, 제안 이름 넷)이 있음(SPEC §12.7.1 ④). 멈출 선·게시 방식 칸 없음, "화면에는 주간 사용 한도 칸이 없다"(SPEC §12.9). 기억 없음 | 규칙 `StartSettings.swift`(59) 이식 + 프로젝트 설정 저장(`projects/<프로젝트>.json`) + UI 칸 | M(H3) | ported, front | H3, I5, U6 |
| M-785 | 자율주행 세션 구분(자율주행이 도는 경로에 보드 탭으로 새 세션 열면 먼저 알림, 세션을 `run.json` 의 `sessions` 로 가림) | 없음 | 엔진은 `run.json` 의 `sessions` 를 씀(`engine/run/turn.rs:105-109`, `engine/run.rs` 의 `sessions`)이나 보드 `autopilot.rs` 는 읽지 않음(`sessions` 검색에 없음). 새 탭 알림 없음 | 보드 백엔드가 `run.json` 의 `sessions` 로 카드의 세션을 가름 + 새 탭 열기 전 경로 겹침 알림(`SlotTable` 의 `path_claims` 읽기). 규칙은 `Multirun.swift` 경로 정규화 재사용 | S + S | Rust, front | S1(경로 정규화), U2 |

## 2. 작업 묶음 (WP)

위 행들이 가리키는 묶음이다. 크기는 S=1·M=2·L=4 단위, 합은 단위 수다.

| WP | 내용 | 크기 | 필요한 규칙 파일(미이식) |
|---|---|---|---|
| G1 | git 자리 확인 이식·`start` 연결·보드 읽기 전 확인 | M=2 | PrepGit·Gitlinks·BoardGit |
| G2 | 가지 이름·승격 차례·출발 가지 | M=2 | Branches·Promotion |
| G3 | 단위 커밋 기록·되돌림 짝짓기·`records scan-reverts` | M=2 | UnitCommits |
| G4 | 단위 끝 남은 변경 처리 | S=1 | Leftovers |
| G5 | git 작업 트리 격리(어댑터 S + 엔진 M + 알림·정리 S) | L=4 | (Leftovers) |
| G6 | `finish merge/promote/discard/cleanup` + git `merge`·`merge-tree` | M=2 | Promotion·Branches |
| G7 | 합치기·승격 보드 시트(승격 순서 UI M + 충돌·하네스 비교 M) | L=4 | BoardGit·PrepGit |
| R1 | 보고서 틀 이식 | M=2 | Report·Sequence·Prose |
| R2 | 엔진 보고서 쓰기 훅 | M=2 | (R1) |
| R3 | 보고서 보기 창(WebView2, 차단 규칙 차례) | M=2 | ReportGate |
| R4 | `report` 명령 | S=1 | (R1) |
| K0f=D1 | 읽기 전용 모델 세션 러너(단위 아닌 세션) | M=2 | - |
| X1 | 비밀 어댑터(DPAPI) + 연결 저장 규칙 | M=2 | Connections |
| X2 | 설정 > 연결 화면·연결 확인·시험 글 | M=2 | - |
| X3 | 바깥 읽기(메타·REST 읽기) | L=4 | Meta·Reading |
| X4 | MCP 읽기 세션 | M=2 | MCPRead |
| X5 | outbox 규칙·엔진 쓰기 | M=2 | Outbox·Formats |
| X6 | 올릴 글 검수 화면 | M=2 | - |
| X7 | 게시 어댑터(Jira 댓글·Confluence·Notion)·자동 올림 | M=2 | (Outbox) |
| X8 | webhook 알림(상태·3시간 요약) | M=2 | Notify |
| X9 | 끝 알림 판 | S=1 | - |
| T1 | Jira 티켓 나무 생성·재개 | L=4 | Tickets |
| T2 | 실행 중 티켓 카드·임시 번호 | M=2 | (Tickets) |
| T3 | 에픽 칸·단위 시작 전 티켓 읽기 | S+S=2 | (Reading) |
| S1 | 경로 자리(`path_claims`)·멈출 선 자리 규칙·엔진 | M=2 | Multirun·SlotTable |
| V1 | 이어받기·돌려주기 규칙·엔진 상태 | L=4 | Takeover |
| V2 | 이어받기 탭 열기·지속·git 보호·`takeover-check` | M=2 | (Takeover·BoardGit) |
| V3 | 이어받기 지시 수집 | M=2 | (Takeover) |
| D2 | 초안 세션·기계 검사 | L=4 | Draft·Prose·Instruction |
| D3 | 스택 칸·버전 목록 | M+S=3 | Stack·Versions·BuiltinVersions |
| D4 | 새 폴더·뼈대(Windows 생성기) | L=4 | NewRepo·Skeleton |
| D5 | 시나리오 커밋·링크 줄 | S+S=2 | Links·(Scenarios) |
| D6 | 주제로 시작 화면·흐름 통합 | M=2 | - |
| I1 | 가져오기 코어·저장소 할 일 문서 원천 | L=4 | Import |
| I2 | 옛 자동화 원천 | M=2 | (Import) |
| I3 | 바깥 목록 원천(Jira·Notion) | M=2 | (Import·Reading) |
| I4 | 가져오기 세션·기계 검사·다시 가져오기 | L=4 | (Import) |
| I5 | 지난 실행 이어 가기·미룬 몫 | M=2 | Carry·History |
| I6 | 원천 고르기·단위 제안 화면 | L=4 | - |
| H1 | 하네스 읽기·확인 지점 카드 | M+S=3 | Harness |
| H2 | 지시 편집·세트 이어 쓰기 | L=4 | Instruction·(Draft) |
| H3 | 프로젝트 설정 저장(모델·멈출 선·게시·승격·`policy_answers`) | M=2 | StartSettings |
| J1 | 시나리오 규칙·실행기(셸·브라우저) | L=4 | Scenarios |
| J2 | 판정 고정본·환경 확인·증거 | M=2 | (Scenarios) |
| J3 | 판정 샌드박스(WSL bwrap, 네이티브는 표시만) | M=2 | JudgeSandbox(WSL 용 새 규칙) |
| J4 | `prerun`·판정 미리 돌리기 | M=2 | (Checks 이식됨) |
| J5 | 반대 탐침 | M=2 | (Critique) |
| J6 | 판정 비판 세션 | L=4 | Critique |
| J7 | 판정 고치기 | M=2 | (Critique·Draft) |
| J8 | 판정 놓침 기록·세트 이어 쓰기 근거 | L=4 | Misses |
| U1 | 자율주행 중 화면(백엔드 읽기 M + 화면 M) | L=4 | - |
| U2 | 보드 표시 완성(보기 선택·눈금·끝난 실행 줄) | M=2 | - |
| U3 | 지난 실행 화면·원문 지우기 | M+S=3 | History·Purge |
| U4 | 방향을 바꿀 말 | M=2 | Inbox |
| U5 | 카드 오른쪽 클릭 메뉴 | S=1 | - |
| U6 | 출발 준비 다단계 시트(준비 상태·4단계 확인·카드) | L=4 | - |
| U7 | 제거 때 작업 스케줄러·작업 트리·비밀 정리 | S=1 | - |
| U8 | `claude-autopilot` PATH 껍데기 | S=1 | - |

## 3. 작업 묶음을 기능 클러스터로 묶기(없음·부분 행)

크기 합은 단위(S=1·M=2·L=4)이고, 한 행을 두 번 세지 않으려고 WP 단위로만 합했다. 합계에는 해당 클러스터가 처음 쓰는 공용 WP(D1·X1 등)를 한 번만 넣었다.

| 클러스터 | WP | 크기 | 닫는 행 | 의존(앞서 필요한 클러스터) |
|---|---|---|---|---|
| A. 진행·보드 표시 | U1·U2(M-737 눈금 포함)·U5·U8·M-780 | 4+2+1+1+1(M-780) = 9 | M-701·M-737·M-751·M-752·M-754(U4 별도)·M-778 PATH·M-780·M-785 일부 | 없음 — 데이터가 이미 엔진에 있음 |
| B. git 안전·격리 | G1·G2·G4·G5·M-739 확인 S | 2+2+1+4+1 = 10 | M-707·M-708·M-709·M-729·M-730·M-739·(M-711 일부) | 없음(규칙 이식 + 어댑터), G5 는 G1·G4 뒤 |
| C. 슬롯·다중 실행 | S1 + U1 의 접힌 줄 | 2+(U1 포함) = 2 | M-761·M-762·M-785 | S1 은 단독 가능, 표 UI 는 A 뒤 |
| D. 합치기·승격 | G3·G6·G7·U3 일부 | 2+2+4 = 8(+U3 3) | M-749·M-763·M-764·M-765 | B(G1·G2·G4·G5), 보고서 링크는 E |
| E. 보고서 | R1·R2·R3·R4 | 2+2+2+1 = 7 | M-766·M-767·M-768 | 없음(R1 은 단독), R3 는 D 에서 링크로 이어짐 |
| F. 이어받기 | V1·V2·V3 | 4+2+2 = 8 | M-755·M-756·M-757·M-758·M-759·M-760 | B(G1: 작업 트리 확인), A(U1: 단추 자리), V3 는 D 의 G3 |
| G. 시험 실행기·판정 비판 | J1·J2·J3·J4·J5·J6·J7·J8 | 4+2+2+2+2+4+2+4 = 22 | M-740~M-748·M-750 | J5·J6 는 B 의 G5(worktree 어댑터), J6·J7 은 H(D1 세션 러너) |
| H. 세션 러너·초안·주제로 시작 | D1·D2·D3·D4·D5·D6 | 2+4+3+4+2+2 = 17 | M-710~M-719 | D4 는 B(G2), D2 는 D1, D6 는 모두 |
| I. 가져오기·원천·이어 가기 | I1·I2·I3·I4·I5·I6 | 4+2+2+4+2+4 = 18 | M-703·M-705·M-720~M-724 | I3 는 J 클러스터(연결·X1·X3), I4 는 D1 |
| J. 연결·비밀·읽기 | X1·X2·X3·X4 | 2+2+4+2 = 10 | M-719·M-722·M-770·M-773·M-775 | 없음(X1 단독) |
| K. 티켓/Jira | T1·T2·T3 + G6(병합) | 4+2+2 = 8 | M-731~M-735·M-774 | J(X1·X3), B(G2), D(G6) |
| L. 내보내기·웹훅(outbox·게시·알림) | X5·X6·X7·X8·X9 | 2+2+2+2+1 = 9 | M-769·M-771·M-772·M-776·M-777 | J(X1·X2), 보고서 글은 E |
| M. 하네스·세트·설정 | H1·H2·H3·U6 | 3+4+2+4 = 13 | M-702·M-704·M-706·M-718·M-725~M-728·M-784 | D1, B(G2), I(원천), U6 는 마지막 |
| N. 기록 저장소 쓰기·정리 | M-779·M-782·M-781(U7)·M-783 | 각 WP 에 분산 + U7 1 | M-779·M-781·M-782·M-783 | 각 WP |

## 4. 만드는 순서(무엇이 무엇을 풀어 주는가)

의존이 없는 순서대로 위에서 아래다. 같은 줄은 병렬로 할 수 있다.

1. 기반 병렬 셋: (A) 진행 화면 U1·U2·U5·U8 — 데이터가 이미 있어 먼저 보이는 이득이 크다. (B1) G1·G2·G4 규칙 이식 — 이후 합치기·이어받기·작업 트리의 선행. (E1) R1 보고서 틀 이식 — 단독으로 닫을 수 있다.
2. 병렬 셋: (J) X1 비밀 어댑터 → X2 연결 화면 — 이후 Jira·outbox·webhook 의 선행. (D1) 읽기 전용 모델 세션 러너 — 초안·가져오기·비판·MCP 읽기의 선행. (C) S1 경로 자리·멈출 선 자리 — 단독.
3. B2 G5 작업 트리 격리 — 합치기(D)·탐침/비판(G)·이어받기 확인의 선행. 같이 E2(R2 엔진 훅)·E3(R3 보고서 창)·G3 단위 커밋 기록.
4. D 합치기·승격: G6 `finish` → G7 시트(보고서 링크 R3 뒤). 이 뒤 M-764 지난 실행(U3)·원문 지우기.
5. F 이어받기: V1 규칙·엔진 → V2 탭·지속·git 보호 → V3 지시 수집. G1·U1·G3 이 선행.
6. G 시험 실행기: J1 → J2 → J3(WSL 판정 샌드박스) → J4 미리 돌리기 → J5 탐침(G5 필요) → J6 비판(D1 필요) → J7 → J8.
7. J 연결 뒤: X3 바깥 읽기 → T3 에픽·티켓 읽기 → X5 outbox → X6 검수 → X7 게시 → X8 알림 → X9 끝 알림. T1 티켓 나무는 X3·G2·G6 뒤, T2 는 T1·X5 뒤.
8. H 주제로 시작: D3 스택 → D2 초안 → D4 새 폴더·뼈대 → D5 → D6. D4 는 G2 뒤.
9. I 가져오기: I1 코어 → I2 → I5 이어 가기 → I3(X3 뒤) → I4(D1 뒤) → I6 화면.
10. M 마지막: H1 하네스 읽기 → H3 설정 저장 → H2 세트 이어 쓰기 → U6 출발 준비 다단계. 다른 클러스터의 카드·원천이 모두 있어야 시트가 의미를 갖는다.

## 5. 정직한 한계

- 크기 숫자는 주관적 추정이며, mac 규칙 파일의 줄 수(`wc -l Sources/AutopilotRules/*.swift`)와 Windows 에서 이미 있는 어댑터(`http.rs`·`git.rs`·`records_sqlite.rs`·`winproc.rs`)를 보고 어림했다. 실제 시간은 재지 않았다.
- 시험 칸의 `real-wsl`·`win-only`·실기 항목은 이 표가 정한 제안이지 돌려 본 결과가 아니다.
- "있음" 세 행(M-736·M-738·M-753)과 M-737 의 엔진 쪽은 SPEC §12.8 의 시험 결과를 믿은 것이고, M-736 의 단계적 종료(SIGINT→SIGTERM)는 코드에서 찾지 못했다.
- macOS 문서(`docs/자율주행/설계.md`·`진행 상황.md`)는 이 표를 쓰는 동안 줄 머리말만 읽었다. 동작의 세부 규칙은 해당 `Sources/AutopilotRules/*.swift` 를 이식할 때 다시 읽어야 한다.
