// 자율주행 규칙(AutopilotRules) — 화면 낱말 바꿈(2차 화면 다시 짜기 단계 3·4 에서 보드 Autopilot.swift 에 두었던 apScreenWords 를 2차 검토 G3 에서 옮김).
// 카드 글(규칙 apProbeCard 등과 보드가 만든 카드, cards.json 으로 할 일 세션이 읽음)과 엔진이 쓰는 글(run.json reason·inbox why·준비 줄의 엔진 글 등)은
// 모델 행동이 바뀌지 않게 원문을 그대로 두고, 보드가 보일 때만 이 표로 옛 낱말(단위·판정·멈출 선·승격·하네스 …)을 화면 낱말로 바꾼다.
//
// 바꾸는 것은 보드·엔진·규칙이 정한 꼬리표 글뿐이다. 사람·모델이 쓴 글이 끼어 있으면 그 조각은 건너뛴다(2차 검토 G3: 할 일 제목 "경로 카드 오른쪽 클릭",
// Jira 제목 "주식 상한가", 경로 src/카드/…·docs/판정 기준.md 까지 바뀌었다):
// - 쓰는 곳이 알려 준 끼운 값(keep: 할 일 제목·모델이 쓴 까닭·사용자 하네스 글 등) — 글 안의 그 조각과 겹치는 바꿈은 하지 않는다
// - 묶은 조각: 「…」·『…』·⟦…⟧(믿지 않는 자료 표시)·“…”·‘…’·`…`·"…"·'…'(ASCII 따옴표·백틱·“” ‘’ 는 같은 줄 안에서 닫힐 때만, 「『⟦ 는 닫히지 않으면 그 줄 끝까지)
// - 코드 울타리(```로 시작하는 줄부터 닫는 ``` 줄까지)와 인용 줄(앞 빈칸 뒤 > 로 시작하는 줄)
// - 경로·파일 꼴 낱말: 빈칸과 ( ) , · ; 、 로 가른 조각 가운데 / 나 \ 가 들었거나 ~ 로 시작하거나 이름.확장자(뒤에 :줄 번호)인 것.
//   표의 말이 그 조각을 통째로 품으면(예 "하네스(CLAUDE.md·.claude/·.mcp.json)를") 정한 꼬리표 글이므로 바꾼다
// 앞에서부터 차례로(긴 말 먼저) 바꾸고, 받침이 달라지는 낱말은 바로 뒤 조사(가/이·를/을·는/은·와/과·로/으로)를 맞춘다.
// 새 낱말에는 옛 낱말이 들어 있지 않아 두 번 거쳐도 같다
import Foundation

public let apScreenTable: [(String, String)] = [
    ("터미널로 이어받기", "직접 하기"),
    ("이미 사람이 이어받았습니다", "이미 사람이 직접 하고 있습니다"),
    ("사람이 이어받은 상태", "사람이 직접 하는 상태"),
    ("사람이 이어받음", "사람이 직접 함"),
    ("이어받을 세션", "직접 할 세션"),
    ("이어받은 동안", "직접 하는 동안"),
    ("이어받은 세션", "직접 하던 세션"),
    ("이어받기 전", "직접 하기 전"),
    ("이어받을 때", "직접 하기 시작할 때"),
    ("이어받은 뒤", "직접 하기 시작한 뒤"),
    ("하네스(CLAUDE.md·.claude/·.mcp.json)를", "프로젝트 규칙(CLAUDE.md·.claude/·.mcp.json)을"),
    ("미통과", "실패"),
    ("합치기·승격", "결과 리뷰"),
    ("승격 차례", "합치는 순서"),
    ("판정 비판 세션", "확인 방법 점검"),
    ("판정 비판", "확인 방법 점검"),
    ("비판 세션", "점검 세션"),
    ("비판 모델", "점검 모델"),
    ("반대 탐침", "확인 방법 시험"),
    ("탐침", "시험"),
    ("판정 명령", "확인 방법"),
    ("판정 시나리오", "확인 시나리오"),
    ("판정 미리 돌리기", "확인 방법 미리 돌려 보기"),
    ("판정 놓침", "확인 놓침"),
    ("모델 판정", "모델 확인"),
    ("판정하", "확인하"),
    ("판정", "확인 방법"),
    ("출발 카드", "출발 전 질문"),
    ("카드", "질문"),
    ("멈출 선", "한도선"),
    ("하네스 확인 지점", "프로젝트 규칙의 확인 지점"),
    ("하네스", "프로젝트 규칙"),
    ("미룬 사람 몫", "남겨 둔 일"),
    ("미룬 몫", "남겨 둔 일"),
    ("단위 상한", "할 일 한도"),
    ("상한", "한도"),
    ("단위", "할 일"),
    ("승격", "합치기"),
    ("원래 작업 트리", "원래 폴더"),
    ("버리는 작업 트리", "버리는 작업 폴더"),
    ("따로 작업 트리", "자율주행 작업 폴더"),
    ("원천", "시작점"),
    ("next_start 에 ", "남겨 둔 일로 "),
]

// 받침 — 한글 음절이면 받침이 있는지와 그 받침이 ㄹ 인지. 한글이 아니면 nil
private func batchim(_ c: Character?) -> (has: Bool, rieul: Bool)? {
    guard let u = c?.unicodeScalars.first?.value, (0xAC00...0xD7A3).contains(u) else { return nil }
    let t = (u - 0xAC00) % 28
    return (t != 0, t == 8)
}
private func hangul(_ c: Character?) -> Bool { batchim(c) != nil }

// 조사 짝(받침 없는 말 뒤, 받침 있는 말 뒤) — 긴 것부터 본다. 한 글자 조사는 뒤에 한글이 바로 이어지면(다른 낱말의 일부) 건드리지 않는다
private let particles: [(String, String)] = [("라는", "이라는"), ("라고", "이라고"), ("로", "으로"), ("가", "이"), ("를", "을"), ("는", "은"), ("와", "과")]

// 건너뛸 조각 — [lo, hi) 글자 차례. path 는 경로·파일 꼴 낱말(표의 말이 통째로 품으면 바꿔도 됨)
struct APScreenGuard: Equatable {
    let lo: Int, hi: Int, path: Bool
}

private let pairs: [Character: Character] = ["「": "」", "『": "』", "⟦": "⟧", "“": "”", "‘": "’", "`": "`", "\"": "\"", "'": "'"]
private let openToLineEnd: Set<Character> = ["「", "『", "⟦"]   // 닫히지 않으면 그 줄 끝까지(줄인 제목 "「긴 제목…")
private let multiLine: Set<Character> = ["「", "『", "⟦"]       // 줄을 넘어 닫혀도 된다
private let tokenStops: Set<Character> = ["(", ")", ",", "·", ";", "、", "「", "」", "『", "』", "⟦", "⟧", "“", "”", "‘", "’", "`", "\"", "'"]

private func isASCIILetter(_ c: Character?) -> Bool { c.map { $0.isASCII && $0.isLetter } ?? false }

// 경로·파일 꼴 낱말인가 — 끝의 문장 부호는 떼고 본다
func apScreenPathLike(_ token: [Character]) -> Bool {
    var t = token
    while let l = t.last, ".,:;!?".contains(l) { t.removeLast() }
    guard !t.isEmpty else { return false }
    if t.contains("/") || t.contains("\\") || t.first == "~" { return true }
    let s = String(t)
    return s.range(of: "^[^\\s.][^\\s]*\\.[A-Za-z][A-Za-z0-9]{0,9}(:[0-9]+(-[0-9]+)?)?$", options: .regularExpression) != nil
        || s.range(of: "^\\.[A-Za-z][A-Za-z0-9._-]*$", options: .regularExpression) != nil   // .mcp.json·.gitignore 같은 점 파일
}

func apScreenGuards(_ s: [Character], keep: [[Character]]) -> [APScreenGuard] {
    var out: [APScreenGuard] = []
    let n = s.count
    // 끼운 값
    for k in keep where !k.isEmpty && k.count <= n {
        var i = 0
        while i + k.count <= n {
            if s[i] == k[0], Array(s[i..<(i + k.count)]) == k { out.append(APScreenGuard(lo: i, hi: i + k.count, path: false)); i += k.count } else { i += 1 }
        }
    }
    // 줄 단위: 코드 울타리·인용 줄
    var lineStart = 0, fence: Int?
    while lineStart <= n {
        var e = lineStart
        while e < n, s[e] != "\n" { e += 1 }
        var f = lineStart
        while f < e, s[f] == " " || s[f] == "\t" { f += 1 }
        let isFence = f + 3 <= e && s[f] == "`" && s[f + 1] == "`" && s[f + 2] == "`"
        if let start = fence {
            if isFence { out.append(APScreenGuard(lo: start, hi: e, path: false)); fence = nil }
        } else if isFence {
            fence = lineStart
        } else if f < e, s[f] == ">" {
            out.append(APScreenGuard(lo: lineStart, hi: e, path: false))
        }
        if e >= n { break }
        lineStart = e + 1
    }
    if let start = fence { out.append(APScreenGuard(lo: start, hi: n, path: false)) }
    // 묶은 조각
    var i = 0
    while i < n {
        let c = s[i]
        guard let close = pairs[c] else { i += 1; continue }
        if c == "'", isASCIILetter(i > 0 ? s[i - 1] : nil), isASCIILetter(i + 1 < n ? s[i + 1] : nil) { i += 1; continue }   // don't 같은 생략 부호
        var j = i + 1
        while j < n, s[j] != close, multiLine.contains(c) || s[j] != "\n" { j += 1 }
        if j < n, s[j] == close {
            out.append(APScreenGuard(lo: i, hi: j + 1, path: false)); i = j + 1
        } else if openToLineEnd.contains(c) {
            var e = i
            while e < n, s[e] != "\n" { e += 1 }
            out.append(APScreenGuard(lo: i, hi: e, path: false)); i = e
        } else {
            i += 1
        }
    }
    // 경로·파일 꼴 낱말
    i = 0
    while i < n {
        if s[i].isWhitespace || tokenStops.contains(s[i]) { i += 1; continue }
        var j = i
        while j < n, !s[j].isWhitespace, !tokenStops.contains(s[j]) { j += 1 }
        if apScreenPathLike(Array(s[i..<j])) { out.append(APScreenGuard(lo: i, hi: j, path: true)) }
        i = j
    }
    return out
}

// [a, b) 를 바꾸면 건너뛸 조각을 건드리는가 — 경로 조각을 통째로 품는 바꿈(표의 말에 그 경로가 든 것)만 지나간다
private func blocked(_ a: Int, _ b: Int, _ gs: [APScreenGuard]) -> Bool {
    gs.contains { g in g.lo < b && a < g.hi && !(g.path && a <= g.lo && g.hi <= b) }
}

// 화면 낱말로 — keep 은 쓰는 곳이 끼운 사람·모델의 글(할 일 제목·까닭·인용 등). 빈 글·앞뒤 빈칸만 다른 값은 같은 것으로 본다
public func apScreenWords(_ text: String, keep: [String] = []) -> String {
    var s = Array(text)
    let keeps = keep.map { Array($0.trimmingCharacters(in: .whitespacesAndNewlines)) }.filter { !$0.isEmpty }
    for (old, new) in apScreenTable {
        let o = Array(old), nw = Array(new)
        guard s.count >= o.count, String(s).contains(old) else { continue }
        let gs = apScreenGuards(s, keep: keeps)
        let ob = batchim(o.last), nb = batchim(nw.last)
        let fix = ob != nil && nb != nil && (ob!.has != nb!.has || ob!.rieul != nb!.rieul)
        var out: [Character] = []
        out.reserveCapacity(s.count + 8)
        var i = 0
        while i < s.count {
            guard s[i] == o[0], i + o.count <= s.count, Array(s[i..<(i + o.count)]) == o, !blocked(i, i + o.count, gs) else {
                out.append(s[i]); i += 1; continue
            }
            out += nw
            i += o.count
            guard fix, let ob, let nb else { continue }
            for (bare, after) in particles {
                // 지금 붙은 조사(옛 말 받침에 맞는 꼴) → 새 말 받침에 맞는 꼴. 로/으로는 ㄹ 받침 뒤에서도 "로"
                let cur = Array(ob.has && !(bare == "로" && ob.rieul) ? after : bare)
                let want = Array(nb.has && !(bare == "로" && nb.rieul) ? after : bare)
                guard i + cur.count <= s.count, Array(s[i..<(i + cur.count)]) == cur, cur != want else { continue }
                let next: Character? = i + cur.count < s.count ? s[i + cur.count] : nil
                if cur.count == 1, hangul(next), !(bare == "로" && ["는", "도", "서", "써", "의", "만"].contains(next!)) { continue }
                if blocked(i, i + cur.count, gs) { break }
                out += want
                i += cur.count
                break
            }
        }
        s = out
    }
    return String(s)
}
