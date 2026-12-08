// 합치기·버리기의 작업 트리 판정(Sources/AutopilotRules/MergeTree.swift, 3.4.1 핫픽스) 시험.
// 받는 가지 확인(apIntoCheckout)의 표는 PrepGitTests.swift 에 있고(같은 가짜 파일 시스템), 여기는 목록 읽기·미리 보기 상태·버리기 판정과 글이다
import Foundation
import Testing
import AutopilotRules

struct IntoTreeRow: Row {
    let note: String
    let checkout: APIntoCheckout
    let needed: Bool
    let status: APGitRead          // 가짜 status 결과(제한 시간 읽기)
    let want: APIntoTree
    let called: Bool               // status 를 불렀는가(확인을 지나지 못한 자리·합칠 것이 없으면 부르지 않는다)
}

private let clean = APGitRead.done(code: 0, out: "")
private let intoTreeRows: [IntoTreeRow] = [
    .init(note: "걸린 작업 트리 없음", checkout: .none, needed: true, status: clean, want: APIntoTree(), called: false),
    .init(note: "확인에 걸리면 모름·잠금(status 를 부르지 않음)", checkout: .unknown(path: "/w/a/inner", why: "X 라"), needed: true, status: clean,
          want: APIntoTree(path: "/w/a/inner", unknown: "X 라"), called: false),
    .init(note: "같은 가지가 둘에 걸림(자리 없음)도 모름·잠금", checkout: .unknown(path: nil, why: "Y 어"), needed: true, status: clean,
          want: APIntoTree(unknown: "Y 어"), called: false),
    .init(note: "이미 들어 있으면(합칠 것 없음) 모름이어도 잠그지 않음", checkout: .unknown(path: "/w/x", why: "X 라"), needed: false, status: clean,
          want: APIntoTree(path: "/w/x"), called: false),
    .init(note: "확인을 지난 깨끗한 작업 트리", checkout: .at(path: "/w/a", pin: ["GIT_DIR=/w/a/.git"]), needed: true, status: clean,
          want: APIntoTree(path: "/w/a"), called: true),
    .init(note: "확인을 지난 작업 트리에 커밋하지 않은 변경", checkout: .at(path: "/w/a", pin: ["GIT_DIR=/w/a/.git"]), needed: true, status: .done(code: 0, out: " M x.txt"),
          want: APIntoTree(path: "/w/a", dirty: true), called: true),
    .init(note: "status 가 0 이 아니게 끝나면 더러움으로(엔진과 같은 닫힌 쪽)", checkout: .at(path: "/w/a", pin: ["GIT_DIR=/w/a/.git"]), needed: true, status: .done(code: 128, out: ""),
          want: APIntoTree(path: "/w/a", dirty: true), called: true),
    .init(note: "표준 오류가 있으면(읽지 못한 폴더) 더러움으로", checkout: .at(path: "/w/a", pin: ["GIT_DIR=/w/a/.git"]), needed: true, status: .done(code: 0, out: "", err: "warning: could not open directory 'x/'"),
          want: APIntoTree(path: "/w/a", dirty: true), called: true),
    .init(note: "띄우지 못하면 더러움으로", checkout: .at(path: "/w/a", pin: ["GIT_DIR=/w/a/.git"]), needed: true, status: .failed,
          want: APIntoTree(path: "/w/a", dirty: true), called: true),
    .init(note: "제한 시간이 넘으면(FIFO 등) 모름·잠금", checkout: .at(path: "/w/a", pin: ["GIT_DIR=/w/a/.git"]), needed: true, status: .timedOut,
          want: APIntoTree(path: "/w/a", unknown: "git 읽기가 10초 안에 끝나지 않아"), called: true),
    .init(note: "합칠 것이 없으면 status 를 부르지 않음", checkout: .at(path: "/w/a", pin: ["GIT_DIR=/w/a/.git"]), needed: false, status: .done(code: 0, out: " M x"),
          want: APIntoTree(path: "/w/a"), called: false),
]

struct DiscardTreeRow: Row {
    let note: String
    let head: APTreeHead
    let discarding: Set<String>
    let want: APDiscardTree
}

private let discardRows: [DiscardTreeRow] = [
    .init(note: "버리는 스토리의 작업 가지가 걸림: 작업 트리째 지움", head: .branch("feat/T-1"), discarding: ["feat/_T-1/parent/T-1", "feat/T-1"], want: .remove),
    .init(note: "다른 스토리의 작업 가지가 걸림: 남김(그 쪽의 커밋하지 않은 변경을 지키려고)", head: .branch("feat/T-2"), discarding: ["feat/_T-1/parent/T-1", "feat/T-1"],
          want: .keep("feat/T-2")),
    .init(note: "자율주행 가지 버리기인데 스토리 가지가 걸림: 남김", head: .branch("feat/T-2"), discarding: ["autopilot/r1"], want: .keep("feat/T-2")),
    .init(note: "자율주행 가지 버리기(보통 따로 작업 트리): 지움", head: .branch("autopilot/r1"), discarding: ["autopilot/r1"], want: .remove),
    .init(note: "떨어진 HEAD: 남김", head: .detached, discarding: ["autopilot/r1"], want: .keep(nil)),
    .init(note: "작업 트리 목록에 없는 폴더: 남김", head: .notTree, discarding: ["autopilot/r1"], want: .keep(nil)),
    .init(note: "걸린 것을 읽지 못함: 아무것도 지우지 않음", head: .unknown("작업 폴더 목록(git worktree list)을 읽지 못해"), discarding: ["autopilot/r1"],
          want: .refuse("작업 폴더 목록(git worktree list)을 읽지 못해")),
]

@Suite("자율주행 합치기·버리기 작업 트리 판정(3.4.1)") struct MergeTreeTests {
    @Test("작업 트리 목록 읽기(-z): 가지·떨어진 HEAD·bare, 경로의 줄바꿈도 한 줄")
    func 목록() {
        let z = "worktree /w/a\0HEAD 01\0branch refs/heads/autopilot/r1\0\0"
            + "worktree /w/wt/x\nbranch refs/heads/dev\0HEAD 02\0detached\0\0"
            + "worktree /w/b.git\0bare\0\0"
            + "worktree /w/wt/y\0HEAD 03\0branch refs/heads/feat/T-1\0locked 이유\0prunable gitdir file points to non-existent location\0\0"
        #expect(apParseWorktreeList(z) == [
            APWorktreeEntry(path: "/w/a", branch: "autopilot/r1"),
            APWorktreeEntry(path: "/w/wt/x\nbranch refs/heads/dev", detached: true),
            APWorktreeEntry(path: "/w/b.git", bare: true),
            APWorktreeEntry(path: "/w/wt/y", branch: "feat/T-1"),
        ])
        #expect(apParseWorktreeList("").isEmpty)
        // 끝 빈 줄이 없어도 마지막 항목을 읽는다
        #expect(apParseWorktreeList("worktree /w/a\0branch refs/heads/dev") == [APWorktreeEntry(path: "/w/a", branch: "dev")])
        // 경로에 든 줄바꿈 뒤 글은 가지로 읽지 않는다 — 받는 가지 dev 는 어디에도 걸려 있지 않다
        let f = FakeGitFS(); f.repo("/w/a")
        #expect(apIntoCheckout(repo: "/w/a", into: "dev", list: z, world: f, home: "/h") == .none)
    }

    @Test("합치기 미리 보기의 받는 가지 작업 트리 상태", arguments: intoTreeRows)
    func 미리보기(_ r: IntoTreeRow) {
        var called = false, gotPin: [String] = []
        let got = apIntoTree(r.checkout, needed: r.needed) { _, pin in called = true; gotPin = pin; return r.status }
        #expect(got == r.want)
        #expect(called == r.called)
        if called, case .at(_, let pin) = r.checkout { #expect(gotPin == pin, "확인이 준 고정 env 로만 돈다") }
    }

    @Test("엔진 작업 트리에 걸린 것: 가지·떨어진 HEAD·목록에 없음·모름")
    func 걸린것() {
        let f = FakeGitFS()
        f.repo("/w/a"); f.mkdir("/h/.claude-board/worktrees/r1/a"); f.links["/h/link"] = "/h/.claude-board/worktrees/r1"
        let list = worktreeListZ([("/w/a", "dev"), ("/h/.claude-board/worktrees/r1/a", "feat/T-2")])
        #expect(apTreeHead(path: "/h/.claude-board/worktrees/r1/a", list: list, world: f) == .branch("feat/T-2"))
        #expect(apTreeHead(path: "/h/link/a", list: list, world: f) == .branch("feat/T-2"), "진짜 경로로 견준다")
        #expect(apTreeHead(path: "/h/.claude-board/worktrees/r1/a", list: worktreeListZ([("/h/.claude-board/worktrees/r1/a", nil)]), world: f) == .detached)
        #expect(apTreeHead(path: "/h/.claude-board/worktrees/r1/a", list: worktreeListZ([("/w/a", "dev")]), world: f) == .notTree)
        #expect(apTreeHead(path: "/w/a", list: nil, world: f) == .unknown("작업 폴더 목록(git worktree list)을 읽지 못해"))
        #expect(apTreeHead(path: "/w/a", list: worktreeListZ([("/w/a", "dev"), ("/w/a", "x")]), world: f) == .unknown("같은 자리가 작업 폴더 목록에 2번 나와"))
    }

    @Test("버리기에서 엔진 작업 트리를 어떻게 할지", arguments: discardRows)
    func 버리기(_ r: DiscardTreeRow) {
        #expect(apDiscardTree(head: r.head, discarding: r.discarding) == r.want)
    }

    @Test("보드 확인 글의 판정을 엔진에 넘기고 지금 판정과 견주기(F5)")
    func 판정맞추기() {
        #expect(apDiscardTreeFlag(.remove) == "remove" && apDiscardTreeFlag(.keep("feat/T-2")) == "keep" && apDiscardTreeFlag(.keep(nil)) == "keep")
        #expect(apDiscardTreeFlag(.refuse("x")) == nil)
        #expect(apDiscardTreeAgrees(expected: "remove", now: [.remove]))
        #expect(!apDiscardTreeAgrees(expected: "keep", now: [.remove]), "확인 글은 남긴다고 했는데 엔진은 지우려 함: 거절")
        #expect(!apDiscardTreeAgrees(expected: "remove", now: [.keep("feat/T-2")]), "확인 글은 지운다고 했는데 엔진은 남기려 함: 거절")
        #expect(apDiscardTreeAgrees(expected: "remove", now: []), "작업 트리가 이미 없으면 지울 것이 없어 맞음")
        #expect(apDiscardTreeAgrees(expected: nil, now: [.remove]), "보드가 넘기지 않으면(명령줄) 보지 않음")
        #expect(apDiscardTreeAgrees(expected: "keep", now: [.refuse("x")]), "모름은 따로 거절된다")
    }

    @Test("제한 시간 읽기 결과: 0 으로 끝나고 표준 오류가 없을 때만 글")
    func 읽기결과() {
        #expect(apGitReadText(.done(code: 0, out: "a\n")) == "a\n")
        #expect(apGitReadText(.done(code: 0, out: "", err: "warning: x")) == nil)
        #expect(apGitReadText(.done(code: 1, out: "a")) == nil)
        #expect(apGitReadText(.timedOut) == nil && apGitReadText(.failed) == nil)
        #expect(apLiveGitSeconds == 10)
    }

    @Test("버리기 확인 글의 작업 트리 문장(긴 줄표 없음)")
    func 확인글() {
        let w = "/h/.claude-board/worktrees/r1/a"
        let rows: [(APDiscardTree, Int?, String)] = [
            (.remove, 0, "작업 폴더(~/.claude-board/worktrees/r1/a)도 지웁니다. 그 안에 커밋하지 않은 변경은 없습니다(무시하는 파일은 세지 않음)."),
            (.remove, 3, "작업 폴더(~/.claude-board/worktrees/r1/a)도 지웁니다. 그 안의 커밋하지 않은 변경 3개도 함께 사라집니다."),
            (.remove, nil, "작업 폴더(~/.claude-board/worktrees/r1/a)도 지웁니다. 그 안에 커밋하지 않은 변경이 있는지 확인하지 못했습니다(있으면 함께 사라집니다)."),
            (.keep("feat/T-2"), 2, "작업 폴더(~/.claude-board/worktrees/r1/a)는 지금 feat/T-2 가 걸려 있어 남깁니다. 그 안의 커밋하지 않은 변경 2개도 그대로 둡니다."),
            (.keep("feat/T-2"), 0, "작업 폴더(~/.claude-board/worktrees/r1/a)는 지금 feat/T-2 가 걸려 있어 남깁니다."),
            (.keep(nil), nil, "작업 폴더(~/.claude-board/worktrees/r1/a)는 버리는 가지가 걸려 있지 않아 남깁니다."),
            (.refuse("작업 폴더 목록(git worktree list)을 읽지 못해"), nil,
             "작업 폴더(~/.claude-board/worktrees/r1/a)는 작업 폴더 목록(git worktree list)을 읽지 못해 무엇이 걸려 있는지 확인하지 못했습니다. 엔진이 버리지 않습니다."),
        ]
        for (d, dirty, want) in rows {
            let t = apDiscardTreeText(path: w, decision: d, dirty: dirty, home: "/h")
            #expect(t == want)
            #expect(!t.contains("—"))
        }
    }
}
