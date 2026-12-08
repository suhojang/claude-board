// 자율주행 규칙 라이브러리(AutopilotRules) — 보드 자율주행 화면(Sources/ClaudeBoard/Autopilot.swift)과 엔진(Sources/ClaudeAutopilot/)이 함께
// import 하는 판정 규칙. Foundation 만 쓴다. 바깥(파일·프로세스·git·HTTP·시각·홈 폴더)은 값으로 받거나 포트(프로토콜, 생기면 Ports.swift)로만 부르고,
// 진짜 어댑터는 보드·엔진에, 가짜 어댑터는 Tests/AutopilotRulesTests 에만 둔다(BoardRules 와 같은 꼴, 이슈 #9). 이미 있는 코드는 손대는 부분부터
// 옮기고, 옮길 때는 옮기기 전 출력과 견준 입력·기대값을 표 시험으로 남긴다. 자율주행 규칙은 맨 위 rules-table/(Windows 공용 표)에 넣지 않는다.
// 이름의 AP 는 보드 자율주행 절의 이름 짓기를 그대로 따른다(보드에서 옮긴 이름을 바꾸지 않았다)
//
// 이 파일: 끝난 실행의 가지 기록(엔진 run.json 의 branches — 기록 저장소 runs.branches 도 같은 꼴)을 읽고 합치기 상태를 정하는 규칙.
// 엔진 finish 가 남긴 promoted·failed·discarded 로만 보고 git 은 부르지 않는다. 2026-10-29 보드 Autopilot.swift 에서 동작 그대로 옮겼다
// (스토리 기록 읽기 apStoryRepos 는 엔진의 같은 함수 storyRepos 도 대신한다)
import Foundation

// JSON 숫자(NSNumber)만 읽는다 — 보드 apNum 과 같다(엔진 num 은 글자로 적힌 수도 읽어 다르다)
private func apNum(_ v: Any?) -> Double? { (v as? NSNumber)?.doubleValue }

// MARK: - 가지 기록 읽기

// 승격 차례 한 단계(projects/<프로젝트>.json promotion: from 이 autopilot 이면 이 실행의 자율주행 가지)
public struct APStep: Equatable, Sendable {
    public let from: String
    public let into: String
    public var after: String?
    public init(from: String, into: String, after: String? = nil) { self.from = from; self.into = into; self.after = after }
}

// 엔진 finish 가 합친 줄(branches.promoted) — source 는 autopilot·story:<키>·branch:<가지>
public struct APPromoted: Equatable, Sendable {
    public var source, repo, branch, into, how, to: String
    public var at: Double?
    public init(source: String = "", repo: String = "", branch: String = "", into: String = "", how: String = "", to: String = "", at: Double? = nil) {
        self.source = source; self.repo = repo; self.branch = branch; self.into = into; self.how = how; self.to = to; self.at = at
    }
}

// 엔진 finish 가 저장소 하나에서 하지 못한 것(먼저 본 확인을 지난 뒤의 중간 실패, branches.failed)
public struct APFailed: Equatable, Sendable {
    public var op, source, repo, branch, into, why: String
    public var at: Double?
    public init(op: String = "", source: String = "", repo: String = "", branch: String = "", into: String = "", why: String = "", at: Double? = nil) {
        self.op = op; self.source = source; self.repo = repo; self.branch = branch; self.into = into; self.why = why; self.at = at
    }
}

// 엔진 run.json 의 branches.stories.<키> 를 저장소별로 읽는다(2026-10-28, 한 스토리가 여러 저장소에 걸침) — 엔진·보드가 함께 쓴다.
// 새 꼴 {repos: {<저장소>: {branch, base, head, merged, unmerged}}}, 옛 꼴(스토리 하나에 저장소 하나 {repo, branch, base, head, merged, unmerged},
// 2026-10-22~28 실행)은 그 저장소 하나로 본다. 저장소 기록에 head 가 없으면 그 저장소에는 스토리 가지를 만들지 않았다
public func apStoryRepos(_ s: Any?) -> [String: [String: Any]] {
    guard let s = s as? [String: Any] else { return [:] }
    if let rs = s["repos"] as? [String: Any] { return rs.compactMapValues { $0 as? [String: Any] } }
    guard let r = s["repo"] as? String, !r.isEmpty else { return [:] }
    var o = s; o["repo"] = nil
    return [r: o]
}

public func apPromotedRows(_ br: [String: Any]) -> [APPromoted] {
    (br["promoted"] as? [[String: Any]] ?? []).map {
        APPromoted(source: $0["source"] as? String ?? "", repo: $0["repo"] as? String ?? "", branch: $0["branch"] as? String ?? "",
                   into: $0["into"] as? String ?? "", how: $0["how"] as? String ?? "", to: $0["to"] as? String ?? "", at: apNum($0["at"]))
    }
}

public func apFailedRows(_ br: [String: Any]) -> [APFailed] {
    (br["failed"] as? [[String: Any]] ?? []).map {
        APFailed(op: $0["op"] as? String ?? "", source: $0["source"] as? String ?? "", repo: $0["repo"] as? String ?? "", branch: $0["branch"] as? String ?? "",
                 into: $0["into"] as? String ?? "", why: $0["why"] as? String ?? "", at: apNum($0["at"]))
    }
}

// 합치기·올리기 가운데 하지 못하고 아직 다시 하지 않은 것 — 그 뒤 같은 합칠 쪽·받는 가지·저장소로 합친 줄이 없으면 남았다
public func apUnresolved(_ promoted: [APPromoted], _ failed: [APFailed], source: String?, into: String) -> [APFailed] {
    failed.filter { f in
        ["merge", "promote"].contains(f.op) && f.into == into && (source == nil || f.source == source)
            && !promoted.contains { $0.source == f.source && $0.into == f.into && $0.repo == f.repo && ($0.at ?? 0) >= (f.at ?? 0) }
    }
}

// 단계가 끝났는가 — 엔진 finish 의 차례 규칙: 그 합칠 쪽(source 가 없으면 무엇이든)을 into 에 합친 줄이 있고, 일부 저장소만 하고 남긴 것이 없다
public func apStepDone(_ promoted: [APPromoted], _ failed: [APFailed], source: String?, into: String) -> Bool {
    promoted.contains { $0.into == into && (source == nil || $0.source == source) } && apUnresolved(promoted, failed, source: source, into: into).isEmpty
}

// MARK: - 합치기 상태

// 합칠 쪽(엔진 finish 의 source) — 스토리마다 "story:<키>", 스토리가 없거나 withAutopilot 이면 자율주행 가지 "autopilot" 도.
// 어느 저장소에도 스토리 가지를 만들지 않은 스토리(그 스토리의 첫 작업이 가지를 만들기 전에 건너뜀, 저장소 기록에 head 가 없음)는 합칠 것도
// 버릴 것도 없어 넣지 않는다 — 엔진 finish --story 의 합칠 쪽(head 있는 저장소)과 같은 기준(2026-10-29 5-3b ④)
public func apMergeSources(_ br: [String: Any], stories withAutopilot: Bool) -> [String] {
    let st = br["stories"] as? [String: Any] ?? [:]
    var sources = st.keys.sorted().filter { k in apStoryRepos(st[k]).values.contains { $0["head"] != nil } }.map { "story:" + $0 }
    if sources.isEmpty || withAutopilot { sources.insert("autopilot", at: 0) }
    return sources
}

// 합칠 쪽에 이 실행의 커밋이 없는가(2026-12-07 화면 다시 짜기 2차 디버거 5 고침) — 실행 끝의 가지 머리(branches.end, 엔진 endBranches)가 출발 때와 같다.
// autopilot: 가지를 만든 모든 저장소에서 자율주행 가지(repos.<저장소>.work)의 끝 머리가 출발 가지의 출발 때 머리(repos.<저장소>.base.head)와 같다.
// 출발 전 자율주행 가지를 이어받은 실행(⑪-2 seed)은 뼈대·시나리오 커밋이 출발 머리 뒤에 있어 비지 않은 것으로 본다.
// story:<키>: 스토리 가지를 만든 저장소(head 있음)마다 스토리 가지 머리(head, 작업을 합칠 때 엔진이 옮김)가 만든 때 머리(base)와 같다 — 합친 작업이 없다.
// 그리고 그 저장소 기록에 합치지 못한 작업(unmerged — 판정을 통과했지만 스토리 가지에 들이지 못해 엔진이 "사람이 합칩니다"로 남긴 것, 실패한 작업)이
// 없다(2026-12-07 2차 최종 검토 G4: 그 작업 가지의 커밋은 스토리 버리기가 함께 지운다). 건너뛴 작업("건너뜀: " 까닭)은 시작하지 않아 작업 가지에
// 커밋이 없으므로 세지 않는다(엔진 skipUnit 은 가지를 만들지 않는다).
// 끝 머리·출발 머리가 없으면(끝 정리 전·옛 실행) 모르므로 커밋이 있다고 본다(합치기를 숨기지 않는 쪽). 기존 가지끼리 올리는 쪽(branch:)은 늘 거짓
public func apSourceEmpty(_ br: [String: Any], source: String) -> Bool {
    func text(_ v: Any?) -> String? { (v as? String).flatMap { $0.isEmpty ? nil : $0 } }
    if source == "autopilot" {
        let repos = br["repos"] as? [String: Any] ?? [:], end = br["end"] as? [String: Any] ?? [:]
        guard !repos.isEmpty else { return false }
        return repos.allSatisfy { r, v in
            let i = v as? [String: Any] ?? [:]
            guard let work = text(i["work"]), let base = text((i["base"] as? [String: Any])?["head"]),
                  let head = text((end[r] as? [String: Any])?[work]) else { return false }
            return head == base
        }
    }
    guard source.hasPrefix("story:") else { return false }
    let made = apStoryRepos((br["stories"] as? [String: Any])?[String(source.dropFirst(6))]).values.filter { $0["head"] != nil }
    guard !made.isEmpty else { return false }
    return made.allSatisfy { e in
        let unmerged = (e["unmerged"] as? [Any] ?? []).filter { !(((($0 as? [String: Any])?["why"] as? String) ?? "").hasPrefix("건너뜀: ")) }
        return unmerged.isEmpty && (text(e["head"]).map { $0 == text(e["base"]) } ?? false)
    }
}

// 보드가 지금 git 으로 본 합칠 쪽 하나(2026-12-07 화면 다시 짜기 2차 최종 검토 B1) — 실행 끝에 적어 둔 머리(apSourceEmpty)만 보면 끝난 뒤
// 사람이 그 가지에 한 커밋이나 작업 폴더에 남은 커밋하지 않은 변경을 모른다. 버리기는 가지와 작업 폴더를 지우므로(엔진 finish discard 는 작업 폴더를
// --force 로 지움) 지금 git 으로 센 값을 함께 본다. 모르면 nil
public struct APSourceLive: Equatable, Sendable {
    // 지금 git 으로 센 이 실행 쪽 커밋 — autopilot: 저장소마다 출발 머리..자율주행 가지, story: 저장소마다 스토리 가지를 만든 때 머리..스토리 가지와
    // 합치지 못한 작업 가지의 스토리 가지에 없는 커밋. 가지를 읽지 못했거나(읽는 중·보드가 돌리지 않은 저장소) 가지가 없으면 nil
    public var commits: Int?
    // 버리기가 지울 작업 폴더(이 실행의 따로 작업 트리, 그 가지가 걸린 폴더)의 git status --porcelain(추적하지 않는 파일 포함)에 무엇이 있다.
    // 볼 폴더가 없으면 false, status 가 실패하면 nil
    public var dirty: Bool?
    public init(commits: Int?, dirty: Bool?) { self.commits = commits; self.dirty = dirty }
}

// 합칠 쪽이 지금 비었는가(B1) — 셋이 다 맞을 때만 빈 것: ① 적어 둔 값이 같음(apSourceEmpty) ② 지금 센 커밋이 0 ③ 작업 폴더가 빔.
// 하나라도 아니거나 모르면 비지 않은 것으로 보고 보드는 옛 꼴(합치기 단추와 보조 버리기, "잃는 것이 없습니다" 장담 없음)로 그린다
public enum APEmptyNow: Equatable, Sendable {
    case empty                 // 셋이 다 맞음 — 합칠 것 없음, 버리기가 주 단추
    case recorded              // 실행 끝 기록부터 이 실행의 커밋이 있음(보통의 합치기)
    case laterCommits(Int)     // 끝 기록은 비었지만 지금 그 가지에 이 실행 쪽 커밋이 있음(끝난 뒤 사람이 커밋 등)
    case uncommitted           // 끝 기록·커밋은 비었지만 작업 폴더에 커밋하지 않은 변경·추적하지 않는 파일이 있음
    case unknown               // 끝 기록은 비었지만 지금 git 을 아직 읽지 못했거나 읽지 못함

    public var isEmpty: Bool { self == .empty }
    // 끝 기록은 비었는데 지금은 비지 않은 까닭(보드 글, 없으면 nil) — 버리면 무엇이 사라지는지
    public var why: String? {
        switch self {
        case .laterCommits(let n): "실행이 끝난 뒤 이 가지에 커밋 \(n)개가 생겼습니다. 바뀐 줄을 보고 합치거나, 버리면 그 커밋도 사라집니다."
        // 따로 작업 트리만 버리기가 폴더째 지운다 — 원래 작업 트리에 걸린 가지는 엔진이 버리지 않는다(2차 최종 검토 2 사소함: 원래 폴더 모드에서 틀린 글)
        case .uncommitted: "작업 폴더에 커밋하지 않은 변경(추적하지 않는 파일 포함)이 있습니다. 버리는 가지가 걸린 자율주행 작업 폴더는 버리면 그 변경과 함께 사라집니다(원래 폴더에 걸린 가지는 엔진이 버리지 않습니다)."
        default: nil
        }
    }
}

public func apSourceEmptyNow(recorded: Bool, live: APSourceLive?) -> APEmptyNow {
    guard recorded else { return .recorded }
    guard let live else { return .unknown }
    if let c = live.commits, c > 0 { return .laterCommits(c) }
    if live.dirty == true { return .uncommitted }
    guard live.commits != nil, live.dirty != nil else { return .unknown }
    return .empty
}

// 제한 시간을 두고 돌린 git 읽기의 결과 APGitRead·제한 시간 apLiveGitSeconds·결과 글 apGitReadText 는 MergeTree.swift 에 하나만 둔다
// (2차 최종 검토 2 N1 과 3.4.1 이 같은 꼴을 따로 만들었던 것을 main 3.4.1 을 합칠 때 모음). 모델이 쓸 수 있던 작업 폴더에 FIFO(.gitignore·.gitattributes·
// 중첩 폴더의 .git/HEAD)가 있으면 git status 가 그것을 열고 쓰는 쪽이 올 때까지 끝나지 않는다(git 2.50 실측: --untracked-files=normal 은 .gitignore·
// 중첩 .git/HEAD 에서, --untracked-files=no 도 .gitattributes 와 내용을 견줘야 하는 추적 파일에서 멈춤. 막는 git 설정은 찾지 못함).
// 2차 최종 검토 3 사소함: 읽지 못한 폴더(chmod 000 등)에서 git status 는 경고를 표준 오류로만 내고 0 으로 끝나 깨끗으로 읽혔다 — 표준 오류가
// 비지 않았으면 모름이다(apGitReadText). 기다리기(waitpid)가 실패하면(ECHILD 등) 종료 코드를 모르므로 failed(보드 apGitTimed·엔진 gitTimed)
// 시간이 넘어 끊긴 읽기가 있었을 때 결과 리뷰에 보이는 글(합칠 것 없음 자리)
public let apLiveGitLateText = "작업 폴더의 git 읽기가 \(Int(apLiveGitSeconds))초 안에 끝나지 않아 끊었습니다(작업 폴더에 FIFO 같은 특수 파일이 있을 수 있습니다). "
    + "합칠 것이 없는지 몰라 합치기 단추를 그대로 둡니다. 저장소를 확인한 뒤 다시 보기를 누릅니다."
// git status --porcelain 결과 → 작업 폴더에 무엇이 있는가. 시간 넘음·띄우지 못함·기다리지 못함·0 아닌 종료·표준 오류가 있음은 모름(nil)
public func apStatusDirty(_ r: APGitRead) -> Bool? {
    guard let out = apGitReadText(r) else { return nil }
    return !out.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}
// git rev-list --count 결과 → 커밋 수. 시간 넘음·띄우지 못함·기다리지 못함·0 아닌 종료·표준 오류가 있음·숫자 아님은 모름(nil)
public func apRevCount(_ r: APGitRead) -> Int? {
    guard let out = apGitReadText(r) else { return nil }
    return Int(out.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0 >= 0 ? $0 : nil }
}

// 버린 합칠 쪽(branches.discarded 의 source)
private func apDiscardedSources(_ br: [String: Any]) -> Set<String> {
    Set((br["discarded"] as? [[String: Any]] ?? []).compactMap { $0["source"] as? String })
}

// 합치기·승격에 남은 것이 있는가(설계 판단, 2단계 5-3) — 보드 본체의 끝난 실행 줄("합치기 기다림"). 엔진 finish 의 promoted·discarded 로만 본다.
// 합칠 쪽(자율주행 가지, Jira 면 스토리마다 — apMergeSources)이 버려지지도 승격 차례의 마지막 자율주행 단계(예 live)에 합쳐지지도 않았고
// 이 실행의 커밋이 있거나(apSourceEmpty — 커밋 0개인 합칠 쪽은 합칠 것이 없어 기다림에 세지 않는다, 2026-12-07 디버거 5 고침),
// 하나라도 그 단계에 합쳤는데 기존 가지끼리의 마지막 단계(예 master ← live)를 아직 안 했으면 남았다.
// withAutopilot: 스토리가 있어도 자율주행 가지를 합칠 쪽에 넣는가(보드는 Jira 실행이면 스토리 없는 단위가 있을 때, 아니면 늘 넣는다)
public func apMergeOpen(_ br: [String: Any], steps: [APStep], stories withAutopilot: Bool) -> Bool {
    let promoted = apPromotedRows(br), failed = apFailedRows(br)
    let discarded = apDiscardedSources(br)
    // 일부 저장소만 합친 단계(엔진 branches.failed 가 남고 그 뒤 그 저장소를 합치지 않음)는 끝나지 않은 것으로 본다 — 엔진 finish 와 같은 규칙
    func done(_ src: String?, _ into: String) -> Bool { apStepDone(promoted, failed, source: src, into: into) }
    let sources = apMergeSources(br, stories: withAutopilot)
    let lastAuto = steps.last { $0.from == "autopilot" }?.into
    func reached(_ s: String) -> Bool { lastAuto.map { done(s, $0) } ?? promoted.contains { $0.source == s } }
    if sources.contains(where: { !discarded.contains($0) && !reached($0) && !apSourceEmpty(br, source: $0) }) { return true }
    if let last = steps.last, last.from != "autopilot", sources.contains(where: reached), !done(nil, last.into) { return true }
    return false
}

// 끝났고 합칠 것은 없지만 아직 버리지 않은 가지가 남았는가(2026-12-07 2차 최종 검토 G3) — 보드 본체·미니의 끝난 실행 줄(글은 다시 재현 N2 부터 "끝날 때 커밋 없음")과
// 원문 지우기 막기. 커밋 0개로 끝난 실행(가장 흔한 오류: 첫 할 일에서 claude 가 뜨지 못함)은 apMergeOpen 이 거짓이라 끝난 실행 줄에서 사라졌는데,
// 가지(따로 작업 트리면 작업 폴더도)는 남는다. 합칠 것이 남지 않았고(apMergeOpen 거짓) 합칠 쪽 가운데 버리지도 합치지도 않았고 이 실행의 커밋이 없는
// (apSourceEmpty) 것이 있으면 참. 엔진의 3시간 요약(apRunMergeOpen)은 합치기를 기다리는 실행만 알리고 이것은 세지 않는다(바깥 알림에 정리 일은 싣지 않음)
public func apCleanupOpen(_ br: [String: Any], steps: [APStep], stories withAutopilot: Bool) -> Bool {
    guard !((br["repos"] as? [String: Any]) ?? [:]).isEmpty, !apMergeOpen(br, steps: steps, stories: withAutopilot) else { return false }
    let discarded = apDiscardedSources(br), promoted = Set(apPromotedRows(br).map(\.source))
    return apMergeSources(br, stories: withAutopilot).contains { !discarded.contains($0) && !promoted.contains($0) && apSourceEmpty(br, source: $0) }
}

// 지난 실행 목록의 합치기 상태 표지. 색은 보드가 정한다(버림 흐림·합침 초록·기다림 노랑, 섞임은 기다림이 있으면 노랑 아니면 초록)
public enum APMergeMark: Equatable, Sendable {
    case discarded          // 버림
    case promoted(String)   // 마지막으로 받은 가지
    case waiting            // 합치기 기다림
    case mixed(promoted: Int, discarded: Int, waiting: Int)   // 합칠 쪽(Jira 면 스토리)마다 결과가 다름 — 그 수
    case nothing            // 끝날 때 커밋 없음 — 합칠 쪽 모두 실행 끝 기록에 이 실행의 커밋이 없고 아직 버리지 않음(apSourceEmpty, 2026-12-07 디버거 5 고침).
                            // 글은 2차 디버거 다시 재현 N2 에서 "합칠 것 없음" → "끝날 때 커밋 없음": 끝 기록만 보므로 그 뒤의 커밋·작업 폴더 변경을 모른다
                            // (지난 실행 목록은 1초 갱신이라 git 을 돌리지 않는다). "합칠 것 없음"은 결과 리뷰가 지금 git 으로 확인한 뒤에만(apSourceEmptyNow)

    public var label: String {
        switch self {
        case .discarded: "버림"
        case .promoted(let last): ["master", "main"].contains(last) ? "\(last) 까지 올림" : "\(last) 에 합침"
        case .waiting: "합치기 기다림"
        case .nothing: "끝날 때 커밋 없음"
        case .mixed(let p, let d, let w):
            [(p, "합침"), (d, "버림"), (w, "기다림")].filter { $0.0 > 0 }.map { "\($0.1) \($0.0)" }.joined(separator: " · ")
        }
    }
    // 아직 합치거나 버리지 않은 합칠 쪽이 있다(지난 실행의 "합치기·승격" 단추를 강조)
    public var hasWaiting: Bool {
        switch self {
        case .waiting: true
        case .mixed(_, _, let w): w > 0
        default: false
        }
    }
}

// 합치기 상태(설계 판단, 2026-10-29 5-3b ② 에서 합칠 쪽마다로): 합칠 쪽(apMergeSources)마다 버림·합침(합친 줄이 있음)·기다림을 정하고,
// 모두 버렸으면 버림, 모두 합쳤으면 마지막으로 받은 가지, 모두 기다리면 합치기 기다림, 섞이면 섞인 수. 가지 기록(branches.repos)이 없는 실행은 nil.
// 이 실행의 커밋이 없는 합칠 쪽(apSourceEmpty, 디버거 5 고침)은 기다림으로 세지 않고 나머지로 정한다 — 모두 그렇고 버린 것도 없으면 합칠 것 없음.
// 마지막으로 받은 가지는 promoted 의 차례로 마지막이면서 into 가 있는 줄이다(시각으로 고르지 않는다. 기존 가지끼리 올린 master 도 셈).
// withAutopilot 은 apMergeOpen 과 같다 — Jira 단위만 있는 실행이 저장소마다 남기는 쓰이지 않은 자율주행 가지를 지운 줄은 버린 합칠 쪽으로 세지 않는다
public func apMergeMark(_ br: [String: Any], stories withAutopilot: Bool) -> APMergeMark? {
    guard !((br["repos"] as? [String: Any]) ?? [:]).isEmpty else { return nil }
    let discarded = apDiscardedSources(br)
    let promoted = Set(apPromotedRows(br).filter { !$0.into.isEmpty }.map(\.source))
    var p = 0, d = 0, w = 0, e = 0
    for s in apMergeSources(br, stories: withAutopilot) {
        if discarded.contains(s) { d += 1 } else if promoted.contains(s) { p += 1 } else if apSourceEmpty(br, source: s) { e += 1 } else { w += 1 }
    }
    if p == 0, w == 0 { return d == 0 && e > 0 ? .nothing : .discarded }
    if d == 0, w == 0, let last = (br["promoted"] as? [[String: Any]] ?? []).compactMap({ $0["into"] as? String }).last { return .promoted(last) }
    if p == 0, d == 0 { return .waiting }
    return .mixed(promoted: p, discarded: d, waiting: w)
}

// MARK: - 버리기 기록

// 엔진 finish discard 가 가지 하나를 어떻게 했는가
public enum APRefFate: Equatable, Sendable {
    case deleted(head: String)   // 지웠다(지우기 전 머리)
    case failed(String)          // 지우지 못했다(git 이 실패한 까닭)
    case missing                 // 이미 없다(보드 밖에서 지웠거나 앞서 버림)
    case foreign                 // 이 실행이 끝난 뒤 같은 이름으로 다시 만들어진 가지라 남겼다
}

// 버리기 한 가지의 기록 줄(2026-10-29 5-3b 에서 엔진 cmdFinish 에서 옮김): 지운 가지는 branches.discarded, 지우지 못한 가지는 branches.failed.
// isSource 는 그 가지가 합칠 쪽 자체(자율주행 가지, 스토리 가지)인가 — 작업 가지는 false.
// 합칠 쪽 가지가 이미 없거나(보드 밖에서 지움) 같은 이름으로 다시 만들어져 남겼어도 버린 줄을 left 와 함께 적는다(5-3b ④) — 그 합칠 쪽은
// 더 합칠 것이 없으니 끝난 것으로 보게(보드 본체의 "합치기 기다림"이 사라짐). 작업 가지는 지운 것만 적는다.
// recorded 는 그 가지(합칠 쪽·저장소·가지)에 버린 줄이 이미 있는가 — 있으면 없음·남김을 다시 적지 않는다(버리기를 다시 눌러도 줄이 늘지 않게)
public func apDiscardRows(source: String, repo: String, branch: String, fate: APRefFate, isSource: Bool, recorded: Bool = false,
                          at: Double) -> (discarded: [String: Any]?, failed: [String: Any]?) {
    switch fate {
    case .deleted(let h): return (["source": source, "repo": repo, "branch": branch, "head": h, "at": at], nil)
    case .failed(let why): return (nil, ["op": "discard", "source": source, "repo": repo, "branch": branch, "why": why, "at": at])
    case .missing: return (isSource && !recorded ? ["source": source, "repo": repo, "branch": branch, "left": "missing", "at": at] : nil, nil)
    case .foreign: return (isSource && !recorded ? ["source": source, "repo": repo, "branch": branch, "left": "foreign", "at": at] : nil, nil)
    }
}

// MARK: - 버리기 직전 다시 보기 (2026-12-07 2차 디버거 다시 재현 N1)

// 결과 리뷰를 연 뒤 그 가지에 커밋하면 보드의 확인 글("합칠 것 없음"·"커밋 0개")이 그대로인 채 버리기가 가지와 작업 폴더를 지워, 그 커밋이 어느
// 가지에서도 닿지 않게 사라졌다(디버거 재현). 보드가 본 값과 지우는 때 사이의 틈이다. 그래서 보드는 확인 글을 그린 값을 엔진 finish discard 에 넘기고
// (늘 --expect-seen, --expect-head <저장소> <가지> <sha> 를 가지마다, 작업 폴더가 깨끗했으면 --expect-clean), 엔진은 지우기 직전에 지울 가지의 지금 머리와 지울 작업 폴더의
// 지금 status(추적하지 않는 파일 포함)·HEAD 를 다시 읽어 이 규칙으로 견준다. 다르거나 모르면 아무것도 지우지 않는다.
// 넘긴 값이 없으면(seen nil: 손 명령·옛 보드) 전처럼 지운다 — 보드는 늘 넘긴다

// 실행이 끝난 뒤 그 실행의 스토리·작업 가지 머리가 바뀐 꼴(3.4.1 합칠 때 목록 8, 디버거 91c7dfc 재현 8). 끝 머리(branches.end·스토리 head)와 지금 머리가
// 같으면 same, 끝 머리가 지금 머리의 조상이면 끝난 뒤 앞으로만 간 가지(사람이 손 커밋을 더함) ahead, 아니면(다시 만들어짐·되감김·끝 머리 기록 없음·
// 조상인지 모름) rewritten. 엔진은 same 만 이 실행의 가지로 움직였고, ahead 를 rewritten 처럼 "다시 만들어진 것"이라 불러 이어 간 실행이 없으면
// 정리할 자리가 없었다 — 이제 ahead 는 사람이 지금 머리를 보고 받아들이면(accepted == 지금 머리) 손 커밋까지 이 실행의 가지로 움직인다
// 리뷰 F2: 끝 머리가 조상인 것만으로는 이어 간 실행이 같은 이름으로 다시 만든 가지(지운 뒤 live 머리에서 — live 가 끝 머리를 품으면 조상)도 ahead 가
// 되었다. 그래서 그 가지의 reflog 가 실행이 끝나기 전부터 이어지고(가장 오랜 줄의 시각 ≤ 끝난 시각) 끝 머리를 품을 때만 ahead 다. git 은 가지를 지우면
// reflog 도 지우므로 다시 만든 가지의 reflog 는 끝난 뒤의 "Created" 줄부터다. reflog 를 못 읽거나 없으면(logAllRefUpdates 끔 등) rewritten(닫힌 쪽)
public enum APBranchDrift: Equatable, Sendable { case same, ahead, rewritten }
public struct APReflogEntry: Equatable, Sendable {
    public let sha: String
    public let at: Double
    public init(sha: String, at: Double) { self.sha = sha; self.at = at }
}
// git reflog show --date=unix --format='%H %gd' refs/heads/<가지> 출력("<sha> <가지>@{<초>}" 줄마다). 꼴이 다른 줄이 있으면 nil
public func apParseReflog(_ out: String) -> [APReflogEntry]? {
    var log: [APReflogEntry] = []
    for line in out.split(separator: "\n") where !line.trimmingCharacters(in: .whitespaces).isEmpty {
        guard let sp = line.firstIndex(of: " "), let o = line.lastIndex(of: "{"), line.hasSuffix("}") else { return nil }
        let sha = String(line[..<sp]), secs = line[line.index(after: o)..<line.index(before: line.endIndex)]
        guard sha.range(of: "^[0-9a-f]{40}([0-9a-f]{24})?$", options: .regularExpression) != nil, let at = Double(secs) else { return nil }
        log.append(APReflogEntry(sha: sha, at: at))
    }
    return log
}
public func apBranchDrift(end: String?, now: String, endedAt: Double?, endIsAncestor: () -> Bool?, reflog: () -> [APReflogEntry]?) -> APBranchDrift {
    guard let end, !end.isEmpty else { return .rewritten }
    if end == now { return .same }
    guard endIsAncestor() == true, let endedAt, let log = reflog(), let first = log.map(\.at).min(),
          first <= endedAt, log.contains(where: { $0.sha == end }) else { return .rewritten }
    return .ahead
}
// 엔진이 이 실행의 가지로 움직이는가: same, 또는 ahead 이고 부르는 쪽이 본 머리(finish --accept-ahead <저장소> <가지> <sha>)가 지금 머리와 같을 때
public func apBranchMoves(_ drift: APBranchDrift, now: String, accepted: String?) -> Bool {
    drift == .same || (drift == .ahead && accepted == now)
}

// 가지를 지워도 되는가(3.4.1 합칠 때 리뷰 F1): git 의 branch -D 가 막는 것(find_shared_symref)과 같게, 어느 작업 폴더의 HEAD 가 그 가지이거나 그 가지를
// rebase(rebase-merge·rebase-apply 의 head-name)·bisect(BISECT_START) 하는 중이면 지우지 않는다 — update-ref -d 는 이것을 보지 않아 사람의 rebase 가 깨졌다.
// dirs 는 저장소의 git 폴더마다(공통 git 폴더와 worktrees/<이름>) 그 파일들의 글. 읽지 못했으면(nil) 지우지 않는다(닫힌 쪽)
public struct APGitDirMarks: Equatable, Sendable {
    public var place: String          // 보일 자리(작업 폴더 경로, 모르면 git 폴더)
    public var head: String?
    public var rebaseMerge: String?
    public var rebaseApply: String?
    public var bisect: String?
    public init(place: String, head: String? = nil, rebaseMerge: String? = nil, rebaseApply: String? = nil, bisect: String? = nil) {
        self.place = place; self.head = head; self.rebaseMerge = rebaseMerge; self.rebaseApply = rebaseApply; self.bisect = bisect
    }
}
public func apBranchInUse(_ branch: String, dirs: [APGitDirMarks]?, home: String) -> String? {
    guard let dirs else { return "작업 폴더 목록을 읽지 못해" }
    let ref = "refs/heads/" + branch
    func t(_ s: String?) -> String? { s?.trimmingCharacters(in: .whitespacesAndNewlines) }
    for d in dirs {
        let at = apPrepShortPath(d.place, home: home)
        if t(d.head) == "ref: " + ref { return "작업 폴더(\(at))에 걸려 있어" }
        if t(d.rebaseMerge) == ref || t(d.rebaseApply) == ref { return "작업 폴더(\(at))에서 rebase 하는 중이라" }
        if let b = t(d.bisect), b == branch || b == ref { return "작업 폴더(\(at))에서 bisect 하는 중이라" }
    }
    return nil
}

// 저장소 하나의 가지 하나
public struct APRefKey: Hashable, Sendable {
    public let repo: String
    public let branch: String
    public init(repo: String, branch: String) { self.repo = repo; self.branch = branch }
}

// 보드가 버리기 확인 글을 그린 값
public struct APDiscardSeen: Equatable, Sendable {
    public var heads: [APRefKey: String]   // 그때 본 가지 머리(sha). 그때 없던 가지는 넣지 않는다
    public var clean: Bool                 // 지울 작업 폴더가 깨끗했다(추적하지 않는 파일도 없음). 거짓이면 사람이 "변경도 함께 사라집니다"를 보고 눌렀다
    public var ignored: Int?               // 지울 작업 폴더의 무시하는 항목 수(파일 + 통째로 무시하는 폴더, 3.4.1 합칠 때 목록 9). 세지 못했으면 nil(견주지 않음)
    public init(heads: [APRefKey: String], clean: Bool, ignored: Int? = nil) { self.heads = heads; self.clean = clean; self.ignored = ignored }
}

// 엔진이 지우기 직전에 다시 읽은 가지 머리
public enum APNowHead: Equatable, Sendable {
    case head(String)
    case missing          // 가지가 없다
    case unknown          // 읽지 못함(시간 넘음·git 실패)
}

// 엔진이 지울 가지 하나의 지금 값
public struct APDiscardRefNow: Equatable, Sendable {
    public let key: APRefKey
    public let now: APNowHead
    public init(repo: String, branch: String, now: APNowHead) { self.key = APRefKey(repo: repo, branch: branch); self.now = now }
}

// 엔진이 지울 작업 폴더 하나의 지금 값(git worktree remove --force 가 지운다)
public struct APDiscardTreeNow: Equatable, Sendable {
    public let path: String
    public let dirty: Bool?   // status --porcelain(추적하지 않는 파일 포함)에 무엇이 있다. 읽지 못하면 nil
    public let loose: Bool?   // HEAD 가 가지에 붙지 않았고 그 커밋이 어느 가지에도 없다(지우면 닿지 않음). 읽지 못하면 nil
    public let ignored: APIgnored?   // 무시하는 항목(.env·node_modules 등 — worktree remove --force 가 함께 지움). 세지 못하면 nil
    public init(path: String, dirty: Bool?, loose: Bool?, ignored: APIgnored? = nil) { self.path = path; self.dirty = dirty; self.loose = loose; self.ignored = ignored }
}

public enum APDiscardVerdict: Equatable, Sendable {
    case go
    case refuse(String)   // 엔진이 그대로 보이는 글(첫 줄과 까닭 줄들)
}

// 본 값과 지금 값을 견줘 지울지. 지울 가지마다: 지금 머리를 모르면 거절, 본 머리와 다르면(바뀜·없어짐·그때 없던 가지가 생김) 거절.
// 지울 작업 폴더마다: HEAD 가 가지 밖 커밋이거나 모르면 거절, 깨끗했다고 본 폴더에 변경이 생겼거나 모르면 거절.
// 보드가 본 가지 가운데 엔진이 지우지 않는 것(같은 이름으로 다시 만든 가지라 남김 등)은 보지 않는다
public func apDiscardCheck(seen: APDiscardSeen?, refs: [APDiscardRefNow], trees: [APDiscardTreeNow], home: String) -> APDiscardVerdict {
    guard let seen else { return .go }
    func short(_ h: String) -> String { String(h.prefix(7)) }
    var why: [String] = []
    for r in refs {
        let name = "\((r.key.repo as NSString).lastPathComponent) \(r.key.branch)"
        switch (seen.heads[r.key], r.now) {
        case (_, .unknown): why.append("\(name): 지금 가지 머리를 읽지 못했습니다")
        case (nil, .missing): break
        case (nil, .head(let h)): why.append("\(name): 확인 글을 그릴 때 없던 가지입니다(지금 \(short(h)))")
        case (.some, .missing): why.append("\(name): 확인 글을 그릴 때 있던 가지가 없어졌습니다")
        case (.some(let s), .head(let h)) where s != h: why.append("\(name): 머리가 \(short(s)) 에서 \(short(h)) 로 바뀌었습니다(그사이 커밋 등)")
        case (.some, .head): break
        }
    }
    for t in trees {
        let place = "작업 폴더(\(apPrepShortPath(t.path, home: home)))"
        switch t.loose {
        case nil: why.append("\(place): HEAD 를 읽지 못했습니다")
        case true?: why.append("\(place): HEAD 가 가지에 붙지 않은 커밋이라 지우면 어느 가지에서도 닿지 않습니다")
        case false?: break
        }
        if seen.clean {
            switch t.dirty {
            case nil: why.append("\(place): 커밋하지 않은 변경이 있는지 읽지 못했습니다")
            case true?: why.append("\(place): 확인 글을 그린 뒤 커밋하지 않은 변경(추적하지 않는 파일 포함)이 생겼습니다")
            case false?: break
            }
        }
    }
    // 무시하는 파일 수(3.4.1 합칠 때 목록 9): 보드가 확인 글에 센 수를 넘겼으면 지울 작업 폴더 모두의 지금 수와 견준다 — 확인 글을 그린 뒤 생긴 .env 같은
    // 무시하는 파일이 알리지 않은 채 함께 지워지지 않게. 지울 작업 폴더가 없으면 지금 수는 0
    if let want = seen.ignored {
        if trees.contains(where: { $0.ignored == nil }) { why.append("지울 작업 폴더의 무시하는 파일 수를 세지 못했습니다") }
        else {
            let now = trees.reduce(0) { $0 + ($1.ignored?.files ?? 0) + ($1.ignored?.dirs ?? 0) }
            if now != want { why.append("지울 작업 폴더의 무시하는 파일(.gitignore 에 든 .env 등)이 \(want)개에서 \(now)개로 바뀌었습니다") }
        }
    }
    guard !why.isEmpty else { return .go }
    return .refuse("버리지 않았습니다(아무것도 바꾸지 않음). 결과 리뷰가 확인 글을 그린 뒤 가지나 작업 폴더가 바뀌었거나 지금 값을 읽지 못했습니다. "
                   + "결과 리뷰에서 다시 보기를 누르고 새 확인 글을 본 뒤 다시 누릅니다.\n" + why.map { "  - " + $0 }.joined(separator: "\n"))
}

// 가지 없는 HEAD(가지를 지운 채 이름이 걸린 작업 폴더)의 깨끗함(디버거 affcdc3 재현 1, K1): git status 는 모든 파일을 새로 더한 것으로 보므로 끝 머리와 견준다.
// index: git diff-index --cached --quiet <끝 머리> --, files: git diff-files --quiet(0 같음·1 다름), others: git ls-files --others --exclude-standard --directory -z
// (비면 추적하지 않는 파일 없음). 셋 다 같으면 true, 하나라도 다르면 false, 시간 넘음·실패·표준 오류는 모름(nil)
public func apUnbornClean(index: APGitRead, files: APGitRead, others: APGitRead) -> Bool? {
    func same(_ r: APGitRead) -> Bool? {
        guard case .done(let c, _, let err) = r, err.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return c == 0 ? true : c == 1 ? false : nil
    }
    guard let i = same(index), let f = same(files), let o = apGitReadText(others) else { return nil }
    return i && f && o.isEmpty
}

// 무시하는 파일(.gitignore 에 든 .env·node_modules 등) — 버리기가 작업 폴더를 지우면(git worktree remove --force) 함께 지워진다. 막을 까닭은 아니고
// 확인 글에 알린다. files 는 파일, dirs 는 통째로 무시하는 폴더(git 이 폴더 하나로 보이는 것, 끝이 /)
public struct APIgnored: Equatable, Sendable {
    public var files: Int
    public var dirs: Int
    public init(files: Int, dirs: Int) { self.files = files; self.dirs = dirs }
}
// git status --porcelain -z --ignored --untracked-files=normal 결과 → 무시하는 항목 수("!! " 로 시작하는 항목). 시간 넘음·실패·표준 오류는 모름(nil).
// -z 꼴의 이름 바꿈·복사 항목(X 가 R·C)은 옛 경로가 다음 칸에 따로 오므로 건너뛴다
public func apIgnoredCount(_ r: APGitRead) -> APIgnored? {
    guard let out = apGitReadText(r) else { return nil }
    var n = APIgnored(files: 0, dirs: 0), skip = false
    for e in out.split(separator: "\0", omittingEmptySubsequences: true) {
        if skip { skip = false; continue }
        if e.hasPrefix("!! ") { if e.hasSuffix("/") { n.dirs += 1 } else { n.files += 1 } }
        else if let x = e.first, x == "R" || x == "C" { skip = true }
    }
    return n
}
// 버리기 확인 글의 한 줄 — 없으면 nil, 셀 수 없으면 "있으면 함께"
public func apIgnoredNote(_ n: APIgnored?) -> String? {
    guard let n else { return "무시하는 파일(.gitignore 에 든 .env 등)이 있으면 함께 지워집니다." }
    let total = n.files + n.dirs
    guard total > 0 else { return nil }
    return n.dirs > 0 ? "무시하는 파일·폴더 \(total)개(.gitignore 에 든 .env·node_modules 등)도 함께 지워집니다."
                      : "무시하는 파일 \(total)개(.gitignore 에 든 .env 등)도 함께 지워집니다."
}

// MARK: - 합치기·승격 시트

// 단계의 "출발 가지에만 있던 커밋 n개가 함께 갑니다" 경고를 셀 단계인가(보드 합치기·승격 시트, 2026-10-29 5-3b 에서 보드 readGit 에서 옮김).
// 세면 받는 가지에 없는 출발 머리(출발 때 출발 가지 머리)의 커밋 수(받는 가지..출발 머리)를 보인다.
// 이 실행의 가지(자율주행·스토리 가지)를 합치는 단계에 앞 단계(after)가 있고 그 가지가 출발 가지일 때만 — 이 실행의 가지가 출발 가지에서
// 갈라져 출발 가지의 커밋을 함께 싣기 때문이다. 기존 가지끼리 올리는 단계(branch:<가지>, 예 master ← live)는 그 가지 전부를 올리므로
// 세지 않는다(세면 앞 실행이 live 에 합친 커밋까지 "출발 가지에만 있던 커밋"으로 셌다, 5-3b ③)
public func apCarriesBase(source: String, after: String?, base: String?) -> Bool {
    !source.hasPrefix("branch:") && after != nil && base == after
}

// MARK: - finish 의 뿌리

// finish 가 쓰는 뿌리(기록 저장소·프로젝트 설정의 승격 차례)는 그 실행이 출발한 뿌리다(run.json dev, start 가 적는다. 설계 판단 5-3b ⑨).
// --dev 는 받되 맞는지만 본다: 설치판 뿌리에서 출발한 실행에 --dev 면 거부한다(다른 뿌리의 차례·기록으로 가지를 움직이지 않게).
// 시험 빌드 실행에 --dev 가 없어도 run.json 을 따른다(보드·옛 손 명령). run.json 에 dev 가 없으면(옛 실행) --dev 를 따른다
public func apFinishRoot(flag: Bool, runDev: Bool?) -> (dev: Bool, refuse: Bool) {
    guard let r = runDev else { return (flag, false) }
    return (r, flag && !r)
}
