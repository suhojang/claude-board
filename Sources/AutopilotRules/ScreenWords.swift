// 자율주행 규칙(AutopilotRules) — 화면 낱말 바꿈(2차 화면 다시 짜기 단계 3·4 에서 보드 Autopilot.swift 에 두었던 apScreenWords 를 2차 검토 G3 에서 옮김).
// 카드 글(규칙 apProbeCard 등과 보드가 만든 카드, cards.json 으로 할 일 세션이 읽음)과 엔진이 쓰는 글(run.json reason·inbox why·준비 줄의 엔진 글 등)은
// 모델 행동이 바뀌지 않게 원문을 그대로 두고, 보드가 보일 때만 이 표로 옛 낱말(단위·판정·멈출 선·승격·하네스 …)을 화면 낱말로 바꾼다.
//
// 바꾸는 것은 보드·엔진·규칙이 정한 꼬리표 글뿐이다. 사람·모델이 쓴 글이 끼어 있으면 그 조각은 건너뛴다(2차 검토 G3: 할 일 제목 "경로 카드 오른쪽 클릭",
// Jira 제목 "주식 상한가", 경로 src/카드/…·docs/판정 기준.md 까지 바뀌었다):
// - 쓰는 곳이 알려 준 끼운 값(keep: 할 일 제목·모델이 쓴 까닭·사용자 하네스 글 등) — 글 안의 그 조각과 겹치는 바꿈은 하지 않는다
// - 묶은 조각: 「…」·『…』·⟦…⟧(믿지 않는 자료 표시)·«…»(사람이 친 요청, 확인 놓침)·“…”·‘…’·`…`·"…"·'…'(ASCII 따옴표·백틱·“” ‘’ 는 같은 줄 안에서
//   닫힐 때만, 「『⟦« 는 닫히지 않으면 그 줄 끝까지, 안에 같은 묶음이 겹치면 바깥 닫는 글자까지 — 2차 최종 검토)
// - 코드 울타리(```로 시작하는 줄부터 닫는 ``` 줄까지)와 인용 줄(앞 빈칸 뒤 > 로 시작하는 줄)
// - 경로·파일 꼴 낱말: 빈칸과 ( ) , · ; 、 로 가른 조각 가운데 / 나 \ 가 들었거나 ~ 로 시작하거나 이름.확장자(뒤에 :줄 번호)인 것.
//   표의 말이 그 조각을 통째로 품으면(예 "하네스(CLAUDE.md·.claude/·.mcp.json)를") 정한 꼬리표 글이므로 바꾼다
// 표의 말은 앞이 한글이 아닐 때만(낱말 가운데를 바꾸지 않음: "이상한"·"원천징수"). 한 낱말 줄(카드·상한·단위·판정·원천·탐침·승격·하네스)은
// 정한 구절일 때만 바꾼다(디버거 1: "온도 단위를 섭씨로"·"트럼프 카드 게임의 승격 규칙"·"카드사마다"는 그대로) — wordRules 참고.
// 앞에서부터 차례로(긴 말 먼저) 바꾸고, 받침이 달라지는 낱말은 바로 뒤 조사(가/이·를/을·는/은·와/과·로/으로)를 맞춘다.
// 새 낱말에는 옛 낱말이 들어 있지 않아 두 번 거쳐도 같다
import Foundation

public let apScreenTable: [(String, String)] = [
    ("터미널로 이어받기", "직접 하기"),
    ("세트 이어 쓰기", "자율주행 지시 다시 쓰기"),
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
    ("판정 미리 돌리기 카드", "확인 방법 미리 돌려 보기 질문"),
    ("판정 미리 돌리기", "확인 방법 미리 돌려 보기"),
    ("판정 놓침", "확인 놓침"),
    ("모델 판정", "모델 확인"),
    ("단위 판정", "할 일 확인 방법"),
    ("판정하", "확인하"),
    ("판정합", "확인합"),
    ("판정한", "확인한"),
    ("판정할", "확인할"),
    ("판정(시나리오)", "확인 방법(시나리오)"),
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

// 한 낱말 줄의 구절 조건 — 낱말 W 는 아래 가운데 하나일 때만 바꾼다(앞이 한글이 아닐 것은 모든 줄 공통):
// ① 빈칸 + 숫자(단위 3/5·카드 2) ② 빈칸 + 정한 뒷말(next: 단위 id·판정 명령·하네스 정책 …, 그 뒷말에 조사가 붙어도)
// ③ 조사(가·를·마다·에서 …)나 문장 부호·글 끝이 바로 붙고, 앞이 정한 앞말(leftWords: 이·다음·지난 …)·글이나 절의 첫머리(문장 부호 뒤)·
//    끼운 값이나 묶은 조각 바로 뒤이거나, 조사 뒤 낱말이 정한 풀이말(verbs: 판정을 돌려·단위를 시작 …)로 시작할 때.
// 정한 말은 규칙·엔진·보드가 쓰는 꼬리표 글에서 모았다. 목록에 없는 구절은 옛 낱말 그대로 보인다(사람 글을 바꾸는 것보다 낫다)
private struct WordRule { let next: [String]; let verbs: [String] }
private let wordRules: [String: WordRule] = [
    "판정": WordRule(next: ["명령", "시나리오", "고치기", "고치", "미리", "놓침", "비판", "샌드박스", "임시", "그대로", "전에", "전부터", "통과", "실패", "쪽",
                           "바꾸기", "글", "시간", "걸음", "뒤", "결과", "증거", "차례", "설정", "자리", "파일", "출력", "단계", "차이", "기록", "사본", "고정본", "방식", "대상"],
                    verbs: ["돌", "통과", "약", "고치", "고칩", "일하기", "보", "없", "띄", "막", "그대로", "출발", "바꾸", "바꿔", "쓸", "찾", "끊", "망", "샌드박스",
                            "실패", "지나", "넘", "거치", "다시", "모두", "늘", "결과", "부르", "스스로", "틀린", "반례", "전", "바뀌", "바뀐", "약해"]),
    "단위": WordRule(next: ["id", "폴더", "목록", "하나", "보고서", "보고", "티켓", "기록", "판정", "확인", "사이", "번호", "시작", "정의", "세션", "크기", "결과",
                           "차례", "줄", "글", "칸", "자리", "근거", "가지", "작업", "커밋", "이름", "제목", "상태", "행", "단계", "전체", "n", "상한", "한도", "예상",
                           "check", "종류"],
                    verbs: ["시작", "끝", "넣", "빼", "뺍", "고르", "골", "건너", "맡", "합치", "합쳐", "묶", "가", "갑", "보", "없", "있", "남", "만들", "스토리",
                            "다시", "이어", "하", "돌", "멈", "마치", "마친", "기다", "통과", "실패", "모두", "늘", "새로"]),
    "카드": WordRule(next: ["id", "답", "글", "초안", "감", "목록", "하나", "종류"],
                    verbs: ["묻", "물", "답", "보", "고르", "골", "넘", "남", "만들", "띄", "다시", "없", "있"]),
    "상한": WordRule(next: [], verbs: ["닿", "넘", "가깝", "도달", "걸"]),
    "원천": WordRule(next: ["항목", "자리", "칸", "키", "글"], verbs: ["쓰", "읽", "가져", "고르"]),
    "탐침": WordRule(next: ["대상", "결과", "증거", "걸음", "카드"], verbs: ["돌", "다시", "걸", "통과"]),
    "승격": WordRule(next: ["뒤", "병합", "단계", "때", "전"], verbs: ["기다", "하", "마치", "마친", "누르", "누를"]),
    "하네스": WordRule(next: ["확인", "고치기", "고치", "바뀜", "정책", "자리", "사본", "기준", "지문", "읽기", "글", "파일", "변경", "쓰기", "검사", "끝"],
                     verbs: ["고치", "바꾸", "바꿨", "바뀌", "바뀐", "읽", "보", "따르", "따름", "지키"]),
]
// 한 낱말 줄 앞에 와도 되는 말(꼬리표 글의 꾸밈말·앞 낱말)
private let leftWords: Set<String> = [
    "이", "그", "새", "한", "첫", "두", "각", "모든", "다음", "앞", "앞선", "뒤", "지금", "이번", "지난", "남은", "끝난", "빠진", "다른", "같은", "맡은", "도는",
    "있는", "없는", "고친", "고른", "뺀", "넣은", "든", "본", "갈", "기대는", "마지막", "통과한", "실패한", "건너뛴", "멈춘", "버린", "합친", "바뀐", "바꾼", "남긴",
    "어느", "의", "및", "또는", "곧", "그대로", "시간", "비용", "읽기", "합계", "크기", "쪽", "출발", "모델", "돌려주기", "기준", "저장소", "사용자", "바깥",
    "대기열", "고정본으로",
    // 영문 키·숫자 뒤에 띄어 쓴 조사("SHOP-1 에 단위", "c1 가 단위의")
    "가", "을", "를", "은", "는", "에", "와", "과", "로", "으로", "에서",
]
// 수·단위가 붙은 앞말("30분 상한", "파일 200개 상한")
private func countWord(_ t: String) -> Bool {
    t.range(of: "^[0-9][0-9.,]*(분|초|개|시간|줄|번|차|%|%p|KB|MB|USD)?$", options: .regularExpression) != nil
}
// 가운뎃점으로 이어 쓴 꼬리표 목록("판정·하네스", "단위·카드·건너뜀")에서 뒤에 와도 되는 말
private let listPartners = ["하네스", "프로젝트", "판정", "확인", "단위", "할", "카드", "질문", "건너뜀", "기록", "지시", "새", "시나리오", "탐침", "시험", "반례", "한도", "상한"]
// 낱말 바로 뒤에 붙는 조사(한글이 이어지는 동안 통째로 견줌)
private let wordParticles: Set<String> = [
    "이", "가", "을", "를", "은", "는", "과", "와", "의", "도", "만", "로", "으로", "에", "에서", "에게", "에는", "에도", "에서는", "에서도", "으로는", "로는",
    "으로도", "로도", "마다", "별", "별로", "부터", "까지", "보다", "이나", "나", "이며", "이고", "라", "이라", "라는", "이라는", "라고", "이라고", "처럼",
    "이면", "면", "이라도", "라도", "들", "들이", "들을", "들은", "들의", "들에", "들도", "만큼", "뿐",
    "부터의", "부터로", "부터는", "까지의", "에서의", "으로의", "로의", "과의", "와의", "대로", "이란", "란",
]
// 절의 첫머리로 보는 앞 글자(이 글자 뒤 빈칸 다음이나 바로 다음)
private let clauseMarks: Set<Character> = ["(", "[", "{", "\n", ".", ":", "·", ",", ";", "-", "!", "?", "'", "\"", "「", "『", "“", "‘", ">", "<", "|", "=", "、", "→"]
// 묶은 조각이어도 꼬리표 글로 보는 것(보드 글이 따옴표로 묶은 상태 이름)
private let quotedLabels: Set<String> = ["상한에서 멈춤"]

// 건너뛸 조각 — [lo, hi) 글자 차례. path 는 경로·파일 꼴 낱말(표의 말이 통째로 품으면 바꿔도 됨)
struct APScreenGuard: Equatable {
    let lo: Int, hi: Int, path: Bool
}

private let pairs: [Character: Character] = ["「": "」", "『": "』", "⟦": "⟧", "«": "»", "“": "”", "‘": "’", "`": "`", "\"": "\"", "'": "'"]
private let openToLineEnd: Set<Character> = ["「", "『", "⟦", "«"]   // 닫히지 않으면 그 줄 끝까지(줄인 제목 "「긴 제목…")
private let multiLine: Set<Character> = ["「", "『", "⟦", "«"]       // 줄을 넘어 닫혀도 되고, 안에 같은 묶음이 겹치면 바깥 닫는 글자까지(「카드 「단위」 화면」)
private let tokenStops: Set<Character> = ["(", ")", ",", "·", ";", "、", "「", "」", "『", "』", "⟦", "⟧", "«", "»", "“", "”", "‘", "’", "`", "\"", "'"]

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
        var j = i + 1, depth = 0
        while j < n, multiLine.contains(c) || s[j] != "\n" {
            if multiLine.contains(c), s[j] == c { depth += 1 }                  // 겹친 같은 묶음(2차 최종 검토: 안쪽 닫는 글자에서 막기가 끝나지 않게)
            else if s[j] == close { if depth == 0 { break }; depth -= 1 }
            j += 1
        }
        if j < n, s[j] == close {
            if !quotedLabels.contains(String(s[(i + 1)..<j])) { out.append(APScreenGuard(lo: i, hi: j + 1, path: false)) }
            i = j + 1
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
        if apScreenPathLike(Array(s[i..<j])) { out.append(APScreenGuard(lo: i, hi: parenPathEnd(s, i, j) ?? j, path: true)) }
        i = j
    }
    return out
}

// 괄호 끝 칸의 빈칸 든 경로(2차 최종 검토 3 사소함): 엔진 글 "(실행 id, ~/work/결제 카드 2)"(같은 경로 자리의 물러남·끝 정리 글)처럼 ( 나 같은 줄의
// 열린 괄호 안 , 바로 뒤에서 / 나 ~ 로 시작한 경로는, 그 뒤 같은 줄에 다른 ( , 없이 닫는 ) 가 오면 거기까지 경로로 본다(전에는 빈칸 뒤 조각의
// "카드 2"·"판정 결과" 가 바뀌었다). 그 사이 낱말은 바꾸지 않는다(경로를 바꾸는 것보다 옛 낱말이 보이는 쪽이 낫다). 경로 끝 빈칸은 뺀다
private func parenPathEnd(_ s: [Character], _ i: Int, _ j: Int) -> Int? {
    guard s[i] == "/" || s[i] == "~" else { return nil }
    var b = i - 1
    while b >= 0, s[b] == " " { b -= 1 }
    guard b >= 0, s[b] == "(" || s[b] == "," else { return nil }
    if s[b] == "," {   // 같은 줄 앞에 닫히지 않은 ( 가 있어야 괄호 안
        var k = b - 1, depth = 0, open = false
        while k >= 0, s[k] != "\n" {
            if s[k] == ")" { depth += 1 } else if s[k] == "(" { if depth == 0 { open = true; break }; depth -= 1 }
            k -= 1
        }
        guard open else { return nil }
    }
    var e = j
    while e < s.count, s[e] != "\n", s[e] != "(", s[e] != ",", s[e] != ")" { e += 1 }
    guard e < s.count, s[e] == ")" else { return nil }
    var hi = e
    while hi > j, s[hi - 1] == " " { hi -= 1 }
    return hi
}

// [a, b) 를 바꾸면 건너뛸 조각을 건드리는가 — 경로 조각을 통째로 품는 바꿈(표의 말에 그 경로가 든 것)만 지나간다
private func blocked(_ a: Int, _ b: Int, _ gs: [APScreenGuard]) -> Bool {
    gs.contains { g in g.lo < b && a < g.hi && !(g.path && a <= g.lo && g.hi <= b) }
}

// 글자 하나가 띄어쓰기·문장 부호가 아닌 낱말 글자인가(한글·영문·숫자)
private func wordChar(_ c: Character) -> Bool { c.isLetter || c.isNumber || c == "_" }

// 한 낱말 줄 W([i, i+len))가 정한 구절인가
private func wordOK(_ s: [Character], _ i: Int, _ len: Int, _ rule: WordRule, _ gs: [APScreenGuard]) -> Bool {
    let n = s.count, j = i + len
    // 뒤: 조사(한글이 이어지는 동안)
    var k = j
    while k < n, hangul(s[k]) { k += 1 }
    let tail = String(s[j..<k])
    if !tail.isEmpty && !wordParticles.contains(tail) { return false }   // 다른 낱말의 일부(카드사·원천징수·단위테스트)
    // 그 뒤의 낱말(빈칸 하나 건너)
    func token(from a: Int) -> String {
        var e = a
        while e < n, wordChar(s[e]) { e += 1 }
        return String(s[a..<e])
    }
    let spaced = k < n && s[k] == " "
    let next = spaced ? token(from: k + 1) : ""
    if tail.isEmpty, spaced {
        if let f = next.first, f.isASCII, f.isNumber { return true }                       // ① 단위 3
        if rule.next.contains(where: { next == $0 || (next.hasPrefix($0) && (wordParticles.contains(String(next.dropFirst($0.count))) || $0.count >= 2)) }) { return true }   // ②
    }
    // 가운뎃점 목록("판정·하네스")은 뒤 말이 꼬리표 목록일 때
    if tail.isEmpty, k < n, s[k] == "·" {
        let after = token(from: k + 1)
        if listPartners.contains(where: { after.hasPrefix($0) }) { return true }
    }
    // ③ 조사·문장 부호·끝(빈칸 뒤 따옴표·괄호로 끼운 값이 와도) — 앞이 정한 앞말·첫머리·끼운 값 뒤이거나, 조사 뒤 풀이말이 정한 것
    if tail.isEmpty, k < n, wordChar(s[k]) { return false }
    if tail.isEmpty, spaced, !next.isEmpty { return false }
    if !tail.isEmpty, spaced, rule.verbs.contains(where: { next.hasPrefix($0) }) { return true }
    var b = i - 1
    while b >= 0, s[b] == " " { b -= 1 }
    if b < 0 { return true }
    if clauseMarks.contains(s[b]) || gs.contains(where: { $0.hi == b + 1 && !$0.path }) { return true }
    // 바로 앞 낱말이 경로·파일 꼴 조각의 일부면(빈칸 든 경로 "~/Desktop/새 카드" 의 뒷조각) 바꾸지 않는다(2차 최종 검토)
    if gs.contains(where: { $0.path && $0.lo <= b && b < $0.hi }) { return false }
    guard b < i - 1 else { return false }   // 빈칸 없이 붙은 앞 글자(영문·숫자)
    var a = b
    while a > 0, wordChar(s[a - 1]) { a -= 1 }
    let left = String(s[a...b])
    return leftWords.contains(left) || countWord(left)
}

// 엔진·규칙 글이 ": " 뒤에 끼운 바깥 글(모델·사람이 쓴 까닭, 지시 줄 인용, 명령 출력 끝 줄 등)의 조각 — 쓰는 곳이 keep 으로 넘긴다(2차 최종 검토 G5).
// 첫 ": " 뒤 전부(앞뒤 빈칸 뺌), 없거나 비면 nil. 앞쪽 엔진 글은 그대로 화면 낱말로 바뀐다
public func apScreenTail(_ text: String) -> String? {
    guard let r = text.range(of: ": ") else { return nil }
    let t = text[r.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
    return t.isEmpty ? nil : t
}

// 엔진 보안 글(「보안: …」, 3.4.1 의 git 자리 바뀜·하네스 바뀜·이어받기 막힘)의 괄호 안 — 바뀐 자리·파일 목록이라 경로가 든다. 빈칸 든 폴더 이름
// ("결제 카드 2/.git")이 낱말 바꾸기에 걸리지 않게 통째로 끼운 값으로 둔다(경로는 원문 그대로, 3.4.1 합칠 때 리뷰 S1). 「보안:」 뒤 같은 줄의
// 맨 바깥 괄호마다(안에 괄호가 겹쳐도 짝을 맞춤). 괄호 밖 엔진 글("하네스가 출발 때와 달라")은 그대로 화면 낱말로 바뀐다
public func apSecurityKeep(_ text: String) -> [String] {
    var out: [String] = []
    var rest = Substring(text)
    while let r = rest.range(of: "보안:") {
        let line = rest[r.upperBound...].prefix { $0 != "\n" }
        var depth = 0, start: Substring.Index?
        for i in line.indices {
            if line[i] == "(" { if depth == 0 { start = line.index(after: i) }; depth += 1 }
            else if line[i] == ")", depth > 0 {
                depth -= 1
                if depth == 0, let a = start { out.append(String(line[a..<i])); start = nil }
            }
        }
        rest = rest[line.endIndex...]
    }
    return out
}

// 화면 낱말로 — keep 은 쓰는 곳이 끼운 사람·모델의 글(할 일 제목·까닭·인용 등). 빈 글·앞뒤 빈칸만 다른 값은 같은 것으로 본다
public func apScreenWords(_ text: String, keep: [String] = []) -> String {
    var s = Array(text)
    let keeps = (keep + apSecurityKeep(text)).map { Array($0.trimmingCharacters(in: .whitespacesAndNewlines)) }.filter { !$0.isEmpty }
    for (old, new) in apScreenTable {
        let o = Array(old), nw = Array(new)
        guard s.count >= o.count, String(s).contains(old) else { continue }
        let gs = apScreenGuards(s, keep: keeps)
        let ob = batchim(o.last), nb = batchim(nw.last)
        let fix = ob != nil && nb != nil && (ob!.has != nb!.has || ob!.rieul != nb!.rieul)
        let rule = wordRules[old]
        var out: [Character] = []
        out.reserveCapacity(s.count + 8)
        var i = 0
        while i < s.count {
            guard s[i] == o[0], i + o.count <= s.count, Array(s[i..<(i + o.count)]) == o, !blocked(i, i + o.count, gs),
                  i == 0 || !hangul(s[i - 1]), rule.map({ wordOK(s, i, o.count, $0, gs) }) ?? true else {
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
