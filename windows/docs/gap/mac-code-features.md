# macOS 코드 기능 목록 (코드에서 뽑은 Windows 이식 대상)
코드에서 직접 뽑은 목록이다(문서 아님). ported 열은 Sources/*Rules 파일에만 채우고 기준은 `windows/crates/autopilot/PORTED.json` 의 `files[].swift` 존재 여부다. 나머지 행은 `-`.
재생성: 각 영역은 scratchpad 의 부분 파일로 쌓고 빌더가 ID 를 매긴다. 행의 anchor 는 `파일:줄` 이며 규칙 파일은 파일 머리(`:1`)다.

## A01 — BoardRules (Sources/BoardRules)
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-001 | Sources/BoardRules/Accounts.swift | 계정 전환 규칙: 저장 계정 모델(Account·만료 판정), accounts.json 해석·깨진 파일 옆으로 치우기, 전환 JSON 변환(switchConfig·replacingAccountToken·accountCacheKeys), store/save/switch/remove 유스케이스, 전환 실패 쪽 분류(SwitchFailureSide) | rule/policy | y | Keychain·security CLI는 포트(KeychainItems)로 격리 | Sources/BoardRules/Accounts.swift:1 | no |
| C-002 | Sources/BoardRules/AutoSwitch.swift | 사용 한도 자동 전환 판단: 한도 걸린 세션 고르기, 떠날 까닭(5시간·주간만), 다음 계정 고르기, 이어 갈 세션(resumeTargets·resumeKey), 전환 실패 후 쉬기(AutoSwitchPause), decideAutoSwitch | rule/policy | y | 없음(순수, 시각은 인자) | Sources/BoardRules/AutoSwitch.swift:1 | no |
| C-003 | Sources/BoardRules/BoardLog.swift | board.log 자리 규칙: 설치판/시험 빌드(com.claude.board.dev) 로그 경로 분리, 파일 없을 때 쓰기 여부 | file contract | n | 없음 | Sources/BoardRules/BoardLog.swift:1 | no |
| C-004 | Sources/BoardRules/Ports.swift | 보드 규칙의 포트 25종: SessionRecords·ProcessProbe·ClaudeLive·Transcripts·ContextUsage·Clock·UsageCache·LoginCredentials·UsageAPI·KeychainItems·ClaudeConfig·SavedAccountList·CredentialsWriteLock·TerminalApps·ProcessControl·TerminalTitles·BoardTabs·TabProbe·SessionMarks·SessionTerminals·ReleaseVersions·KeyboardLayout (Windows 어댑터가 채울 자리 목록) | rule/policy | n | Keychain·AppleScript·tty·NSEvent 자판은 이 포트 뒤로 격리 | Sources/BoardRules/Ports.swift:1 | no |
| C-005 | Sources/BoardRules/SessionControl.swift | 세션 조작 순서·판단: 일시중지·재개·중단·보드로 옮기기·이어 열기·한 번 누르기 갈래, 끝나기 기다리기(exitWait), 재개 프롬프트 글, .paused 표지 데이터(pausedMarkData) | rule/policy | y | ProcessControl(signal)·tty 키 넣기는 포트 | Sources/BoardRules/SessionControl.swift:1 | no |
| C-006 | Sources/BoardRules/SessionScan.swift | 세션 상태 판정 유스케이스(scanSessions): sessions/<sid>.json + 프로세스 + ~/.claude/sessions/<pid>.json + 대화 기록 + 컨텍스트로 카드 상태 확정, 서브에이전트 대화 기록 경로(subagentTranscript), 제목 마크다운 제거 | rule/policy | y | 없음(포트) | Sources/BoardRules/SessionScan.swift:1 | no |
| C-007 | Sources/BoardRules/Sessions.swift | 세션·서브에이전트·카드 모델, 묶음(groupSessions by project_dir)·정렬(sortGroups pinned)·숨김(visibleSessions handedTo/parkedFrom)·경과 글자(elapsed)·displayPath·Brain/Ctx 모델 | rule/policy | y | 없음 | Sources/BoardRules/Sessions.swift:1 | no |
| C-008 | Sources/BoardRules/Shortcuts.swift | 단축키 판정: KeyCombo·바꿀 수 있는 동작 표(ShortcutTable)·UserDefaults shortcuts 해석·겹침 검사·키 받기(recordShortcut)·시스템 단축키 충돌(systemShortcutTaken, Carbon 수식키) | rule/policy | y | Carbon 수식키·ASCII 자판 글자(KeyboardLayout 포트) | Sources/BoardRules/Shortcuts.swift:1 | no |
| C-009 | Sources/BoardRules/TabPairing.swift | 보드 탭 짝짓기(pairTabs: 세션 tty = 탭 tty, headless는 pid 조상) 와 자리 판정(sessionPlace·parkedScreen·shownSessionPlace) | rule/policy | y | tty·pid 조상 추적(TabProbe 포트) | Sources/BoardRules/TabPairing.swift:1 | no |
| C-010 | Sources/BoardRules/Terminals.swift | 다른 터미널 조작 규칙: 조상 앱 번들 id→TerminalKind, 조작 길(DriveRoute/FocusRoute), AppleScript 글자 생성(ghosttyFind/Focus/Send·ttyFocus·ttyCount), appleScriptEscaped, 표지 제목(titleMarker), TerminalControl | integration | y | AppleScript(Ghostty·iTerm2·Terminal.app)·번들 id | Sources/BoardRules/Terminals.swift:1 | no |
| C-011 | Sources/BoardRules/Updates.swift | 업데이트 판단: VERSION 본문 검증(releaseVersion), 새 버전 비교(isNewerVersion, 자릿수 0 채움), 확인하는 빌드인지(updateEligible), 결과 알림 글(UpdateCheckResult.notice) | rule/policy | y | ReleaseVersions 포트(GitHub releases/latest) | Sources/BoardRules/Updates.swift:1 | no |
| C-012 | Sources/BoardRules/Usage.swift | 사용량 규칙: 사용량 API 응답 해석(parseUsage→Limit, 모델별 주간 id 중복 -2·-3), 로그인 토큰 상태(loginToken), 캐시 신뢰(checkUsageCache)·받기(fetchUsage)·결과 처리(settleUsage) | rule/policy | y | Keychain 토큰·api.anthropic.com/api/oauth/usage는 포트 | Sources/BoardRules/Usage.swift:1 | no |

## A02 — AutopilotRules (Sources/AutopilotRules)
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-013 | Sources/AutopilotRules/BoardGit.swift | 합치기·승격 시트의 git 바꿔치기 감지(apBoardGitChanged: run.json의 git 폴더 자리·inode와 비교)와 GIT_DIR/refs 박기(apBoardRefsPin) | rule/policy | n | inode(stat) 의존 | Sources/AutopilotRules/BoardGit.swift:1 | no |
| C-014 | Sources/AutopilotRules/Branches.swift | 합치기·승격 가지 규칙: 승격된 행·실패 행·미해결(apUnresolved)·합칠 출처·합칠 수 있는지(apMergeOpen)·가지 버리기 운명(APRefFate)·기반 이어받기(apCarriesBase)·끝 루트(apFinishRoot) | rule/policy | y | 없음 | Sources/AutopilotRules/Branches.swift:1 | no |
| C-015 | Sources/AutopilotRules/BuiltinVersions.swift | 앱에 든 기술 스택 버전 목록(공식 목록·캐시 둘 다 못 받을 때 오래된 목록으로 사용) | rule/policy | y | 없음 | Sources/AutopilotRules/BuiltinVersions.swift:1 | no |
| C-016 | Sources/AutopilotRules/Carry.swift | 지난 실행 이어 가기의 미룬 사람 몫(next_start) 중 이어 간 줄 밖의 열린 몫 고르기(apOpenParked) | rule/policy | y | 없음 | Sources/AutopilotRules/Carry.swift:1 | no |
| C-017 | Sources/AutopilotRules/Checks.swift | 판정 명령 실패 때 엔진이 남기는 글(진행 기록·모델에게 넘기는 글·미통과 까닭·상한 글·출력 꼬리) | rule/policy | y | 없음 | Sources/AutopilotRules/Checks.swift:1 | yes |
| C-018 | Sources/AutopilotRules/Connections.swift | 바깥 연결 목록 connections.json 꼴(비밀 없음)·사이트 주소 규칙(https만, 시험 빌드만 127.0.0.1)·키체인 서비스 이름(apSecretService)·검사 기록(APCheckRecord)·만료 | file contract | y | 비밀은 Keychain(APSecrets 포트) | Sources/AutopilotRules/Connections.swift:1 | no |
| C-019 | Sources/AutopilotRules/Control.swift | control.json 판정: 끝난 상태 목록·허용 동작(pause/resume/stop/takeover 등)·보드가 조작 가능한 상태·재시작 계획(apRestartPlan)·재열기 intake | rule/policy | y | 없음 | Sources/AutopilotRules/Control.swift:1 | yes |
| C-020 | Sources/AutopilotRules/Critique.swift | 판정 비판 일반판: 판정 파일 경로·보호 경로·반대 탐침(probe) 대상·리터럴 추출·케이스 경로 검사·비판 세션 프롬프트·판정 고치기 차례 (103개 공개 심볼, 가장 큰 규칙 파일 중 하나) | rule/policy | y | 없음 | Sources/AutopilotRules/Critique.swift:1 | no |
| C-021 | Sources/AutopilotRules/Draft.swift | 주제로 시작의 초안 세션: 지시 머리줄·초안 프롬프트·모델·예산(USD)·최대 시간·단위/카드 수 상한·스택 줄·APDraftPaths(결과 파일 다섯) | rule/policy | y | 없음 | Sources/AutopilotRules/Draft.swift:1 | no |
| C-022 | Sources/AutopilotRules/EngineGit.swift | 엔진이 샌드박스 밖에서 부르는 git 보호 환경(fsmonitor·hooks·attributes·gpgsign 끄기, 시스템·전역 설정 무시, 신원 환경) | rule/policy | n | 환경변수 GIT_CONFIG_*(경로 의미는 OS별) | Sources/AutopilotRules/EngineGit.swift:1 | yes |
| C-023 | Sources/AutopilotRules/Evidence.swift | 근거 묶음 MANIFEST.json 꼴(출처·읽은 시각·해시·가린 비밀 수)·메타 파일 이름 규칙(<n>-<출처>-<id>.json)·Figma 그림 항목 | file contract | n | 없음 | Sources/AutopilotRules/Evidence.swift:1 | yes |
| C-024 | Sources/AutopilotRules/Formats.swift | 올릴 글 형식 변환: APDoc→Jira ADF·Confluence storage·Notion blocks, 글자 상한·블록 상한·배치 분할, 문서 JSON 파싱 | rule/policy | y | 없음 | Sources/AutopilotRules/Formats.swift:1 | no |
| C-025 | Sources/AutopilotRules/Gitlinks.swift | 모델이 심은 중첩 git 저장소(하위 모듈) 가리기·막기(apGitlinkExcludes·apHasSubmodule·apSubmoduleReason) | rule/policy | n | git 경로 규칙 | Sources/AutopilotRules/Gitlinks.swift:1 | no |
| C-026 | Sources/AutopilotRules/Harness.swift | 하네스 읽기: CLAUDE.md·.claude/에서 확인 지점(사람 확인·승인·묻기·hook 막기) 기계로 찾기, 자율주행 지시가 금지한 줄 검사, 하네스 카드·정책 카드 id, 시나리오 경로 검사 | rule/policy | y | 없음 | Sources/AutopilotRules/Harness.swift:1 | no |
| C-027 | Sources/AutopilotRules/History.swift | 지난 실행 화면의 실행 고르기(apHistoryPick, 프로젝트별 최근) | rule/policy | y | 없음 | Sources/AutopilotRules/History.swift:1 | no |
| C-028 | Sources/AutopilotRules/Import.swift | 가져오기: 원천 셋(저장소 할 일 문서·바깥 목록·옛 자동화) 항목화, 키·상태·digest(FNV64), 할 일 문서 파서(제목 단계·크기 상한) | rule/policy | y | 없음 | Sources/AutopilotRules/Import.swift:1 | no |
| C-029 | Sources/AutopilotRules/Inbox.swift | 방향을 바꿀 말 inbox/<시각>.md: 쓰기 꼴(to: now/next)·이름·상한·파싱·받음/봤음/처리 상태 바인딩 | file contract | y | 없음 | Sources/AutopilotRules/Inbox.swift:1 | no |
| C-030 | Sources/AutopilotRules/Instruction.swift | 자율주행 지시(set/autopilot.md) 그 자리 고치기·줄 단위 diff(apLineDiff)·저장 문제 검사 | rule/policy | y | 없음 | Sources/AutopilotRules/Instruction.swift:1 | no |
| C-031 | Sources/AutopilotRules/JudgeSandbox.swift | 판정 샌드박스 SBPL 프로필 생성(쓰기·읽기 금지·소켓·네트워크·브라우저 mach 서비스) — macOS Seatbelt sandbox-exec 전제 | rule/policy | n | macOS Seatbelt(sandbox-exec, SBPL, mach 서비스) | Sources/AutopilotRules/JudgeSandbox.swift:1 | no |
| C-032 | Sources/AutopilotRules/Leftovers.swift | 단위가 끝난 자리에 남은 변경 처리 결정(apLeftover)·읽기 전용 자리 stash 보관(apStashMessage) | rule/policy | n | git stash | Sources/AutopilotRules/Leftovers.swift:1 | no |
| C-033 | Sources/AutopilotRules/Links.swift | 주제로 시작 자료 링크 줄: 종류(Figma·Confluence·Notion·Jira·웹)·주소 꼴·추가 문제 검사 | rule/policy | y | 없음 | Sources/AutopilotRules/Links.swift:1 | no |
| C-034 | Sources/AutopilotRules/MCPRead.swift | MCP 읽기 세션: 등록 서버 이름·허용 도구 접두(읽기 동사/쓰기 동사)·설정 JSON 생성·settings 허용/거부 규칙·프롬프트·모델·예산·시간 | rule/policy | y | claude CLI·MCP 서버 설정 | Sources/AutopilotRules/MCPRead.swift:1 | no |
| C-035 | Sources/AutopilotRules/Meta.swift | 바깥 읽기 메타 형식 JSON(APMeta: 목차·필드·링크·섹션·Figma 프레임/색/폰트) 직렬화·파싱·상한 | file contract | n | 없음 | Sources/AutopilotRules/Meta.swift:1 | no |
| C-036 | Sources/AutopilotRules/Misses.swift | 판정 놓침 되먹임: 신호 종류·놓침 행(judge/instruction 쪽)·기록 저장소 judge_misses 짝짓기·다이제스트 행 | rule/policy | y | 없음 | Sources/AutopilotRules/Misses.swift:1 | no |
| C-037 | Sources/AutopilotRules/Multirun.swift | 여러 실행 함께 돌리기: 사용률 읽는 길(apUsageSteps)·자리 표(slot) TTL·재확인·남은 자리·APSlotGate·APSlotChange | rule/policy | y | 없음 | Sources/AutopilotRules/Multirun.swift:1 | no |
| C-038 | Sources/AutopilotRules/NewRepo.swift | 주제로 시작의 새 폴더 만들기: git init·빈 첫 커밋·승격 가지(dev·live·master, 출발 live) 계획·검사·실행(apCreateRepo) | rule/policy | y | git | Sources/AutopilotRules/NewRepo.swift:1 | no |
| C-039 | Sources/AutopilotRules/Notify.swift | 알림 webhook: 형식(slack·gchat·json)·정리(apNotifyClean/Escape)·상태·3시간 요약·끝 알림 본문·합치기 대기 알림 | integration | y | HTTP webhook(포트) | Sources/AutopilotRules/Notify.swift:1 | no |
| C-040 | Sources/AutopilotRules/Outbox.swift | 올릴 글 outbox/<글 id>.json과 게시 방식(자동/손으로)·대상 서비스(Jira·Confluence·Notion)·이슈/스페이스/페이지 id 패턴·시도 기록·상태 | file contract | y | HTTP(APHTTP)·Keychain 비밀 | Sources/AutopilotRules/Outbox.swift:1 | no |
| C-041 | Sources/AutopilotRules/Ports.swift | 자율주행 규칙의 포트 25종: APClock·APFolders·APGitRunner·APStackFiles·APVersionFeeds/Cache·APRawFiles·APReportSink·APHTTP·APSecrets·APWaiter·APOutboxStore·APEvidenceStore·APToolProbe·APJudgeRunner·APHarnessSource … | rule/policy | n | Keychain(APSecrets)·Seatbelt(APJudgeRunner) 등 어댑터 자리 | Sources/AutopilotRules/Ports.swift:1 | no |
| C-042 | Sources/AutopilotRules/PrepGit.swift | 출발 준비 때 보드가 git 읽기 전 확인(top·gitDir·commonDir·block·pin, 읽기 환경 apPrepGitReadEnv)과 막는 글 | rule/policy | n | git 경로·inode | Sources/AutopilotRules/PrepGit.swift:1 | no |
| C-043 | Sources/AutopilotRules/Promotion.swift | 저장소 가지 자리(dev·live·master)와 승격 차례 기본값·문제 검사·선택지 | rule/policy | y | 없음 | Sources/AutopilotRules/Promotion.swift:1 | no |
| C-044 | Sources/AutopilotRules/Prose.swift | 모델이 쓴 글 다듬기(apPlain)·HTML 이스케이프(apEscapeHTML)·안전한 링크(apSafeLink) | rule/policy | n | 없음 | Sources/AutopilotRules/Prose.swift:1 | no |
| C-045 | Sources/AutopilotRules/Purge.swift | 지난 실행 원문 지우기: 지울 수 있는지 판정(apPurgeCheck: 끝났나·합치기 대기·워크트리 남음)·지운 기록(apPurgeKept) | rule/policy | y | 파일 삭제(APRawFiles 포트) | Sources/AutopilotRules/Purge.swift:1 | no |
| C-046 | Sources/AutopilotRules/Reading.swift | 내장 읽기: Jira·Confluence·Notion·Figma REST 요청 만들기·링크→읽을 대상(호스트 일치)·메타 변환·이미지 호스트/크기/PNG 검사 | integration | y | HTTP(APHTTP) | Sources/AutopilotRules/Reading.swift:1 | no |
| C-047 | Sources/AutopilotRules/Records.swift | 실행 기록 저장소 SQLite 표 꼴(판 1~5, 마이그레이션 SQL, apRecordsTables) | file contract | n | SQLite | Sources/AutopilotRules/Records.swift:1 | yes |
| C-048 | Sources/AutopilotRules/Report.swift | 실행 보고서 HTML 틀(result.json·run.json·queue.json·engine.json→한 파일 HTML), 상한, 변경·결정·흐름·이월·티켓·참조 | file contract | y | 보고서 창 WebKit이 표시(규칙 자체는 순수) | Sources/AutopilotRules/Report.swift:1 | no |
| C-049 | Sources/AutopilotRules/ReportGate.swift | 보고서 창 콘텐츠 규칙(http/ws/ftp 요청 막기) 준비 차례: 준비 전·실패·다시 시도 단계와 안내 글 | rule/policy | y | WebKit WKContentRuleList 컴파일 | Sources/AutopilotRules/ReportGate.swift:1 | no |
| C-050 | Sources/AutopilotRules/Scenarios.swift | 시험 실행기 순수 규칙: 시나리오 종류·브라우저 드라이버·판정 기준(criteria) 파싱·경로 검사·모델 판정 기준 버리기·카드 텍스트 | rule/policy | y | 없음 | Sources/AutopilotRules/Scenarios.swift:1 | no |
| C-051 | Sources/AutopilotRules/Sequence.swift | 결과 기록 sequence[].mermaid 의 작은 부분집합을 읽어 인라인 SVG로 그림(apSequenceSVG, 참가자·항목·글 폭 상한) | rule/policy | y | 없음 | Sources/AutopilotRules/Sequence.swift:1 | no |
| C-052 | Sources/AutopilotRules/Skeleton.swift | 주제로 시작의 뼈대: 스택별 공식 생성기 단계 계획(apSkeletonPlan)·FastAPI/compose 템플릿·버전 검사·시나리오 커밋 | rule/policy | y | 외부 생성기 CLI(npm·gradle 등) | Sources/AutopilotRules/Skeleton.swift:1 | no |
| C-053 | Sources/AutopilotRules/SlotTable.swift | 보드에 그리는 멈출 선 자리 표(stopline_slots·path_claims 읽기 전용 요약) | rule/policy | y | SQLite 읽기 | Sources/AutopilotRules/SlotTable.swift:1 | no |
| C-054 | Sources/AutopilotRules/Stack.swift | 기술 스택 칸 셋(프론트·백엔드·DB): 기존 저장소 빌드·설정 파일 감지(apDetectStack)·주제 글 낱말 대조(apTopicStack) | rule/policy | y | 없음(파일은 포트) | Sources/AutopilotRules/Stack.swift:1 | no |
| C-055 | Sources/AutopilotRules/StartSettings.swift | 출발 확인 설정 줄(모델 선택지·멈출 선 주간/5시간 선택지) 그 자리 바꾸기·문제 검사 | setting key | y | 없음 | Sources/AutopilotRules/StartSettings.swift:1 | no |
| C-056 | Sources/AutopilotRules/Stopline.swift | 계정 멈출 선: 사용률(퍼센트 꼴 풀기 apUsageFromPercent)과 멈출 선 견주기·기다림 글(apStoplineWait)·5시간 표시 규칙 | rule/policy | y | 없음 | Sources/AutopilotRules/Stopline.swift:1 | yes |
| C-057 | Sources/AutopilotRules/Takeover.swift | 터미널로 이어받기·돌려주기: taken_over 상태·세션 id 검사·이어받기 막는 조건·takeover 표지(저장소 상태·대화 기록 크기)·돌려줄 때 비교 | rule/policy | y | claude 대화 기록 경로 slug | Sources/AutopilotRules/Takeover.swift:1 | no |
| C-058 | Sources/AutopilotRules/Tickets.swift | 출발 때 Jira 티켓 나무(에픽 아래 스토리·작업·부모 바꾸기) 계획 파일 tickets-plan.json·티켓 책 기록·실행 중 새 티켓 상태 | file contract | y | HTTP(Jira) | Sources/AutopilotRules/Tickets.swift:1 | no |
| C-059 | Sources/AutopilotRules/UnitCommits.swift | 단위 커밋 기록(unit_commits)·승격 뒤 되돌림(revert) 신호·SHA·ref 이름 검사·되돌림 범위 훑기 | rule/policy | n | git log 파싱 | Sources/AutopilotRules/UnitCommits.swift:1 | no |
| C-060 | Sources/AutopilotRules/Versions.swift | 기술 스택 버전 목록과 추천: Spring(start.spring.io)·endoflife.date·npm·PyPI 파싱, 하루 캐시, 공개 주소만 받기 | integration | y | HTTP(APVersionFeeds) | Sources/AutopilotRules/Versions.swift:1 | no |

## A03 — ClaudeBoard 앱 — MARK 절별 (Sources/ClaudeBoard, 원래 ClaudeBoard.swift)
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-061 | main.swift (진입점) | 시작 순서: 전역 선초기화(unfocusedSplitOpacity·mdRenderDir) → instanceName(설치판 claude-board / 시험 claude-board-dev) → --action 인자면 분산 알림만 보내고 종료 → flock 단일 인스턴스(두 번째는 .show 알림) → 엔진 리소스 번들 경로 보정 → CLAUDE*/AI_AGENT/CODEX_COMPANION_* 환경변수 제거 → NSApplication.run | hook | n | AppKit·DistributedNotificationCenter·ObjC runtime swizzle(Bundle.bundleURL)·flock | Sources/ClaudeBoard/main.swift:14 | - |
| C-062 | main.swift (performAction) | --action 수신 처리: quit·autopilot-open·autopilot-merge·pause·resume·stop·reopen·focus (세션 id로 Store에서 세션 찾아 실행) | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:31 | - |
| C-063 | BoardWindow.swift / MARK 창 | FirstClickHostingView(첫 클릭 통과)·SizeGuard(창 크기 하한/상한 델리게이트) | UI | y | AppKit NSHostingView·NSWindowDelegate | Sources/ClaudeBoard/BoardWindow.swift:14 | - |
| C-064 | BoardTiers.swift / MARK 창 크기 단계 | BoardTier full·medium·mini 로 창 크기에 따라 다른 화면, 미니 제목 막대(MiniTitleBar)·MiniBoard·MiniRow·SnapButton, 원래 크기 복원 프레임 저장(boardRestoreFrame·miniFromExpanded) | UI | y | AppKit NSWindow 프레임·SwiftUI | Sources/ClaudeBoard/BoardTiers.swift:14 | - |
| C-065 | BoardFontScale.swift / MARK 보드 글자 크기 | boardFont 수식자: 보드 글자 크기 배율(boardFontScale) 적용, 단축키 키우기·줄이기·원래대로 | setting key | y | SwiftUI ViewModifier | Sources/ClaudeBoard/BoardFontScale.swift:14 | - |
| C-066 | BoardViews.swift / MARK 화면 (카드) | 세션 카드 화면 전체: GroupCard(경로별 카드)·SessionRow·SubagentRow·KindSection·PlaceChip(자리 칩)·KindLabel·SessionNameLabel·ContextLabel(컨텍스트 사용량)·ModelLabel·EffortBars·TreeBranch·MuteToggle·AllMuteButton | UI | y | SwiftUI·AppKit(NSMenu 앵커) | Sources/ClaudeBoard/BoardViews.swift:14 | - |
| C-067 | BoardViews.swift / UsagePanel·AccountChip | 사용량 패널(5시간·주간·모델별 한도, 초기화 시각 resetText, 간략/전체 UsageModeButton, CompactLimit)과 계정 칩(저장 계정 메뉴·지우기) | UI | y | SwiftUI·NSMenu | Sources/ClaudeBoard/BoardViews.swift:190 | - |
| C-068 | BoardViews.swift / SessionMenu·SessionMenuView | 세션 줄 컨텍스트 메뉴(일시중지·재개·중단·보드로 옮기기·이어 열기·복사 등), ActionItem NSMenuItem, WrapRow Layout | UI | y | NSMenu·NSViewRepresentable | Sources/ClaudeBoard/BoardViews.swift:667 | - |
| C-069 | Folding.swift / MARK 접기·펼치기 | 그룹·종류·서브에이전트 접기(collapsed·kindCollapsed·subCollapsed)·HeaderButton·ClearEndedButton(끝난 세션 치우기)·foldIn 전환 | UI | y | SwiftUI | Sources/ClaudeBoard/Folding.swift:14 | - |
| C-070 | StatusAnimation.swift / MARK 상태 표시 | AmbientTicker·Spinner·Pulse·Check·StateIcon·Shimmer — 작업 중/대기/완료 애니메이션 | UI | y | SwiftUI TimelineView | Sources/ClaudeBoard/StatusAnimation.swift:14 | - |
| C-071 | Hints.swift / MARK 힌트 | HintPanel(마우스 올릴 때 힌트 패널)·SummaryChip(상태 개수 칩)·Foreman 감독 캐릭터 말풍선 foremanQuips(상태·한도에 따른 대사)·claudeVersion() 표시 | UI | y | NSPanel·SwiftUI | Sources/ClaudeBoard/Hints.swift:14 | - |
| C-072 | BrainrotMascots.swift / MARK 브레인롯 캐릭터 | 제목 옆 캐릭터(Mascot enum, BrainrotFigure 벡터 그림)·mascot 설정 | UI | y | SwiftUI Shape | Sources/ClaudeBoard/BrainrotMascots.swift:14 | - |
| C-073 | BrainrotMascots.swift / EdgeDock·TerminalApp | 화면 가장자리 도킹(EdgeDock)·PointerTracker 마우스 추적·OpacitySlider 투명도·LauncherButton(다른 터미널 앱 띄우기 TerminalAppStore, findCommand/userShell) | UI | y | NSResponder 마우스 추적·NSWorkspace·/usr/bin | Sources/ClaudeBoard/BrainrotMascots.swift:548 | - |
| C-074 | BrainrotMascots.swift / BoardView | 보드 루트 화면: 헤더(제목·종·핀·사용량·계정)·카드 스크롤·자율주행 전환(autopilotView) | UI | y | SwiftUI | Sources/ClaudeBoard/BrainrotMascots.swift:847 | - |
| C-075 | BoardData.swift / MARK 데이터 | 파일 어댑터: ModelReader·InterruptReader(대화 기록 끝 중단 표지)·HandoffReader·ClaudeNames(~/.claude/sessions/<pid>.json 이름·status)·ContextReader(context/<sid>.json, context-windows.json) | file contract | n | 없음(파일 읽기) | Sources/ClaudeBoard/BoardData.swift:14 | - |
| C-076 | BoardData.swift / 세션 상태 판정의 진짜 어댑터 | SessionFiles·SystemProcesses(ps/kill -0)·TranscriptFiles·SystemClock — BoardRules.scanSessions 포트 구현 (pid 생존·tty 조회는 유닉스) | file contract | n | ps·sysctl·kill(유닉스 프로세스 조회) | Sources/ClaudeBoard/BoardData.swift:332 | - |
| C-077 | BoardData.swift / 사용량의 진짜 어댑터 | UsageStore(1회 조회+캐시 /tmp/.claude-usage-cache.json·offline 표지 usageOffline)·UsageCacheFile·KeychainCredentials(Claude Code-credentials 키체인 OAuth 토큰)·OAuthUsageAPI(api.anthropic.com/api/oauth/usage) | integration | y | Keychain `security` CLI·URLSession | Sources/ClaudeBoard/BoardData.swift:402 | - |
| C-078 | LimitSwitching.swift / MARK 사용 한도 자동 전환 | AutoSwitcher(tick·switchAway: 한도 걸리면 저장 계정으로 전환 후 세션 재개, auto-switch.log·autoSwitch·autoSwitchLast·autoSwitchFull) | background job | y | Keychain `security`·보드 탭 키 넣기 | Sources/ClaudeBoard/LimitSwitching.swift:22 | - |
| C-079 | LimitSwitching.swift / Store | Store(1초 타이머로 sessions/*.json mtime 캐시 읽기→경로별 Group 묶기, pinned·hiddenGroups·pinnedGroups·endedOpen·autoFolded·collapsed, backgroundShells() ps 훑기), Palette, SecondTicker·EverySecond·TickingText | background job | y | ps(백그라운드 셸 pid 조회) | Sources/ClaudeBoard/LimitSwitching.swift:174 | - |
| C-080 | AccountSwitching.swift / MARK 계정 전환 | Keychain enum(/usr/bin/security add/find/delete-generic-password), credentialsService, withFileLock(flock), patchJSON(~/.claude.json 의 oauthAccount 바꿔 끼움), SavedAccountsFile(accounts.json), StorageWriteLock, AccountStore(저장·전환·삭제·로그인 추가) | integration | y | Keychain·security CLI·flock | Sources/ClaudeBoard/AccountSwitching.swift:14 | - |
| C-081 | AccountSwitching.swift / LoginWebWindow | 보드 안 계정 추가 로그인 웹 창(WKWebView, claude.ai OAuth) | UI | y | WebKit WKWebView·WKUIDelegate | Sources/ClaudeBoard/AccountSwitching.swift:200 | - |
| C-082 | AppUpdate.swift / MARK 업데이트 | Updater(1시간 타이머·autoUpdateCheck·수동 확인)·GitHubReleaseVersions(releases/latest/download/VERSION)·UpdateBanner·install.sh 실행·update.log | integration | y | URLSession·bash install.sh·codesign 인증서 SHA1 고정(install.sh) | Sources/ClaudeBoard/AppUpdate.swift:14 | - |
| C-083 | KeyboardShortcuts.swift / MARK 단축키 | Shortcuts(전역 단축키 RegisterEventHotKey: 보드 보기·핀·붙이기·터미널 펼치기, 메뉴 keyEquivalent 바인딩)·ShortcutSettings(사용자 지정 shortcuts)·systemHotKeys()(CopySymbolicHotKeys 충돌 검사)·SystemKeyboardLayout | setting key | y | Carbon RegisterEventHotKey·CopySymbolicHotKeys·TIS 자판 | Sources/ClaudeBoard/KeyboardShortcuts.swift:14 | - |
| C-084 | SettingsScreen.swift / MARK 설정 화면 | 설정 화면(⌘,): 왼쪽 묶음·검색, 오른쪽 항목. 일반·창·알림·터미널·보드·계정·단축키·업데이트(+자율주행)를 터미널 영역 위에 덮음, settingsTransition 전환 | UI | y | SwiftUI·AppKit | Sources/ClaudeBoard/SettingsScreen.swift:14 | - |
| C-085 | SettingsScreen.swift / 항목 — 일반·창 | 항목 id: pin(항상 위)·login(로그인할 때 열기)·mascot·side(보드 위치)·opacity·animation·transition | setting key | y | NSWindow.level | Sources/ClaudeBoard/SettingsScreen.swift:446 | - |
| C-086 | SettingsScreen.swift / 항목 — 알림·터미널·보드 | 항목 id: allMute·position(알림 위치 5곳)·terminalFont·theme·sessionCommand·sessionMd·boardFont·usageCompact | setting key | y | 없음 | Sources/ClaudeBoard/SettingsScreen.swift:498 | - |
| C-087 | SettingsScreen.swift / 항목 — 계정·단축키·업데이트 | 항목 id: accounts·autoSwitch·key.<액션 id>(단축키 행, 키 받기 모드)·version(업데이트 확인) | setting key | y | 없음 | Sources/ClaudeBoard/SettingsScreen.swift:554 | - |
| C-088 | SettingsScreen.swift / 로그인할 때 열기 | LaunchAgent ~/Library/LaunchAgents/<번들 id>.plist 를 켜고 끔(끄면 plist 삭제+login-launch-off 표지, bootout 하면 보드 종료) | packaging | y | launchd(LaunchAgent plist, launchctl) | Sources/ClaudeBoard/SettingsScreen.swift:183 | - |
| C-089 | SettingsScreen.swift / 알림 위치 | notify-position 표지 파일(중앙은 파일 삭제)을 notify.py 가 읽음 | file contract | y | 없음 | Sources/ClaudeBoard/SettingsScreen.swift:212 | - |
| C-090 | SettingsScreen.swift / MARK 다른 터미널·세션 조작의 진짜 어댑터 | AppleScript(osascript) 실행으로 Ghostty·iTerm2·Terminal 포커스·키 보내기, tty 제목, 보드 탭 어댑터, 세션 표지(.paused), kill 신호 — BoardRules Terminals/SessionControl 포트 구현 | integration | y | AppleScript·NSAppleScript·/bin/ps·signal | Sources/ClaudeBoard/SettingsScreen.swift:1247 | - |
| C-091 | SettingsScreen.swift / AppDelegate | 앱 델리게이트: 창 구성(투명 제목 막대·fullSizeContentView)·기본값 등록·메뉴 막대 구성·분산 알림 .show/.action 구독·종료 확인(confirmShutdown)·.quit 표지·메뉴 막대 상태 항목(NSStatusItem) | UI | y | NSApplicationDelegate·NSStatusBar·NSMenu·DistributedNotificationCenter | Sources/ClaudeBoard/SettingsScreen.swift:1601 | - |
| C-092 | EmbeddedTerminal.swift / MARK 내장 터미널 (엔진·뷰) | libghostty 엔진 위 BoardTerminalView(한글 조합 중 Return·Esc 고침)·BoardSurface(pty 하나)·SplitNode(분할 트리)·Ghostty 설정 읽기(ghosttyConfigValue·글꼴·테마 GhosttyTheme) | UI | y | libghostty-spm(GhosttyTerminal)·NSEvent·pty | Sources/ClaudeBoard/EmbeddedTerminal.swift:14 | - |
| C-093 | EmbeddedTerminal.swift / TerminalHub 탭·경로 | 탭(BoardTab) 관리, 경로(workspace) 줄, openShell(로그인 셸), launch(claude 명령을 셸에 붙여넣기+Return), --session-id·--name 부여, applyRenames(/rename), md-render 플러그인 --plugin-dir 한 번 붙임 | UI | y | libghostty·로그인 셸(userShell)·pty | Sources/ClaudeBoard/EmbeddedTerminal.swift:554 | - |
| C-094 | EmbeddedTerminal.swift / 탭 복원 | 쥔 탭 목록을 terminalTabs 에 저장하고 다시 뜰 때 restoreTabs 가 resume_cmd 로 이어 연다 (분할 트리 포함) | setting key | y | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:884 | - |
| C-095 | EmbeddedTerminal.swift / 분할·포커스·확대 | split(right)·focusSurface·resizeSplit·equalizeSplits·toggleZoom·stepTab·beginRename | UI | y | SwiftUI/AppKit | Sources/ClaudeBoard/EmbeddedTerminal.swift:1245 | - |
| C-096 | EmbeddedTerminal.swift / 이어받기 탭 | launchTakeover·runTakeover·takeoverTabBusy: 자율주행 터미널로 이어받기용 탭(GIT_DIR 박기 환경 포함) | integration | y | pty·셸 | Sources/ClaudeBoard/EmbeddedTerminal.swift:733 | - |
| C-097 | EmbeddedTerminal.swift / 종료 확인 | confirmShutdown·ShutdownList: 업데이트·종료 전 끊기는 탭 주 세션에 .paused 표지, 재시작 뒤 resumeHeld | UI | y | NSAlert | Sources/ClaudeBoard/EmbeddedTerminal.swift:1546 | - |
| C-098 | EmbeddedTerminal.swift / md-render 연결 | mdRenderCommand(--plugin-dir)·mdRenderOff(세션별 끔)·newSessionMdRender 기본 | integration | y | claude CLI 플러그인 | Sources/ClaudeBoard/EmbeddedTerminal.swift:1621 | - |
| C-099 | EmbeddedTerminal.swift / 창 레이아웃 | BoardRootView[터미널 │ PaneDivider │ 보드]·TerminalAreaView·SurfaceContainerView·SplitDividerView·boardSide(왼/오른쪽)·boardPaneWidth | UI | y | NSView·CALayer | Sources/ClaudeBoard/EmbeddedTerminal.swift:1873 | - |
| C-100 | EmbeddedTerminal.swift / 탭 줄·새 세션 | TerminalTabBar·TerminalWorkspaceBar·TerminalTabButton·TabNameField(이름 바꾸기)·NewSessionSheet(폴더·명령·md 꾸미기)·ThemeListView(터미널 테마 목록)·TerminalNotice(토스트)·TerminalEmptyView | UI | y | SwiftUI·NSViewRepresentable | Sources/ClaudeBoard/EmbeddedTerminal.swift:2127 | - |
| C-101 | EmbeddedTerminal.swift / 프로세스 도우미 | parentPid·processArgs·isLiveClaude(ps/sysctl)·sessionRecord·freshSessionCommand | integration | n | ps/sysctl KERN_PROCARGS2 | Sources/ClaudeBoard/EmbeddedTerminal.swift:1445 | - |

## A04 — ClaudeBoard 앱 — 자율주행 (Autopilot*.swift)
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-102 | Autopilot.swift / MARK 자율주행 (뿌리·모델) | autopilotRoot = ~/Library/Application Support/Claude Board[ Dev]/autopilot, apRead(JSON), APRun 파싱(run.json·queue.json·tickets.json), apDevBuild 구분 | file contract | y | Application Support 경로 | Sources/ClaudeBoard/Autopilot.swift:15 | - |
| C-103 | Autopilot.swift / 터미널로 이어받기와 돌려주기 | 이어받기 보드 탭 열기(apTakeoverTabCommand, takeover-check 호출, GIT_DIR 박기 환경), 돌려주기, autopilotTabClaude(시험) | integration | y | 보드 탭(libghostty)·엔진 CLI | Sources/ClaudeBoard/Autopilot.swift:660 | - |
| C-104 | Autopilot.swift / MARK 기록 저장소(읽기 전용) | autopilotRoot/private/records.sqlite 를 sqlite3 로 읽기(runs·sets·misses·unit_commits·stopline_slots·path_claims) + apPurge 입력 | file contract | n | SQLite3 C API·CryptoKit | Sources/ClaudeBoard/Autopilot.swift:795 | - |
| C-105 | Autopilot.swift / MARK 작은 부품 | 공통 SwiftUI 부품(칩·카드·단추·상태 점·진행 막대) 자율주행 화면용 | UI | y | SwiftUI | Sources/ClaudeBoard/Autopilot.swift:1193 | - |
| C-106 | Autopilot.swift / MARK 보드 본체 | AutopilotStore: runs/ 폴더 훑기(1초 mtime 캐시)·끝난 줄·합치기 나중에(autopilotMergeLater)·control.json 쓰기(send)·보드 본체 화면의 자율주행 줄 | background job | y | 없음(파일 폴링) | Sources/ClaudeBoard/Autopilot.swift:1385 | - |
| C-107 | Autopilot.swift / MARK 자율주행 중 화면 | 실행 중 화면: 단위 목록·진행·사용률·멈출 선 자리 표(SlotTable)·방향 바꿀 말(inbox)·일시정지·재개·중지·다시 출발·터미널로 이어받기 | UI | y | SwiftUI | Sources/ClaudeBoard/Autopilot.swift:1648 | - |
| C-108 | Autopilot.swift / MARK 지난 실행 | 지난 실행 목록·선택(apHistoryPick)·원문 지우기·이어 가기·보고서 열기 | UI | y | SwiftUI | Sources/ClaudeBoard/Autopilot.swift:2326 | - |
| C-109 | Autopilot.swift / MARK 출발 화면 | 출발 화면(카드 단계): 프로젝트·주제·단위·스택·연결·게시 방식·모델·멈출 선·승격 차례·티켓 계획·승인 후 `claude-autopilot start` 호출 (약 1,500줄) | UI | y | SwiftUI·엔진 CLI | Sources/ClaudeBoard/Autopilot.swift:2864 | - |
| C-110 | Autopilot.swift / 5-2b 그 자리 바꾸기 묶음 | 이어 간 줄 밖의 열린 미룬 몫·게시 방식·설정 줄(모델·멈출 선)·승격 차례·자율주행 지시(set/autopilot.md)를 출발 확인 화면에서 바로 고침 | UI | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:4300 | - |
| C-111 | Autopilot.swift / 주제로 시작의 2단계 보드가 준비 | 링크 읽기·스택 감지·뼈대·하네스 확인·초안 세션 호출(claude -p 비슷한 짧은 세션)·시나리오 커밋 | integration | y | claude CLI 자식 프로세스·git | Sources/ClaudeBoard/Autopilot.swift:4431 | - |
| C-112 | Autopilot.swift / 판정 비판 5단계 ⑪-3 | 반대 탐침 줄·비판 세션·판정 고치기 차례(주제로 시작 판정 점검) | integration | y | claude CLI·git | Sources/ClaudeBoard/Autopilot.swift:5048 | - |
| C-113 | Autopilot.swift / 가져오기 7단계 ⑫-7a | 원천 셋(저장소 할 일 문서·바깥 목록·옛 자동화 옮기기)에서 출발 카드 만들기 | UI | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:5391 | - |
| C-114 | Autopilot.swift / MARK 합치기·승격 | 끝난 실행의 가지 합치기·승격 시트(merge --into·promote·discard·cleanup), BoardGit 바꿔치기 막기, 엔진 `finish` 호출 | UI | y | git·엔진 CLI | Sources/ClaudeBoard/Autopilot.swift:7152 | - |
| C-115 | AutopilotImport.swift / MARK 가져오기 | 가져오기 원천 읽기 화면·요약 | UI | y | 없음 | Sources/ClaudeBoard/AutopilotImport.swift:6 | - |
| C-116 | AutopilotNotify.swift / MARK 끝 알림 | APNotices: 끝난 실행 감시→알림 패널(claude-notifier)·누르면 autopilot-open/merge 동작·하루 뒤 재알림(autopilotEndNotified·autopilotMergeReminded) | background job | y | ClaudeNotifier 패널·--action | Sources/ClaudeBoard/AutopilotNotify.swift:15 | - |
| C-117 | AutopilotPublish.swift / MARK 연결과 올릴 글 | 설정 › 연결(Jira·Confluence·Notion·Figma 토큰을 Keychain `Claude Board-…` 에 저장·확인)과 올릴 글 검수 화면(outbox list/post/skip/later) | integration | y | Keychain `security`·엔진 CLI | Sources/ClaudeBoard/AutopilotPublish.swift:15 | - |
| C-118 | AutopilotPublish.swift / MARK 올릴 글 검수 | 올릴 글 하나씩 검수·게시 | UI | y | 없음 | Sources/ClaudeBoard/AutopilotPublish.swift:347 | - |
| C-119 | AutopilotReport.swift / MARK 보고서 뷰어 | 보고서 HTML 을 WKWebView 로 보여 줌(JavaScript 끔·바깥 요청 막는 콘텐츠 규칙 WKContentRuleList·이동 막기) | UI | y | WebKit WKWebView·WKContentRuleList | Sources/ClaudeBoard/AutopilotReport.swift:15 | - |
| C-120 | AutopilotTopic.swift / MARK 주제로 시작 | AutopilotTopic 준비 상태·자료 링크·낱말 대조·작업 경로·버전 목록(공식 목록 받기)·새 폴더 만들기·1단계 입력 판 | UI | y | URLSession·git·FileManager | Sources/ClaudeBoard/AutopilotTopic.swift:7 | - |

## A05 — UserDefaults 키
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-121 | UserDefaults `pinned` | 보드 창 항상 위 고정(기본 true, register) | setting key | y | NSWindow.level·@AppStorage | Sources/ClaudeBoard/BrainrotMascots.swift:851 | - |
| C-122 | UserDefaults `mascot` | 제목 옆 캐릭터 고른 값(기본 Mascot.tralalero) | setting key | y | 없음 | Sources/ClaudeBoard/BrainrotMascots.swift:16 | - |
| C-123 | UserDefaults `autoUpdateCheck` | 1시간 주기 자동 업데이트 확인(기본 true) | setting key | y | 없음 | Sources/ClaudeBoard/AppUpdate.swift:50 | - |
| C-124 | UserDefaults `newSessionMdRender` | 새 세션에 md-render 플러그인 붙임(기본 true) | setting key | y | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:1053 | - |
| C-125 | UserDefaults `mdRenderOff` | md-render 를 끈 세션 id 목록(pruneMdRenderOff 로 청소) | setting key | n | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:1645 | - |
| C-126 | UserDefaults `boardFontScale` | 보드 글자 배율 0.8~1.5(기본 1) | setting key | y | 없음 | Sources/ClaudeBoard/BoardFontScale.swift:20 | - |
| C-127 | UserDefaults `opacity` | 창 투명도(WindowOpacity.range, 기본 1) | setting key | y | NSWindow.alphaValue | Sources/ClaudeBoard/BrainrotMascots.swift:747 | - |
| C-128 | UserDefaults `boardSide` | 보드가 터미널 왼쪽/오른쪽(left 면 왼쪽) | setting key | y | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:569 | - |
| C-129 | UserDefaults `boardPaneWidth` | 보드 영역 너비(기본 boardLaunchWidth) | setting key | n | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:566 | - |
| C-130 | UserDefaults `boardMini` | 미니 크기로 끈 뒤 다음에도 미니로 열기 | setting key | n | 없음 | Sources/ClaudeBoard/BoardTiers.swift:51 | - |
| C-131 | UserDefaults `miniFromExpanded` | 미니로 줄이기 전 터미널이 펼쳐져 있었는지(복원용) | setting key | n | 없음 | Sources/ClaudeBoard/BoardTiers.swift:49 | - |
| C-132 | UserDefaults `boardRestoreFrame` | 미니 전 원래 창 프레임(복원용) | setting key | n | NSWindow 프레임 문자열 | Sources/ClaudeBoard/BoardTiers.swift:57 | - |
| C-133 | UserDefaults `NSWindow Frame ClaudeBoard` | 창 위치·크기 자동 저장(AppKit 프레임 키) | setting key | n | NSWindow setFrameAutosaveName | Sources/ClaudeBoard/SettingsScreen.swift:1685 | - |
| C-134 | UserDefaults `usageCompact` | 사용 한도 간략 보기 | setting key | y | 없음 | Sources/ClaudeBoard/BoardViews.swift:196 | - |
| C-135 | UserDefaults `usageOffline` | 사용량 조회를 하지 않는 표지(시험·오프라인) | setting key | n | 없음 | Sources/ClaudeBoard/BoardData.swift:471 | - |
| C-136 | UserDefaults `terminalExpanded` | 터미널 영역 펼침(기본 true) | setting key | y | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:564 | - |
| C-137 | UserDefaults `terminalFontSize` | 터미널 글자 크기(없으면 Ghostty 설정값) | setting key | y | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:236 | - |
| C-138 | UserDefaults `terminalTheme` | 터미널 테마 이름(없으면 사용자 Ghostty 설정의 theme) | setting key | y | GhosttyTheme | Sources/ClaudeBoard/EmbeddedTerminal.swift:194 | - |
| C-139 | UserDefaults `terminalAnimation` | 터미널 펼치기·접기 애니메이션 켜기 | setting key | y | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:1672 | - |
| C-140 | UserDefaults `terminalTabs` | 쥔 탭·분할 트리 저장(다시 뜰 때 restoreTabs) | setting key | n | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:896 | - |
| C-141 | UserDefaults `newSessionCommand` | 새 세션 기본 명령 | setting key | y | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:2396 | - |
| C-142 | UserDefaults `settingsTransition` | 설정 화면 전환 효과(기본 slide) | setting key | y | 없음 | Sources/ClaudeBoard/SettingsScreen.swift:78 | - |
| C-143 | UserDefaults `shortcuts` | 사용자가 바꾼 단축키 표(동작 id→[코드,수식키]) | setting key | y | Carbon 키 코드 | Sources/ClaudeBoard/KeyboardShortcuts.swift:56 | - |
| C-144 | UserDefaults `collapsed` | 접은 카드(그룹) 목록 | setting key | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:179 | - |
| C-145 | UserDefaults `kindCollapsed` | 접은 종류 구역(그룹 id 와 종류를 묶은 키) | setting key | n | 없음 | Sources/ClaudeBoard/BoardViews.swift:1325 | - |
| C-146 | UserDefaults `subCollapsed` | 접은 서브에이전트 줄 | setting key | n | 없음 | Sources/ClaudeBoard/BoardViews.swift:534 | - |
| C-147 | UserDefaults `endedOpen` | 끝난 세션 구역 펼침 | setting key | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:227 | - |
| C-148 | UserDefaults `autoFolded` | 자동으로 접힌 카드 기억 | setting key | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:263 | - |
| C-149 | UserDefaults `pinnedGroups` | 위로 고정한 경로 카드 | setting key | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:235 | - |
| C-150 | UserDefaults `hiddenGroups` | 숨긴 경로 카드 | setting key | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:244 | - |
| C-151 | UserDefaults `autoSwitch` | 한도 차면 다른 계정으로 자동 전환 켜기 | setting key | y | 없음 | Sources/ClaudeBoard/AccountSwitching.swift:260 | - |
| C-152 | UserDefaults `autoSwitchLast` | 마지막 자동 전환 시각·계정 기록 | setting key | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:29 | - |
| C-153 | UserDefaults `autoSwitchFull` | 한도 가득 찬 계정 표시(계정 id→풀린 시각) | setting key | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:42 | - |
| C-154 | UserDefaults `autopilotView` | 자율주행 화면 켜기(보드 대신 자율주행 중 화면) | setting key | y | 없음 | Sources/ClaudeBoard/BoardViews.swift:1321 | - |
| C-155 | UserDefaults `autopilotMergeLater` | 합치기·승격 나중에 — 실행 id→다시 보일 시각(하루) | setting key | n | 없음 | Sources/ClaudeBoard/Autopilot.swift:429 | - |
| C-156 | UserDefaults `autopilotMergeReminded` | 합치기 다시 알림을 보낸 기록 | setting key | n | 없음 | Sources/ClaudeBoard/AutopilotNotify.swift:46 | - |
| C-157 | UserDefaults `autopilotEndSeeded` | 끝 알림 기준 시각(그 전 실행은 알리지 않음) | setting key | n | 없음 | Sources/ClaudeBoard/AutopilotNotify.swift:43 | - |
| C-158 | UserDefaults `autopilotEndNotified` | 끝 알림을 이미 보낸 실행 id | setting key | n | 없음 | Sources/ClaudeBoard/AutopilotNotify.swift:45 | - |
| C-159 | UserDefaults `autopilotReadClaude` | 시험 빌드(apDevBuild)만: 읽기 세션에 쓰는 claude 경로 재정의 | setting key | n | 없음 | Sources/ClaudeBoard/Autopilot.swift:4615 | - |
| C-160 | UserDefaults `autopilotToolPath` | 시험 빌드(apDevBuild)만: 외부 도구 PATH 재정의 | setting key | n | 없음 | Sources/ClaudeBoard/Autopilot.swift:4616 | - |
| C-161 | UserDefaults `autopilotExternalGenerators` | 시험 빌드(apDevBuild)만: 외부 생성기 허용 표지 | setting key | n | 없음 | Sources/ClaudeBoard/Autopilot.swift:4617 | - |
| C-162 | UserDefaults `autopilotUsagePath` | 시험 빌드(apDevBuild)만: 장난감 사용량 파일 경로(두 엔진이 함께 읽음) | setting key | n | 없음 | Sources/ClaudeBoard/Autopilot.swift:5428 | - |
| C-163 | UserDefaults `autopilotTabClaude` | 시험 빌드(apDevBuild)만: 이어받기 탭이 치는 claude 대체 | setting key | n | 없음 | Sources/ClaudeBoard/Autopilot.swift:693 | - |
| C-164 | UserDefaults `autopilotVersionsOffline` | 시험 빌드(apDevBuild)만: 기술 스택 공식 목록 받지 않음 | setting key | n | 없음 | Sources/ClaudeBoard/AutopilotTopic.swift:513 | - |
| C-165 | UserDefaults `autopilotMCPFrom` | 시험 빌드(apDevBuild)만: MCP 서버 설정을 읽어올 위치 | setting key | n | 없음 | Sources/ClaudeBoard/AutopilotTopic.swift:295 | - |
| C-166 | UserDefaults `autopilotReportRuleDelay` | 시험 빌드(apDevBuild)만: 보고서 창 콘텐츠 규칙 컴파일 지연 | setting key | n | WebKit | Sources/ClaudeBoard/AutopilotReport.swift:137 | - |
| C-167 | UserDefaults `autopilotReportRuleFail` | 시험 빌드(apDevBuild)만: 보고서 창 콘텐츠 규칙 컴파일 실패 흉내 | setting key | n | WebKit | Sources/ClaudeBoard/AutopilotReport.swift:75 | - |

## A06 — ~/.claude/notifier/ 파일 약속
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-168 | ~/.claude/notifier/sessions/<sid>.json | 세션 상태 파일: state·pid·tty·headless·cwd·project_dir·topic·last_message·subagents·limit_hit·resume_cmd·transcript_path·model — state.py(hook)가 씀, 보드·TUI·notify.py 가 읽음 | file contract | y | tty 경로·pid 의미가 유닉스 | state.py:224 | - |
| C-169 | ~/.claude/notifier/sessions/.<sid>.lock | 서브에이전트 동시 hook 때 읽고-고쳐-쓰기 보호 flock | file contract | n | fcntl.flock | state.py:226 | - |
| C-170 | ~/.claude/notifier/sessions/<sid>.mute | 세션별 알림 끄기 표지(보드가 만들고 notify.py 가 확인) | file contract | y | 없음 | notify.py:172 | - |
| C-171 | ~/.claude/notifier/mute-all | 전체 알림 끄기 표지(보드 윗줄 종 단추) | file contract | y | 없음 | notify.py:168 | - |
| C-172 | ~/.claude/notifier/notify-position | 알림 패널 위치(center·top-left·top-right·bottom-left·bottom-right), 중앙은 파일 삭제 | file contract | y | 없음 | notify.py:192 | - |
| C-173 | ~/.claude/notifier/sessions/<sid>.paused | 일시중지 표지(보드가 씀, state.py 가 새 요청 오면 지움) | file contract | y | 없음 | state.py:290 | - |
| C-174 | ~/.claude/notifier/context/<sid>.json | 사용자 상태줄 스크립트가 쓰는 컨텍스트 사용량·effort(저장소에 스크립트 없음) | file contract | y | 없음 | Sources/ClaudeBoard/BoardData.swift:227 | - |
| C-175 | ~/.claude/notifier/context-windows.json | 모델별 컨텍스트 창 크기 표(보드 읽기) | file contract | n | 없음 | Sources/ClaudeBoard/BoardData.swift:233 | - |
| C-176 | ~/.claude/sessions/<pid>.json | Claude Code 가 도는 세션마다 쓰는 이름·status(보드가 카드 이름 라벨·승인 창 확인에 읽음) | file contract | y | pid 파일명 | Sources/ClaudeBoard/BoardData.swift:138 | - |
| C-177 | ~/.claude/notifier/accounts.json | 저장 계정 목록(oauthAccount+토큰 요약, 깨지면 accounts.json.broken-<시각>) | file contract | y | Keychain 과 함께 사용 | Sources/ClaudeBoard/AccountSwitching.swift:162 | - |
| C-178 | Keychain `Claude Code-credentials` | Claude Code 로그인 토큰(보드가 계정 전환 때 바꿔 끼움) | integration | y | macOS Keychain·/usr/bin/security | Sources/ClaudeBoard/AccountSwitching.swift:91 | - |
| C-179 | Keychain `Claude Board-account` | 보드가 저장한 계정별 토큰(서비스 이름) | integration | y | macOS Keychain·/usr/bin/security | Sources/BoardRules/Ports.swift:137 | - |
| C-180 | ~/.claude.json oauthAccount | 계정 전환 때 patchJSON 으로 바꿔 끼우는 필드(+ accountCacheKeys 지움) | file contract | y | 없음 | Sources/BoardRules/Accounts.swift:135 | - |
| C-181 | /tmp/.claude-usage-cache.json | 사용량 캐시(보드·상태줄 스크립트가 함께 씀) | file contract | y | /tmp 고정 경로(유닉스) | Sources/ClaudeBoard/BoardData.swift:482 | - |
| C-182 | ~/.claude/notifier/auto-switch.log | 자동 계정 전환 기록 | file contract | n | 없음 | Sources/ClaudeBoard/LimitSwitching.swift:45 | - |
| C-183 | ~/.claude/notifier/update.log | 업데이트(install.sh) 출력 기록 | file contract | n | 없음 | Sources/ClaudeBoard/AppUpdate.swift:41 | - |
| C-184 | ~/.claude/notifier/board.log | 보드 문제 기록(단축키 등록 실패·AppleScript 오류), 시험 빌드는 따로 | file contract | n | 없음 | Sources/BoardRules/BoardLog.swift:12 | - |
| C-185 | ~/.claude/notifier/login-launch-off | 로그인 때 열기를 끈 표지(업데이트가 LaunchAgent 를 다시 등록하지 않게) | file contract | y | launchd 와 쌍 | Sources/ClaudeBoard/SettingsScreen.swift:183 | - |
| C-186 | ~/.claude/notifier/plugins/md-render/ | 앱 안 사본에서 바뀐 파일만 옮긴 md-render 플러그인(Claude Code 가 tsconfig.json·types 를 더 씀) | file contract | n | 없음 | Sources/ClaudeBoard/EmbeddedTerminal.swift:1621 | - |
| C-187 | ~/.claude/notifier/{state.py,notify.py,hooks.py,board-tui.py,claude-notifier} | 설치된 hook 스크립트·알림 패널 바이너리·TUI(설치가 복사, hook 이 직접 호출) | packaging | y | python3·Mach-O 바이너리 | build-board.sh:1 | - |
| C-188 | ~/.claude/settings.json hooks | hooks.py install/uninstall 이 넣는 11개 이벤트 hook(명령에 .claude/notifier/ 포함이 자기 것 표시)+CLAUDE_CODE_DISABLE_TERMINAL_TITLE env, 백업 settings.json.bak-claude-board-<시각> | hook | n | 없음 | hooks.py:24 | - |
| C-189 | $TMPDIR/claude-board.lock (-dev) | 단일 인스턴스 flock 파일 | file contract | n | NSTemporaryDirectory·flock | Sources/ClaudeBoard/main.swift:50 | - |
| C-190 | $TMPDIR/claude-board.quit (-dev) | 종료 상태 표지(재시작 때 탭 복원 판단) | file contract | n | NSTemporaryDirectory | Sources/ClaudeBoard/SettingsScreen.swift:1992 | - |
| C-191 | ~/Library/LaunchAgents/<번들 id>.plist | 보드 로그인 때 열기 LaunchAgent(user-setup.sh 가 등록) | packaging | y | launchd | Sources/ClaudeBoard/SettingsScreen.swift:183 | - |
| C-192 | ~/Library/Application Support/Claude Board[ Dev]/autopilot/ | 자율주행 뿌리: projects/<프로젝트>.json(승격 차례)·runs/<id>/·private/records.sqlite·private/<id>/(하네스 사본)·private/projects/<p>/set/autopilot.md·connections.json·cache/stack-versions.json·pinned/ | file contract | y | Application Support 경로 | Sources/ClaudeBoard/Autopilot.swift:25 | - |
| C-193 | autopilot/runs/<id>/run.json | 실행 상태(state·reason·branches.repos·control_seen·settings·stopline·dev…) — 엔진이 씀, 보드가 읽음 | file contract | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:536 | - |
| C-194 | autopilot/runs/<id>/queue.json | 단위 대기열(단위·판정 시나리오·상태·est_pp) | file contract | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:1126 | - |
| C-195 | autopilot/runs/<id>/control.json | 사람이 끼어드는 요청(pause·resume·stop·restart_from_intake·takeover·giveback) | file contract | y | 없음 | Sources/AutopilotRules/Control.swift:1 | - |
| C-196 | autopilot/runs/<id>/inbox/<시각>.md | 방향을 바꿀 말(to: now 또는 next) | file contract | y | 없음 | Sources/AutopilotRules/Inbox.swift:1 | - |
| C-197 | autopilot/runs/<id>/outbox/<글 id>.json | 올릴 글(Jira 댓글·보고서) 대기·게시 상태 | file contract | y | 없음 | Sources/AutopilotRules/Outbox.swift:1 | - |
| C-198 | autopilot/runs/<id>/tickets.json | 티켓 책(키·상태·URL) | file contract | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:1126 | - |
| C-199 | autopilot/runs/<id>/tickets-plan.json | 출발 때 만들 Jira 티켓 계획 | file contract | y | 없음 | Sources/AutopilotRules/Tickets.swift:1 | - |
| C-200 | autopilot/runs/<id>/{prerun,import,import-queue,harness,topic,cards,answers}.json | 출발 준비 산출물(판정 미리 돌리기·가져오기·하네스 확인 지점·주제·카드·답) | file contract | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:3995 | - |
| C-201 | autopilot/runs/<id>/units/<n>/engine.json·report.html + report.html | 단위별 엔진 기록·보고서 HTML(완결 한 파일) | file contract | y | 없음 | Sources/AutopilotRules/Report.swift:1 | - |
| C-202 | autopilot/runs/<id>/engine.log·output.log | 엔진 로그(launchd 가 stdout 을 보냄)·모델 출력 로그 | file contract | n | launchd 표준 출력 리다이렉트 | Sources/ClaudeAutopilot/main.swift:95 | - |
| C-203 | autopilot/connections.json | 바깥 연결 목록(비밀 없음), 비밀은 Keychain | file contract | y | Keychain | Sources/AutopilotRules/Connections.swift:1 | - |
| C-204 | autopilot/private/records.sqlite | 실행 기록 저장소(판 5) — 엔진이 쓰고 보드는 읽기 전용 | file contract | n | SQLite | Sources/AutopilotRules/Records.swift:1 | - |

## A07 — 분산 알림 이름 · CLI 인자 · 메뉴·단축키
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-205 | 분산 알림 `claude-board.show` (-dev: `claude-board-dev.show`) | 두 번째 실행이 보내면 떠 있는 보드가 창을 앞으로 불러옴 | integration | y | DistributedNotificationCenter(macOS 프로세스 간 알림) | Sources/ClaudeBoard/main.swift:54 | - |
| C-206 | 분산 알림 `claude-board.action` (-dev: `claude-board-dev.action`) | userInfo {action,id} 를 받아 보드가 동작 실행(CLI `--action` 과 ClaudeNotifier 클릭이 보냄) | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/SettingsScreen.swift:1744 | - |
| C-207 | CLI `claude-board --action pause <세션 id>` | 세션 일시중지(보드 탭 세션은 탭에 직접, 그 밖은 신호) | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:40 | - |
| C-208 | CLI `claude-board --action resume <세션 id>` | 일시중지한 세션 재개 | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:41 | - |
| C-209 | CLI `claude-board --action stop <세션 id>` | 세션 중단(확인 없이) | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:42 | - |
| C-210 | CLI `claude-board --action reopen <세션 id>` | 끝난 세션 이어 열기 | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:43 | - |
| C-211 | CLI `claude-board --action focus <세션 id>` | 세션으로 이동(보드 탭은 펼치고 그 탭, 다른 터미널은 그 창) — 알림 패널 클릭이 부름 | integration | y | DistributedNotificationCenter·AppleScript | Sources/ClaudeBoard/main.swift:44 | - |
| C-212 | CLI `claude-board --action quit -` | 설치 스크립트가 청하는 정상 종료(requestQuit, 세션 id 안 봄) | integration | n | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:33 | - |
| C-213 | CLI `claude-board --action autopilot-open <실행 id>` | 자율주행 끝 알림을 누른 것과 같은 길: 올릴 글 있으면 검수, 없고 합치기 남았으면 합치기·승격(apRunIDOK 검사) | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:35 | - |
| C-214 | CLI `claude-board --action autopilot-merge <실행 id>` | 자율주행 합치기·승격 시트 열기 | integration | y | DistributedNotificationCenter | Sources/ClaudeBoard/main.swift:36 | - |
| C-215 | CLI `claude-autopilot` 서브명령 21종 | start·run·control·status·takeover-check·records·prerun·report·outbox·connection·finish·read·tickets·notify·seed·draft·critic·misses·revise·import·harness (행별 설명은 A10) | packaging | y | launchd·Seatbelt | Sources/ClaudeAutopilot/main.swift:8241 | - |
| C-216 | CLI `claude-notifier --title --subtitle --body` | 알림 패널 글(title 기본 Claude Code, subtitle=프로젝트, body 한 문장) | UI | y | AppKit NSPanel | ClaudeNotifier.swift:36 | - |
| C-217 | CLI `claude-notifier --kind done/wait` | 패널 색·아이콘(done=초록 체크, wait=주황 손) | UI | y | SF Symbols(checkmark.seal.fill·hand.raised.fill) | ClaudeNotifier.swift:43 | - |
| C-218 | CLI `claude-notifier --summary waiting=1,working=2,idle=3` | 패널에 상태별 세션 수 한 줄 | UI | y | 없음 | ClaudeNotifier.swift:45 | - |
| C-219 | CLI `claude-notifier --sound <이름>` | 알림 소리(기본 Glass) | UI | y | NSSound 시스템 소리 이름 | ClaudeNotifier.swift:39 | - |
| C-220 | CLI `claude-notifier --duration <초>` | 패널이 떠 있는 시간(기본 10) | UI | y | 없음 | ClaudeNotifier.swift:40 | - |
| C-221 | CLI `claude-notifier --activate <번들 id>` | 그 앱(보드)이 떠 있을 때만 띄우고 아니면 창 없이 종료 | UI | n | NSRunningApplication 번들 id | ClaudeNotifier.swift:41 | - |
| C-222 | CLI `claude-notifier --session <세션 id>` | 누르면 보드에 focus 동작을 알림 | integration | y | DistributedNotificationCenter | ClaudeNotifier.swift:42 | - |
| C-223 | CLI `claude-notifier --position center/top-left/top-right/bottom-left/bottom-right` | 패널 자리(여러 패널은 슬롯 파일로 자리 나눔, class Slot) | UI | y | NSScreen 좌표·슬롯 파일 | ClaudeNotifier.swift:44 | - |
| C-224 | CLI `python3 hooks.py install/uninstall` | 전역 settings.json 에 hook 11개 넣기·빼기(백업 포함) | hook | n | 없음 | hooks.py:56 | - |
| C-225 | CLI `python3 state.py <working/waiting/idle/ended/subagent>` | hook 입력 JSON(stdin)으로 세션 파일 기록 + tty 제목에 상태 아이콘 | hook | y | ps·tty·fcntl | state.py:208 | - |
| C-226 | CLI `python3 notify.py <stop/notification>` | Stop·Notification hook 에서 알림 패널 띄움(분리 프로세스) | hook | y | claude-notifier 바이너리 | notify.py:159 | - |
| C-227 | CLI `claude-board-tui` (키 q 종료·t 테마 바꾸기) | 터미널판 보드, 대체 화면·cbreak 입력·ANSI 색 테마 | UI | y | termios·tty·select | board-tui.py:335 | - |
| C-228 | 메뉴 `Claude Board > 세션 보드 보기` | 보드 창 앞으로(단축키 showBoard) | UI | y | NSMenu | Sources/ClaudeBoard/SettingsScreen.swift:1763 | - |
| C-229 | 메뉴 `Claude Board > 항상 위에 고정` | 창 level 토글(pin) | UI | y | NSMenu | Sources/ClaudeBoard/SettingsScreen.swift:1764 | - |
| C-230 | 메뉴 `Claude Board > 설정…` (⌘,) | 설정 화면 열기(고정 키, 바꿀 수 없음) | UI | y | NSMenu | Sources/ClaudeBoard/SettingsScreen.swift:1767 | - |
| C-231 | 메뉴 `Claude Board > 업데이트 확인…` | 수동 업데이트 확인 | UI | y | NSMenu | Sources/ClaudeBoard/SettingsScreen.swift:1769 | - |
| C-232 | 메뉴 `Claude Board > Claude Board 가리기 (⌘H)·종료 (⌘Q)` | 표준 앱 메뉴 항목 | UI | y | NSApplication.hide/terminate | Sources/ClaudeBoard/SettingsScreen.swift:1771 | - |
| C-233 | 메뉴 `편집`(실행 취소·다시 실행·잘라내기·복사하기·붙여넣기·모두 선택) | 표준 편집 메뉴(⌘Z·⇧⌘Z·⌘X·⌘C·⌘V·⌘A) | UI | y | NSText 응답자 체인 | Sources/ClaudeBoard/SettingsScreen.swift:1779 | - |
| C-234 | 메뉴 `윈도우 > 닫기 (⌘W)·최소화 (⌘M)` | 표준 창 메뉴 항목 | UI | y | NSWindow.performClose/performMiniaturize | Sources/ClaudeBoard/SettingsScreen.swift:1797 | - |
| C-235 | 메뉴 `윈도우 > 처음 크기로 오른쪽/왼쪽에 붙이기` | 창을 처음 크기로 화면 가장자리에 붙임(boardSide 에 따라 글자가 바뀜) | UI | y | NSMenu·NSScreen | Sources/ClaudeBoard/SettingsScreen.swift:1802 | - |
| C-236 | 메뉴 `윈도우 > 탭으로 가기` (하위 메뉴) | 탭 1~9·이전/다음 탭·경로 이동 항목 | UI | y | NSMenu | Sources/ClaudeBoard/SettingsScreen.swift:1813 | - |
| C-237 | 메뉴 `윈도우 > 화면 나누기` (하위 메뉴) | 오른쪽/아래로 나누기·화면 고르기·경계 옮기기·크기 고르게·화면 하나 크게 | UI | y | NSMenu | Sources/ClaudeBoard/SettingsScreen.swift:1846 | - |
| C-238 | 메뉴 `윈도우 > 글자 크기` (하위 메뉴) | 터미널·보드 글자 크게·작게·원래대로 | UI | y | NSMenu | Sources/ClaudeBoard/SettingsScreen.swift:1871 | - |
| C-239 | 메뉴 막대 상태 항목(NSStatusItem) | 메뉴 막대 아이콘(세션 상태 요약·메뉴, 보드 열기) | UI | y | NSStatusBar·NSStatusItem | Sources/ClaudeBoard/SettingsScreen.swift:1898 | - |
| C-240 | 세션 줄 컨텍스트 메뉴(SessionMenu) | 일시중지·재개·중단·보드로 옮기기·이어 열기·세션 id 복사 등 줄 단위 동작 | UI | y | NSMenu 앵커 | Sources/ClaudeBoard/BoardViews.swift:667 | - |
| C-241 | 계정 칩 메뉴 | Claude 계정 고르기(헤더 문구)·저장한 계정 지우기 | UI | y | NSMenu | Sources/ClaudeBoard/BoardViews.swift:408 | - |
| C-242 | 단축키 `showBoard` (보드) | 세션 보드 보기 — 기본 Carbon 키 코드 29 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:97 | - |
| C-243 | 단축키 `pin` (보드) | 항상 위에 고정 — 기본 Carbon 키 코드 35 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:98 | - |
| C-244 | 단축키 `snap` (보드) | 처음 크기로 붙이기 (어느 앱에서든) — 기본 Carbon 키 코드 11 + ⌃⌥. 전역(앱 밖에서도 동작, RegisterEventHotKey) | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:99 | - |
| C-245 | 단축키 `terminal` (보드) | 터미널 펼치기·접기 (어느 앱에서든) — 기본 Carbon 키 코드 17 + ⌃⌥. 전역(앱 밖에서도 동작, RegisterEventHotKey) | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:100 | - |
| C-246 | 단축키 `newSession` (터미널) | 새 세션… — 기본 Carbon 키 코드 17 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:101 | - |
| C-247 | 단축키 `rename` (터미널) | 탭 이름 바꾸기 — 기본 Carbon 키 코드 15 + ⌘⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:102 | - |
| C-248 | 단축키 `tab1` (탭으로 가기) | 탭 1 — 기본 Carbon 키 코드 18 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-249 | 단축키 `tab2` (탭으로 가기) | 탭 2 — 기본 Carbon 키 코드 19 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-250 | 단축키 `tab3` (탭으로 가기) | 탭 3 — 기본 Carbon 키 코드 20 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-251 | 단축키 `tab4` (탭으로 가기) | 탭 4 — 기본 Carbon 키 코드 21 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-252 | 단축키 `tab5` (탭으로 가기) | 탭 5 — 기본 Carbon 키 코드 23 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-253 | 단축키 `tab6` (탭으로 가기) | 탭 6 — 기본 Carbon 키 코드 22 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-254 | 단축키 `tab7` (탭으로 가기) | 탭 7 — 기본 Carbon 키 코드 26 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-255 | 단축키 `tab8` (탭으로 가기) | 탭 8 — 기본 Carbon 키 코드 28 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-256 | 단축키 `tab9` (탭으로 가기) | 탭 9 — 기본 Carbon 키 코드 25 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:103 | - |
| C-257 | 단축키 `prevTab` (탭으로 가기) | 이전 탭 — 기본 Carbon 키 코드 123 + ⌃⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:104 | - |
| C-258 | 단축키 `nextTab` (탭으로 가기) | 다음 탭 — 기본 Carbon 키 코드 124 + ⌃⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:105 | - |
| C-259 | 단축키 `prevTab2` (탭으로 가기) | 이전 탭 (보조) — 기본 Carbon 키 코드 33 + ⌘⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:106 | - |
| C-260 | 단축키 `nextTab2` (탭으로 가기) | 다음 탭 (보조) — 기본 Carbon 키 코드 30 + ⌘⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:107 | - |
| C-261 | 단축키 `prevTab3` (탭으로 가기) | 이전 탭 (보조 2) — 기본 Carbon 키 코드 48 + ⌃⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:108 | - |
| C-262 | 단축키 `nextTab3` (탭으로 가기) | 다음 탭 (보조 2) — 기본 Carbon 키 코드 48 + ⌃. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:109 | - |
| C-263 | 단축키 `prevWorkspace` (탭으로 가기) | 이전 경로 — 기본 Carbon 키 코드 126 + ⌃⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:110 | - |
| C-264 | 단축키 `nextWorkspace` (탭으로 가기) | 다음 경로 — 기본 Carbon 키 코드 125 + ⌃⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:111 | - |
| C-265 | 단축키 `splitRight` (화면 나누기) | 오른쪽으로 나누기 — 기본 Carbon 키 코드 2 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:112 | - |
| C-266 | 단축키 `splitDown` (화면 나누기) | 아래로 나누기 — 기본 Carbon 키 코드 2 + ⌘⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:113 | - |
| C-267 | 단축키 `prevSurface` (화면 나누기) | 이전 화면 — 기본 Carbon 키 코드 33 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:114 | - |
| C-268 | 단축키 `nextSurface` (화면 나누기) | 다음 화면 — 기본 Carbon 키 코드 30 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:115 | - |
| C-269 | 단축키 `focusUp` (화면 나누기) | 위로 화면 고르기 — 기본 Carbon 키 코드 126 + ⌘⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:117 | - |
| C-270 | 단축키 `focusDown` (화면 나누기) | 아래로 화면 고르기 — 기본 Carbon 키 코드 125 + ⌘⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:117 | - |
| C-271 | 단축키 `focusLeft` (화면 나누기) | 왼쪽으로 화면 고르기 — 기본 Carbon 키 코드 123 + ⌘⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:117 | - |
| C-272 | 단축키 `focusRight` (화면 나누기) | 오른쪽으로 화면 고르기 — 기본 Carbon 키 코드 124 + ⌘⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:117 | - |
| C-273 | 단축키 `resizeUp` (화면 나누기) | 경계를 위로 옮기기 — 기본 Carbon 키 코드 126 + ⌘⌃. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:118 | - |
| C-274 | 단축키 `resizeDown` (화면 나누기) | 경계를 아래로 옮기기 — 기본 Carbon 키 코드 125 + ⌘⌃. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:118 | - |
| C-275 | 단축키 `resizeLeft` (화면 나누기) | 경계를 왼쪽으로 옮기기 — 기본 Carbon 키 코드 123 + ⌘⌃. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:118 | - |
| C-276 | 단축키 `resizeRight` (화면 나누기) | 경계를 오른쪽으로 옮기기 — 기본 Carbon 키 코드 124 + ⌘⌃. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:118 | - |
| C-277 | 단축키 `equalize` (화면 나누기) | 크기 고르게 — 기본 Carbon 키 코드 24 + ⌘⌃. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:119 | - |
| C-278 | 단축키 `zoom` (화면 나누기) | 화면 하나 크게 보기 — 기본 Carbon 키 코드 36 + ⌘⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:120 | - |
| C-279 | 단축키 `terminalBigger` (글자 크기) | 터미널 글자 크게 — 기본 Carbon 키 코드 24 + ⌘⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:121 | - |
| C-280 | 단축키 `terminalBigger2` (글자 크기) | 터미널 글자 크게 (보조) — 기본 Carbon 키 코드 24 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:122 | - |
| C-281 | 단축키 `terminalSmaller` (글자 크기) | 터미널 글자 작게 — 기본 Carbon 키 코드 27 + ⌘. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:123 | - |
| C-282 | 단축키 `terminalReset` (글자 크기) | 터미널 글자 원래 크기 — 기본 기본 키 없음(사용자가 지정). | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:124 | - |
| C-283 | 단축키 `boardBigger` (글자 크기) | 보드 글자 크게 — 기본 Carbon 키 코드 24 + ⌘⌥⇧. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:125 | - |
| C-284 | 단축키 `boardBigger2` (글자 크기) | 보드 글자 크게 (보조) — 기본 Carbon 키 코드 24 + ⌘⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:126 | - |
| C-285 | 단축키 `boardSmaller` (글자 크기) | 보드 글자 작게 — 기본 Carbon 키 코드 27 + ⌘⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:127 | - |
| C-286 | 단축키 `boardReset` (글자 크기) | 보드 글자 원래 크기 — 기본 Carbon 키 코드 29 + ⌘⌥. | setting key | y | Carbon 가상 키 코드·NSMenuItem keyEquivalent | Sources/BoardRules/Shortcuts.swift:128 | - |

## A08 — ClaudeNotifier.swift · state.py · notify.py · hooks.py · board-tui.py
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-287 | state.py / find_claude | hook 프로세스 조상(ps -o ppid,tty,comm)을 최대 6단계 올라가 claude 세션 프로세스의 pid·tty 를 찾음(백그라운드 데몬 → pty 호스트 → bg-spare 이름 처리) | hook | n | ps·tty 장치 이름·조상 pid 체인(유닉스) | state.py:28 | - |
| C-288 | state.py / proc_args·carry_args | 세션 프로세스 명령줄에서 이어 열 때 넘길 플래그(CARRY_ONE·CARRY_MANY·CARRY_FLAG)만 중복 없이 추림 → args | hook | n | ps -o args | state.py:59 | - |
| C-289 | state.py / resume_cmd | 종료된 세션을 같은 인자+마지막 권한 모드·모델로 다시 여는 `claude … --resume <id>` 문자열을 세션 파일에 남김(shlex.join) | hook | y | shlex(POSIX 인용) | state.py:111 | - |
| C-290 | state.py / main 입력 걸러내기 | Notification 중 idle_prompt 는 idle 로, WAIT_NOTIFICATIONS(permission_prompt·worker_permission_prompt·elicitation_dialog·elicitation_url_dialog) 밖 알림은 기록하지 않음 | hook | y | 없음 | state.py:207 | - |
| C-291 | state.py / update 세션 기록 | 세션 파일 읽고-고쳐-쓰기: pid·tty·headless·started·args·transcript_path·permission_mode·model·cwd·project·project_dir(CLAUDE_PROJECT_DIR)·topic(프롬프트 40자)·state·since·last_message·resume_cmd | hook | y | flock·mkstemp+os.replace | state.py:231 | - |
| C-292 | state.py / 서브에이전트 추적 | agent_id 가 있는 hook 은 세션 상태 대신 subagents 에만 기록(track_subagent·subagent_meta 로 subagents/agent-<id>.meta.json: 호출 설명·실행 방식), 서브에이전트 승인 요청은 세션을 승인 대기로 올렸다가 state_before_sub_wait 로 되돌림 | hook | y | 없음 | state.py:164 | - |
| C-293 | state.py / 한도 걸림 limit_hit/StopFailure(error=rate_limit)이고 문구가 "hit your | usage limit"일 때 limit_hit{at,message} 기록, 새 요청·도구·Stop·SessionStart 가 오면 지움 | hook | y | 없음 | state.py:297 | - |
| C-294 | state.py / paused 해제 | UserPromptSubmit 이 오면 sessions/<sid>.paused 지움(재개된 것) | hook | y | 없음 | state.py:288 | - |
| C-295 | state.py / prune | SessionStart 때 짝(.json)이 없는 .lock·.paused·.mute 를 지우고, 종료된 지 2일 넘고 pid 가 죽은 세션 파일을 지움 | hook | n | 없음 | state.py:141 | - |
| C-296 | state.py / set_title | 상태 아이콘(🔵 작업 중·🟠 승인 대기·🟢 대기·⚫ 종료)+프로젝트·주제를 /dev/<tty> 에 터미널 탭 제목 이스케이프로 씀 | hook | y | /dev/ttyXXX 쓰기·터미널 제목 OSC | state.py:133 | - |
| C-297 | notify.py / main 알림 결정 | mute-all·<sid>.mute 면 무음, Notification 은 WAIT_NOTIFICATIONS 만, stop=작업 완료(Glass 소리·done)/notification=승인 대기(Ping·wait), 마지막 assistant 글에서 첫 문장(first_sentence)을 본문으로 | hook | y | 없음 | notify.py:159 | - |
| C-298 | notify.py / last_assistant_text | transcript JSONL 끝을 거꾸로 읽어 마지막 assistant 텍스트를 찾음(Stop hook 에 메시지가 없을 때) | hook | n | 파일 seek | notify.py:21 | - |
| C-299 | notify.py / interrupted_at·claude_status | Esc 중단 표지([Request interrupted by user…])와 ~/.claude/sessions/<pid>.json 의 status·statusUpdatedAt 으로 hook 이 안 오는 상태(중단·승인 뒤 busy)를 메움 — 보드(InterruptReader·ClaudeNames)·board-tui 와 같은 규칙 | hook | y | pid 파일명 | notify.py:46 | - |
| C-300 | notify.py / session_summary | sessions/*.json 을 훑어 waiting·working·idle 개수를 `--summary` 로 넘김 | hook | y | 없음 | notify.py:111 | - |
| C-301 | notify.py / 패널 띄우기 | claude-notifier 를 start_new_session 분리 프로세스로 실행(--activate com.claude.board --duration 10 --position <notify-position>) | hook | y | Popen start_new_session·번들 id | notify.py:196 | - |
| C-302 | hooks.py / HOOKS 표 | 이벤트 11개: SessionStart·UserPromptSubmit·PreToolUse*·PostToolUse*·PermissionRequest*·Notification·Stop·StopFailure·SessionEnd·SubagentStart·SubagentStop → state.py/notify.py, timeout 5(*=matcher) | hook | n | `python3 "$HOME/.claude/notifier/…"` 명령 꼴 | hooks.py:24 | - |
| C-303 | hooks.py / install·uninstall | settings.json 읽기→백업→strip(자기 hook 제거)→추가→env CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1 설정/제거→원자적 쓰기 | hook | n | 없음 | hooks.py:56 | - |
| C-304 | board-tui.py / 화면 | 세션 목록 읽기(1초 주기)·ended 승격(pid 죽음)·중단/status 보정·30분 지난 ended 파일 삭제·경로별 카드·상태 필 렌더, FRAME 0.12초 애니메이션 | UI | y | termios·tty·ANSI 대체 화면·select | board-tui.py:176 | - |
| C-305 | board-tui.py / 테마 | 색 테마 4종(Catppuccin Mocha·Tokyo Night·Rosé Pine·Nord), t 키로 순환, 고른 테마는 notifier/board-theme 파일에 저장 | setting key | y | 없음 | board-tui.py:27 | - |
| C-306 | board-tui.py / 키 입력 | q 종료·t 테마, 터미널 제목 설정(OSC 2)·커서 숨김·대체 화면 진입/복귀 | UI | y | termios·tty cbreak | board-tui.py:335 | - |
| C-307 | ~/.claude/notifier/board-theme | TUI 가 고른 색 테마 이름 | file contract | n | 없음 | board-tui.py:49 | - |
| C-308 | ClaudeNotifier.swift / 패널 | 화면 가운데·모서리 패널(NSPanel level .statusBar, canJoinAllSpaces, fullScreenAuxiliary), 페이드·글로우 애니메이션(GlowView·BackdropView), 마우스 올리면 유지(hover)·누르면 보드에 focus 알림 | UI | y | AppKit NSPanel·NSAnimationContext·CALayer | ClaudeNotifier.swift:208 | - |
| C-309 | ClaudeNotifier.swift / 슬롯 | $TMPDIR/claude-notifier-slots/<0..4> 슬롯 파일(flock)로 동시 패널 순번·세로 범위를 나눠 쌓음(120초 지난 슬롯 재사용) | background job | n | NSTemporaryDirectory·flock | ClaudeNotifier.swift:58 | - |
| C-310 | ClaudeNotifier.swift / 소리·활성 검사 | NSSound(named:) 재생, --activate 앱이 안 떠 있으면 창 없이 종료(NSRunningApplication) | UI | y | NSSound·NSRunningApplication | ClaudeNotifier.swift:274 | - |

## A09 — plugins/md-render · rules-table · hook-table · packaging · build
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-311 | CLI `ClaudeBoard --background` | Ghostty 셸 시작 때 보드를 포커스 없이 띄움(창만 앞으로 orderFrontRegardless, showBoard 안 함) — ~/.zshrc 블록이 `open -g -a … --args --background` 로 부름 | integration | y | NSWindow·open -g·zsh rc 블록 | Sources/ClaudeBoard/SettingsScreen.swift:1740 | - |
| C-312 | plugins/md-render (hooks/register.tsx) | Claude Code mod: 답변이 끝나면 제목·굵게·기울임·취소선·인라인 코드·목록 기호·인용·링크를 색으로 다시 그림(코드 블록·표는 Claude Code 렌더러), 보드 탭 claude 에 --plugin-dir 로 붙임 | integration | y | Claude Code mod 모듈(TSX, claude CLI 안 실행 — OS 무관) | plugins/md-render/hooks/register.tsx:1 | - |
| C-313 | plugins/md-render (.claude-plugin/plugin.json·hooks/hooks.json) | 플러그인 메타(name md-render 0.1.0, MIT)·모듈 목록 {"modules":["./register.tsx"]} | packaging | n | 없음 | plugins/md-render/hooks/hooks.json:1 | - |
| C-314 | plugins/md-render 설치 경로 | 앱 Contents/Resources/plugins/md-render 에 LICENSE·README.md·plugin.json·hooks.json·register.tsx 다섯만 싣고 보드가 시작할 때 ~/.claude/notifier/plugins/md-render 로 바뀐 파일만 복사 | packaging | n | 앱 번들 경로 | plugins/md-render/README.md:1 | - |
| C-315 | rules-table/sessions-group.json | 공유 시험 표 family sessions-group(rule group): 카드 묶음·정렬 26줄, macOS Swift·Windows Rust·Svelte 가 같은 줄로 시험 | rule/policy | n | 없음 | rules-table/sessions-group.json:1 | - |
| C-316 | rules-table/session-scan.json | 공유 시험 표 rule scan: 세션 상태 판정 18줄 | rule/policy | n | 없음 | rules-table/session-scan.json:1 | - |
| C-317 | rules-table/usage.json | 공유 시험 표 rule parse·cache·settle: 사용량 해석·캐시·정산 69줄 | rule/policy | n | 없음 | rules-table/usage.json:1 | - |
| C-318 | rules-table/autoswitch.json | 공유 시험 표 rule decide·failed: 자동 전환 판단·실패 127줄 | rule/policy | n | 없음 | rules-table/autoswitch.json:1 | - |
| C-319 | rules-table/pairing.json | 공유 시험 표 rule screen-session·place·workspace-dot: 보드 탭 짝짓기·자리·경로 점 73줄 | rule/policy | n | 없음 | rules-table/pairing.json:1 | - |
| C-320 | hook-table/state.json | state.py 시나리오 33개: hook 인자·입력·가짜 claude 실행 인자·CLAUDE_PROJECT_DIR → sessions/ 폴더 결과(Python 이 기준) | hook | n | 없음 | hook-table/state.json:1 | - |
| C-321 | hook-table/notify.json | notify.py 시나리오 35개: 심은 파일·입력 → 띄울 패널 인자(안 띄우면 null) | hook | n | 없음 | hook-table/notify.json:1 | - |
| C-322 | hook-table/hooks.json | hooks.py install 이 넣는 이벤트·matcher·명령·type·timeout·env 기대값(+ gen.py 생성기) | hook | n | 없음 | hook-table/hooks.json:1 | - |
| C-323 | build-board.sh | SwiftPM(--disable-keychain --triple)로 보드·엔진 빌드, swiftc 로 알림 패널·AppIcon, Info.plist heredoc, 엔진 리소스 번들·md-render·THIRD_PARTY_NOTICES 싣기, ad-hoc/인증서 서명, ~/.claude/notifier 복사, --dev 시험 빌드(번들 id com.claude.board.dev) | packaging | n | swift·swiftc·codesign·plutil·open | build-board.sh:1 | - |
| C-324 | packaging/make-dmg.sh | universal(arm64+x86_64) 빌드→앱 서명→pkg→dmg·curl 설치용 앱 zip 생성(Info.plist 버전 삽입, 엔진 리소스 번들 Contents/Resources) | packaging | n | lipo·codesign·pkgbuild·productbuild·hdiutil | packaging/make-dmg.sh:1 | - |
| C-325 | packaging/release.sh | CHANGELOG 의 `## <버전>` 항목 검사 후 gh release 생성(앱 zip·install.sh·VERSION 업로드, Latest 로 표시) | packaging | n | gh·macOS 빌드 | packaging/release.sh:1 | - |
| C-326 | packaging/make-cert.sh | 자체 서명 인증서 "Claude Board Signing" 생성·로그인 키체인 신뢰 등록(LibreSSL p12) | packaging | n | security·openssl(LibreSSL)·Keychain | packaging/make-cert.sh:1 | - |
| C-327 | packaging/install.sh | curl 설치·업데이트: 최신 릴리스 앱 받기→서명 인증서 SHA1(CERT_SHA1) 확인→/Applications 바꿔 끼움→user-setup.sh. 보드 관계 판정(tab·updater·outside)·정상 종료 요청(--action quit, .quit 표지 asking·cancel) | packaging | y | bash·curl·codesign·launchctl | packaging/install.sh:1 | - |
| C-328 | packaging/pkg/scripts/user-setup.sh | 사용자 설정 6단계: 알림 패널·hook 스크립트 복사 → hooks.py install → 명령(claude-board·claude-board-tui) → 예전 ~/Applications 판 삭제 → Ghostty ~/.zshrc 블록(`# >>> claude-board >>>`) → LaunchAgent 로그인 자동 실행(login-launch-off 이면 건너뜀) | packaging | y | zsh rc·launchd·Ghostty | packaging/pkg/scripts/user-setup.sh:1 | - |
| C-329 | packaging/pkg/scripts/preinstall·postinstall·Distribution.xml | Installer(root): preinstall 이 실행 중 보드를 끄고, postinstall 이 사용자 권한으로 user-setup.sh 실행. Distribution.xml·conclusion.txt 는 pkg UI | packaging | y | macOS Installer(pkg) | packaging/pkg/scripts/postinstall:1 | - |
| C-330 | packaging/Install.command·Uninstall.command | 손 설치(dmg 안)·제거: 앱·파일·hook·로그인 항목·셸 줄·키체인 저장 계정·자율주행 LaunchAgent(com.claude.board.autopilot.<실행 id>)·작업 트리 정리 | packaging | y | launchctl·security·osascript 대신 bash | packaging/Uninstall.command:1 | - |
| C-331 | packaging/hooks.py + hooks.py | 같은 내용의 두 사본(build-board.sh 는 앞, make-dmg.sh 는 뒤를 앱에 넣음) | packaging | n | 없음 | packaging/hooks.py:1 | - |
| C-332 | packaging/THIRD_PARTY_NOTICES.txt·README.txt | 정적으로 들어간 구성요소 고지·설치 가이드(모든 기능의 자세한 설명) | packaging | y | 없음 | packaging/README.txt:1 | - |
| C-333 | .github/workflows/rules.yml·pages.yml·windows.yml | CI: 규칙 시험·사이트 배포·Windows 빌드/smoke/릴리스 (macOS 쪽 swift test 는 CLT 툴셋 clt-testing.json) | packaging | n | GitHub Actions 러너 | .github/workflows/rules.yml:1 | - |
| C-334 | tools/split-board.py | ClaudeBoard.swift 를 MARK 절별 파일로 나눈 일회성 도구(최상위 실행문은 main.swift 에만) | packaging | n | 없음 | tools/split-board.py:1 | - |

## A10 — ClaudeAutopilot 엔진 (Sources/ClaudeAutopilot/main.swift)
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-335 | ClaudeAutopilot / MARK 공통 도구 | runTool(자식 짧은 명령)·시각·JSON 읽기·쓰기·atomic 쓰기·home/uid·로그(engine.log) | rule/policy | n | Foundation·Darwin(uid·posix) | Sources/ClaudeAutopilot/main.swift:30 | - |
| C-336 | ClaudeAutopilot / MARK 시험 실행기 도우미 | 판정 시나리오 실행기 도우미(5단계 ⑪-1): 샌드박스 가능 판정(sandbox-exec 시험 한 번) | background job | n | sandbox-exec(Seatbelt) | Sources/ClaudeAutopilot/main.swift:144 | - |
| C-337 | ClaudeAutopilot / MARK 자식 프로세스 | posix_spawn·process group·타임아웃·SIGTERM/SIGKILL 정리, claude 를 엔진과 같은 group 에 둠(엔진이 죽으면 launchd 가 같이 끝냄) | background job | n | posix_spawn·setpgid·killpg·launchd 프로세스 그룹 | Sources/ClaudeAutopilot/main.swift:352 | - |
| C-338 | ClaudeAutopilot / MARK 로그인 셸 환경 | 로그인 셸에서 PATH 등 환경을 깨끗하게 읽어 claude 에 전달(launchd·손 터미널 세션 변수 새지 않게) | integration | n | /bin/zsh -l 로그인 셸 | Sources/ClaudeAutopilot/main.swift:492 | - |
| C-339 | ClaudeAutopilot / MARK 사용률 | 사용량 읽기(키체인 OAuth 토큰·사용량 API, 시험 빌드는 장난감 파일)로 멈출 선 판단 | integration | n | /usr/bin/security(Keychain) | Sources/ClaudeAutopilot/main.swift:555 | - |
| C-340 | ClaudeAutopilot / MARK 모델에게 주는 글 | 엔진이 claude 에 주는 시스템 글·단위 프롬프트·재시도 글 | rule/policy | n | 없음 | Sources/ClaudeAutopilot/main.swift:600 | - |
| C-341 | ClaudeAutopilot / MARK 사용자 하네스 사본과 지문 | 사용자 하네스(CLAUDE.md·.claude) 고정 사본 만들고 해시 지문으로 변경 감시 | rule/policy | n | 없음 | Sources/ClaudeAutopilot/main.swift:666 | - |
| C-342 | ClaudeAutopilot / MARK 가지 | autopilot/<실행 id> 가지·워크트리 만들기·정리, 저장소별 스토리 가지 | integration | n | git(worktree·branch) | Sources/ClaudeAutopilot/main.swift:851 | - |
| C-343 | ClaudeAutopilot / MARK 사람 저장소 git 자리 확인 | PrepGit 규칙 실행: 출발 전 git 자리 확인 | integration | n | git·inode | Sources/ClaudeAutopilot/main.swift:872 | - |
| C-344 | ClaudeAutopilot / MARK 실행 기록 저장소 SQLite | records.sqlite 열기·판 올리기(Records 판 1~5)·runs·units·sets·misses·unit_commits 쓰기, 암호 해시 | file contract | n | SQLite3·CryptoKit | Sources/ClaudeAutopilot/main.swift:1345 | - |
| C-345 | ClaudeAutopilot / MARK 여러 실행 함께 돌리기 자리 표 | stopline_slots·path_claims 표를 여러 엔진이 함께 씀(Multirun 규칙), 프로세스 생존 확인 | background job | n | SQLite·kill(pid,0) | Sources/ClaudeAutopilot/main.swift:1473 | - |
| C-346 | ClaudeAutopilot / MARK 승격 뒤 되돌림 훑기 | records scan-reverts: git log 로 revert 커밋 찾기(UnitCommits 규칙) | background job | n | git | Sources/ClaudeAutopilot/main.swift:1958 | - |
| C-347 | ClaudeAutopilot / MARK 엔진 | 엔진 본체 상태기계(start→working→paused→taken_over→finished…), control.json 폴링, inbox 처리, 시작·끝, 멈출 선, 가지, 단위 루프, claude 한 턴(stream-json 읽기), 판정 명령, 시험 실행기 | background job | n | launchd KeepAlive·SIGTERM 정리 | Sources/ClaudeAutopilot/main.swift:2047 | - |
| C-348 | ClaudeAutopilot / 엔진 — control.json·터미널로 이어받기 | control.json 읽기·지우기·run.json control_seen, 이어받기(claude 정지·세션 id 남김·taken_over)·돌려주기·방향 바꿀 말·멈추고 다시 출발 | file contract | n | SIGSTOP/SIGCONT·pid | Sources/ClaudeAutopilot/main.swift:2343 | - |
| C-349 | ClaudeAutopilot / 엔진 — 시작과 끝·멈출 선 | 시작·끝 정리(LaunchAgent plist 지우기 후 launchctl bootout)·멈출 선(사용률)·멈출 선 자리 함께 보기 | background job | n | launchd(plist·bootout) | Sources/ClaudeAutopilot/main.swift:2551 | - |
| C-350 | ClaudeAutopilot / 엔진 — 단위·claude 한 턴·판정 | 단위 실행(claude -p stream-json, 예산·시간·턴 상한)·판정 명령(시험 샌드박스 안에서 실행)·시나리오 판정 시험 실행기 | background job | n | claude CLI·sandbox-exec | Sources/ClaudeAutopilot/main.swift:3578 | - |
| C-351 | ClaudeAutopilot / MARK 하위 명령 (CLI) | 서브명령 21종: report·start·run·control·takeover-check·status·records(import·scan-reverts)·prerun·finish(merge·promote·discard·cleanup)·outbox(list·post·skip·later·unskip)·connection(check)·read(servers·epic)·tickets·notify(test·summary)·seed(base·scenarios·drop·recover)·draft·critic·misses·revise·import(gather)·harness | packaging | y | CLI(보드가 자식 프로세스로 호출) | Sources/ClaudeAutopilot/main.swift:4564 | - |
| C-352 | ClaudeAutopilot / start·run (LaunchAgent) | start 는 run.json·queue.json 확인→고정 사본→LaunchAgent plist 쓰고 launchd 에 올림, run 은 launchd 가 부르는 본체(고정 설정 해시 인자) | packaging | n | launchd LaunchAgent plist·launchctl bootstrap/bootout | Sources/ClaudeAutopilot/main.swift:5070 | - |
| C-353 | ClaudeAutopilot / control·status·takeover-check | control: pause·resume·stop·restart_from_intake·takeover·giveback [--accept 카드 id] 를 control.json 에 씀, status [--json] 요약, takeover-check JSON {ok, why} | integration | y | 없음 | Sources/ClaudeAutopilot/main.swift:5264 | - |
| C-354 | ClaudeAutopilot / MARK 올릴 글과 바깥 연결 | outbox 게시(자동/손)·connection check(Jira·Confluence·Notion·Figma REST)·키체인 비밀 | integration | y | Keychain·HTTPS(URLSession/curl) | Sources/ClaudeAutopilot/main.swift:6256 | - |
| C-355 | ClaudeAutopilot / MARK 티켓 나무와 알림 | tickets(Jira 티켓 나무 만들기)·notify(상태 알림·3시간 요약·끝 알림 webhook slack/gchat/json) | integration | y | HTTP webhook | Sources/ClaudeAutopilot/main.swift:6549 | - |
| C-356 | ClaudeAutopilot / MARK 바깥 읽기와 근거 묶음 | read: 내장 읽기(Jira·Confluence·Notion·Figma)·MCP 읽기 세션(claude 자식 세션 + --mcp-config)·근거 묶음 MANIFEST.json | integration | y | claude CLI·HTTPS | Sources/ClaudeAutopilot/main.swift:6805 | - |
| C-357 | ClaudeAutopilot / MARK 주제로 시작의 뼈대·초안 세션 | seed(base·scenarios)·draft·critic·misses·revise: 외부 생성기로 뼈대·초안 claude 세션·판정 비판·놓침 되먹임 | integration | y | claude CLI·외부 생성기 CLI(npm·gradle…) | Sources/ClaudeAutopilot/main.swift:6996 | - |
| C-358 | ClaudeAutopilot / MARK 가져오기 | import gather(저장소 할 일 문서·바깥 목록·옛 자동화) | integration | y | 없음 | Sources/ClaudeAutopilot/main.swift:7940 | - |
| C-359 | ClaudeAutopilot / harness 하위 명령 | harness: 하네스 읽기·확인 지점 카드·정책 카드 | integration | y | 없음 | Sources/ClaudeAutopilot/main.swift:7158 | - |

## A11 — macOS UI·OS 통합 지점 (코드 전수 grep)
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-360 | Ghostty 실행 감지(AppDelegate) | NSWorkspace.didLaunchApplication 으로 com.mitchellh.ghostty 가 뜨면 보드 창도 포커스 없이 앞으로 띄움(orderFrontRegardless) | integration | y | NSWorkspace 알림·번들 id | Sources/ClaudeBoard/SettingsScreen.swift:1749 | - |
| C-361 | 창 크기 더블클릭 전환 | 터미널 펼친 상태에서 제목 막대·탭 줄 빈 곳 더블클릭 = 창 크기 전환(화면 전체 ↔ 60%), 클릭은 삼킴(isWindowSizeDoubleClick·toggleWindowSize) | UI | y | NSEvent 로컬 모니터 | Sources/ClaudeBoard/SettingsScreen.swift:1668 | - |
| C-362 | ⌘ 누르는 동안 탭 줄 힌트 | ⌘ 를 누르고 있으면 탭 줄에 ⌘번호·이름 바꾸기 단축키를 보이고, 앱이 비활성(didResignActive)이면 끔(commandFlag) | UI | y | NSEvent flagsChanged 모니터 | Sources/ClaudeBoard/SettingsScreen.swift:1675 | - |
| C-363 | 키 입력 가로채기(Shortcuts.handle) | 앱 단위 keyDown 로컬 모니터가 사용자 지정 단축키 표를 동작으로 번역(전역 키는 RegisterEventHotKey 따로) | UI | y | NSEvent 로컬 모니터 | Sources/ClaudeBoard/SettingsScreen.swift:1734 | - |
| C-364 | 창 위치·크기 규칙 | 화면 visibleFrame 안에 붙이기·복원(saved frame 이 보이는 화면과 겹칠 때만)·터미널 최소 폭·미니 최소 높이·boardMinWidth·창 크기 전환 | UI | y | NSScreen.visibleFrame·여러 모니터 좌표 | Sources/ClaudeBoard/BoardTiers.swift:82 | - |
| C-365 | 창 모양 | 투명 제목 막대·titleVisibility 숨김·isMovableByWindowBackground·isOpaque false·fullSizeContentView·강제 다크(NSAppearance darkAqua) | UI | y | NSWindow styleMask·NSAppearance | Sources/ClaudeBoard/SettingsScreen.swift:1609 | - |
| C-366 | 터미널 앱 런처(TerminalAppStore) | 목록 Ghostty(com.mitchellh.ghostty)·iTerm2(com.googlecode.iterm2)·터미널(com.apple.Terminal)·Orca(com.stablyai.orca) — 설치·실행 중 여부를 NSWorkspace 로 보고 openApplication 으로 띄움, 실행 알림 관찰 | integration | y | NSWorkspace urlForApplication·runningApplications·번들 id | Sources/ClaudeBoard/BrainrotMascots.swift:481 | - |
| C-367 | 명령줄 도구 위치 탐색(findCommand) | 보드는 로그인 셸 PATH 를 모르므로 흔한 설치 위치를 직접 훑어 claude·git 등을 찾음 | integration | y | 유닉스 경로(/opt/homebrew/bin 등) | Sources/ClaudeBoard/BrainrotMascots.swift:487 | - |
| C-368 | 메뉴 팝업 위치·바깥 클릭 닫기 | SessionMenu 앵커 위치를 화면 visibleFrame 안으로 맞추고 NSEvent 로컬+전역 마우스 모니터로 바깥 클릭에 닫음 | UI | y | NSEvent addGlobalMonitor(전역 마우스) | Sources/ClaudeBoard/BoardViews.swift:779 | - |
| C-369 | 힌트 패널 닫기 | HintPanel 이 로컬 마우스 모니터로 바깥 클릭·스크롤에 닫히고 화면 안으로 위치 조정 | UI | y | NSEvent 로컬 모니터·NSPanel | Sources/ClaudeBoard/Hints.swift:38 | - |
| C-370 | 손가락 커서 | 보드가 초당 20번 다시 그려 NSCursor.set 이 되돌아가므로 HandPointer 수식자로 pointingHand 유지(macOS 15 SwiftUI 포인터 우회) | UI | y | NSCursor | Sources/ClaudeBoard/BrainrotMascots.swift:798 | - |
| C-371 | 계정 로그인 웹 창(AccountLoginPanel) | WKWebView 로 로그인(팝업 createWebViewWith 처리), 다른 브라우저에서 열기(NSWorkspace.open)·URL 복사(NSPasteboard) | UI | y | WebKit·NSPasteboard·NSWorkspace | Sources/ClaudeBoard/SettingsScreen.swift:1056 | - |
| C-372 | 계정 지우기·확인 대화상자 | NSAlert 로 저장 계정 지우기 확인·실패 안내 | UI | y | NSAlert | Sources/ClaudeBoard/BoardViews.swift:451 | - |
| C-373 | 종료·닫기·중단 확인 대화상자 | NSAlert 로 탭 닫기·세션 중단·업데이트/종료 전 확인(취소는 Esc 키 지정) | UI | y | NSAlert | Sources/ClaudeBoard/EmbeddedTerminal.swift:411 | - |
| C-374 | 폴더 고르기 패널 | 새 세션 폴더·주제로 시작 작업 경로 고르기(NSOpenPanel) | UI | y | NSOpenPanel | Sources/ClaudeBoard/EmbeddedTerminal.swift:2440 | - |
| C-375 | 보고서 내보내기·바깥 링크 열기 | NSSavePanel 로 보고서 HTML 저장, 보고서 안 링크는 확인 후 NSWorkspace.open, 팝업 창 막음 | UI | y | NSSavePanel·NSWorkspace·WKNavigationDelegate | Sources/ClaudeBoard/AutopilotReport.swift:236 | - |
| C-376 | 증거 폴더 열기·변경 내용 링크 | Finder 에서 증거 폴더 선택 표시(activateFileViewerSelecting), 변경 내용(CHANGELOG URL) 브라우저로 열기 | integration | y | NSWorkspace·Finder | Sources/ClaudeBoard/Autopilot.swift:2846 | - |
| C-377 | 엔진 호출(apEngine) | Bundle executable 옆 claude-autopilot 을 Process 로 실행해 JSON 출력 받기(없으면 오류 글) | integration | y | Bundle.main·Process | Sources/ClaudeBoard/Autopilot.swift:2876 | - |
| C-378 | 보드의 git 호출(apGitRun) | /usr/bin/git 을 보호 인자(apGitHardenC)와 함께 실행해 merge-tree·status 등을 읽음 | integration | y | /usr/bin/git 고정 경로 | Sources/ClaudeBoard/Autopilot.swift:7160 | - |
| C-379 | 백그라운드 셸 훑기(backgroundShells) | /bin/ps -axo ppid=,command= 로 응답이 끝난 뒤 남은 run_in_background 셸 자식을 세어 카드에 반영 | background job | y | /bin/ps | Sources/ClaudeBoard/LimitSwitching.swift:369 | - |
| C-380 | 업데이트 실행(Updater) | /bin/bash 로 install.sh 를 pipefail 로 실행하고 출력은 update.log 파일로 받음(스크립트가 앱을 끄므로 파이프 금지) | integration | y | /bin/bash·curl | Sources/ClaudeBoard/AppUpdate.swift:99 | - |
| C-381 | 프로세스 인자 읽기(parentPid·processArgs) | sysctl KERN_PROC·KERN_PROCARGS2 로 부모 pid·실행 인자(state.py proc_args 와 같은 방식) | integration | n | sysctl(macOS 전용 mib) | Sources/ClaudeBoard/EmbeddedTerminal.swift:1445 | - |
| C-382 | 세션 id 환경 변수 청소 | 보드가 Claude Code 안에서 열렸을 때 물려받은 CLAUDE*·AI_AGENT·CODEX_COMPANION_* 를 시작 때 unsetenv — 안 지우면 보드 탭 claude 가 자식 세션으로 보고 기록 저장 안 함 | rule/policy | n | 환경변수 | Sources/ClaudeBoard/main.swift:82 | - |

## A12 — 하위 MARK·기타 파일
| ID | module / MARK / file | behaviour | type | user-visible | macOS-only dependency | anchor | ported (Sources/*Rules only) |
|---|---|---|---|---|---|---|---|
| C-383 | SettingsScreen.swift / MARK 왼쪽 — 돌아가기·검색·묶음 | 설정 화면 왼쪽: 돌아가기 단추(SettingsBackButton)·검색 입력(항목 keywords 로 전체 검색)·묶음 단추(SettingsSectionButton), Esc 순서 = 키 받기 취소 → 검색어 지우기 → 닫기 | UI | y | SwiftUI | Sources/ClaudeBoard/SettingsScreen.swift:321 | - |
| C-384 | SettingsScreen.swift / MARK 오른쪽 — 고른 묶음 또는 검색 결과 | 오른쪽: 고른 묶음의 카드(SettingsCard) 목록 또는 모든 묶음에서 찾은 검색 결과 | UI | y | SwiftUI | Sources/ClaudeBoard/SettingsScreen.swift:370 | - |
| C-385 | SettingsScreen.swift / MARK 항목 | 항목 정의 20개 남짓(SettingsItem id·section·card·title·keywords) + 단축키 행은 동작마다 `key.<id>` | setting key | y | 없음 | Sources/ClaudeBoard/SettingsScreen.swift:440 | - |
| C-386 | SettingsScreen.swift / MARK 조절기 | 공용 조절기: SettingsSwitch·SettingsButton·SettingsLinkButton·SettingsSegments·SettingsStepper·SettingsTextField, BoardSidePicker·NotifyPositionPicker(5곳)·MascotGrid(캐릭터 8종)·AccountList·ShortcutRow(키 받기) | UI | y | SwiftUI·NSEvent(키 받기) | Sources/ClaudeBoard/SettingsScreen.swift:670 | - |
| C-387 | BrainrotMascots.swift / Mascot 8종 | 트랄랄레로·봄바르디로·퉁퉁퉁 사후르·리릴리 라릴라·브르르 브르르 파타핌·보네카 암발라부·카푸치노 아사시노(벡터로 직접 그림) + 현장 감독(foreman, 상태·한도에 따라 대사) | UI | y | SwiftUI Shape (래스터 없음) | Sources/ClaudeBoard/BrainrotMascots.swift:17 | - |
| C-388 | Autopilot.swift / MARK 5-2b 미룬 몫 고르기 | 이어 간 줄 밖의 열린 미룬 몫을 골라 출발 카드로 가져옴(toggleParked·includeParked) | UI | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:4300 | - |
| C-389 | Autopilot.swift / MARK 게시 방식 바꾸기 | 게시 방식(수동/자동·서비스·Jira 댓글·알림 목록)을 출발 확인에서 바로 바꾸고 apPublishParse 로 검증 후 run.json 에 저장(setPublish) | setting key | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:4307 | - |
| C-390 | Autopilot.swift / MARK 설정 줄(모델·멈출 선) 바꾸기 | 프로젝트 설정의 모델·멈출 선(주간 0.80·5시간 0.95 기본)을 이 준비의 run.json 에 그 자리에서 기록 | setting key | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:4329 | - |
| C-391 | Autopilot.swift / MARK 승격 차례 바꾸기 | 바꾼 차례를 apPromotionProblems 로 검사해 저장 | setting key | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:4352 | - |
| C-392 | Autopilot.swift / MARK 자율주행 지시 고치기 | 세트 private/projects/<프로젝트>/set/autopilot.md 를 화면에서 고치고 지난 판과 줄 단위 diff 표시 | UI | y | 없음 | Sources/ClaudeBoard/Autopilot.swift:4392 | - |
| C-393 | AutopilotTopic.swift / MARK 진짜 어댑터 | APSystemClock·폴더·git·스택 파일·버전 피드·원본 파일 포트의 진짜 구현(AutopilotRules/Ports.swift 의 어댑터) | integration | n | URLSession·FileManager·git·Process | Sources/ClaudeBoard/AutopilotTopic.swift:14 | - |
| C-394 | AutopilotTopic.swift / MARK 주제로 시작의 준비 상태 | 준비 상태 모델(링크·스택·작업 경로·버전 목록·새 폴더·하네스 확인 상태 묶음) | rule/policy | y | 없음 | Sources/ClaudeBoard/AutopilotTopic.swift:167 | - |
| C-395 | AutopilotTopic.swift / MARK 자료 링크 | 자료 링크 줄 추가·삭제·종류 판정(Figma·Confluence·Notion·Jira·웹)·읽기 상태(연결됨·연결 필요·읽을 수 없음) | UI | y | 없음 | Sources/ClaudeBoard/AutopilotTopic.swift:275 | - |
| C-396 | AutopilotTopic.swift / MARK 주제 글 낱말 대조 | 주제 글에서 알려진 이름·버전 꼴을 낱말 대조해 스택 칸 미리 채우기·경고 | rule/policy | y | 없음 | Sources/ClaudeBoard/AutopilotTopic.swift:324 | - |
| C-397 | AutopilotTopic.swift / MARK 작업 경로 | 작업 경로(기존 저장소·새 폴더) 고르기(NSOpenPanel)·git 자리 확인(PrepGit) | UI | y | NSOpenPanel·git | Sources/ClaudeBoard/AutopilotTopic.swift:425 | - |
| C-398 | AutopilotTopic.swift / MARK 버전 목록 | 기술 스택 칸의 버전 목록·추천을 공식 목록으로 받고(하루 캐시 cache/stack-versions.json) 안 되면 앱 안 목록 | integration | y | URLSession(start.spring.io·endoflife.date·npm·PyPI) | Sources/ClaudeBoard/AutopilotTopic.swift:508 | - |
| C-399 | AutopilotTopic.swift / MARK 새 폴더 만들기 | 새 폴더 + git init + 빈 첫 커밋 + 승격 가지(dev·live·master) 만들기 2단계 준비 줄 | integration | y | git | Sources/ClaudeBoard/AutopilotTopic.swift:541 | - |
| C-400 | AutopilotTopic.swift / MARK 화면 — 1단계 입력 판 | 주제 글·링크·스택·작업 경로 입력 화면 | UI | y | SwiftUI | Sources/ClaudeBoard/AutopilotTopic.swift:570 | - |
| C-401 | ClaudeStatus.swift | 예전 메뉴 막대 앱(sessions/*.json 을 2초마다 읽어 요약) — 어떤 빌드 스크립트도 빌드하지 않음, 이식 대상 아님 | UI | n | AppKit NSStatusItem | ClaudeStatus.swift:1 | - |
| C-402 | AppIcon.swift | 앱 아이콘 PNG(iconset)를 인자 폴더에 도형으로 직접 그림(SF Symbols 미사용), 결과 AppIcon.icns 커밋 | packaging | n | AppKit 그리기·iconutil | AppIcon.swift:1 | - |

## 정직한 한계

- 행의 동작 설명은 MARK 제목, 파일 머리 주석, `public` 심볼 grep, 부분 읽기에서 뽑았다. ClaudeBoard 약 20k줄과 엔진 8k줄을 줄 단위로 읽지는 않았다. 특히 A04·A10 의 자율주행 행은 MARK 단위이고 그 안의 세부 동작(카드 단계, 단위 루프 분기)은 비어 있을 수 있다.
- 규칙 파일(A01·A02)의 공개 심볼은 파일당 앞 26~40개만 훑었다. `ported` 열은 PORTED.json 의 `files[].swift` 존재 여부만 본다(BoardRules 는 거기 없으므로 모두 no. Windows 쪽 다른 구현은 보지 않았다).
- 앵커 줄 번호는 파일 길이 안에 있는지만 기계로 확인했다. 앵커가 `:1` 인 행은 파일 단위다. Windows 쪽 구현 여부는 이 목록에 넣지 않았다(`ported` 열 외).
- 시험 빌드 전용 UserDefaults 키(`apDevBuild` 일 때만 읽음)는 설치판 동작이 아니다.

세는 명령: `grep -c "^| C-" windows/docs/gap/mac-code-features.md`
