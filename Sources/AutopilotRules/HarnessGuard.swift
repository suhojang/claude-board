// 자율주행 규칙(AutopilotRules) — 모델 세션을 띄우기 전의 하네스 다시 재기(3.4.1 핫픽스, 판정 샌드박스 쓰기 범위 좁힘의 겹 하나).
// 엔진은 출발 때 하네스 지문(엔진 전용 폴더 harness/manifest.json: 폴더·경로·지문)을 남기고 끝 정리(wrapUp)에서만 다시 쟀다. 그 사이 하네스
// (.claude/settings*.json 같은, 다음 claude 세션이 읽는 자리)가 바뀌면 같은 실행의 다음 단위나 다시 맡기는 세션이 그 설정으로 뜬다.
// 그래서 단위를 시작하거나 다시 맡기기 전마다 다시 재어 기준과 다르면 띄우지 않고 일시정지한다(엔진 runUnit). 기준은 출발 때 지문이고,
// 터미널로 이어받았다가 사람이 하네스 바뀜을 받아들이고 돌려주면(돌려주기 카드) 그때 지문이 새 기준이다.
// 파일 읽기는 포트(APHarnessFiles)로만 — 진짜 어댑터는 엔진 EngineHarnessFiles(scanHarness), 가짜는 Tests/AutopilotRulesTests/HarnessGuardTests
import Foundation

// 하네스 파일 하나의 지문(엔진 scanHarness 한 줄: 폴더·폴더 안 경로·sha256 또는 종류)
public struct APHarnessMark: Equatable, Sendable {
    public let folder: String
    public let path: String
    public let mark: String
    public init(folder: String, path: String, mark: String) { self.folder = folder; self.path = path; self.mark = mark }
}
public struct APHarnessDrift: Equatable, Sendable {
    public let path: String      // 폴더가 여럿이면 "<폴더 이름>/<경로>", 하나면 경로
    public let change: String    // changed·added·removed
    public init(path: String, change: String) { self.path = path; self.change = change }
}

public protocol APHarnessFiles {
    /// 폴더들의 지금 하네스 지문(출발 때와 같은 자리·같은 규칙)
    func scan(_ folders: [String]) -> [APHarnessMark]
}

// 견주는 열쇠는 폴더 전체 경로 + 경로(폴더 이름만 쓰면 끝 이름이 같은 두 폴더가 겹쳐 한쪽 바뀜이 가려진다). 줄인 이름은 보일 글에만
private struct HKey: Hashable, Comparable {
    let folder: String, path: String
    static func < (a: HKey, b: HKey) -> Bool { (a.folder, a.path) < (b.folder, b.path) }
}
private func hmap(_ ms: [APHarnessMark]) -> [HKey: String] {
    var out: [HKey: String] = [:]
    for m in ms { out[HKey(folder: m.folder, path: m.path)] = m.mark }
    return out
}

// 기준과 지금의 차이(폴더·경로 차례)
public func apHarnessDrift(base: [APHarnessMark], now: [APHarnessMark]) -> [APHarnessDrift] {
    let many = Set(base.map(\.folder) + now.map(\.folder)).count > 1
    func shown(_ k: HKey) -> String { many ? (k.folder as NSString).lastPathComponent + "/" + k.path : k.path }
    let before = hmap(base), after = hmap(now)
    var out: [APHarnessDrift] = []
    for k in Set(before.keys).union(after.keys).sorted() {
        switch (before[k], after[k]) {
        case let (b?, a?) where a != b: out.append(APHarnessDrift(path: shown(k), change: "changed"))
        case (_?, nil): out.append(APHarnessDrift(path: shown(k), change: "removed"))
        case (nil, _?): out.append(APHarnessDrift(path: shown(k), change: "added"))
        default: break
        }
    }
    return out
}

// 돌려받을 때의 새 기준: 이어받을 때 기준과 같았고(그 앞에 바뀌지 않음) 이어받은 동안 바뀐 것만 지금 지문으로 바꾼다 — 돌려주기 카드가 묻고
// 사람이 받아들인 것이 바로 그것이다. 이어받기 전에 이미 기준과 달랐던 것은 기준을 그대로 두어 다음 모델 세션 앞에서 다시 일시정지한다.
// mark 는 이어받기 표지의 하네스(markKey 꼴 열쇠 → 지문). 열쇠가 겹쳐 엉뚱한 값과 견주게 되면 같지 않아 기준을 그대로 둔다(닫힌 쪽)
public func apHarnessRebase(base: [APHarnessMark], mark: [String: String], now: [APHarnessMark], markKey: (APHarnessMark) -> String) -> [APHarnessMark] {
    let before = hmap(base), after = hmap(now)
    var out: [APHarnessMark] = []
    for k in Set(before.keys).union(after.keys).sorted() {
        let probe = APHarnessMark(folder: k.folder, path: k.path, mark: "")
        let keep = before[k] == mark[markKey(probe)] ? after[k] : before[k]
        if let v = keep { out.append(APHarnessMark(folder: k.folder, path: k.path, mark: v)) }
    }
    return out
}

// 단위 작업 폴더 사슬(3.4.1): claude 는 작업 폴더와 그 위 폴더들의 하네스(.claude·CLAUDE.md 등)를 읽으므로, 단위마다 작업 폴더에서 그 하네스 폴더
// (저장소 뿌리)까지의 폴더들은 깊이 상한(엔진 훑기 4단)과 상관없이 하네스 지문과 쓰기 금지에 늘 넣는다. rel 은 하네스 폴더 안 상대 경로(뿌리는 "")
public struct APHarnessChainDir: Equatable, Hashable, Sendable {
    public let folder: String
    public let rel: String
    public var path: String { rel.isEmpty ? folder : folder + "/" + rel }
    public init(folder: String, rel: String) { self.folder = folder; self.rel = rel }
}
public func apHarnessChainDirs(cwds: [String], folders: [String]) -> [APHarnessChainDir] {
    func trim(_ p: String) -> String { var x = p; while x.count > 1, x.hasSuffix("/") { x.removeLast() }; return x }
    let fs = folders.map(trim)
    var out: [APHarnessChainDir] = [], seen = Set<APHarnessChainDir>()
    for c in cwds.map(trim) {
        // 그 작업 폴더를 품은 가장 깊은 하네스 폴더(밖이면 넣지 않는다 — 엔진은 그 작업 폴더 자체를 하네스 폴더로 둔다)
        guard let f = fs.filter({ c == $0 || c.hasPrefix($0 + "/") }).max(by: { $0.count < $1.count }) else { continue }
        let parts = c == f ? [] : c.dropFirst(f.count + 1).split(separator: "/").map(String.init)
        for i in 0...parts.count {
            let d = APHarnessChainDir(folder: f, rel: parts.prefix(i).joined(separator: "/"))
            if seen.insert(d).inserted { out.append(d) }
        }
    }
    return out
}

// 하네스 이름인가(엔진 훑기·사슬): APFS 는 대소문자를 가리지 않아 `.Claude`·`claude.MD` 도 claude 가 읽는 그 자리다 — 접은 꼴(apPathKey)로 본다
public enum APHarnessName: Equatable, Sendable { case claudeDir, file }
public func apHarnessName(_ name: String) -> APHarnessName? {
    switch apPathKey(name) {
    case ".claude": return .claudeDir
    case "claude.md", "claude.local.md", ".mcp.json": return .file
    default: return nil
    }
}

// 사슬을 manifest.json 에 남기는 꼴 — 출발 때 한 번 실제 경로로 푼 것을 그대로 쓴다(재는 때마다 다시 풀면, 사슬 폴더가 바로 가기로 바뀐 뒤
// 작업 폴더가 하네스 폴더 밖으로 풀려 사슬이 통째로 빠진다)
public func apHarnessChainsJSON(_ cs: [APHarnessChainDir]) -> [[String: String]] { cs.map { ["folder": $0.folder, "rel": $0.rel] } }
public func apHarnessChainsParse(_ v: Any?) -> [APHarnessChainDir]? {
    guard let a = v as? [[String: Any]] else { return nil }
    return a.compactMap { o in
        guard let f = o["folder"] as? String, let r = o["rel"] as? String, f.hasPrefix("/"),
              !r.split(separator: "/", omittingEmptySubsequences: false).contains(where: { $0 == ".." || $0 == "." }) || r.isEmpty else { return nil }
        return APHarnessChainDir(folder: f, rel: r)
    }
}

// 이어받기 표지의 하네스 열쇠(폴더가 여럿이면 끝 이름 + 경로)로 폴더를 가릴 수 없는가 — 그러면 돌려받을 때 기준을 바꾸지 않는다(닫힌 쪽)
public func apHarnessMarkKeysAmbiguous(_ folders: [String]) -> Bool {
    Set(folders.map { ($0 as NSString).lastPathComponent }).count != folders.count
}

// 유스케이스: 모델 세션을 띄워도 되는가. 기준이 없으면(출발 때 지문이 없는 옛 실행) 보지 않는다. 바뀌었으면 일시정지 까닭 글.
// sessionOpen: 이 단위의 모델 세션이 이미 열렸는가 — 새 단위 앞(세션 전)이면 이어받을 세션이 없어(규칙 apTakeoverBlock) 글이 재개부터 하는 길을 알린다
// 기준과 다른 하네스를 보일 글(앞 셋과 나머지 수). 같으면 nil
private func apHarnessShown(base: [APHarnessMark]?, folders: [String], files: APHarnessFiles) -> String? {
    guard let base, !folders.isEmpty else { return nil }
    let d = apHarnessDrift(base: base, now: files.scan(folders))
    guard !d.isEmpty else { return nil }
    let word = ["changed": "바뀜", "added": "새로 생김", "removed": "없어짐"]
    return d.prefix(3).map { "\($0.path) \(word[$0.change] ?? $0.change)" }.joined(separator: ", ") + (d.count > 3 ? " 외 \(d.count - 3)곳" : "")
}
public func apHarnessGuard(base: [APHarnessMark]?, folders: [String], files: APHarnessFiles, sessionOpen: Bool = true) -> String? {
    guard let shown = apHarnessShown(base: base, folders: folders, files: files) else { return nil }
    let head = "보안: 하네스가 출발 때와 달라(\(shown)) 다음 모델 세션을 띄우지 않고 일시정지했습니다. 출발 때 사본(엔진 전용 폴더의 harness)과 견줘 되돌린 뒤 재개하거나, "
    guard sessionOpen else {
        return head + "바꾼 하네스로 이어 가려면 이 단위는 아직 모델 세션이 열리지 않아 지금은 터미널로 이어받을 수 없으니, 되돌린 뒤 재개하고 모델 세션이 열리면 "
            + "터미널로 이어받아 그 안에서 다시 바꾸고 돌려주기에서 하네스 바뀜을 그대로 둡니다(이어받은 동안 바꾼 것만 새 기준이 됩니다). 이 실행을 멈추고 바꾼 하네스로 새로 출발해도 됩니다."
    }
    return head + "바꾼 하네스로 이어 가려면 되돌린 뒤 터미널로 이어받아 그 안에서 다시 바꾸고, 돌려주기에서 하네스 바뀜을 그대로 둡니다(이어받은 동안 바꾼 것만 새 기준이 됩니다)."
}

// 터미널로 이어받아도 되는가(3.4.1): 보드 탭의 claude --resume 은 자율주행 샌드박스 없이 사람 권한으로 그 하네스(hook 등)를 읽는다. 기준(apHarnessGuard 와
// 같은 것: 돌려받을 때 받아들인 것, 없으면 출발 때)과 다르면 이어받지 않고 까닭 글. 이어받은 동안 사람이 바꾼 것은 돌려주기 카드가 묻는다(여기서 보지 않음)
public func apHarnessTakeoverGuard(base: [APHarnessMark]?, folders: [String], files: APHarnessFiles) -> String? {
    guard let shown = apHarnessShown(base: base, folders: folders, files: files) else { return nil }
    return "보안: 하네스가 출발 때와 달라(\(shown)) 이어받지 않습니다. 보드 탭의 claude 는 자율주행 샌드박스 없이 그 설정을 읽습니다. "
        + "출발 때 사본(엔진 전용 폴더의 harness)과 견줘 되돌린 뒤 다시 이어받으세요."
}
