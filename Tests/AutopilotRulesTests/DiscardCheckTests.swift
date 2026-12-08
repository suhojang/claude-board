// 버리기 직전 다시 보기 규칙(Sources/AutopilotRules/Branches.swift apDiscardCheck·apIgnoredCount·apIgnoredNote) 시험 — 2026-12-07 화면 다시 짜기 2차
// 디버거 다시 재현 N1: 결과 리뷰를 연 뒤 그 가지에 커밋하면 "합칠 것 없음·커밋 0개" 그대로 버리기가 그 커밋을 지웠다. 보드가 본 값(--expect-head·
// --expect-clean)과 엔진이 지우기 직전에 다시 읽은 값을 견주는 표다(같음 → 지움, 머리 다름·새 변경·모름 → 거절, 넘긴 값 없음 → 전처럼)
import Foundation
import Testing
import AutopilotRules

private let home = "/Users/zz"
private let repo = "/Users/zz/w/toy", repo2 = "/Users/zz/w/toy2"
private let work = "autopilot/zz-ap-1"
private let tree = "/Users/zz/.claude-board/worktrees/zz-ap-1/toy"
private let a = String(repeating: "a", count: 40), b = String(repeating: "b", count: 40), c = String(repeating: "c", count: 40)

private func k(_ r: String = repo, _ br: String = work) -> APRefKey { APRefKey(repo: r, branch: br) }

struct DiscardCheckRow: Row {
    let note: String
    let seen: APDiscardSeen?
    let refs: [APDiscardRefNow]
    let trees: [APDiscardTreeNow]
    let go: Bool
    let has: [String]      // 거절 글에 들어 있어야 할 낱말
}

private let discardRows: [DiscardCheckRow] = [
    .init(note: "같음: 본 머리 그대로·깨끗했고 지금도 깨끗·HEAD 가 가지에 붙음 → 지움",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: false, loose: false)], go: true, has: []),
    .init(note: "N1 재현: 결과 리뷰를 연 뒤 그 가지에 손 커밋 → 머리 다름 → 거절(아무것도 지우지 않음)",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .head(b))],
          trees: [.init(path: tree, dirty: false, loose: false)], go: false, has: ["아무것도 바꾸지 않음", "toy autopilot/zz-ap-1: 머리가 aaaaaaa 에서 bbbbbbb 로 바뀌었습니다"]),
    .init(note: "작업 폴더에 새 변경: 깨끗하다고 본 뒤 추적하지 않는 파일이 생김 → 거절",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: true, loose: false)], go: false, has: ["작업 폴더(~/.claude-board/worktrees/zz-ap-1/toy)", "커밋하지 않은 변경"]),
    .init(note: "모름: 가지 머리를 읽지 못함(시간 넘음·git 실패) → 거절",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .unknown)],
          trees: [.init(path: tree, dirty: false, loose: false)], go: false, has: ["지금 가지 머리를 읽지 못했습니다"]),
    .init(note: "모름: 깨끗하다고 본 작업 폴더의 status 를 읽지 못함(FIFO·자리 확인에 걸림) → 거절",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: nil, loose: false)], go: false, has: ["커밋하지 않은 변경이 있는지 읽지 못했습니다"]),
    .init(note: "모름: 작업 폴더 HEAD 를 읽지 못함 → 거절",
          seen: APDiscardSeen(heads: [k(): a], clean: false), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: true, loose: nil)], go: false, has: ["HEAD 를 읽지 못했습니다"]),
    .init(note: "작업 폴더 HEAD 를 가지에서 떼어 커밋함(어느 가지에도 없음) → 거절",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: false, loose: true)], go: false, has: ["가지에 붙지 않은 커밋"]),
    .init(note: "넘긴 값 없음(손 명령·옛 보드): 머리가 달라도 전처럼 지움(호환)",
          seen: nil, refs: [.init(repo: repo, branch: work, now: .head(b))], trees: [.init(path: tree, dirty: true, loose: nil)], go: true, has: []),
    .init(note: "변경을 보고 누름(--expect-clean 없음): 지금도 변경이 있으면 지움(사람이 함께 사라진다는 글을 봄)",
          seen: APDiscardSeen(heads: [k(): a], clean: false), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: true, loose: false)], go: true, has: []),
    .init(note: "변경을 보고 누름: status 를 몰라도 보지 않음(깨끗하다고 장담하지 않았음)",
          seen: APDiscardSeen(heads: [k(): a], clean: false), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: nil, loose: false)], go: true, has: []),
    .init(note: "확인 글을 그릴 때 없던 가지가 생김 → 거절",
          seen: APDiscardSeen(heads: [:], clean: true), refs: [.init(repo: repo, branch: work, now: .head(c))], trees: [], go: false,
          has: ["확인 글을 그릴 때 없던 가지입니다(지금 ccccccc)"]),
    .init(note: "있던 가지가 그사이 없어짐 → 거절(다르면 지우지 않음)",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .missing)], trees: [], go: false,
          has: ["있던 가지가 없어졌습니다"]),
    .init(note: "그때도 지금도 없는 가지(보드 밖에서 지움 — 버린 것으로 적기) → 지움",
          seen: APDiscardSeen(heads: [:], clean: true), refs: [.init(repo: repo, branch: work, now: .missing)], trees: [], go: true, has: []),
    .init(note: "보드가 본 가지 가운데 엔진이 지우지 않는 것(같은 이름으로 다시 만든 가지라 남김)은 보지 않음",
          seen: APDiscardSeen(heads: [k(): a, k(repo, "features/ZZ-9"): b], clean: true), refs: [.init(repo: repo, branch: work, now: .head(a))], trees: [], go: true, has: []),
    .init(note: "여러 저장소: 한 저장소만 바뀌어도 거절, 그 저장소 이름",
          seen: APDiscardSeen(heads: [k(): a, k(repo2): a], clean: true),
          refs: [.init(repo: repo, branch: work, now: .head(a)), .init(repo: repo2, branch: work, now: .head(c))], trees: [], go: false,
          has: ["toy2 autopilot/zz-ap-1: 머리가"]),
    .init(note: "스토리 버리기: 스토리 가지는 같고 작업 가지에 커밋이 생김 → 거절",
          seen: APDiscardSeen(heads: [k(repo, "features/parent/ZZ-1"): a, k(repo, "features/ZZ-2"): b], clean: true),
          refs: [.init(repo: repo, branch: "features/parent/ZZ-1", now: .head(a)), .init(repo: repo, branch: "features/ZZ-2", now: .head(c))], trees: [], go: false,
          has: ["features/ZZ-2: 머리가 bbbbbbb 에서 ccccccc"]),
    // 3.4.1 합칠 때(목록 9): 보드가 확인 글에 센 무시하는 항목 수(--expect-ignored)와 지울 작업 폴더의 지금 수
    .init(note: "무시하는 파일 수가 같음(파일 2·폴더 1 = 3) → 지움",
          seen: APDiscardSeen(heads: [k(): a], clean: true, ignored: 3), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: false, loose: false, ignored: APIgnored(files: 2, dirs: 1))], go: true, has: []),
    .init(note: "확인 글을 그린 뒤 .env 같은 무시하는 파일이 생김 → 거절",
          seen: APDiscardSeen(heads: [k(): a], clean: true, ignored: 0), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: false, loose: false, ignored: APIgnored(files: 1, dirs: 0))], go: false,
          has: ["무시하는 파일(.gitignore 에 든 .env 등)이 0개에서 1개로 바뀌었습니다"]),
    .init(note: "무시하는 파일을 세지 못함(FIFO·자리 확인에 걸림) → 거절",
          seen: APDiscardSeen(heads: [k(): a], clean: false, ignored: 2), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: true, loose: false, ignored: nil)], go: false, has: ["무시하는 파일 수를 세지 못했습니다"]),
    .init(note: "수를 넘기지 않음(세지 못해 확인 글이 \"있으면 함께\"): 무시하는 파일은 보지 않음",
          seen: APDiscardSeen(heads: [k(): a], clean: true), refs: [.init(repo: repo, branch: work, now: .head(a))],
          trees: [.init(path: tree, dirty: false, loose: false, ignored: APIgnored(files: 5, dirs: 0))], go: true, has: []),
    .init(note: "지울 작업 폴더가 없음(3.4.1 판정 keep — 다른 가지가 걸려 남김): 수를 넘겼어도 지금 수 0 과 견줌",
          seen: APDiscardSeen(heads: [k(): a], clean: true, ignored: 0), refs: [.init(repo: repo, branch: work, now: .head(a))], trees: [], go: true, has: []),
]

private let ignoredRows: [(String, APGitRead, APIgnored?)] = [
    ("무시하는 파일·통째로 무시하는 폴더·추적하지 않는 파일", .done(code: 0, out: "?? new.txt\0!! .env\0!! a.log\0!! node_modules/\0"), APIgnored(files: 2, dirs: 1)),
    ("이름 바꿈 항목의 옛 경로 칸은 건너뜀", .done(code: 0, out: "R  new.txt\0!! old-name\0!! a.log\0"), APIgnored(files: 1, dirs: 0)),
    ("없음", .done(code: 0, out: ""), APIgnored(files: 0, dirs: 0)),
    ("시간 넘음(FIFO) → 셀 수 없음", .timedOut, nil),
    ("표준 오류(읽지 못한 폴더) → 셀 수 없음", .done(code: 0, out: "!! .env\0", err: "warning: could not open directory 'x/': Permission denied\n"), nil),
    ("0 아닌 종료 → 셀 수 없음", .done(code: 128, out: ""), nil),
]

@Suite("자율주행 버리기 직전 다시 보기") struct DiscardCheckTests {
    @Test("보드가 본 값과 지금 값이 같을 때만 지우고, 다르거나 모르면 거절한다", arguments: discardRows)
    func 표(_ r: DiscardCheckRow) {
        let x = apDiscardCheck(seen: r.seen, refs: r.refs, trees: r.trees, home: home)
        switch x {
        case .go: #expect(r.go)
        case .refuse(let why):
            #expect(!r.go)
            #expect(why.hasPrefix("버리지 않았습니다(아무것도 바꾸지 않음)") && why.contains("다시 보기"))
            for h in r.has { #expect(why.contains(h), "\(h)") }
            #expect(!why.contains("—") && !why.contains("–"))   // 결과 리뷰에 그대로 보이는 글
        }
    }

    @Test("무시하는 파일 세기(git status -z --ignored)", arguments: ignoredRows.indices)
    func 무시(_ i: Int) {
        let (note, read, want) = ignoredRows[i]
        #expect(apIgnoredCount(read) == want, "\(note)")
    }

    @Test("무시하는 파일 글: 셀 수 없으면 있으면 함께, 0개면 없음, 폴더가 있으면 파일·폴더")
    func 글() {
        #expect(apIgnoredNote(nil) == "무시하는 파일(.gitignore 에 든 .env 등)이 있으면 함께 지워집니다.")
        #expect(apIgnoredNote(APIgnored(files: 0, dirs: 0)) == nil)
        #expect(apIgnoredNote(APIgnored(files: 3, dirs: 0)) == "무시하는 파일 3개(.gitignore 에 든 .env 등)도 함께 지워집니다.")
        #expect(apIgnoredNote(APIgnored(files: 2, dirs: 1)) == "무시하는 파일·폴더 3개(.gitignore 에 든 .env·node_modules 등)도 함께 지워집니다.")
    }
}

// 끝난 뒤 앞으로만 간 가지(3.4.1 합칠 때 목록 8, 디버거 91c7dfc 재현 8): 같음·앞으로만 감(손 커밋)·다시 만들어짐을 가르고, 앞으로만 간 가지는
// 사람이 지금 머리를 받아들였을 때만 엔진이 움직인다. 리뷰 F2: reflog 가 실행이 끝나기 전부터 이어지고 끝 머리를 품을 때만 앞으로만 감
private let ended = 1_000.0
private let keptLog = [APReflogEntry(sha: c, at: 500), APReflogEntry(sha: a, at: 900), APReflogEntry(sha: b, at: 1_200)]   // 만든 때(실행 중) → 끝 머리 → 손 커밋
private let remadeLog = [APReflogEntry(sha: a, at: 1_100), APReflogEntry(sha: b, at: 1_200)]                                // 끝난 뒤 지우고 끝 머리(=live)에서 다시 만듦
private let driftRows: [(String, String?, String, Bool?, [APReflogEntry]?, APBranchDrift)] = [
    ("끝 머리와 같음", a, a, nil, nil, .same),
    ("끝 머리가 조상이고 reflog 가 끝나기 전부터 이어지며 끝 머리를 품음(손 커밋)", a, b, true, keptLog, .ahead),
    ("F2: 지운 뒤 끝 머리(live)에서 다시 만듦 — reflog 가 끝난 뒤부터라 다시 만들어짐", a, b, true, remadeLog, .rewritten),
    ("F2: reflog 에 끝 머리가 없음(live 머리에서 다시 만듦)", a, b, true, [APReflogEntry(sha: c, at: 500), APReflogEntry(sha: b, at: 1_200)], .rewritten),
    ("reflog 를 못 읽음·없음 → 닫힌 쪽", a, b, true, nil, .rewritten),
    ("reflog 가 비었음 → 닫힌 쪽", a, b, true, [], .rewritten),
    ("끝 머리가 조상이 아님(다시 만들어짐·되감김)", a, c, false, keptLog, .rewritten),
    ("조상인지 모름(시간 상한·git 실패) → 닫힌 쪽", a, b, nil, keptLog, .rewritten),
    ("끝 머리 기록 없음 → 닫힌 쪽", nil, b, true, keptLog, .rewritten),
    ("끝 머리가 빈 글 → 닫힌 쪽", "", b, true, keptLog, .rewritten),
]

@Suite("자율주행 끝난 뒤 앞으로만 간 가지") struct BranchDriftTests {
    @Test("같음·앞으로만 감·다시 만들어짐", arguments: driftRows.indices)
    func 가르기(_ i: Int) {
        let (note, end, now, anc, log, want) = driftRows[i]
        var asked = false
        let got = apBranchDrift(end: end, now: now, endedAt: ended, endIsAncestor: { asked = true; return anc }, reflog: { log })
        #expect(got == want, "\(note)")
        if end == now { #expect(!asked, "같으면 조상을 묻지 않음") }
        #expect(apBranchDrift(end: end, now: now, endedAt: nil, endIsAncestor: { anc }, reflog: { log }) != .ahead, "끝난 시각을 모르면 앞으로만 감이 아님")
    }

    @Test("reflog 읽기(git reflog show --date=unix --format='%H %gd')")
    func 리플로그() {
        #expect(apParseReflog("\(b) S@{1200}\n\(a) S@{900}\n") == [APReflogEntry(sha: b, at: 1_200), APReflogEntry(sha: a, at: 900)])
        #expect(apParseReflog("") == [])
        #expect(apParseReflog("\(a) features/parent/ZZ-1@{1796698933}") == [APReflogEntry(sha: a, at: 1_796_698_933)])
        #expect(apParseReflog("fatal: bad") == nil)
        #expect(apParseReflog("\(a) S@{x}") == nil)
    }

    @Test("엔진이 움직이는가: 같음, 또는 앞으로만 갔고 받아들인 머리가 지금 머리일 때만")
    func 움직임() {
        #expect(apBranchMoves(.same, now: a, accepted: nil))
        #expect(!apBranchMoves(.ahead, now: b, accepted: nil))
        #expect(apBranchMoves(.ahead, now: b, accepted: b))
        #expect(!apBranchMoves(.ahead, now: c, accepted: b), "받아들인 뒤 머리가 또 바뀜")
        #expect(!apBranchMoves(.rewritten, now: c, accepted: c), "다시 만들어진 가지는 받아들여도 움직이지 않음")
    }

    // 리뷰 F1: branch -D 처럼 작업 폴더에 걸렸거나 rebase·bisect 중인 가지는 지우지 않는다
    @Test("가지를 지워도 되는가(git find_shared_symref 와 같은 확인)")
    func 쓰는중() {
        let S = "features/ZZ-1"
        #expect(apBranchInUse(S, dirs: [APGitDirMarks(place: "/Users/zz/w/toy", head: "ref: refs/heads/main\n")], home: home) == nil)
        #expect(apBranchInUse(S, dirs: [APGitDirMarks(place: "/Users/zz/w/wt", head: "ref: refs/heads/\(S)\n")], home: home) == "작업 폴더(~/w/wt)에 걸려 있어")
        #expect(apBranchInUse(S, dirs: [APGitDirMarks(place: "/Users/zz/w/toy", head: a + "\n", rebaseMerge: "refs/heads/\(S)\n")], home: home)?.contains("rebase 하는 중") == true)
        #expect(apBranchInUse(S, dirs: [APGitDirMarks(place: "/Users/zz/w/toy", head: a, rebaseApply: "refs/heads/\(S)")], home: home)?.contains("rebase 하는 중") == true)
        #expect(apBranchInUse(S, dirs: [APGitDirMarks(place: "/Users/zz/w/toy", head: a, bisect: S + "\n")], home: home)?.contains("bisect 하는 중") == true)
        #expect(apBranchInUse(S, dirs: [APGitDirMarks(place: "/Users/zz/w/toy", head: "ref: refs/heads/\(S)-old", rebaseMerge: "refs/heads/other")], home: home) == nil, "비슷한 이름은 아님")
        #expect(apBranchInUse(S, dirs: nil, home: home) == "작업 폴더 목록을 읽지 못해", "못 읽으면 지우지 않음")
    }

    // 디버거 affcdc3 재현 1(K1): 가지 없는 HEAD 의 깨끗함은 끝 머리와 견줌
    @Test("가지 없는 HEAD 의 깨끗함")
    func 가지없는HEAD() {
        #expect(apUnbornClean(index: .done(code: 0, out: ""), files: .done(code: 0, out: ""), others: .done(code: 0, out: "")) == true)
        #expect(apUnbornClean(index: .done(code: 1, out: ""), files: .done(code: 0, out: ""), others: .done(code: 0, out: "")) == false)
        #expect(apUnbornClean(index: .done(code: 0, out: ""), files: .done(code: 1, out: ""), others: .done(code: 0, out: "")) == false)
        #expect(apUnbornClean(index: .done(code: 0, out: ""), files: .done(code: 0, out: ""), others: .done(code: 0, out: "note.txt\0")) == false)
        #expect(apUnbornClean(index: .timedOut, files: .done(code: 0, out: ""), others: .done(code: 0, out: "")) == nil)
        #expect(apUnbornClean(index: .done(code: 128, out: ""), files: .done(code: 0, out: ""), others: .done(code: 0, out: "")) == nil)
        #expect(apUnbornClean(index: .done(code: 0, out: ""), files: .done(code: 0, out: "", err: "warning\n"), others: .done(code: 0, out: "")) == nil)
    }
}
