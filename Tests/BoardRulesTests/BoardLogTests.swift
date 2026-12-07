// 보드 기록 파일 자리(BoardLog.swift) 시험 — 옮기기 전 두 곳(boardLog 의 NSHomeDirectory() + "/.claude/notifier/board.log",
// AppleScript 오류 기록의 (NSHomeDirectory() as NSString).appendingPathComponent(".claude/notifier/board.log"))이 만들던 글자와 같은지 본다.
// 시험 빌드(com.claude.board.dev)만 따로 자리(다듬기 ⑬-1), 설치판은 번들 id 가 무엇이든(없어도) 옛 자리 그대로.
// 쓰기 전 할 일(만들기·덧붙이기·돌려 쓰기)과 한 줄 꼴(지역 시각 + 시간대, 줄바꿈은 \n 글자로)도 여기서 본다
import Foundation
import Testing
import BoardRules

struct BoardLogTests {
    @Test("옮기기 전 두 곳의 글자와 같다", arguments: ["/Users/a", "/Users/max mac", "/Users/한글 이름", "/var/root"])
    func sameAsBefore(home: String) {
        let old1 = home + "/.claude/notifier/board.log"
        let old2 = (home as NSString).appendingPathComponent(".claude/notifier/board.log")
        #expect(boardLogPath(home: home) == old1)
        #expect(boardLogPath(home: home) == old2)
    }

    struct PlaceRow: Sendable, CustomTestStringConvertible {
        let note: String
        let bundleID: String?
        let path: String
        let dev: Bool
        var testDescription: String { note }
    }

    @Test("설치판은 옛 자리 그대로, 시험 빌드만 따로 자리", arguments: [
        PlaceRow(note: "설치판", bundleID: "com.claude.board", path: "/Users/a/.claude/notifier/board.log", dev: false),
        PlaceRow(note: "번들 id 없음(swift run 등)", bundleID: nil, path: "/Users/a/.claude/notifier/board.log", dev: false),
        PlaceRow(note: "다른 번들 id", bundleID: "com.example.other", path: "/Users/a/.claude/notifier/board.log", dev: false),
        PlaceRow(note: "대소문자만 다른 번들 id 는 시험 빌드가 아니다", bundleID: "com.claude.board.DEV", path: "/Users/a/.claude/notifier/board.log", dev: false),
        PlaceRow(note: "시험 빌드", bundleID: "com.claude.board.dev", path: "/Users/a/Library/Application Support/Claude Board Dev/board.log", dev: true),
    ])
    func place(_ r: PlaceRow) {
        let p = boardLogPlace(bundleID: r.bundleID, home: "/Users/a")
        #expect(p.path == r.path)
        #expect(p.dev == r.dev)
        if !r.dev { #expect(p.path == boardLogPath(home: "/Users/a")) }
    }

    struct StepRow: Sendable, CustomTestStringConvertible {
        let note: String
        let size: Int?
        let adding: Int
        let step: BoardLogStep
        var testDescription: String { note }
    }

    @Test("쓰기 전 할 일 — 없으면 만들고(설치판도), 1 MB 를 넘으려 하면 돌려 쓴다", arguments: [
        StepRow(note: "파일이 없으면 만든다(예전 설치판은 쓰지 않고 버렸다)", size: nil, adding: 40, step: .create),
        StepRow(note: "파일이 없으면 상한보다 긴 줄이어도 만든다", size: nil, adding: (1 << 20) + 1, step: .create),
        StepRow(note: "있으면 덧붙인다", size: 1000, adding: 40, step: .append),
        StepRow(note: "덧붙여 꼭 1 MB 면 덧붙인다", size: (1 << 20) - 40, adding: 40, step: .append),
        StepRow(note: "덧붙이면 1 MB 를 넘으면 돌려 쓴다", size: (1 << 20) - 39, adding: 40, step: .rotate),
        StepRow(note: "이미 1 MB 를 넘은 파일(예전 판이 키운 것)도 돌려 쓴다", size: 5 << 20, adding: 1, step: .rotate),
        StepRow(note: "빈 파일은 상한보다 긴 줄이어도 돌려 쓰지 않는다(빈 앞 파일만 남지 않게)", size: 0, adding: (1 << 20) + 1, step: .append),
    ])
    func step(_ r: StepRow) {
        #expect(boardLogStep(size: r.size, adding: r.adding) == r.step)
    }

    @Test("상한은 1 MB, 앞 파일은 .1 하나") func limit() {
        #expect(boardLogLimit == 1_048_576)
        #expect(boardLogStep(size: 10, adding: 10, limit: 15) == .rotate)
        #expect(boardLogRotated("/Users/a/.claude/notifier/board.log") == "/Users/a/.claude/notifier/board.log.1")
    }

    struct LineRow: Sendable, CustomTestStringConvertible {
        let note: String
        let message: String
        let zone: String
        let line: String
        var testDescription: String { note }
    }

    // 2026-12-07 05:06:07 UTC
    static let at = Date(timeIntervalSince1970: 1_796_619_967)

    @Test("한 줄 꼴 — 이 Mac 의 지역 시각에 시간대, 줄바꿈은 글자로", arguments: [
        LineRow(note: "UTC 면 예전 꼴(Date 의 글자)과 같다", message: "바깥 탭 열기: opened", zone: "UTC",
                line: "2026-12-07 05:06:07 +0000 바깥 탭 열기: opened\n"),
        LineRow(note: "서울은 +0900", message: "바깥 탭 열기: opened", zone: "Asia/Seoul",
                line: "2026-12-07 14:06:07 +0900 바깥 탭 열기: opened\n"),
        LineRow(note: "30분 단위 시간대", message: "x", zone: "Asia/Kolkata", line: "2026-12-07 10:36:07 +0530 x\n"),
        LineRow(note: "서쪽 시간대는 전날일 수 있다", message: "x", zone: "America/Los_Angeles", line: "2026-12-06 21:06:07 -0800 x\n"),
        LineRow(note: "글 안의 줄바꿈(\\n·\\r\\n·\\r)은 \\n 글자로 — 기록 하나가 늘 한 줄",
                message: "-1743 첫 줄\n2026-12-07 00:00:00 +0000 가짜 줄\r\n셋\r넷", zone: "UTC",
                line: "2026-12-07 05:06:07 +0000 -1743 첫 줄\\n2026-12-07 00:00:00 +0000 가짜 줄\\n셋\\n넷\n"),
    ])
    func line(_ r: LineRow) throws {
        let zone = try #require(TimeZone(identifier: r.zone))
        #expect(boardLogLine(r.message, at: Self.at, timeZone: zone) == r.line)
    }

    @Test("UTC 줄의 시각 부분은 예전에 쓰던 Date 의 글자와 같다") func sameAsDateDescription() {
        #expect(boardLogLine("m", at: Self.at, timeZone: TimeZone(identifier: "UTC")!) == "\(Self.at) m\n")
    }
}
