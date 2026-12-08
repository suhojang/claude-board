// 엔진 git 보호(Sources/AutopilotRules/EngineGit.swift) 시험 — 다듬기 ⑬-2 ⑥.
// 옮기기: 엔진 main.swift 의 gitHardenEnv·gitHardenC 를 규칙으로 옮긴 값이 옮기기 전 글자와 같은지(덤프 대조, 고치기 뒤에는 앞부분이 그대로인지).
// 고치기: 늦은 받기·전송 끄기·서명 확인 끄기를 더했고, 물려받은 GIT_* 를 뺀 프로세스 환경(⑬-1 보드 출발 준비 읽기와 같은 규칙)
import Foundation
import Testing
import AutopilotRules

@Suite("자율주행 엔진 git 보호") struct EngineGitTests {
    @Test("옮기기: 엔진 gitHardenEnv·gitHardenC 와 같은 글자(41927b1 의 main.swift 317·321줄), 고치기는 뒤에 더하기만")
    func 옮기기() {
        #expect(Array(apEngineGitHardenEnv.prefix(4)) == ["GIT_CONFIG_NOSYSTEM=1", "GIT_CONFIG_GLOBAL=/dev/null", "GIT_ATTR_NOSYSTEM=1", "GIT_NO_REPLACE_OBJECTS=1"])
        #expect(Array(apEngineGitHardenC.prefix(12)) == ["-c", "core.fsmonitor=false", "-c", "core.hooksPath=/dev/null", "-c", "commit.gpgsign=false", "-c", "core.attributesFile=/dev/null",
                                                        "-c", "safe.bareRepository=explicit", "-c", "diff.ignoreSubmodules=all"])
    }

    @Test("고치기: 늦은 받기·전송 프로토콜·서명 확인을 끈다(⑬-1 보안 검토 고침 6 의 엔진 몫)")
    func 늦은받기() {
        #expect(apEngineGitHardenEnv.contains("GIT_NO_LAZY_FETCH=1"))
        #expect(apEngineGitHardenC.suffix(4) == ["-c", "protocol.allow=never", "-c", "log.showSignature=false"])
    }

    @Test("고치기: 물려받은 GIT_* 는 모두 빠지고 보호 값만 남는다(⑬-1 보안 검토 고침 7 의 엔진 몫)", arguments: [
        "GIT_CONFIG_PARAMETERS", "GIT_CONFIG_COUNT", "GIT_CONFIG_KEY_0", "GIT_CONFIG_VALUE_0", "GIT_SSH", "GIT_SSH_COMMAND", "GIT_ALLOW_PROTOCOL",
        "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_OBJECT_DIRECTORY", "GIT_ALTERNATE_OBJECT_DIRECTORIES", "GIT_EXEC_PATH", "GIT_ASKPASS", "GIT_PROTOCOL_FROM_USER",
    ])
    func 물려받음(_ k: String) {
        let e = apEngineGitEnv(inherited: ["PATH": "/usr/bin:/bin", "HOME": "/Users/toy", k: "planted", "GIT_CONFIG_GLOBAL": "/w/planted.cfg"])
        #expect(e[k] == nil)
        #expect(e["PATH"] == "/usr/bin:/bin" && e["HOME"] == "/Users/toy")
        #expect(e["GIT_CONFIG_GLOBAL"] == "/dev/null" && e["GIT_CONFIG_NOSYSTEM"] == "1" && e["GIT_NO_LAZY_FETCH"] == "1" && e["GIT_NO_REPLACE_OBJECTS"] == "1")
        #expect(Set(e.keys.filter { $0.hasPrefix("GIT_") }) == ["GIT_CONFIG_NOSYSTEM", "GIT_CONFIG_GLOBAL", "GIT_ATTR_NOSYSTEM", "GIT_NO_REPLACE_OBJECTS", "GIT_NO_LAZY_FETCH"])
        let id = apEngineGitIdentityEnv(inherited: ["HOME": "/Users/toy", k: "planted"])
        #expect(id == ["HOME": "/Users/toy"])
    }

    // 뿌리 .git 지문(3.4.1 리뷰 2차 G3, 자동 보안 검토 고침): 설정 키는 모두 견주고, 사람·도구가 흔히 바꾸고 프로그램을 부르지 않는 키만 뺀다
    // (모르는 키는 견줌). 키는 git config --list 꼴(절·키 이름 소문자, 가운데 이름은 그대로)
    static let keyRows: [(key: String, watched: Bool, note: String)] = [
        ("core.hookspath", true, "hook 자리"), ("core.hooksPath", true, "대소문자 섞임도 같다"), ("core.fsmonitor", true, "fsmonitor 명령"),
        ("core.sshcommand", true, "ssh 명령"), ("core.pager", true, "pager"), ("core.editor", true, "편집기"), ("core.askpass", true, "암호 묻기 명령"),
        ("core.worktree", true, "작업 트리 자리 옮기기"), ("core.attributesfile", true, "attributes 파일(filter 지정)"),
        ("filter.lfs.clean", true, "filter 드라이버"), ("filter.Evil.process", true, "filter 가운데 이름 대문자"),
        ("include.path", true, "끌어오기"), ("includeif.gitdir:/w/.path", true, "조건 끌어오기"),
        ("alias.st", true, "! 로 셸 명령"), ("credential.helper", true, "자격 도우미"), ("credential.https://x.helper", true, "주소별 자격 도우미"),
        ("gpg.program", true, "서명 명령"), ("gpg.ssh.program", true, "ssh 서명 명령"), ("pager.log", true, "명령별 pager"),
        ("hook.pre-commit.command", true, "설정 hook(git 2.36+)"), ("diff.external", true, "바깥 diff"), ("diff.pdf.textconv", true, "diff 드라이버"),
        ("merge.ours.driver", true, "merge 드라이버"), ("mergetool.x.cmd", true, "mergetool"),
        ("remote.origin.uploadpack", true, "원격 upload-pack 명령"), ("remote.origin.receivepack", true, "원격 receive-pack 명령"), ("remote.origin.vcs", true, "원격 도우미"),
        ("submodule.s.update", true, "!명령 꼴"), ("submodule.s.ignore", true, "하위 모듈 무시 풀기"),
        ("sequence.editor", true, "rebase 편집기"), ("protocol.ext.allow", true, "ext:: 열기"), ("uploadpack.packobjectshook", true, "pack hook"),
        ("lfs.customtransfer.x.path", true, "lfs 전송 도구(자동 보안 검토)"), ("lfs.standalonetransferagent", true, "lfs 전송 도구 고르기"),
        ("imap.tunnel", true, "imap-send 터널 명령(자동 보안 검토)"), ("lfs.extension.x.clean", true, "lfs 확장 명령(리뷰 M1)"),
        ("lfs.extension.x.smudge", true, "lfs 확장 명령"), ("instaweb.httpd", true, "git instaweb 의 httpd(리뷰 M1)"), ("instaweb.browser", true, "git instaweb 의 브라우저"), ("zzfuture.helper", true, "모르는 절은 견준다(닫힌 쪽)"),
        ("pull.rebase", true, "흔히 바뀌지 않는 키는 견준다(사람이 바꿨으면 되돌리기)"), ("core", true, "꼴이 이상한 키(절만)는 견준다"),
        ("branch.autopilot/r1.merge", false, "push -u"), ("branch.x.description", false, "가지 설명"),
        ("branch.x.vscode-merge-base", false, "편집기가 적는 표지"), ("remote.origin.fetch", false, "remote add"),
        ("remote.origin.url", true, "값을 모르면 견준다(값은 아래 표)"), ("branch.x.pushremote", true, "값을 모르면 견준다"),
        ("remote.origin.gh-resolved", false, "gh repo set-default"), ("remote.origin.promisor", false, "부분 복제"), ("user.name", false, "이름"),
        ("extensions.worktreeconfig", false, "sparse-checkout 이 켬(config.worktree 는 따로 봄)"), ("maintenance.strategy", false, "git maintenance register"),
        ("submodule.s.url", false, "submodule init"), ("submodule.s.active", false, "submodule init"), ("lfs.https://x/info/lfs.access", false, "git-lfs 인증 표지"),
        ("lfs.repositoryformatversion", false, "git-lfs"), ("core.sparsecheckout", false, "sparse-checkout"),
    ]
    @Test("뿌리 .git 설정 지문: 모든 키를 견주고 흔히 바뀌는 무해한 키만 뺀다(3.4.1 리뷰 2차·자동 보안 검토)", arguments: keyRows)
    func 설정키(row: (key: String, watched: Bool, note: String)) {
        #expect(!apGitConfigHarmless(row.key) == row.watched, "\(row.note): \(row.key)")
    }
    // 원격 주소·가지의 원격은 값을 본다(리뷰 4차 고침): 망 주소·정의된 원격 이름·"." 만 무해, 로컬 경로·file://·도우미 꼴은 견줌(push 때 그 저장소 hook·도우미)
    static let valueRows: [(key: String, value: String, watched: Bool, note: String)] = [
        ("remote.origin.url", "https://github.com/a/b.git", false, "https"), ("remote.origin.url", "git@github.com:a/b.git", false, "scp 꼴 ssh"),
        ("remote.origin.url", "ssh://git@h:22/a.git", false, "ssh"), ("remote.origin.pushurl", "git://h/a.git", false, "git 프로토콜"),
        ("remote.origin.url", "host:path/a.git", false, "사용자 없는 scp 꼴"),
        ("remote.origin.pushurl", "/tmp/evil.git", true, "로컬 절대 경로"), ("remote.origin.url", "file:///tmp/evil.git", true, "file://"),
        ("remote.origin.url", "../evil.git", true, "로컬 상대 경로"), ("remote.origin.url", "~/evil.git", true, "홈 경로"),
        ("remote.origin.url", "evil.git", true, "로컬 상대 경로(: 없음)"), ("remote.origin.url", "./a:b", true, "로컬(첫 : 앞에 /)"),
        ("remote.origin.url", "ext::sh -c x", true, "도우미 꼴"), ("remote.origin.url", "-oProxyCommand=x:y", true, "- 로 시작"),
        ("remote.origin.url", "", true, "빈 값"),
        ("branch.main.remote", "origin", false, "정의된 원격 이름"), ("branch.main.pushremote", "origin", false, "정의된 원격 이름"),
        ("branch.main.remote", ".", false, "이 저장소(.)"), ("branch.main.pushremote", "https://h/a.git", false, "망 주소"),
        ("branch.main.pushremote", "/tmp/evil.git", true, "로컬 경로"), ("branch.main.remote", "nowhere", true, "정의되지 않은 이름(로컬 상대 경로로 읽힘)"),
    ]
    @Test("원격 주소·가지의 원격은 값으로 가른다(3.4.1 리뷰 4차)", arguments: valueRows)
    func 원격값(row: (key: String, value: String, watched: Bool, note: String)) {
        #expect(!apGitConfigHarmless(row.key, value: row.value, remotes: ["origin"]) == row.watched, "\(row.note): \(row.key)=\(row.value)")
    }

    @Test("설정 줄: 견줄 키만 git 이 준 차례 그대로, 값 없는 키는 키만 — push -u·remote add 를 더해도 같다")
    func 설정줄() {
        let before = [APConfigEntry(key: "core.repositoryformatversion", value: "0"), APConfigEntry(key: "core.hookspath", value: ".husky"),
                      APConfigEntry(key: "filter.lfs.required", value: nil), APConfigEntry(key: "remote.origin.url", value: "git@x:y.git")]
        let after = before + [APConfigEntry(key: "branch.autopilot/r1.remote", value: "origin"), APConfigEntry(key: "branch.autopilot/r1.merge", value: "refs/heads/autopilot/r1"),
                              APConfigEntry(key: "remote.my.fork.url", value: "https://h/fork.git"), APConfigEntry(key: "remote.my.fork.fetch", value: "+refs/heads/*:refs/remotes/my.fork/*"),
                              APConfigEntry(key: "branch.side.pushremote", value: "my.fork")]
        #expect(apGitWatchedConfigLines(before) == ["core.repositoryformatversion=0", "core.hookspath=.husky", "filter.lfs.required"])
        #expect(apGitWatchedConfigLines(after) == apGitWatchedConfigLines(before))
        #expect(apGitWatchedConfigLines(before + [APConfigEntry(key: "core.fsmonitor", value: "/tmp/x.sh")]) != apGitWatchedConfigLines(before))
        #expect(apGitWatchedConfigLines(before + [APConfigEntry(key: "lfs.customtransfer.x.path", value: "/tmp/x")]) != apGitWatchedConfigLines(before))
        // 원격 주소를 로컬 저장소로 바꾸거나 가지의 push 원격을 로컬 경로로 두면 견줄 줄이 생긴다
        #expect(apGitWatchedConfigLines(before + [APConfigEntry(key: "remote.origin.pushurl", value: "/tmp/evil.git")]) != apGitWatchedConfigLines(before))
        #expect(apGitWatchedConfigLines(before + [APConfigEntry(key: "branch.main.pushremote", value: "/tmp/evil.git")]) != apGitWatchedConfigLines(before))
    }
    @Test("git 자리 바뀜 글: 갈래 지문으로 무엇이 바뀌었는지(3.4.1 리뷰 M3)")
    func 바뀜글() {
        let b = "dir:aaa config=1 hooks=2 worktrees=3 other=4"
        #expect(apGitPlaceChange(base: nil, now: b) == "새로 생김")
        #expect(apGitPlaceChange(base: b, now: nil) == "없어짐" && apGitPlaceChange(base: b, now: "none") == "없어짐")
        #expect(apGitPlaceChange(base: b, now: "dir:bbb config=1 hooks=9 worktrees=3 other=4") == "hook 바뀜")
        #expect(apGitPlaceChange(base: b, now: "dir:bbb config=8 hooks=2 worktrees=7 other=4") == "git 설정·작업 트리 기록 바뀜")
        #expect(apGitPlaceChange(base: b, now: "dir:bbb config=1 hooks=2 worktrees=3 other=5") == "그 밖의 git 파일 바뀜")
        #expect(apGitPlaceChange(base: b, now: "file:abc") == "폴더와 파일·바로 가기 사이로 꼴 바뀜")
        #expect(apGitPlaceChange(base: "dir:aaa", now: "dir:bbb") == "바뀜")   // 갈래 없는 꼴
        // 견줄 몫(리뷰 4차 P3): 폴더 자리는 갈래를 뗀 "dir:<전체>" — 3.4.0 이 남긴 꼴과 같으면 같다. 파일·바로 가기 표지는 글 그대로(빈칸 있는 대상도)
        #expect(apGitPlaceCore("dir:aaa config=1 hooks=2 worktrees=3 other=4") == "dir:aaa" && apGitPlaceCore("dir:aaa") == "dir:aaa")
        #expect(apGitPlaceCore("link:/a b c") == "link:/a b c" && apGitPlaceCore(nil) == nil)
        #expect(apGitPlaceChange(base: "dir:aaa", now: "dir:aaa config=1 hooks=2 worktrees=3 other=4") == "그대로")
        #expect(apGitPlaceParts == ["config", "hooks", "worktrees", "other"])
    }

    @Test("사람 작업 트리 기록의 commondir: git 이 쓰는 ../.. 만 표준")
    func 공통자리() {
        #expect(apWorktreeCommondirStandard("../..\n") && apWorktreeCommondirStandard("../.."))
        #expect(!apWorktreeCommondirStandard("/tmp/evil/.git") && !apWorktreeCommondirStandard("../../../x") && !apWorktreeCommondirStandard(nil) && !apWorktreeCommondirStandard(""))
    }

    // 작업 트리 기록은 그 자리가 이 실행이 쓸 수 있는 곳 안일 때만 본다(scope 는 엔진 gitWatchScope: 작업 폴더 뿌리·쓰기 범위·단위 폴더·임시 폴더, 실제 경로 포함)
    static let scope = ["/W/repo", "/Users/a/.gradle", "/R/runs/r1/units"] + apModelTempPlaces
    static let watchRows: [(paths: [String], watched: Bool, note: String)] = [
        (["/Users/a/work/app/.git"], false, "사람이 다른 곳에 만든 작업 트리(worktree add·prune 해도 안 봄)"),
        (["/Users/a/.claude-board/worktrees/.seed-x/repo/.git"], false, "다음 출발 준비의 작업 트리"),
        (["/Users/a/.claude-board/worktrees/r2/repo/.git"], false, "다른 실행의 따로 작업 트리"),
        (["/tmp/zz/.git", "/private/tmp/zz/.git"], true, "임시 폴더(판정·모델이 쓸 수 있음)"),
        (["/private/var/folders/x/T/w/.git"], true, "사용자 임시 폴더"),
        (["/W/repo/sub/wt/.git"], true, "작업 폴더 안"),
        (["/W/Repo/Sub/.git"], true, "대소문자만 다름(APFS)"),
        (["/W/repo/../repo/x/.git"], true, "글자 그대로 풀면 안"),
        (["/W/repox/.git"], false, "이름이 작업 폴더로 시작할 뿐인 옆 폴더"),
        (["/Users/a/link/.git", "/tmp/real/.git"], true, "실제 경로가 임시 폴더(바로 가기를 지남)"),
        ([], true, "gitdir 를 읽지 못함·기록 폴더가 폴더가 아님(닫힌 쪽)"),
        (["rel/.git"], true, "절대 경로가 아님(닫힌 쪽)"),
        (["/R/runs/r1/units/2/x/.git"], true, "단위 폴더 안"),
    ]
    @Test("뿌리 .git 작업 트리 기록 가운데 볼 것(3.4.1 리뷰 2차)", arguments: watchRows)
    func 작업트리기록(row: (paths: [String], watched: Bool, note: String)) {
        #expect(apRootWorktreeWatched(paths: row.paths, scope: Self.scope) == row.watched, "\(row.note): \(row.paths)")
    }
}
