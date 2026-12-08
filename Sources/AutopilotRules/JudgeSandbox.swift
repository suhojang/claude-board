// 자율주행 규칙(AutopilotRules) — 판정 샌드박스(5단계 ⑪-1, 2026-10-30, 설계 4장 "격리" 의 남는 한계 "판정 명령은 엔진이 샌드박스 밖에서 돌린다" 를 없앰).
// 판정(판정 명령·시나리오)은 모델이 쓴 코드를 부를 수 있다(작업 폴더의 시험·앱). 그래서 엔진이 macOS Seatbelt(`sandbox-exec -f <프로필>`)로 돌린다.
// 원칙: 판정은 모델 세션보다 넓게 쓰거나 읽지 않는다(이번 증거 폴더와 판정 임시 폴더만 더). 여기는 그 프로필 글을 만드는 순수 함수다.
// - 쓰기: 처음에 모두 막고 → 작업 폴더·write_roots·판정 임시 폴더·작업 트리의 git 폴더를 열고 → 자율주행 뿌리·~/.claude·키체인·LaunchAgents·하네스 자리·
//   다른 가지·시나리오 원본을 다시 막고 → 이번 증거 폴더를 마지막에 연다(Seatbelt 는 뒤 규칙이 이긴다, 2026-10-30 sandbox-exec 로 잼)
// - 읽기: 키체인·엔진 전용 뿌리·모든 실행의 engine 폴더·read_deny·올릴 글은 막는다(모델과 같은 목록)
// - 네트워크(⑪-1 보안 검토 2): 기본은 없음. 실행 network_allow 의 localhost·127.0.0.1 포트(모델 세션이 쓰는 같은 목록)로 나가기, 단위 check_ports(판정이 스스로
//   묶는 포트)는 묶기·받기·나가기, 실행 local_binding 이 참이면 모델처럼 localhost 모두. 이름 풀이(mDNSResponder)는 막혀도 localhost 는 풀린다(잼).
//   unix socket 은 판정 임시 폴더·증거 폴더 안과 사람이 정한 것만
// - IPC(⑪-1 보안 검토 1): (allow default) 위에서 앱 열기(lsopen)·AppleEvent 보내기를 막고 mach-lookup 은 기본으로 막은 뒤 해석기·도구에 필요한 것만 연다.
//   LaunchServices 로 장난감 앱을 열어 샌드박스 밖에서 쓰기 범위 밖에 쓰던 길을 sandbox-exec 로 재현했고, 고친 뒤 막힘을 쟀다. 브라우저 걸음만
//   Chrome 이 쓰는 것(LaunchServices 조회·WindowServer·자기 프로세스끼리의 rendezvous)을 더 연다(앱 열기는 lsopen 막기로 그대로 막힘, 잼)
// 경로는 진짜 경로(/tmp → /private/tmp, /var → /private/var)로 넘겨야 한다(Seatbelt 는 풀린 경로로 맞춘다). 그 일은 어댑터(엔진)가 한다
import Foundation

// 판정의 네트워크(localhost 만 다룬다. 바깥 주소는 늘 막힘)
public enum APJudgeNet: Equatable, Sendable {
    case none                              // 없음(기본)
    case ports(out: [Int], bind: [Int])    // 나갈 수 있는 localhost 포트, 묶고 받을 수 있는 포트(판정이 스스로 띄우는 서버)
    case allLocal                          // localhost 모두(실행 local_binding: true, 모델 세션과 같은 넓이)
}

// 실행 설정에서 판정 네트워크를 정한다: local_binding 참이면 localhost 모두, 아니면 network_allow 의 localhost·127.0.0.1·[::1] 포트로 나가기와
// 단위 check_ports 로 묶기·받기·나가기. 둘 다 없으면 없음
public func apJudgeNet(networkAllow: [String], localBinding: Bool, checkPorts: [Int]) -> APJudgeNet {
    if localBinding { return .allLocal }
    var out: [Int] = []
    for e in networkAllow {
        let l = e.lowercased()
        for host in ["localhost:", "127.0.0.1:", "[::1]:"] where l.hasPrefix(host) {
            if let p = Int(l.dropFirst(host.count)), (1...65535).contains(p), !out.contains(p) { out.append(p) }
        }
    }
    let bind = checkPorts.filter { (1...65535).contains($0) }
    for p in bind where !out.contains(p) { out.append(p) }
    return out.isEmpty && bind.isEmpty ? .none : .ports(out: out.sorted(), bind: Array(Set(bind)).sorted())
}

// 모든 판정 걸음이 찾아도 되는 mach 서비스(사용자·그룹 조회, 임시 폴더, 알림 중심, 기록, 설정 읽기, 네트워크 설정·DNS 설정, 인증서 확인, 시각, 글꼴).
// 2026-10-30 sandbox-exec 로 셸·git·python3(HTTP 서버와 요청)·node(HTTP)·swift 스크립트가 이 목록만으로 돎을 쟀다. 키체인(securityd)·앱 열기(launchservicesd·lsd)·
// 분산 알림(보드 --action 이 쓰는 길)·붙여넣기 판·TCC 는 없다
public let apJudgeMachBase = [
    "com.apple.system.opendirectoryd.libinfo", "com.apple.system.opendirectoryd.membership", "com.apple.bsd.dirhelper",
    "com.apple.system.notification_center", "com.apple.system.logger", "com.apple.logd", "com.apple.diagnosticd",
    "com.apple.cfprefsd.daemon", "com.apple.cfprefsd.agent", "com.apple.SystemConfiguration.configd",
    "com.apple.SystemConfiguration.DNSConfiguration", "com.apple.trustd", "com.apple.trustd.agent", "com.apple.timed.xpc",
    "com.apple.fonts", "com.apple.FontObjectsServer",
]
// 브라우저 걸음(Chrome 계열 headless)이 더 찾는 것: LaunchServices 조회(앱 열기 자체는 lsopen 막기로 막힘)·WindowServer, 자기 프로세스끼리의 rendezvous(이름 앞부분)
public let apJudgeMachBrowser = ["com.apple.coreservices.launchservicesd", "com.apple.windowserver.active"]
public let apJudgeMachBrowserPrefixes = ["com.google.Chrome.MachPortRendezvousServer.", "org.chromium.Chromium.MachPortRendezvousServer.",
                                         "com.google.chrome.for.testing.MachPortRendezvousServer.", "com.microsoft.edgemac.MachPortRendezvousServer."]

public struct APJudgeSandbox: Equatable, Sendable {
    public var write: [String]        // 쓰기 허용 폴더
    public var denyWrite: [String]    // 쓰기 금지(폴더·파일, 조각에 * 글롭)
    public var evidence: String       // 이번 증거 폴더(쓰기 금지보다 뒤라 이긴다)
    public var denyRead: [String]     // 읽기 금지(조각에 * 글롭)
    public var socketDirs: [String]   // unix socket 을 만들고 닿을 수 있는 폴더(판정 임시 폴더·증거 폴더)
    public var unixSockets: [String]  // 그 밖에 닿을 수 있는 socket 파일(실행 check_unix_sockets, 사람이 정함)
    public var network: APJudgeNet
    public var browser: Bool          // 브라우저 걸음(mach 를 조금 더 연다)
    public init(write: [String], denyWrite: [String], evidence: String, denyRead: [String], socketDirs: [String], unixSockets: [String] = [],
                network: APJudgeNet = .none, browser: Bool = false) {
        self.write = write; self.denyWrite = denyWrite; self.evidence = evidence; self.denyRead = denyRead
        self.socketDirs = socketDirs; self.unixSockets = unixSockets; self.network = network; self.browser = browser
    }
}

// 판정 샌드박스의 git 폴더 자리(엔진 judgeSandbox 에서 옮김, 3.4.1 판정 샌드박스 쓰기 범위 좁힘). 경로는 진짜 경로로 받는다.
// - git 폴더가 작업 폴더 밖이면(따로 작업 트리의 <원래>/.git/worktrees/<이름>, 저장소 하위 폴더에서 도는 판정의 .git) 열되(색인 새로 쓰기 등) 그 설정 자리는 막는다.
// - 원래 작업 트리 모드(git 폴더가 공통 git 폴더 그 자체)면 공통 git 폴더의 worktrees 를 통째로 막는다. 판정은 작업 트리 기록을 쓸 일이 없다.
//   따로 작업 트리 모드는 그대로다(열린 자리는 그 작업 트리의 git 폴더 하나라 worktrees 의 다른 자리는 이미 막혀 있다)
public func apJudgeGitPlaces(work: String, gitDir: String, commonDir: String?) -> (write: [String], deny: [String]) {
    var write: [String] = [], deny: [String] = []
    if !gitDir.hasPrefix(work + "/") {
        write.append(gitDir)
        // locked: 작업 트리 목록이 읽는 잠금 까닭 파일, objects/info/alternates·modules: 저장소 하위 폴더에서 도는 판정이 연 .git 의 다른 설정 자리
        deny += ["config.worktree", "commondir", "gitdir", "config", "hooks", "info", "locked", "objects/info/alternates", "modules"].map { gitDir + "/" + $0 }
    }
    // HEAD: 판정은 가지를 바꿀 일이 없다(판정 미리 돌리기도 — 가지 보호 자리가 없는 걸음에서도 git 폴더 자리를 정하는 HEAD 를 지킨다)
    deny.append(gitDir + "/HEAD")
    if let c = commonDir, c == gitDir { deny.append(c + "/worktrees") }
    return (write, deny)
}

// 막은 자리의 조상 가운데 쓰기 범위 안인 것(그 범위 뿌리 포함, 아직 없는 자리도, 3.4.1 판정 샌드박스 쓰기 범위 좁힘). 이 폴더들은 정확히 그 경로만
// 만들기·지우기(이름 바꾸기·옮기기 포함)와 내용 쓰기를 막는다(apJudgeProfile, apJudgeLockOps). 그 폴더 자체의 시각·확장 속성·권한 쓰기는 두어
// 뿌리에 폴더 내용을 통째로 복사하는 판정(cp -R·rsync -a 등)이 되고, 그 안의 다른 파일 쓰기(커밋 등)도 그 경로가 아니라 그대로 된다. 글롭 조각(*)은 그대로 둔다
// 그 잠금이 막는 Seatbelt 연산: 만들기·지우기(이름 바꾸기·옮기기·바꿔치기·옮겨 오기·바로 가기·하드 링크·복제는 이 둘에 걸림)와 내용 쓰기(잠금 자리가
// 파일일 때 — 하위 저장소·하위 모듈의 .git 파일), 2026-12-08 sandbox-exec 실측. 시각·확장 속성·권한·표지 쓰기(file-write-times·xattr·mode·flags)는 막지 않는다
public let apJudgeLockOps = ["file-write-create", "file-write-unlink", "file-write-data"]
public func apJudgeAncestorLocks(write: [String], denyWrite: [String]) -> [String] {
    func trim(_ p: String) -> String { var x = p; while x.count > 1, x.hasSuffix("/") { x.removeLast() }; return x }
    let roots = write.map(trim)
    var out: [String] = [], seen = Set<String>()
    for d in denyWrite.map(trim) where d.hasPrefix("/") {
        var a = d
        while let i = a.lastIndex(of: "/"), i > a.startIndex {
            a = String(a[..<i])
            guard roots.contains(where: { a == $0 || a.hasPrefix($0 + "/") }) else { continue }
            if seen.insert(a).inserted { out.append(a) }
        }
    }
    return out.sorted()
}

// 하네스 이름 꼴(3.4.1): 판정은 하네스를 쓸 일이 없으므로, 깊이·프로필을 만들 때 있던 폴더와 상관없이 어디서든 .claude 자리(그 폴더 자체와 안 모두)와
// CLAUDE.md·CLAUDE.local.md·.mcp.json 쓰기를 막는다. APFS 는 대소문자를 가리지 않으므로 글자마다 두 꼴로 맞춘다
private func sbAnyCase(_ s: String) -> String {
    s.map { ch -> String in
        let l = String(ch).lowercased(), u = String(ch).uppercased()
        if l != u { return "[" + u + l + "]" }
        return ch == "." ? "\\." : String(ch)
    }.joined()
}
public let apJudgeHarnessPatterns: [String] = [
    "/" + sbAnyCase(".claude") + "(/|$)",
    "/" + sbAnyCase("CLAUDE.md") + "$",
    "/" + sbAnyCase("CLAUDE.local.md") + "$",
    "/" + sbAnyCase(".mcp.json") + "$",
]

// 경로 하나를 그 경로 자체에만 맞는 Seatbelt 거르개로(조상 잠금): 글롭이 없으면 (literal "…"), 있으면 (regex #"^…$")
public func apSBPLLiteral(_ path: String) -> String? {
    guard path.hasPrefix("/"), !path.unicodeScalars.contains(where: { $0.value < 0x20 || $0 == "\"" || $0.value == 0x7f }) else { return nil }
    if path.contains("*") { return "(regex #\"^" + sbRegexBody(path) + "$\")" }
    return "(literal " + sbString(path.replacingOccurrences(of: "\\", with: "\\\\")) + ")"
}

// 판정이 늘 쓸 수 있는 장치 파일(출력 버리기·터미널·난수·dtrace 도우미). /dev/fd 와 터미널은 꼴로
private let devLiterals = ["/dev/null", "/dev/zero", "/dev/tty", "/dev/dtracehelper", "/dev/random", "/dev/urandom", "/dev/stdout", "/dev/stderr"]

private func sbString(_ s: String) -> String { "\"" + s + "\"" }

// 정규식 글자를 그대로 쓰게 이스케이프(* 는 경로 조각 하나로 바꿈)
private func sbRegexBody(_ p: String) -> String {
    var out = ""
    for ch in p {
        switch ch {
        case "*": out += "[^/]+"
        case ".", "+", "?", "(", ")", "[", "]", "{", "}", "^", "$", "|", "\\": out += "\\" + String(ch)
        default: out.append(ch)
        }
    }
    return out
}

// 경로 하나를 Seatbelt 거르개로: 글롭이 없으면 (subpath "…"), 있으면 (regex #"^…(/|$)"). 절대 경로가 아니거나 따옴표·조절 글자가 있으면 nil
public func apSBPLFilter(_ path: String) -> String? {
    guard path.hasPrefix("/"), !path.unicodeScalars.contains(where: { $0.value < 0x20 || $0 == "\"" || $0.value == 0x7f }) else { return nil }
    var p = path
    while p.count > 1, p.hasSuffix("/") { p.removeLast() }
    if p.contains("*") { return "(regex #\"^" + sbRegexBody(p) + "(/|$)\")" }
    return "(subpath " + sbString(p.replacingOccurrences(of: "\\", with: "\\\\")) + ")"
}

// 프로필 글. 나타낼 수 없는 경로는 빼고 skipped 로 돌려준다(엔진이 진행 기록에 남김)
public func apJudgeProfile(_ s: APJudgeSandbox) -> (text: String, skipped: [String]) {
    var skipped: [String] = []
    func filters(_ ps: [String]) -> [String] {
        var seen = Set<String>(), out: [String] = []
        for p in ps {
            guard let f = apSBPLFilter(p) else { skipped.append(p); continue }
            if seen.insert(f).inserted { out.append(f) }
        }
        return out
    }
    func rule(_ head: String, _ fs: [String]) -> String? { fs.isEmpty ? nil : "(" + head + "\n  " + fs.joined(separator: "\n  ") + ")" }
    var lines = [
        ";; Claude Board 자율주행 판정 샌드박스(엔진이 만든다, 고치지 않는다)",
        "(version 1)",
        "(allow default)",
        ";; IPC: 앱 열기·AppleEvent 는 막고, mach 서비스는 기본으로 막은 뒤 필요한 것만",
        "(deny lsopen)",
        "(deny appleevent-send)",
        "(deny mach-lookup)",
        "(allow mach-lookup\n  " + (apJudgeMachBase + (s.browser ? apJudgeMachBrowser : [])).map { "(global-name " + sbString($0) + ")" }.joined(separator: "\n  ")
            + (s.browser ? "\n  " + apJudgeMachBrowserPrefixes.map { "(global-name-prefix " + sbString($0) + ")" }.joined(separator: "\n  ") : "") + ")",
        ";; 쓰기: 모두 막고 정한 곳만 연다",
        "(deny file-write* (subpath \"/\"))",
        "(allow file-write*\n  " + devLiterals.map { "(literal " + sbString($0) + ")" }.joined(separator: "\n  ")
            + "\n  (regex #\"^/dev/fd/[0-9]+$\")\n  (regex #\"^/dev/ttys[0-9]+$\"))",
    ]
    if let r = rule("allow file-write*", filters(s.write)) { lines.append(r) }
    if let r = rule("deny file-write*", filters(s.denyWrite)) { lines.append(";; 쓰기 범위 안에서도 막는 곳(자율주행 뿌리·하네스 자리·다른 가지·시나리오 원본 등)"); lines.append(r) }
    let locks = apJudgeAncestorLocks(write: s.write, denyWrite: s.denyWrite).compactMap { p -> String? in
        guard let f = apSBPLLiteral(p) else { skipped.append(p); return nil }
        return f
    }
    if let r = rule("deny " + apJudgeLockOps.joined(separator: " "), locks) { lines.append(";; 막은 곳을 품은 폴더(쓰기 범위 안, 그 경로만)는 만들거나 이름을 바꾸거나 옮기거나 지우지 못하게"); lines.append(r) }
    lines.append(";; 하네스 자리는 깊이와 상관없이 어디서든(.claude 폴더와 그 안, CLAUDE.md·CLAUDE.local.md·.mcp.json, 대소문자 모두)")
    lines.append(rule("deny file-write*", apJudgeHarnessPatterns.map { "(regex #\"" + $0 + "\")" })!)
    if let r = rule("allow file-write*", filters([s.evidence])) { lines.append(";; 이번 증거 폴더(뒤 규칙이 이긴다)"); lines.append(r) }
    if let r = rule("deny file-read*", filters(s.denyRead)) { lines.append(";; 읽기 금지(키체인·엔진 전용 자리·올릴 글 등)"); lines.append(r) }
    lines.append("(deny network*)")
    switch s.network {
    case .none:
        lines.insert(";; 네트워크: 없음(실행 network_allow·local_binding, 단위 check_ports 가 없음)", at: lines.count - 1)
    case .ports(let out, let bind):
        lines.insert(";; 네트워크: localhost 의 정한 포트만(나가기 \(out.map(String.init).joined(separator: ",")), 묶기·받기 \(bind.isEmpty ? "없음" : bind.map(String.init).joined(separator: ",")))", at: lines.count - 1)
        if !out.isEmpty { lines.append("(allow network-outbound\n  " + out.map { "(remote ip \"localhost:\($0)\")" }.joined(separator: "\n  ") + ")") }
        if !bind.isEmpty { lines.append("(allow network-bind network-inbound\n  " + bind.map { "(local ip \"localhost:\($0)\")" }.joined(separator: "\n  ") + ")") }
    case .allLocal:
        lines.insert(";; 네트워크: localhost 모두(실행 local_binding: true)", at: lines.count - 1)
        lines.append("(allow network-outbound (remote ip \"localhost:*\"))")
        lines.append("(allow network-bind network-inbound (local ip \"localhost:*\"))")
    }
    let socks = filters(s.socketDirs)
    if !socks.isEmpty {
        lines.append(";; unix socket: 판정 임시 폴더·증거 폴더 안만(브라우저의 SingletonSocket 등)")
        lines.append("(allow network-bind network-outbound network-inbound\n  " + socks.map { "(local unix-socket " + $0 + ")" }.joined(separator: "\n  ")
                     + "\n  " + socks.map { "(remote unix-socket " + $0 + ")" }.joined(separator: "\n  ") + ")")
    }
    let exact = s.unixSockets.filter { $0.hasPrefix("/") && !$0.contains("\"") }
    skipped += s.unixSockets.filter { !exact.contains($0) }
    if !exact.isEmpty {
        lines.append(";; 사람이 정한 unix socket(check_unix_sockets)")
        lines.append("(allow network-outbound\n  " + exact.map { "(remote unix-socket (path-literal " + sbString($0) + "))" }.joined(separator: "\n  ") + ")")
    }
    return (lines.joined(separator: "\n") + "\n", skipped)
}

// 출발 전 status 와 증거 요약에 쓰는 한 줄
public func apJudgeNetText(_ n: APJudgeNet) -> String {
    switch n {
    case .none: return "없음"
    case .ports(let out, let bind):
        return "localhost 포트 " + out.map(String.init).joined(separator: ",") + (bind.isEmpty ? "" : "(판정이 띄우는 포트 " + bind.map(String.init).joined(separator: ",") + ")")
    case .allLocal: return "localhost 모두(local_binding)"
    }
}

public func apJudgeSandboxNote(on: Bool, network: APJudgeNet = .none) -> String {
    on ? "판정은 샌드박스 안에서 돕니다(쓰기: 작업 폴더·쓰기 범위·이번 증거 폴더·판정 임시 폴더, 네트워크: \(apJudgeNetText(network)), 앱 열기·AppleEvent·키체인·자율주행 뿌리·~/.claude 막음)"
       : "판정은 샌드박스 밖에서 돕니다(check_sandbox: false, 사람이 정함). 판정이 부르는 모델이 쓴 코드도 밖에서 돕니다"
}
