// 엔진 다시 띄우기 규칙(Sources/AutopilotRules/Revive.swift) 시험 — 2026-12-07 화면 다시 짜기 2차 디버거 2 고침.
// 가짜 바깥(APReviveWorld)의 표: run.json·고정 사본·고정 설정 해시·남은 plist·launchd·엔진 잠금을 줄마다 바꾸고, 올렸는지(bootstrap 을 불렀는지)와
// 결과(revived·running·refused)·까닭 낱말을 본다. LaunchAgent 꼴(apLaunchJob)은 엔진 start 에서 옮긴 값 그대로인지 줄로 고정한다
import Foundation
import Testing
import AutopilotRules

private let home = "/Users/toy"
private let roots = (installed: home + "/Library/Application Support/Claude Board/autopilot", dev: home + "/Library/Application Support/Claude Board Dev/autopilot")
private let devDir = roots.dev + "/runs/zz-ap-1"
private let instDir = roots.installed + "/runs/zz-ap-2"
private let sha = "ab12"

// 가짜 바깥 — 줄마다 바꾸는 값과, 부른 기록(bootstrap 한 plist)
private final class FakeRevive: APReviveWorld, @unchecked Sendable {
    var run: [String: Any]?
    var hash: String? = sha
    var engine = true
    var plist: APPlistRead = .missing
    var loaded = false
    var holds = false
    var boot: (code: Int32, out: String) = (0, "")
    var up = true
    var claim: APClaimResult = .ok(cleared: [])
    var stop = false
    var booted: [String] = []
    init(run: [String: Any]?) { self.run = run }
    func runFile(_ dir: String) -> [String: Any]? { run }
    func frozenHash(_ dir: String) -> String? { hash }
    func engineFile(_ path: String) -> Bool { engine }
    func readPlist(_ path: String) -> APPlistRead { plist }
    func jobLoaded(_ label: String) -> Bool { loaded }
    func engineHolds(_ dir: String) -> Bool { holds }
    func bootstrap(_ plist: String) -> (code: Int32, out: String) { booted.append(plist); return boot }
    func waitEngine(_ dir: String) -> Bool { up }
    func claimCheck(_ dir: String) -> APClaimResult { claim }
    func stopAsked(_ dir: String) -> Bool { stop }
}

private func runJSON(_ dir: String, state: String = "running", dev: Bool = true, label: String? = nil) -> [String: Any] {
    let id = (dir as NSString).lastPathComponent
    return ["state": state, "dev": dev, "launchd_label": label ?? apLaunchLabel(id: id, dev: dev), "engine_pid": 4242]
}
// 출발 때 꼴 그대로의 plist(plist 로 읽은 꼴처럼 NSNumber·NSArray)
private func goodJob(_ dir: String, dev: Bool = true, hash: String = sha) -> [String: Any] {
    let id = (dir as NSString).lastPathComponent
    let j = apLaunchJob(label: apLaunchLabel(id: id, dev: dev), pinned: dir + "/pinned/claude-autopilot", dir: dir, sha: hash)
    let d = try! PropertyListSerialization.data(fromPropertyList: j, format: .xml, options: 0)
    return try! PropertyListSerialization.propertyList(from: d, format: nil) as! [String: Any]
}

struct ReviveRow: Row {
    let note: String
    let dir: String
    let flagDev: Bool
    let setup: @Sendable (FakeReviveBox) -> Void
    let outcome: APReviveOutcome
    let has: String          // 까닭(why)에 들어 있어야 할 낱말
    let booted: Bool         // bootstrap 을 불렀나
}
// 클로저가 가짜를 고치게 감싼다(표 줄이 Sendable 이게)
final class FakeReviveBox: @unchecked Sendable {
    fileprivate let f: FakeRevive
    fileprivate init(_ f: FakeRevive) { self.f = f }
}

private let reviveRows: [ReviveRow] = [
    .init(note: "꺼진 시험 빌드 실행: 남은 plist 가 출발 때 꼴이면 올린다", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)) }, outcome: .revived, has: "다시 띄웠습니다", booted: true),
    .init(note: "꺼진 설치판 실행도 같은 길(이름 접두 com.claude.board)", dir: instDir, flagDev: false,
          setup: { $0.f.run = runJSON(instDir, dev: false); $0.f.plist = .found(goodJob(instDir, dev: false)) }, outcome: .revived, has: "다시 띄웠습니다", booted: true),
    .init(note: "일시정지한 실행도 올린다(다시 뜬 엔진은 일시정지 그대로 쉰다)", dir: devDir, flagDev: true,
          setup: { $0.f.run = runJSON(devDir, state: "paused"); $0.f.plist = .found(goodJob(devDir)) }, outcome: .revived, has: "다시 띄웠습니다", booted: true),
    .init(note: "이어받은 실행도 올린다(다시 뜬 엔진은 돌려주기를 기다린다)", dir: devDir, flagDev: true,
          setup: { $0.f.run = runJSON(devDir, state: "taken_over"); $0.f.plist = .found(goodJob(devDir)) }, outcome: .revived, has: "다시 띄웠습니다", booted: true),
    .init(note: "올렸지만 엔진이 아직 잠금을 쥐지 않음", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.up = false }, outcome: .revived, has: "곧 떠서", booted: true),
    .init(note: "run.json 을 읽지 못함", dir: devDir, flagDev: true, setup: { $0.f.run = nil }, outcome: .refused, has: "run.json", booted: false),
    .init(note: "출발하지 않은 실행", dir: devDir, flagDev: true, setup: { $0.f.run = ["dev": true] }, outcome: .refused, has: "출발하지 않은", booted: false),
    .init(note: "끝난 실행은 다시 띄우지 않는다(사람이 중단한 실행 포함)", dir: devDir, flagDev: true,
          setup: { $0.f.run = runJSON(devDir, state: "stopped"); $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "끝난 실행", booted: false),
    .init(note: "오류로 끝난 실행도", dir: devDir, flagDev: true,
          setup: { $0.f.run = runJSON(devDir, state: "error"); $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "끝난 실행", booted: false),
    .init(note: "설치판이 시험 빌드 실행을 올리지 않는다", dir: devDir, flagDev: false,
          setup: { $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "시험 빌드(--dev)로 출발한", booted: false),
    .init(note: "시험 빌드가 설치판 실행을 올리지 않는다", dir: instDir, flagDev: true,
          setup: { $0.f.run = runJSON(instDir, dev: false); $0.f.plist = .found(goodJob(instDir, dev: false)) }, outcome: .refused, has: "설치판으로 출발한", booted: false),
    .init(note: "자율주행 뿌리 밖 폴더는 거절", dir: "/tmp/zz-ap-1", flagDev: true,
          setup: { $0.f.plist = .found(goodJob("/tmp/zz-ap-1")) }, outcome: .refused, has: "뿌리의 실행 폴더가 아닙니다", booted: false),
    .init(note: "시험 빌드 실행인데 설치판 뿌리에 있으면 거절", dir: roots.installed + "/runs/zz-ap-1", flagDev: true,
          setup: { $0.f.run = runJSON(roots.installed + "/runs/zz-ap-1") }, outcome: .refused, has: "뿌리의 실행 폴더가 아닙니다", booted: false),
    .init(note: "run.json 의 LaunchAgent 이름이 다름", dir: devDir, flagDev: true,
          setup: { $0.f.run = runJSON(devDir, label: "com.claude.board.dev.autopilot.other"); $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "이 실행 것", booted: false),
    .init(note: "엔진이 이미 돌면 할 일 없음", dir: devDir, flagDev: true,
          setup: { $0.f.holds = true; $0.f.loaded = true; $0.f.plist = .found(goodJob(devDir)) }, outcome: .running, has: "이미 돌고", booted: false),
    .init(note: "실려 있으면 launchd 가 곧 다시 띄운다(올리지 않음)", dir: devDir, flagDev: true,
          setup: { $0.f.loaded = true; $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "이미 launchd 에 실려", booted: false),
    .init(note: "고정 엔진이 없음", dir: devDir, flagDev: true,
          setup: { $0.f.engine = false; $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "고정 엔진", booted: false),
    .init(note: "고정 설정을 읽지 못함", dir: devDir, flagDev: true,
          setup: { $0.f.hash = nil; $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "고정 설정", booted: false),
    .init(note: "plist 가 없음(제거 도구·사람이 지움)", dir: devDir, flagDev: true, setup: { $0.f.plist = .missing }, outcome: .refused, has: "LaunchAgent 파일이 없습니다", booted: false),
    .init(note: "plist 를 믿고 읽을 수 없음(바로 가기 등)", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .unreadable("바로 가기") }, outcome: .refused, has: "바로 가기", booted: false),
    .init(note: "고정 설정이 출발 뒤 바뀌어 해시가 다름", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir, hash: "old0")) }, outcome: .refused, has: "고정 설정 해시", booted: false),
    .init(note: "프로그램이 이 실행의 고정 사본이 아님", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["ProgramArguments"] = ["/tmp/evil", "run", devDir, sha]; $0.f.plist = .found(j) }, outcome: .refused, has: "프로그램", booted: false),
    .init(note: "실행 폴더 인자가 다름", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["ProgramArguments"] = [devDir + "/pinned/claude-autopilot", "run", "/tmp/x", sha]; $0.f.plist = .found(j) }, outcome: .refused, has: "실행 폴더", booted: false),
    .init(note: "출발 때 꼴에 없는 칸(환경 변수)을 더한 plist", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["EnvironmentVariables"] = ["DYLD_INSERT_LIBRARIES": "/tmp/x.dylib"]; $0.f.plist = .found(j) }, outcome: .refused, has: "EnvironmentVariables", booted: false),
    .init(note: "다시 띄우기 꼴을 바꾼 plist(KeepAlive)", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["KeepAlive"] = true; $0.f.plist = .found(j) }, outcome: .refused, has: "KeepAlive", booted: false),
    // 2차 최종 검토 G1: 엔진이 꺼진 동안 다른 출발이 같은 경로를 잡았으면(명령줄 start) 올리지 않는다
    .init(note: "G1: 같은 경로를 다른 살아 있는 실행이 쥐었으면 올리지 않음", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.claim = .busy(run: "zz-ap-b", path: home + "/w/toy", mine: home + "/w/toy") },
          outcome: .refused, has: "같은 경로에서 다른 자율주행이 돌고 있어(zz-ap-b, ~/w/toy)", booted: false),
    .init(note: "G1: 남은 자리만 있으면(치울 수 있는 자리) 그대로 올림 — 다시 뜬 엔진이 자리를 다시 잡는다", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.claim = .ok(cleared: ["zz-ap-dead"]) }, outcome: .revived, has: "다시 띄웠습니다", booted: true),
    // 2차 최종 검토 2 N2: 같은 경로를 다른 실행이 쥐었어도 남은 중단 요청이 있으면 올린다 — 다시 뜬 엔진이 작업 트리를 건드리지 않고 끝낸다
    .init(note: "N2: 같은 경로를 다른 살아 있는 실행이 쥐었어도 남은 중단 요청이 있으면 올림(엔진이 중단을 받아 끝냄)", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.claim = .busy(run: "zz-ap-b", path: home + "/w/toy", mine: home + "/w/toy"); $0.f.stop = true },
          outcome: .revived, has: "남은 중단 요청을 먼저 받아 실행을 끝냅니다", booted: true),
    // 2차 디버거 다시 재현 N3: 중단만 하는 엔진을 올릴 때 다른 실행 때문에 작업 폴더를 건드리지 않는다고 적는다(디버거 빌드는 이 갈래 앞이라 거절됨)
    .init(note: "N3: 같은 경로를 다른 실행이 쥐었고 남은 중단 요청 → 올리고 그 실행과 작업 폴더를 건드리지 않음을 적음", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.claim = .busy(run: "zz-dbg-same", path: home + "/w/toy", mine: home + "/w/toy"); $0.f.stop = true; $0.f.up = false },
          outcome: .revived, has: "같은 경로에서 다른 자율주행이 돌고 있어(zz-dbg-same, ~/w/toy) 작업 폴더는 건드리지 않고", booted: true),
    .init(note: "N3: 남은 중단 요청이 있고 같은 경로가 비었으면 그 글은 없음", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.stop = true }, outcome: .revived, has: "남은 중단 요청을 먼저 받아 실행을 끝냅니다.", booted: true),
    .init(note: "N2: 남은 중단 요청이 있고 엔진이 아직 잠금을 쥐지 않음", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.stop = true; $0.f.up = false }, outcome: .revived, has: "곧 떠서 남은 중단 요청을 받아", booted: true),
    .init(note: "N2: 다시 띄운 글은 잇는다고 장담하지 않음(자리를 잡지 못하면 일시정지로 둠)", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)) }, outcome: .revived, has: "잡지 못하면 일시정지로 두고 까닭을 남깁니다", booted: true),
    // 2차 최종 검토 revive ⑥: 빠진 반례
    .init(note: "⑥ Program 칸을 더한 plist(launchd 는 ProgramArguments[0] 보다 Program 을 먼저 씀)", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["Program"] = "/tmp/evil"; $0.f.plist = .found(j) }, outcome: .refused, has: "Program 칸", booted: false),
    .init(note: "⑥ plist 안 Label 만 다름(파일 이름은 이 실행 것)", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["Label"] = "com.claude.board.dev.autopilot.other"; $0.f.plist = .found(j) }, outcome: .refused, has: "Label 칸", booted: false),
    .init(note: "⑥ 출발 때 꼴의 칸이 빠진 plist(기록 자리)", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["StandardOutPath"] = nil; $0.f.plist = .found(j) }, outcome: .refused, has: "StandardOutPath 칸", booted: false),
    .init(note: "⑥ 실행 인자 수가 다름(끝에 인자를 더함)", dir: devDir, flagDev: true,
          setup: { var j = goodJob(devDir); j["ProgramArguments"] = [devDir + "/pinned/claude-autopilot", "run", devDir, sha, "--x"]; $0.f.plist = .found(j) },
          outcome: .refused, has: "실행 인자 수", booted: false),
    .init(note: "⑥ 실행 id 꼴이 아님(뿌리 아래여도)", dir: roots.dev + "/runs/zz;ap", flagDev: true,
          setup: { $0.f.plist = .found(goodJob(roots.dev + "/runs/zz;ap")) }, outcome: .refused, has: "뿌리의 실행 폴더가 아닙니다", booted: false),
    .init(note: "⑥ 손으로 띄운 엔진(잠금은 쥐었고 LaunchAgent 는 실리지 않음) → 이미 돎, 올리지 않음", dir: devDir, flagDev: true,
          setup: { $0.f.holds = true; $0.f.loaded = false; $0.f.plist = .found(goodJob(devDir)) }, outcome: .running, has: "이미 돌고", booted: false),
    .init(note: "③ 출발하는 중(starting — 출발 명령이 LaunchAgent 를 올리는 사이)은 올리지 않음", dir: devDir, flagDev: true,
          setup: { $0.f.run = runJSON(devDir, state: "starting"); $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "출발하는 중", booted: false),
    .init(note: "③ 엔진이 한 번도 뜨지 않은 실행(engine_pid 없음)은 올리지 않음", dir: devDir, flagDev: true,
          setup: { var r = runJSON(devDir); r["engine_pid"] = nil; $0.f.run = r; $0.f.plist = .found(goodJob(devDir)) }, outcome: .refused, has: "엔진 pid 기록 없음", booted: false),
    .init(note: "bootstrap 실패는 까닭과 함께 거절", dir: devDir, flagDev: true,
          setup: { $0.f.plist = .found(goodJob(devDir)); $0.f.boot = (5, "Bootstrap failed: 5: Input/output error\n") }, outcome: .refused, has: "코드 5: Bootstrap failed", booted: true),
]

@Suite("자율주행 엔진 다시 띄우기") struct ReviveTests {
    @Test("다시 띄울지와 까닭", arguments: reviveRows)
    func revive(_ r: ReviveRow) {
        let id = (r.dir as NSString).lastPathComponent
        let f = FakeRevive(run: runJSON(r.dir, dev: !r.dir.hasPrefix(roots.installed)))   // 줄의 setup 이 바꾸지 않으면 그 뿌리의 판
        r.setup(FakeReviveBox(f))
        let x = apRevive(dir: r.dir, flagDev: r.flagDev, roots: roots, home: home, world: f)
        #expect(x.outcome == r.outcome)
        #expect(x.why.contains(r.has), "\(x.why)")
        #expect(!f.booted.isEmpty == r.booted)
        if r.booted { #expect(f.booted == [apLaunchPlist(label: apLaunchLabel(id: id, dev: r.flagDev), home: home)]) }
        // 보드에서 더 할 수 없는 거절(plist·고정 사본·고정 설정이 없거나 다름)은 손으로 plist 를 고치지 말라는 고칠 길
        let manual = ["이 실행 것", "고정", "LaunchAgent 파일", "바로 가기", "프로그램", "EnvironmentVariables", "KeepAlive", "Program", "Label", "StandardOutPath", "실행 인자 수"]
            .contains(where: r.has.hasPrefix) || r.note == "실행 폴더 인자가 다름"
        #expect((x.fix?.contains("손으로") == true) == manual)
        #expect(x.manual == manual)   // 보드가 "⋯ 에서 중단" 안내를 바꾸는 표지(revive ⑤)
        #expect(!x.why.contains("—") && !(x.fix ?? "").contains("—"))   // 화면 글자에 긴 줄표를 쓰지 않는다
        if r.note.hasPrefix("N3: 남은 중단 요청이 있고 같은 경로가 비었으면") { #expect(!x.why.contains("작업 폴더는 건드리지 않고")) }
        // 같은 경로 거절은 중단으로 끝낼 길을 함께 알린다(N3 — 디버거 화면에서 거절 글만 남아 끝낼 길을 몰랐다)
        if x.outcome == .refused, x.why.contains("같은 경로에서 다른 자율주행") { #expect(x.fix?.contains("⋯ 에서 중단") == true) }
    }

    @Test("LaunchAgent 꼴은 엔진 start 의 값 그대로")
    func job() {
        #expect(apLaunchLabel(id: "r1", dev: false) == "com.claude.board.autopilot.r1")
        #expect(apLaunchLabel(id: "r1", dev: true) == "com.claude.board.dev.autopilot.r1")
        #expect(apLaunchPlist(label: "com.claude.board.autopilot.r1", home: "/Users/a") == "/Users/a/Library/LaunchAgents/com.claude.board.autopilot.r1.plist")
        let j = apLaunchJob(label: "L", pinned: "/r/pinned/claude-autopilot", dir: "/r", sha: "h")
        let d = try! JSONSerialization.data(withJSONObject: j, options: [.sortedKeys, .withoutEscapingSlashes])
        #expect(String(decoding: d, as: UTF8.self) ==
                #"{"KeepAlive":{"SuccessfulExit":false},"Label":"L","ProcessType":"Interactive","ProgramArguments":["/r/pinned/claude-autopilot","run","/r","h"],"RunAtLoad":true,"StandardErrorPath":"/r/engine.log","StandardOutPath":"/r/engine.log","ThrottleInterval":10,"WorkingDirectory":"/r"}"#)
        // plist 로 썼다 읽은 꼴(NSNumber)과도 같다고 본다
        #expect(apLaunchJobDiff(goodJob(devDir), apLaunchJob(label: apLaunchLabel(id: "zz-ap-1", dev: true), pinned: devDir + "/pinned/claude-autopilot", dir: devDir, sha: sha)) == nil)
    }
}
