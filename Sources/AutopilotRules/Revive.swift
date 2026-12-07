// 자율주행 규칙(AutopilotRules) — 엔진 다시 띄우기(revive, 2026-12-07 화면 다시 짜기 2차 디버거 2 고침).
// 실행 상태의 주인은 엔진 하나다(설계 1장 "죽으면 launchd 가 다시 띄우고 상태 파일에서 잇는다"). 엔진이 꺼진 실행(run.json 은 도는 상태인데
// 엔진이 없음 — 사람이 launchctl bootout 으로 내렸거나 launchd 에서 빠짐)은 보드가 run.json 을 고치지 않고, 그 실행 자기 LaunchAgent 를 다시 올려
// 엔진이 상태 파일에서 잇게 한다. 다시 뜬 엔진은 일을 잇기 전에 control.json(꺼진 동안 남은 중단·일시정지·멈추고 다시 출발)을 먼저 받는다(엔진 main).
// 일시정지·이어받은 실행은 다시 떠도 그 자리에서 쉰다(엔진 main 의 paused·taken_over 갈래) — "사람이 멈춘 실행은 다시 띄우지 않는다"와 부딪치지 않는다.
// 올리는 것은 그 실행이 출발 때 쓴 plist 뿐이다: 실려 있지 않고, 이름·고정 사본·실행 폴더·고정 설정 해시가 출발 때 꼴(apLaunchJob) 그대로일 때만.
// 바깥(파일·launchctl·잠금)은 포트 APReviveWorld 로만 부른다 — 진짜 어댑터는 엔진 EngineReviveWorld, 가짜는 Tests/AutopilotRulesTests 에만
import Foundation

// MARK: - LaunchAgent 꼴(엔진 start 에서 옮김, 같은 값 — start 와 revive 가 함께 쓴다)

// LaunchAgent 이름 — 설치판 com.claude.board, 시험 빌드(--dev 로 출발한 실행만) com.claude.board.dev
public func apLaunchLabel(id: String, dev: Bool) -> String { (dev ? "com.claude.board.dev" : "com.claude.board") + ".autopilot." + id }
public func apLaunchPlist(label: String, home: String) -> String { home + "/Library/LaunchAgents/\(label).plist" }
// 출발 때 쓰는 LaunchAgent 내용 — 고정 사본 pinned/claude-autopilot 을 run <실행 폴더> <고정 설정 해시> 로, 실행 폴더에서, 실리면 바로·비정상으로
// 끝나면 다시(10초 간격), 기록은 engine.log. ProcessType Interactive 는 빌드·시험을 터미널에서처럼 제 속도로 돌리려고(지정하지 않으면 가벼운 자원 제한)
public func apLaunchJob(label: String, pinned: String, dir: String, sha: String) -> [String: Any] {
    ["Label": label, "ProgramArguments": [pinned, "run", dir, sha], "WorkingDirectory": dir,
     "RunAtLoad": true, "KeepAlive": ["SuccessfulExit": false], "ThrottleInterval": 10,
     "ProcessType": "Interactive",
     "StandardOutPath": dir + "/engine.log", "StandardErrorPath": dir + "/engine.log"]
}

// 남은 plist 가 출발 때 꼴과 다른 첫 칸(같으면 nil) — 칸 이름 차례로 본다. 값은 plist 를 읽은 꼴(NSNumber·NSArray)과 견준다
public func apLaunchJobDiff(_ found: [String: Any], _ expected: [String: Any]) -> String? {
    for k in Set(found.keys).union(expected.keys).sorted() {
        guard let a = found[k], let b = expected[k] else { return k }
        if !NSDictionary(dictionary: [k: a]).isEqual(to: [k: b]) { return k }
    }
    return nil
}

// 다른 칸을 사람이 읽는 말로 — ProgramArguments 는 어느 자리가 다른지까지(프로그램·실행 폴더·고정 설정 해시)
func apLaunchDiffText(_ key: String, found: [String: Any], expected: [String: Any]) -> String {
    guard key == "ProgramArguments" else { return "\(key) 칸" }
    let a = found[key] as? [Any] ?? [], b = expected[key] as? [Any] ?? []
    guard a.count == b.count else { return "실행 인자 수" }
    let names = ["프로그램(이 실행의 고정 엔진이 아님)", "하위 명령", "실행 폴더", "고정 설정 해시(출발 뒤 고정 설정이 바뀌었을 수 있음)"]
    for i in a.indices where !NSArray(array: [a[i]]).isEqual(to: [b[i]]) { return names.indices.contains(i) ? names[i] : "실행 인자 \(i + 1)" }
    return "실행 인자"
}

// MARK: - 포트

// 남은 plist 를 읽은 결과
public enum APPlistRead {
    case missing                    // 파일이 없다
    case unreadable(String)         // 있지만 믿고 읽을 수 없다(바로 가기·다른 사용자 파일·plist 꼴이 아님 등, 까닭)
    case found([String: Any])
}

public protocol APReviveWorld {
    func runFile(_ dir: String) -> [String: Any]?           // 실행 폴더의 run.json
    func frozenHash(_ dir: String) -> String?                // pinned/frozen.json 의 sha256(읽지 못하면 nil)
    func engineFile(_ path: String) -> Bool                  // 고정 사본이 실행 파일인가(바로 가기는 아님)
    func readPlist(_ path: String) -> APPlistRead
    func jobLoaded(_ label: String) -> Bool                  // launchd 에 실렸는가(launchctl print)
    func engineHolds(_ dir: String) -> Bool                  // 실행 폴더 .engine.lock 을 다른 프로세스가 쥐었는가(그 실행의 엔진이 돈다)
    func bootstrap(_ plist: String) -> (code: Int32, out: String)   // launchctl bootstrap gui/<uid> <plist>
    func waitEngine(_ dir: String) -> Bool                   // 올린 뒤 엔진이 잠금을 쥘 때까지 잠깐 기다린다(떴으면 true)
    // 이 실행의 같은 경로 자리를 읽기만 하는 자리 표로 본다(규칙 apClaimPaths, 2차 최종 검토 G1) — 다른 살아 있는 실행이 쥐었으면 busy
    func claimCheck(_ dir: String) -> APClaimResult
    // 꺼진 동안 남은 중단 요청이 있는가(control.json 의 새 요청이 stop, 2차 최종 검토 2 N2) — 읽기만 한다(엔진이 받으며 지운다)
    func stopAsked(_ dir: String) -> Bool
}

// MARK: - 다시 띄우기

public enum APReviveOutcome: String, Sendable {
    case revived    // 다시 올렸다
    case running    // 엔진이 이미 돈다(할 일 없음)
    case refused    // 올리지 않았다(까닭과 고칠 길)
}
public struct APRevive: Equatable, Sendable {
    public let outcome: APReviveOutcome
    public let why: String          // 사람이 읽는 한 줄
    public let fix: String?         // 고칠 길(거절일 때)
    public var ok: Bool { outcome != .refused }
    // 보드에서 더 할 수 없는 거절(plist·고정 사본·고정 설정이 없거나 다름) — 보드의 중단도 엔진이 받아 정리하므로 이때는 보드에서 끝낼 수 없다(2차 최종 검토 revive ⑤)
    public var manual: Bool { fix == apReviveManual }
    public init(_ outcome: APReviveOutcome, _ why: String, fix: String? = nil) { self.outcome = outcome; self.why = why; self.fix = fix }
}

// 보드에서 더 할 수 없는 거절(plist·고정 사본·고정 설정이 없거나 다름)의 고칠 길 — 손으로 plist 를 만들어 올리지 않게(출발 때 꼴과 해시가 믿음의 바탕)
let apReviveManual = "보드에서는 이 실행의 엔진을 다시 띄울 수 없습니다. 실행 폴더의 engine.log 를 보고 사람이 확인합니다(LaunchAgent 파일을 손으로 만들거나 고쳐 올리지 않습니다)."

// 엔진 다시 띄우기 — dir 은 실제 경로로 푼 실행 폴더, flagDev 는 부른 쪽이 시험 빌드인가(--dev), roots 는 설치판·시험 빌드 자율주행 뿌리(실제 경로).
// 차례: run.json → 출발했고 끝나지 않은 실행 → 부른 쪽과 같은 판(설치판·시험 빌드) → 그 뿌리의 runs/<id> → run.json 의 LaunchAgent 이름이 이 실행 것 →
// 엔진이 이미 돌면 그대로 → 이미 실렸으면 거절(launchd 가 곧 다시 띄움) → 고정 사본·고정 설정 → 남은 plist 가 출발 때 꼴 그대로 → bootstrap
public func apRevive(dir: String, flagDev: Bool, roots: (installed: String, dev: String), home: String, world: APReviveWorld) -> APRevive {
    let id = (dir as NSString).lastPathComponent
    guard let run = world.runFile(dir) else { return APRevive(.refused, "run.json 을 읽지 못했습니다.", fix: "실행 폴더(\(dir))가 맞는지 봅니다.") }
    let state = run["state"] as? String ?? ""
    if state.isEmpty { return APRevive(.refused, "아직 출발하지 않은 실행입니다.") }
    if apRunEnded(state) { return APRevive(.refused, "이미 끝난 실행입니다(\(state)). 다시 띄우지 않습니다.") }
    // 출발 명령이 LaunchAgent 를 쓰고 올리는 사이(starting)이거나 엔진이 한 번도 뜨지 않은 실행(engine_pid 없음)은 올리지 않는다(2차 최종 검토 revive ③) —
    // 출발 명령이 bootstrap 에 실패하면 run.json 을 error 로 두는데, 그 사이에 올리면 엔진이 떠 버린다
    if state == "starting" {
        return APRevive(.refused, "출발하는 중인 실행입니다(출발 명령이 LaunchAgent 를 올리는 중). 다시 띄우지 않습니다.", fix: "1분이 지나도 출발하지 않으면 실행 폴더의 engine.log 를 봅니다.")
    }
    guard ((run["engine_pid"] as? NSNumber)?.intValue ?? 0) > 0 else {
        return APRevive(.refused, "엔진이 한 번도 뜨지 않은 실행입니다(엔진 pid 기록 없음). 다시 띄우지 않습니다.", fix: "실행 폴더의 engine.log 를 봅니다. 출발이 끝나지 않았으면 새로 출발합니다.")
    }
    let dev = run["dev"] as? Bool ?? false
    if dev != flagDev {
        return APRevive(.refused, dev ? "시험 빌드(--dev)로 출발한 실행입니다. 설치판에서는 다시 띄우지 않습니다." : "설치판으로 출발한 실행입니다. 시험 빌드(--dev)에서는 다시 띄우지 않습니다.",
                        fix: dev ? "시험 빌드 보드(또는 --dev)로 다시 띄웁니다." : "설치판 보드(--dev 없이)로 다시 띄웁니다.")
    }
    let root = dev ? roots.dev : roots.installed
    guard id.range(of: "^[A-Za-z0-9._-]+$", options: .regularExpression) != nil, dir == root + "/runs/" + id else {
        return APRevive(.refused, "자율주행 뿌리의 실행 폴더가 아닙니다(\(dir)).")
    }
    let label = apLaunchLabel(id: id, dev: dev)
    guard run["launchd_label"] as? String == label else {
        return APRevive(.refused, "run.json 의 LaunchAgent 이름이 이 실행 것(\(label))이 아닙니다.", fix: apReviveManual)
    }
    if world.engineHolds(dir) { return APRevive(.running, "엔진이 이미 돌고 있습니다.") }
    if world.jobLoaded(label) {
        return APRevive(.refused, "LaunchAgent 가 이미 launchd 에 실려 있습니다. launchd 가 엔진을 곧 다시 띄웁니다(10초 간격).",
                        fix: "1분이 지나도 꺼져 있으면 실행 폴더의 engine.log 를 봅니다.")
    }
    let pinned = dir + "/pinned/claude-autopilot"
    guard world.engineFile(pinned) else { return APRevive(.refused, "이 실행의 고정 엔진(pinned/claude-autopilot)이 없습니다.", fix: apReviveManual) }
    guard let sha = world.frozenHash(dir) else { return APRevive(.refused, "이 실행의 고정 설정(pinned/frozen.json)을 읽지 못했습니다.", fix: apReviveManual) }
    let plist = apLaunchPlist(label: label, home: home)
    switch world.readPlist(plist) {
    case .missing:
        return APRevive(.refused, "LaunchAgent 파일이 없습니다(\(label).plist). 제거 도구나 사람이 지운 것으로 보입니다.", fix: apReviveManual)
    case .unreadable(let w):
        return APRevive(.refused, "LaunchAgent 파일을 믿고 읽을 수 없습니다(\(w)).", fix: apReviveManual)
    case .found(let job):
        let want = apLaunchJob(label: label, pinned: pinned, dir: dir, sha: sha)
        if let k = apLaunchJobDiff(job, want) {
            return APRevive(.refused, "LaunchAgent 파일이 이 실행이 출발 때 쓴 것과 다릅니다(\(apLaunchDiffText(k, found: job, expected: want))). 그대로 올리지 않습니다.", fix: apReviveManual)
        }
    }
    // 같은 경로를 다른 살아 있는 실행이 쥐었으면 올리지 않는다(2차 최종 검토 G1) — 엔진이 꺼진 동안 다른 출발이 이 실행의 자리를 치우고 같은 경로에서 돌 수 있다.
    // 올리면 두 엔진이 같은 작업 트리에서 돈다(다시 뜬 엔진도 apReclaimPaths 로 물러나지만, 보드에서는 올리기 전에 까닭을 보인다).
    // 다만 남은 중단 요청이 있으면 올린다(2차 최종 검토 2 N2): 다시 뜬 엔진은 다시 잡기·물러나기 전에 중단을 받아 끝내고, 그 실행이 도는 동안은 작업 트리를
    // 건드리지 않는다(apEndTouch). 올리지 않으면 그 실행이 끝날 때까지 이 실행을 끝낼 길이 없다
    let stopAsked = world.stopAsked(dir)
    var busyWith: String?   // 같은 경로를 쥔 다른 살아 있는 실행(남은 중단이 있어 올릴 때 글에 적는다 — 2차 디버거 다시 재현 N3)
    if case .busy(let other, let path, _) = world.claimCheck(dir) {
        let shown = path.hasPrefix(home + "/") ? "~/" + path.dropFirst(home.count + 1) : Substring(path)
        guard stopAsked else {
            return APRevive(.refused, "같은 경로에서 다른 자율주행이 돌고 있어(\(other), \(shown)) 다시 띄우지 않았습니다. 같은 작업 트리에서 엔진 둘이 돌지 않게 합니다.",
                            fix: "그 실행이 끝난 뒤 다시 누릅니다. 이 실행을 끝내려면 ⋯ 에서 중단합니다(중단만 하는 엔진은 그 실행이 돌아도 띄웁니다).")
        }
        busyWith = "\(other), \(shown)"
    }
    let b = world.bootstrap(plist)
    guard b.code == 0 else {
        let out = b.out.trimmingCharacters(in: .whitespacesAndNewlines)
        return APRevive(.refused, "launchctl bootstrap 이 실패했습니다(코드 \(b.code)\(out.isEmpty ? "" : ": " + String(out.prefix(200)))).",
                        fix: "잠시 뒤 다시 누릅니다. 계속 실패하면 실행 폴더의 engine.log 를 봅니다.")
    }
    // 다시 뜬 엔진이 같은 경로 자리를 다시 잡지 못하면 일시정지로 두거나 물러난다(apReclaimPaths) — "잇습니다" 로 장담하지 않는다(2차 최종 검토 2 N2)
    if stopAsked {
        // 중단만 하는 엔진(N3): 일을 잇지 않고(claude·확인 방법을 띄우지 않음) 같은 경로 자리를 다른 실행에게서 뺏지 않으며, 그 실행이 돌면 작업 폴더를 건드리지
        // 않고(apEndTouch) 기록만 정리한다 — 엔진 main 의 apReviveStep 이 다시 잡기·물러나기보다 중단을 먼저 받는다
        let tail = busyWith.map { " 같은 경로에서 다른 자율주행이 돌고 있어(\($0)) 작업 폴더는 건드리지 않고(가지 되돌리기·남은 변경 보관 건너뜀) 기록만 정리합니다." } ?? ""
        return APRevive(.revived, (world.waitEngine(dir) ? "엔진을 다시 띄웠습니다. 남은 중단 요청을 먼저 받아 실행을 끝냅니다." : "launchd 에 다시 올렸습니다. 엔진이 곧 떠서 남은 중단 요청을 받아 실행을 끝냅니다.") + tail)
    }
    return world.waitEngine(dir)
        ? APRevive(.revived, "엔진을 다시 띄웠습니다. 꺼진 동안 남은 요청(중단·일시정지 등)을 먼저 받고, 같은 경로 자리를 다시 잡은 뒤 상태 파일에서 잇습니다(잡지 못하면 일시정지로 두고 까닭을 남깁니다).")
        : APRevive(.revived, "launchd 에 다시 올렸습니다. 엔진이 곧 떠서 같은 경로 자리를 다시 잡은 뒤 잇습니다(잡지 못하면 일시정지로 두고 까닭을 남깁니다).")
}
