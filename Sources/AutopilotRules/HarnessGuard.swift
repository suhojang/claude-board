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

// 기준과 지금의 차이(경로 차례)
public func apHarnessDrift(base: [APHarnessMark], now: [APHarnessMark]) -> [APHarnessDrift] {
    let many = Set(base.map(\.folder) + now.map(\.folder)).count > 1
    func key(_ m: APHarnessMark) -> String { many ? (m.folder as NSString).lastPathComponent + "/" + m.path : m.path }
    var before: [String: String] = [:], after: [String: String] = [:]
    for m in base { before[key(m)] = m.mark }
    for m in now { after[key(m)] = m.mark }
    var out: [APHarnessDrift] = []
    for k in Set(before.keys).union(after.keys).sorted() {
        switch (before[k], after[k]) {
        case let (b?, a?) where a != b: out.append(APHarnessDrift(path: k, change: "changed"))
        case (_?, nil): out.append(APHarnessDrift(path: k, change: "removed"))
        case (nil, _?): out.append(APHarnessDrift(path: k, change: "added"))
        default: break
        }
    }
    return out
}

// 유스케이스: 모델 세션을 띄워도 되는가. 기준이 없으면(출발 때 지문이 없는 옛 실행) 보지 않는다. 바뀌었으면 일시정지 까닭 글
public func apHarnessGuard(base: [APHarnessMark]?, folders: [String], files: APHarnessFiles) -> String? {
    guard let base, !folders.isEmpty else { return nil }
    let d = apHarnessDrift(base: base, now: files.scan(folders))
    guard !d.isEmpty else { return nil }
    let word = ["changed": "바뀜", "added": "새로 생김", "removed": "없어짐"]
    let shown = d.prefix(3).map { "\($0.path) \(word[$0.change] ?? $0.change)" }.joined(separator: ", ") + (d.count > 3 ? " 외 \(d.count - 3)곳" : "")
    return "보안: 하네스가 출발 때와 달라(\(shown)) 다음 모델 세션을 띄우지 않고 일시정지했습니다. 출발 때 사본(엔진 전용 폴더의 harness)과 견줘 되돌린 뒤 재개하거나, "
        + "바꾼 하네스로 이어 가려면 터미널로 이어받은 뒤 돌려주기에서 하네스 바뀜을 그대로 둡니다."
}
