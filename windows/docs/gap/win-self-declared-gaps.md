# Windows 가 스스로 적은 격차

Windows 판 문서(README·SPEC·CHANGELOG·설치 가이드)가 직접 적은 빈 곳과 미확인이다. 줄 번호는 조사 시점 문서 기준이다.
README = windows/README.md, CL = windows/CHANGELOG.md, 가이드 = windows/docs/설치 가이드.md. 기능 전체 목록(68행)은 SPEC 에서 읽는다.

## 구현이 없는 것
1. 화면 나누기 GUI(자료구조·순수 함수만 있음), 터미널 글꼴 크기·테마·애니메이션 설정, 보드 글자 배율 (README L123, SPEC §11.7 L457·L1343-1346, CL L138)
2. 자율주행: 합치기/승격 화면, Jira·Notion·Figma 연결, 보고서, 터미널로 이어받기(takeover·giveback), 여러 실행 자리(슬롯), 트레이 메뉴 항목 (README L166, SPEC L1505, 가이드 L430, CL L29)
3. 자율주행 규칙 중 못 옮긴 것: PrepGit, UnitCommits, ReportGate, SlotTable, Tickets, Report, Draft, StartSettings, apAddEvidence (SPEC L1509·L1512, CL L31)
4. `claude-autopilot` 명령이 PATH 에 없다. 제거해도 작업 스케줄러 등록이 남는다(`unregister --all` 을 먼저 해야 함). 엔진 재기동 최대 약 60초(macOS 10초). 시간·비용 상한 칸을 비우면 기본값이 120분·100 USD (README L158·L169, SPEC L1507-1508·L1514)
5. WSL 탭에서 손으로 친 `claude` 는 카드가 안 생긴다. 보드는 WSL 탭에 claude 를 치지 않는다 (README L153-154, SPEC L684·L1357)
6. 세션 이름 라벨은 pid 없는 세션의 백그라운드 셸 수를 세지 않는다 (SPEC L292)

## 설계 차이(격차 아님, README L200-215)
hook 은 python3 스크립트가 아니라 `claude-board-hook.exe`, 저장 토큰은 키체인 대신 DPAPI 파일, 자동 실행은 LaunchAgent 대신 HKCU Run 값, 새 버전 확인은 `windows-v*` 태그, 앱 서명 확인은 SHA256+SmartScreen, 일시중지 등은 Ghostty 키 입력 대신 콘솔 입력, 터미널 독은 Windows Terminal·PowerShell·cmd·Git Bash·WSL.

## 실제 환경에서 확인하지 못한 것
7. 일시중지·재개·중단·자동 전환 뒤 이어 가기·이어 열기·`/rename` 은 실제 Claude Code 로 확인하지 못했다(콘솔 입력 최선 노력) (README L10, SPEC L355·L1362, CL L54)
8. Windows Terminal 탭 고르기(UI Automation)와 세션 창 앞으로 가져오기 (SPEC L355·L1014·L1094)
9. 실제 Windows 10, ARM64 Windows (README L125·L205-213, SPEC L1259-1261·L1347, CL L149)
10. 실제 계정 전환, 진짜 `claude auth login` 출력과 `BROWSER` 준수, 로그인 창(구글 로그인 포함), 실제 계정 삭제, 로그인 중 보드를 끌 때 프로세스 종료 (SPEC L817·L1353-1354·L1359·L1374, README L113)
11. 사용량 API 가 읽는 `.credentials.json` 필드 이름이 공식 문서에 없다. 없으면 조용히 "불러오지 못했습니다" (SPEC L327)
12. 로그인할 때 열기의 진짜 `HKCU\…\Run` 값 쓰기·지우기 (SPEC L1355)
13. 전역 단축키: 보드가 보이는데 다른 창에 포커스가 있을 때, Ctrl+Alt+T 와 JetBrains 충돌, AltGr 배열, 키 받는 중 웹뷰 새로 고침 (README L113·L150-152, SPEC L1347·L1356·L1372)
14. 크기 바꾸기 장벽은 합성 출력 5종·빌드 26300 한 대로만 측정. 실제 Claude 화면에서 줄이 깨질 수 있고 경계를 끌어 열을 줄이면 줄이 잘린다(원인 미확인) (README L148, SPEC L598·L1328·L1330)
15. 웹뷰 새로 고침 시 안 들어간 복원 탭이 화면에서 사라진다. 지워진 폴더의 탭은 `.paused` 가 남는다 (README L147, SPEC L617·L1366-1367)
16. 세션 짝짓기: 탭 안 `claude -p` 는 부모가 살아 있는 동안 `CB`, `atPrompt` 는 최대 3초 묵은 값, 실제 `--bg` 프로세스 모양, 보드 탭에서 손으로 띄운 실제 claude 의 hook 분류 (SPEC L576·L1132)
17. md-render: 실제 Claude Code 가 플러그인으로 답변을 다시 그리는 것, setup.exe 실제 배치, npm `claude.cmd` 중계의 `&` 경로 처리 (SPEC L649·L1338, CL L89)
18. 보드로 옮기기·알림에서 세션으로: Windows Terminal 안의 세션, `/exit` 가 "Background work" 로 막히는 경우, 승인 대기 세션의 확인 창, 둘째 모니터의 알림 패널. 입력 칸에 쓰다 만 글이 있으면 `/exit` 가 질문으로 전송될 수 있다 (SPEC L662)
19. 클래식 콘솔이 클릭 지점을 덮으면 더블 클릭의 둘째 클릭이 콘솔 QuickEdit 로 들어가 출력이 멈춘다(1회 관찰) (SPEC L1257)
20. 모니터가 여럿이거나 배율이 다른 환경의 실기 확인이 없다. 투명도가 한 번 0.5 로 남은 것을 봤지만 재현하지 못했다 (README L125, SPEC L1348·L1370)
21. 알림 소리, Mica, 트레이 아이콘 이벤트(이 PC 에 쓸 수 있는 트레이 아이콘이 없었다) (SPEC L1090·L1094·L1352)
22. 코드 서명이 없어 SmartScreen 경고 (README L54·L205-213)
23. `pwsh` Store 별칭의 `CreateProcessW`와 가짜 콘솔 속성, `STARTF_USESTDHANDLES` 의 콘솔 핸들 상속, JS Channel index 순 전달 (SPEC L490·L504·L508)
24. 폴더를 바꿔 띄운 `uninstall` 도 설치된 보드를 포함해 실행 중인 `ClaudeBoard.exe` 를 모두 끝낸다 (SPEC L1373)
25. Jev 시험 협업 도구는 키가 없어 모든 판정이 UNVERIFIED (SPEC L707-708·L1366-1376)
26. 자율주행: 네이티브 환경에는 샌드박스가 없고 거부 규칙은 도구 권한만 막는다(`cmd /c git push` 우회도 못 막음) (README L163-164, SPEC L1454·L1510)
27. 자율주행 미확인(이 PR 이전 기록): 시작 준비 화면의 실제 창·폴더 선택 창, 로그오프·재부팅 뒤 재시작, 오래 도는 실행 (README L168, SPEC L1513)
