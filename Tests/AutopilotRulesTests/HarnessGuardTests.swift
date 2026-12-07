// 모델 세션을 띄우기 전의 하네스 다시 재기(Sources/AutopilotRules/HarnessGuard.swift, 3.4.1) 시험 — 가짜 어댑터(지금 하네스 지문)로
// 출발 때 기준과 견준 결과(띄움·일시정지 까닭)를 본다
import Foundation
import Testing
import AutopilotRules

struct FakeHarnessFiles: APHarnessFiles {
    let now: [APHarnessMark]
    func scan(_ folders: [String]) -> [APHarnessMark] { now.filter { folders.contains($0.folder) } }
}

private func m(_ path: String, _ mark: String, _ folder: String = "/w/a") -> APHarnessMark { APHarnessMark(folder: folder, path: path, mark: mark) }

struct GuardRow: Row {
    let note: String
    let base: [APHarnessMark]?
    let now: [APHarnessMark]
    var folders = ["/w/a"]
    let drift: [APHarnessDrift]
    let paused: Bool
}

private let start = [m("CLAUDE.md", "aa/10"), m(".claude/settings.json", "bb/20"), m(".claude/hooks/pre.sh", "cc/30")]
private let guardRows: [GuardRow] = [
    .init(note: "출발 때와 같으면 띄움", base: start, now: start, drift: [], paused: false),
    .init(note: "판정 뒤 .claude/settings.json 이 바뀌면 띄우지 않고 일시정지", base: start,
          now: [m("CLAUDE.md", "aa/10"), m(".claude/settings.json", "dd/90"), m(".claude/hooks/pre.sh", "cc/30")],
          drift: [APHarnessDrift(path: ".claude/settings.json", change: "changed")], paused: true),
    .init(note: "없던 .claude/settings.local.json 이 생기면(없는 자리로 옮겨 온 폴더 등) 일시정지", base: [m("CLAUDE.md", "aa/10")],
          now: [m("CLAUDE.md", "aa/10"), m(".claude/settings.local.json", "ee/40")],
          drift: [APHarnessDrift(path: ".claude/settings.local.json", change: "added")], paused: true),
    .init(note: "hook 스크립트가 없어져도 일시정지", base: start, now: [m("CLAUDE.md", "aa/10"), m(".claude/settings.json", "bb/20")],
          drift: [APHarnessDrift(path: ".claude/hooks/pre.sh", change: "removed")], paused: true),
    .init(note: "바로 가기로 바뀌면(지문 꼴이 종류로) 일시정지", base: start,
          now: [m("CLAUDE.md", "aa/10"), m(".claude/settings.json", "link:/tmp/x/0"), m(".claude/hooks/pre.sh", "cc/30")],
          drift: [APHarnessDrift(path: ".claude/settings.json", change: "changed")], paused: true),
    .init(note: "폴더가 여럿이면 폴더 이름을 붙임", base: [m("CLAUDE.md", "aa/10", "/w/a"), m("CLAUDE.md", "aa/10", "/w/b")],
          now: [m("CLAUDE.md", "aa/10", "/w/a"), m("CLAUDE.md", "zz/11", "/w/b")], folders: ["/w/a", "/w/b"],
          drift: [APHarnessDrift(path: "b/CLAUDE.md", change: "changed")], paused: true),
    .init(note: "기준이 없으면(출발 때 지문이 없는 옛 실행) 보지 않음", base: nil, now: [m(".claude/settings.json", "dd/90")], drift: [m(".claude/settings.json", "dd/90")].map { APHarnessDrift(path: $0.path, change: "added") }, paused: false),
]

@Suite("자율주행 하네스 다시 재기(3.4.1)") struct HarnessGuardTests {
    @Test("모델 세션 전: 기준과 같으면 띄우고 다르면 일시정지", arguments: guardRows)
    func 다시재기(_ r: GuardRow) {
        if let b = r.base { #expect(apHarnessDrift(base: b, now: r.now) == r.drift) }
        let why = apHarnessGuard(base: r.base, folders: r.folders, files: FakeHarnessFiles(now: r.now))
        #expect((why != nil) == r.paused)
        if let w = why { #expect(w.hasPrefix("보안: 하네스가 출발 때와 달라(") && !w.contains("—")) }
    }

    @Test("끝 이름이 같은 두 폴더도 따로 견준다(한쪽 바뀜이 가려지지 않게)")
    func 폴더겹침() {
        let base = [m("CLAUDE.md", "aa/10", "/w/x/app"), m("CLAUDE.md", "aa/10", "/w/y/app")]
        let now = [m("CLAUDE.md", "aa/10", "/w/x/app"), m("CLAUDE.md", "zz/11", "/w/y/app")]
        #expect(apHarnessDrift(base: base, now: now) == [APHarnessDrift(path: "app/CLAUDE.md", change: "changed")])
        // 차례가 바뀌어도(뒤 폴더가 앞 값을 덮던 꼴) 그대로 잡는다
        #expect(apHarnessDrift(base: base.reversed(), now: now.reversed()).count == 1)
        #expect(apHarnessGuard(base: base, folders: ["/w/x/app", "/w/y/app"], files: FakeHarnessFiles(now: now)) != nil)
    }

    @Test("돌려받을 때의 새 기준: 이어받은 동안 바뀐 것만 받아들이고 그 앞의 바뀜은 그대로 둔다")
    func 새기준() {
        let key = { (x: APHarnessMark) in x.path }
        let base = [m(".claude/settings.json", "s0/1"), m("CLAUDE.md", "c0/1"), m(".claude/hooks/a.sh", "h0/1")]
        // 이어받을 때: settings.json 은 이미 바뀌어 있었고(그 앞 바뀜), CLAUDE.md·hooks/a.sh 는 기준과 같았다
        let mark = [".claude/settings.json": "s1/1", "CLAUDE.md": "c0/1", ".claude/hooks/a.sh": "h0/1"]
        // 돌려줄 때: 사람이 CLAUDE.md 를 고치고 hooks/a.sh 를 지우고 rules/r.md 를 새로 만들었다
        let now = [m(".claude/settings.json", "s1/1"), m("CLAUDE.md", "c2/1"), m(".claude/rules/r.md", "r2/1")]
        let rebased = apHarnessRebase(base: base, mark: mark, now: now, markKey: key)
        #expect(Set(rebased.map { "\($0.path)=\($0.mark)" }) == ["CLAUDE.md=c2/1", ".claude/rules/r.md=r2/1", ".claude/settings.json=s0/1"])
        // 그래서 다음 모델 세션 앞에서 이어받기 전 바뀜(settings.json)만 다시 걸린다
        #expect(apHarnessDrift(base: rebased, now: now) == [APHarnessDrift(path: ".claude/settings.json", change: "changed")])
        // 이어받기 전에 새로 생긴 파일도 받아들이지 않는다
        let r2 = apHarnessRebase(base: [m("CLAUDE.md", "c0/1")], mark: ["CLAUDE.md": "c0/1", ".claude/settings.local.json": "l1/1"],
                                 now: [m("CLAUDE.md", "c0/1"), m(".claude/settings.local.json", "l1/1")], markKey: key)
        #expect(r2 == [m("CLAUDE.md", "c0/1")])
        // 열쇠가 겹쳐 엉뚱한 값과 견주게 되면 기준을 그대로 둔다(닫힌 쪽)
        let r3 = apHarnessRebase(base: [m("CLAUDE.md", "c0/1", "/w/x/app")], mark: ["app/CLAUDE.md": "other/9"],
                                 now: [m("CLAUDE.md", "c5/1", "/w/x/app")], markKey: { ($0.folder as NSString).lastPathComponent + "/" + $0.path })
        #expect(r3 == [m("CLAUDE.md", "c0/1", "/w/x/app")])
    }

    @Test("이어받기 표지 열쇠가 폴더를 가릴 수 없으면(끝 이름 겹침) 기준을 바꾸지 않을 것")
    func 열쇠겹침() {
        #expect(apHarnessMarkKeysAmbiguous(["/w/x/app", "/w/y/app"]))
        #expect(!apHarnessMarkKeysAmbiguous(["/w/x/app", "/w/y/web"]))
        #expect(!apHarnessMarkKeysAmbiguous(["/w/x/app"]))
    }

    @Test("까닭 글은 세 곳까지와 나머지 수")
    func 글() {
        let base = (1...5).map { m(".claude/rules/r\($0).md", "a/1") }
        let now = (1...5).map { m(".claude/rules/r\($0).md", "b/1") }
        let w = apHarnessGuard(base: base, folders: ["/w/a"], files: FakeHarnessFiles(now: now)) ?? ""
        #expect(w.contains("(.claude/rules/r1.md 바뀜, .claude/rules/r2.md 바뀜, .claude/rules/r3.md 바뀜 외 2곳)"))
        #expect(apHarnessGuard(base: base, folders: [], files: FakeHarnessFiles(now: now)) == nil, "폴더가 없으면 보지 않음")
    }
}
