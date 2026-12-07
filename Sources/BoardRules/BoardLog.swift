// 보드 기록 파일(board.log) 자리와 쓰는 규칙 — 보드는 그대로 동작해야 하는 문제(단축키 등록 실패·AppleScript 오류 등)를 한 줄씩 남긴다.
// 쓰는 곳이 둘(EmbeddedTerminal.swift 의 boardLog, SettingsScreen.swift 의 AppleScript 오류 기록 — 둘 다 boardLog 를 거친다)이라 자리를 여기 한 곳에서 정한다.
// 시험 빌드(번들 id com.claude.board.dev, build-board.sh --dev)는 설치판 기록에 줄을 더하지 않게 시험 빌드 자율주행 뿌리 옆
// ~/Library/Application Support/Claude Board Dev/board.log 에 쓴다(다듬기 ⑬-1).
// 예전 설치판 boardLog 는 파일이 없으면 쓰지 않았고 파일을 만드는 길은 AppleScript 오류 하나뿐이라, 그 오류가 없던 Mac 에서는
// 바깥 탭 열기·되살리지 않은 탭·터미널 설정 거부 같은 줄이 모두 조용히 버려졌다. 이제 두 판 모두 처음 쓸 때 폴더·파일(0600)을 만들고,
// 파일이 boardLogLimit 을 넘으려 하면 board.log.1 하나로 돌려 쓴다(boardLogStep). 그 자리가 일반 파일이 아니거나(바로 가기·폴더) 하드 링크면 쓰지 않는다.
// 시각은 이 Mac 의 지역 시각에 시간대를 붙이고, 글의 제어 문자는 글자 표기로 바꾸며 한 줄 길이에 상한을 둔다(boardLogLine)
import Foundation

/// 시험 빌드의 번들 id — 잠금 파일·분산 알림 이름·자율주행 뿌리를 따로 쓰는 것과 같은 기준
public let boardDevBundleID = "com.claude.board.dev"

/// 보드 기록 파일 자리 — 설치판은 홈 폴더 아래 ~/.claude/notifier/board.log(hook 스크립트가 쓰는 폴더와 같은 자리)
public func boardLogPath(home: String) -> String {
    home + "/.claude/notifier/board.log"
}

/// 기록 파일 자리 — dev 면 시험 빌드 자리. 없을 때 만드는 것은 두 판 같다(boardLogStep)
public struct BoardLogPlace: Equatable, Sendable {
    public let path: String
    public let dev: Bool
    public init(path: String, dev: Bool) { self.path = path; self.dev = dev }
}

/// 이 앱이 쓰는 기록 파일 자리. 설치판(시험 빌드가 아닌 모든 번들 id·번들 id 없음)은 boardLogPath 그대로
public func boardLogPlace(bundleID: String?, home: String) -> BoardLogPlace {
    if bundleID == boardDevBundleID {
        return BoardLogPlace(path: home + "/Library/Application Support/Claude Board Dev/board.log", dev: true)
    }
    return BoardLogPlace(path: boardLogPath(home: home), dev: false)
}

/// 기록 파일 하나의 크기 상한(1 MB) — 넘으려 하면 돌려 쓴다. 남는 것은 지금 파일과 앞 파일 하나(.1)라 많아야 약 2 MB
public let boardLogLimit = 1 << 20

/// 돌려 쓸 때 앞 파일 자리 — 하나만 남긴다(더 앞의 것은 덮어써 지운다)
public func boardLogRotated(_ path: String) -> String { path + ".1" }

/// 기록 파일 자리의 지금 값 — 앱이 lstat(쓰기 전)·fstat(연 뒤)으로 떠 넘긴다
public struct BoardLogFile: Equatable, Sendable {
    public let size: Int
    public let regular: Bool   // 일반 파일(바로 가기·폴더·장치가 아님)
    public let links: Int      // 하드 링크 수
    public init(size: Int, regular: Bool, links: Int) { self.size = size; self.regular = regular; self.links = links }
}

/// 그 자리에 덧붙여도 되는가 — 일반 파일이고 하드 링크가 하나뿐일 때만. 바로 가기는 따라가지 않고, 하드 링크면 다른 파일 끝에 줄을 붙이고
/// 그 파일 권한을 0600 으로 좁히게 되므로 쓰지 않는다(그 줄은 버린다)
public func boardLogWritable(_ f: BoardLogFile) -> Bool { f.regular && f.links == 1 }

/// 한 줄을 쓰기 전에 할 일
public enum BoardLogStep: Equatable, Sendable {
    case create   // 파일이 없다 — 폴더를 만들고(새로 만드는 폴더만 0700) 파일을 0600 으로 새로 만들어 쓴다
    case append   // 있는 파일 끝에 덧붙인다
    case rotate   // 지금 파일을 boardLogRotated 자리로 옮기고(앞 것은 지움) 새로 만들어 쓴다. 옮기지 못하면 그 줄은 버린다(상한을 넘겨 자라지 않게)
    case skip     // 일반 파일이 아니거나 하드 링크다 — 쓰지 않는다
}

/// file 은 지금 파일 값(없으면 nil), adding 은 이번 줄의 바이트 수. 덧붙이면 상한을 넘을 때 돌려 쓰되,
/// 빈 파일은 돌려 쓰지 않는다(상한보다 긴 한 줄이 빈 앞 파일만 남기고 사라지지 않게)
public func boardLogStep(file: BoardLogFile?, adding: Int, limit: Int = boardLogLimit) -> BoardLogStep {
    guard let file else { return .create }
    guard boardLogWritable(file) else { return .skip }
    return file.size > 0 && file.size > limit - adding ? .rotate : .append
}

/// 기록 한 줄의 글 길이 상한(글자 수, 시각 뒤 글만) — 넘으면 앞부분만 남기고 줄인 글자 수를 적는다
public let boardLogLineMax = 2000

/// 기록 한 줄 — "2026-12-07 14:05:09 +0900 <글>" 와 줄바꿈. 예전 꼴(Date 의 글자: UTC 와 +0000)과 같은 모양에 이 Mac 의 지역 시각을 쓴다.
/// 글의 제어 문자는 글자 표기로 바꿔 한 기록이 늘 한 줄이고 cat 으로 볼 때 터미널을 움직이지 않게 한다: 줄바꿈(\r\n·\n·\r)은 \n, 탭은 \t,
/// 나머지 C0·DEL·C1·줄 나눔(U+2028·U+2029)은 \u{1B} 꼴. 글이 boardLogLineMax 를 넘으면 앞부분과 "…(n자 줄임)"
public func boardLogLine(_ message: String, at date: Date, timeZone: TimeZone) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.calendar = Calendar(identifier: .gregorian)
    f.timeZone = timeZone
    f.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
    var text = ""
    for v in message.replacingOccurrences(of: "\r\n", with: "\n").unicodeScalars {
        switch v.value {
        case 0x0A, 0x0D: text += "\\n"
        case 0x09: text += "\\t"
        case 0x00..<0x20, 0x7F, 0x80...0x9F, 0x2028, 0x2029: text += "\\u{" + String(v.value, radix: 16, uppercase: true) + "}"
        default: text.unicodeScalars.append(v)
        }
    }
    if text.count > boardLogLineMax { text = String(text.prefix(boardLogLineMax)) + "…(\(text.count - boardLogLineMax)자 줄임)" }
    return "\(f.string(from: date)) \(text)\n"
}
