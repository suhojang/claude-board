// 자율주행 규칙(AutopilotRules) — 합치기·버리기가 작업 트리를 다루기 전의 판정(3.4.1 핫픽스).
// ① 합치기 받는 가지 확인 보강: 받는 가지가 어느 작업 트리에 걸려 있으면 합치기는 그 자리의 커밋하지 않은 변경을 보고 그 자리에서 앞으로 감기를 한다.
//    그 자리에서 git 을 돌리기 전에 출발 준비와 같은 git 자리 확인(apPrepGitCheck)을 거치고, 그 자리가 이 저장소(같은 공통 git 폴더)의 작업 트리 뿌리인지 보고,
//    확인이 준 고정 env(pin)로만 돌린다. 지나지 못하거나 같은 가지가 작업 트리 둘 이상에 걸려 있으면 그 자리를 모름으로 둔다 —
//    보드는 합치기를 잠그고 까닭을 보이며, 엔진은 합치지 않는다(ref 만 옮기는 길로 돌아가지 않는다).
// ② 스토리 버리기의 작업 트리 보호: 따로 작업 트리 모드에서 엔진이 만든 작업 트리는 버리는 가지가 거기 걸려 있을 때만 작업 트리째 지운다.
//    다른 스토리·자율주행 가지가 걸려 있으면 그 쪽의 커밋하지 않은 변경이 함께 사라지므로 남긴다. 걸린 가지를 읽지 못하면 버리지 않는다.
// 파일 시스템·git 설정은 출발 준비 확인과 같은 포트(APPrepGitWorld)로만 본다 — 진짜 어댑터는 보드 APBoardPrepGit·엔진 EnginePrepGitWorld
import Foundation

// git worktree list --porcelain -z 의 한 항목
public struct APWorktreeEntry: Equatable, Sendable {
    public var path: String
    public var branch: String?      // refs/heads/ 뒤 가지 이름(떨어진 HEAD·bare 면 nil)
    public var detached = false
    public var bare = false
    public init(path: String, branch: String? = nil, detached: Bool = false, bare: Bool = false) {
        self.path = path; self.branch = branch; self.detached = detached; self.bare = bare
    }
}

// -z 꼴: 줄마다 NUL, 항목 끝에 빈 줄(NUL 하나 더). 경로에 줄바꿈이 있어도 한 줄로 읽힌다
public func apParseWorktreeList(_ z: String) -> [APWorktreeEntry] {
    var out: [APWorktreeEntry] = [], cur: APWorktreeEntry?
    for f in z.split(separator: "\0", omittingEmptySubsequences: false) {
        if f.isEmpty { if let c = cur { out.append(c) }; cur = nil; continue }
        if f.hasPrefix("worktree ") {
            if let c = cur { out.append(c) }
            cur = APWorktreeEntry(path: String(f.dropFirst(9)))
        } else if f.hasPrefix("branch refs/heads/") { cur?.branch = String(f.dropFirst(18)) }
        else if f == "detached" { cur?.detached = true }
        else if f == "bare" { cur?.bare = true }
    }
    if let c = cur { out.append(c) }
    return out
}

// 받는 가지가 걸린 작업 트리
public enum APIntoCheckout: Equatable, Sendable {
    case none                                  // 어느 작업 트리에도 걸려 있지 않음(엔진은 ref 만 옮긴다)
    case at(path: String, pin: [String])       // 확인을 지난 작업 트리 하나와 그 자리의 git 에 박을 env
    case unknown(path: String?, why: String)   // 확인하지 못함(why 는 "…라"·"…어" 꼴, apIntoUnknownText 가 문장으로)
}

// 유스케이스: 저장소 repo 의 작업 트리 목록(list, git worktree list --porcelain -z 출력. 읽지 못했으면 nil)에서 into 가 걸린 자리를 확인한다.
// records 는 출발 때 git 자리 기록(저장소 뿌리 → 기록, apPrepGitCheck ③)
public func apIntoCheckout(repo: String, into: String, list: String?, world: APPrepGitWorld, records: [String: APGitRecord] = [:], home: String) -> APIntoCheckout {
    guard let list else { return .unknown(path: nil, why: "작업 트리 목록(git worktree list)을 읽지 못해") }
    let hits = apParseWorktreeList(list).filter { $0.branch == into }
    guard let first = hits.first else { return .none }
    if hits.count > 1 {
        return .unknown(path: nil, why: "\(into) 가 작업 트리 \(hits.count)곳(\(hits.map { apPrepShortPath($0.path, home: home) }.joined(separator: ", ")))에 함께 걸려 있어")
    }
    let w = first.path
    let own = apPrepGitCheck(repo, world: world, records: records, home: home)
    guard own.block == nil, let common = own.commonDir else {
        return .unknown(path: w, why: "저장소(\(apPrepShortPath(repo, home: home)))의 git 자리 확인을 지나지 못해")
    }
    let c = apPrepGitCheck(w, world: world, records: records, home: home)
    if let why = c.block { return .unknown(path: w, why: why) }
    guard let top = c.top else { return .unknown(path: w, why: "없는 자리이거나 git 작업 트리가 아니라") }
    guard top == (world.real(w) ?? w) else { return .unknown(path: w, why: "작업 트리 뿌리가 아니라") }
    guard c.commonDir == common else { return .unknown(path: w, why: "이 저장소(\(apPrepShortPath(repo, home: home)))의 작업 트리가 아니라") }
    return .at(path: w, pin: c.pin)
}

// 모름의 문장(보드 잠금 까닭·엔진 거절 글이 앞뒤를 붙인다)
public func apIntoUnknownText(into: String, path: String?, why: String, home: String) -> String {
    "받는 가지 \(into) 가 걸린 작업 트리\(path.map { "(\(apPrepShortPath($0, home: home)))" } ?? "")는 \(why) 확인하지 못했습니다"
}

// 합치기 미리 보기의 받는 가지 작업 트리 상태. needed 는 합칠 것이 있는가(이미 들어 있으면 그 자리를 보지 않는다).
// status 는 확인을 지난 자리에서 박은 env 로 돌린 git status --porcelain(실패하면 nil — 더러움으로 본다, 엔진과 같은 닫힌 쪽)
public struct APIntoTree: Equatable, Sendable {
    public var path: String?
    public var dirty = false
    public var unknown: String?     // 확인하지 못한 까닭(있으면 합치기를 잠근다)
    public init(path: String? = nil, dirty: Bool = false, unknown: String? = nil) { self.path = path; self.dirty = dirty; self.unknown = unknown }
}
public func apIntoTree(_ c: APIntoCheckout, needed: Bool, status: (_ path: String, _ pin: [String]) -> String?) -> APIntoTree {
    switch c {
    case .none: return APIntoTree()
    case .unknown(let p, let why): return APIntoTree(path: p, unknown: needed ? why : nil)
    case .at(let p, let pin):
        guard needed else { return APIntoTree(path: p) }
        return APIntoTree(path: p, dirty: !(status(p, pin) ?? "x").isEmpty)
    }
}

// 엔진이 만든 작업 트리(따로 작업 트리 모드)에 지금 걸린 것
public enum APTreeHead: Equatable, Sendable {
    case branch(String)
    case detached
    case notTree            // 작업 트리 목록에 없음(git 이 작업 트리로 알지 못하는 폴더)
    case unknown(String)    // 목록을 읽지 못함 등("…해"·"…라" 꼴)
}
public func apTreeHead(path: String, list: String?, world: APPrepGitWorld) -> APTreeHead {
    guard let list else { return .unknown("작업 트리 목록(git worktree list)을 읽지 못해") }
    let want = world.real(path) ?? path
    let hits = apParseWorktreeList(list).filter { (world.real($0.path) ?? $0.path) == want }
    guard hits.count <= 1 else { return .unknown("같은 자리가 작업 트리 목록에 \(hits.count)번 나와") }
    guard let e = hits.first else { return .notTree }
    return e.branch.map { .branch($0) } ?? .detached
}

// 버리기에서 그 작업 트리를 어떻게 할지
public enum APDiscardTree: Equatable, Sendable {
    case remove             // 버리는 가지가 걸려 있음: 작업 트리째 지운다(그 안의 커밋하지 않은 변경은 버리는 가지의 것)
    case keep(String?)      // 다른 가지(이름)가 걸려 있거나 떨어진 HEAD·작업 트리 아님: 손대지 않고 남긴다
    case refuse(String)     // 걸린 것을 읽지 못함: 아무것도 지우지 않는다
}
public func apDiscardTree(head: APTreeHead, discarding: Set<String>) -> APDiscardTree {
    switch head {
    case .branch(let b): return discarding.contains(b) ? .remove : .keep(b)
    case .detached, .notTree: return .keep(nil)
    case .unknown(let why): return .refuse(why)
    }
}

// 보드 버리기 확인 글의 작업 트리 문장. dirty: 그 안의 커밋하지 않은 변경 수(추적하지 않는 새 파일 포함, 확인하지 못했으면 nil)
public func apDiscardTreeText(path: String, decision: APDiscardTree, dirty: Int?, home: String) -> String {
    let w = apPrepShortPath(path, home: home)
    switch decision {
    case .remove:
        let d = dirty.map { $0 == 0 ? "그 안에 커밋하지 않은 변경은 없습니다." : "그 안의 커밋하지 않은 변경 \($0)개도 함께 사라집니다." }
            ?? "그 안에 커밋하지 않은 변경이 있는지 확인하지 못했습니다(있으면 함께 사라집니다)."
        return "작업 트리(\(w))도 지웁니다. " + d
    case .keep(let b):
        let d = (dirty ?? 0) > 0 ? " 그 안의 커밋하지 않은 변경 \(dirty ?? 0)개도 그대로 둡니다." : ""
        return "작업 트리(\(w))는 " + (b.map { "지금 \($0) 가 걸려 있어" } ?? "버리는 가지가 걸려 있지 않아") + " 남깁니다." + d
    case .refuse(let why):
        return "작업 트리(\(w))는 \(why) 무엇이 걸려 있는지 확인하지 못했습니다. 엔진이 버리지 않습니다."
    }
}
