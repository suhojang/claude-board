// 자율주행 규칙(AutopilotRules) — 엔진이 샌드박스 밖에서 부르는 git 의 보호(다듬기 ⑬-2 ⑥ 에서 엔진 main.swift 의 gitHardenEnv·gitHardenC 를 그대로 옮김, 옮기기 커밋).
// 보안 검토 2026-10-22 둘째: 저장소 설정의 fsmonitor·hooks·attributesFile·gpgsign 을 쓰지 않고, 시스템·전역 설정과 전역 attributes·replace 객체도 읽지 않는다 —
// 모델이 저장소 설정·attributes·replace 에 명령을 심어도 밖의 git 이 실행하지 않게.
// safe.bareRepository=explicit(2026-10-30 5-4 보안): 작업 폴더가 bare 저장소 꼴(HEAD·objects·refs)이어도 git 이 스스로 그것을 저장소로 쓰지 않게.
// diff.ignoreSubmodules=all(2026-10-30 ⑦ 보안): 모델이 작업 폴더에 심은 중첩 git(gitlink)으로 status·diff·switch 가 들어가 그 저장소의 filter 를
// 돌리지 않게(Gitlinks.swift). 자율주행은 git 하위 모듈을 쓰지 않아 통째로 무시해도 된다. add·stash 는 경로를 빼는 pathspec 으로 따로 막는다.
// 다듬기 ⑬-2 ⑥(⑬-1 보드 출발 준비 읽기와 맞춤, 보안 검토 고침 6·7 의 엔진 몫):
//  · 늦은 받기·전송 끄기 — GIT_NO_LAZY_FETCH=1(부분 복제 저장소에서 빠진 객체를 받으려고 원격 명령 remote.*.uploadpack·core.sshCommand 를 부르지 않게)과
//    -c protocol.allow=never(모든 전송 프로토콜, 명령줄 무게라 저장소 설정이 덮지 못함). 엔진은 원격을 쓰는 git(fetch·push·clone·ls-remote·submodule)을
//    부르지 않는다(Spring 뼈대 받기는 git 이 아닌 curl). 부분 복제 저장소에서 빠진 객체가 필요한 걸음(가지 바꾸기 등)은 실패한다(닫힌 쪽)
//  · log.showSignature=false — git log 가 저장소 설정의 gpg.program 을 부르지 않게(되돌림 훑기, UnitCommits.swift)
//  · 물려받은 GIT_*(GIT_CONFIG_PARAMETERS·GIT_CONFIG_COUNT/KEY/VALUE·GIT_SSH*·GIT_ALLOW_PROTOCOL·GIT_DIR·GIT_INDEX_FILE 등)는 모두 빼고 박은 값만(apEngineGitEnv)
import Foundation

public let apEngineGitHardenEnv = ["GIT_CONFIG_NOSYSTEM=1", "GIT_CONFIG_GLOBAL=/dev/null", "GIT_ATTR_NOSYSTEM=1", "GIT_NO_REPLACE_OBJECTS=1", "GIT_NO_LAZY_FETCH=1"]
public let apEngineGitHardenC = ["-c", "core.fsmonitor=false", "-c", "core.hooksPath=/dev/null", "-c", "commit.gpgsign=false", "-c", "core.attributesFile=/dev/null",
                                 "-c", "safe.bareRepository=explicit", "-c", "diff.ignoreSubmodules=all", "-c", "protocol.allow=never", "-c", "log.showSignature=false"]

// 엔진 git 의 프로세스 환경: 물려받은 환경에서 GIT_* 를 모두 빼고(⑬-1 의 apPrepGitEnv 와 같은 규칙) 보호 값을 넣는다.
// 엔진은 이 위에 명령마다 박는 값(GIT_DIR·GIT_WORK_TREE 등, "이름=값")을 /usr/bin/env 로 더한다
public func apEngineGitEnv(inherited: [String: String]) -> [String: String] { apPrepGitEnv(inherited: inherited, extra: apEngineGitHardenEnv) }
// 사용자 git 신원 읽기(git config --get user.name·user.email, 아무것도 실행하지 않음)는 전역 설정을 읽어야 하므로 물려받은 GIT_* 만 뺀다
public func apEngineGitIdentityEnv(inherited: [String: String]) -> [String: String] { inherited.filter { !$0.key.hasPrefix("GIT_") } }

// 뿌리 .git 지문(3.4.1, 원래 작업 트리 모드의 받침)에 넣을 것. 사람이 같은 저장소의 다른 작업 트리에서 흔히 하는 일(작업 트리 더하기·치우기,
// 가지 추적 설정, 원격 더하기)로는 지문이 바뀌지 않아야 한다 — 바뀌면 그 실행 끝까지 터미널로 이어받기가 막힌다(apTakeoverGitBlock).
// ① 설정 파일(config·config.worktree)은 모든 키를 견주되, 사람·도구가 흔히 바꾸고 프로그램을 부르지 않는 키만 뺀다(모르는 키는 견주는 닫힌 쪽 —
//    코드를 부르는 키 목록으로 고르면 빠뜨린 키(lfs 전송 도구·imap 터널 등)가 받침에서 샌다, 자동 보안 검토 고침). key 는 git config --list 꼴
//    (절·키 이름 소문자, 가운데 이름은 그대로)이라 소문자로 본다
// 원격 주소가 망 주소인가(https·http·ssh·git, ssh 의 사용자@호스트:경로 꼴). 로컬 경로·file://·"<도우미>::" 꼴은 아니다 — push 하면 그 저장소의 hook 을
// 사람 권한으로 돌리거나 도우미 명령을 부른다(리뷰 4차 고침)
public func apGitRemoteURLNetwork(_ v: String) -> Bool {
    let t = v.trimmingCharacters(in: .whitespaces), l = t.lowercased()
    guard !t.isEmpty, !t.contains("::"), !t.hasPrefix("-") else { return false }
    if ["https://", "http://", "ssh://", "git://", "git+ssh://", "ssh+git://"].contains(where: { l.hasPrefix($0) }) { return true }
    if l.contains("://") || t.hasPrefix("/") || t.hasPrefix(".") || t.hasPrefix("~") { return false }   // file:// 등, 로컬 경로
    // scp 꼴(git 규칙: 첫 : 앞에 / 가 없으면 ssh 호스트)
    guard let c = t.firstIndex(of: ":"), c != t.startIndex else { return false }
    return !t[..<c].contains("/")
}
// value: 그 키의 값, remotes: 같은 설정 파일에 정의된 원격 이름(remote.<이름>.url·pushurl). 원격 주소와 가지의 원격은 값을 본다(리뷰 4차 고침 —
// 다른 작업 트리의 push -u·remote add 는 망 주소·원격 이름이라 막히지 않고, 로컬 경로로 바꾸면 견준다)
public func apGitConfigHarmless(_ key: String, value: String? = nil, remotes: Set<String> = []) -> Bool {
    let k = key.lowercased()
    let parts = k.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
    guard parts.count >= 2, let section = parts.first, let last = parts.last else { return false }
    switch section {
    case "branch":   // push -u·branch -u·checkout --track·gh pr checkout·설명
        guard parts.count >= 3 else { return false }
        if last == "remote" || last == "pushremote" {
            guard let v = value?.trimmingCharacters(in: .whitespaces) else { return false }
            return v == "." || remotes.contains(v) || apGitRemoteURLNetwork(v)
        }
        return true
    case "remote":   // remote add·set-url·gh 표지
        guard parts.count >= 3, !["uploadpack", "receivepack", "vcs", "proxy"].contains(last) else { return false }
        if last == "url" || last == "pushurl" { return value.map(apGitRemoteURLNetwork) ?? false }
        return true
    case "user", "author", "committer": return true
    case "extensions": return true                                           // sparse-checkout 이 켜는 worktreeconfig 등(그 파일은 따로 견줌)
    case "maintenance": return true                                          // git maintenance register(git 의 일만 돌림)
    case "submodule": return parts.count >= 3 && ["url", "active"].contains(last)   // submodule init(update·ignore 는 견줌)
    case "lfs": return k == "lfs.repositoryformatversion" || (parts.count >= 3 && ["access", "locksverify"].contains(last))   // git-lfs 가 스스로 적는 것
    case "core": return parts.count == 2 && ["sparsecheckout", "sparsecheckoutcone"].contains(last)   // sparse-checkout(config.worktree)
    default: return false
    }
}
// 지문에 넣을 설정 줄(git 이 준 차례 그대로, 흔히 바뀌는 무해한 키만 뺌)
public func apGitWatchedConfigLines(_ es: [APConfigEntry]) -> [String] {
    // 원격 이름(가운데 이름은 점을 품을 수 있다: remote.my.fork.url)
    var remotes = Set<String>()
    for e in es {
        let k = e.key, l = k.lowercased()
        guard l.hasPrefix("remote."), l.hasSuffix(".url") || l.hasSuffix(".pushurl") else { continue }
        let mid = k.dropFirst("remote.".count)
        if let dot = mid.lastIndex(of: "."), dot != mid.startIndex { remotes.insert(String(mid[..<dot])) }
    }
    return es.filter { !apGitConfigHarmless($0.key, value: $0.value, remotes: remotes) }.map { $0.key.lowercased() + ($0.value.map { "=" + $0 } ?? "") }
}
// 사람 작업 트리 기록의 commondir 는 git 이 늘 "../.." 로 쓴다 — 그 밖이면(다른 공통 git 폴더를 가리킴) 견준다
public func apWorktreeCommondirStandard(_ text: String?) -> Bool { text?.trimmingCharacters(in: .whitespacesAndNewlines) == "../.." }
// ② 작업 트리 기록(worktrees/<이름>)은 그 작업 트리 자리(gitdir 파일이 가리키는 .git 파일)가 이 실행이 쓸 수 있는 자리(작업 폴더·쓰기 범위·단위 폴더·
//    임시 폴더) 안이면 통째로 본다. paths 는 엔진이 읽은 자리의 후보(글자 그대로 푼 것과 실제 경로)이고, 비었으면(읽지 못함·기록 폴더가 폴더가 아님) 본다(닫힌 쪽).
//    밖을 가리키는 기록(사람 작업 트리 등)도 더하고 치우는 것만 보지 않고, 그 안의 config.worktree 견줄 키·표준이 아닌 commondir·보통 파일이 아닌 locked 는
//    엔진이 본다(gitPlaceDigest — 기록 안 글로 볼지 말지를 정해 버리지 않게, 자동 보안 검토 고침)
public let apModelTempPlaces = ["/tmp", "/private/tmp", "/var/tmp", "/private/var/tmp", "/var/folders", "/private/var/folders"]
// 글자로만 푼 경로(. 과 .. 조각, 겹친 빗금). standardizedFileURL 은 있는 자리일 때만 /private 를 떼어 견주기가 디스크에 따라 달라져 쓰지 않는다
private func apLexicalPath(_ p: String) -> String {
    var out: [Substring] = []
    for c in p.split(separator: "/") where c != "." {
        if c == ".." { if !out.isEmpty { out.removeLast() } } else { out.append(c) }
    }
    return "/" + out.joined(separator: "/")
}
public func apRootWorktreeWatched(paths: [String], scope: [String]) -> Bool {
    func key(_ p: String) -> String { apPathKey(apLexicalPath(p)) }
    let ps = paths.filter { $0.hasPrefix("/") }.map(key)
    guard !ps.isEmpty else { return true }
    let sc = scope.filter { $0.hasPrefix("/") }.map(key)
    if sc.contains("/") { return true }
    return ps.contains { p in sc.contains { p == $0 || p.hasPrefix($0 + "/") } }
}

// git 자리 지문의 갈래(3.4.1 리뷰 고침): 엔진 gitPlaceDigest 는 폴더 자리를 "dir:<전체> config=<h> hooks=<h> worktrees=<h> other=<h>" 로 남긴다.
// 출발 때와 지금 지문으로 무엇이 바뀌었는지 사람이 읽을 글(알 수 있는 만큼 — 갈래가 없는 꼴이면 "바뀜")
public let apGitPlaceParts = ["config", "hooks", "worktrees", "other"]
// 견줄 때 쓰는 몫: 폴더 자리는 갈래를 뗀 "dir:<전체>"(3.4.0 이 남긴 꼴과 같다 — 업데이트 전에 출발한 실행의 뿌리 아닌 git 자리가 거짓 바뀜이 되지 않게,
// 리뷰 4차 고침), 그 밖(파일·바로 가기 표지 등, 대상에 빈칸이 있을 수 있음)은 글 그대로
public func apGitPlaceCore(_ d: String?) -> String? {
    guard let d else { return nil }
    guard d.hasPrefix("dir:"), let sp = d.firstIndex(of: " ") else { return d }
    return String(d[..<sp])
}
public func apGitPlaceChange(base: String?, now: String?) -> String {
    guard let base else { return "새로 생김" }
    if apGitPlaceCore(base) == apGitPlaceCore(now) { return "그대로" }
    guard let now, now != "none" else { return "없어짐" }
    func parts(_ d: String) -> [String: String]? {
        let t = d.split(separator: " ").map(String.init)
        guard t.first?.hasPrefix("dir:") == true else { return nil }
        var o: [String: String] = [:]
        for x in t.dropFirst() { if let i = x.firstIndex(of: "=") { o[String(x[..<i])] = String(x[x.index(after: i)...]) } }
        return o.isEmpty ? nil : o
    }
    if base.hasPrefix("dir:") != now.hasPrefix("dir:") { return "폴더와 파일·바로 가기 사이로 꼴 바뀜" }
    guard let b = parts(base), let n = parts(now) else { return "바뀜" }
    let words = [("config", "git 설정"), ("hooks", "hook"), ("worktrees", "작업 트리 기록"), ("other", "그 밖의 git 파일")]
    let changed = words.filter { b[$0.0] != n[$0.0] }.map(\.1)
    return changed.isEmpty ? "바뀜" : changed.joined(separator: "·") + " 바뀜"
}
