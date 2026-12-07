// 화면 낱말 바꿈(Sources/AutopilotRules/ScreenWords.swift) 시험 — 2차 검토 G3·디버거 1.
// 보드가 정한 꼬리표 글만 바꾸고, 사람·모델이 쓴 글(쓰는 곳이 알려 준 끼운 값·「」·따옴표·백틱·코드 울타리·인용 줄·경로·파일 이름)은 그대로 두는지,
// 한 낱말 줄(카드·상한·단위·판정·원천·탐침·승격·하네스)은 정한 구절일 때만 바꾸는지 본다.
// 검토가 낸 보기(할 일 제목 "경로 카드 오른쪽 클릭", Jira 제목 "주식 상한가", src/카드/…, docs/판정 기준.md)와 디버거 재현 보기
// (「카드 결제 단위 테스트」, "이상한", "원천징수", "온도 단위를 섭씨로", "트럼프 카드 게임의 승격 규칙")가 표에 들어 있다. 받침에 따른 조사 맞춤은 2차 단계 3 그대로
import Testing
import AutopilotRules

struct ScreenWordsRow: Row {
    let note: String
    let text: String
    var keep: [String] = []
    let want: String
}

private let screenRows: [ScreenWordsRow] = [
    // 꼬리표 글은 바꾼다(2차 단계 3·4 그대로)
    .init(note: "꼬리표 글: 받침이 바뀌면 조사도(가 → 이)", text: "단위가 단위 상한에 가깝습니다", want: "할 일이 할 일 한도에 가깝습니다"),
    .init(note: "꼬리표 글: 를 → 을, 와 → 과", text: "하네스를 읽고 출발 카드와 견줍니다", want: "프로젝트 규칙을 읽고 출발 전 질문과 견줍니다"),
    .init(note: "꼬리표 글: ㄹ 받침 뒤 로는 그대로", text: "다음 단위로 갑니다", want: "다음 할 일로 갑니다"),
    .init(note: "뒤에 한글이 이어지면 다른 낱말(카드가게)이라 바꾸지 않음", text: "카드가게", want: "카드가게"),
    .init(note: "꼬리표 글: 엔진 낱말", text: "claude 가 세 번 오류로 끝나 미통과로 기록합니다", want: "claude 가 세 번 오류로 끝나 실패로 기록합니다"),
    .init(note: "꼬리표 글: next_start", text: "그 부분만 보류하고 next_start 에 남깁니다", want: "그 부분만 보류하고 남겨 둔 일로 남깁니다"),
    .init(note: "경로가 든 표의 말은 통째로 바꿈(돌려주기 카드)", text: "사람이 하네스(CLAUDE.md·.claude/·.mcp.json)를 바꿨습니다",
          want: "사람이 프로젝트 규칙(CLAUDE.md·.claude/·.mcp.json)을 바꿨습니다"),

    // 끼운 값(keep) — 할 일 제목·Jira 제목
    .init(note: "G3 보기: 할 일 제목 '경로 카드 오른쪽 클릭'은 끼운 값이라 그대로", text: "판정이 일하기 전부터 통과합니다: 경로 카드 오른쪽 클릭",
          keep: ["경로 카드 오른쪽 클릭"], want: "확인 방법이 일하기 전부터 통과합니다: 경로 카드 오른쪽 클릭"),
    .init(note: "G3 보기: 끼운 값을 알리지 않아도 한 낱말 줄은 정한 구절에서만 바꿔 제목은 그대로", text: "판정이 일하기 전부터 통과합니다: 경로 카드 오른쪽 클릭",
          want: "확인 방법이 일하기 전부터 통과합니다: 경로 카드 오른쪽 클릭"),
    .init(note: "G3 보기: Jira 제목 '주식 상한가'(끼운 값)", text: "주식 상한가: 상한 3개를 넘었습니다", keep: ["주식 상한가"], want: "주식 상한가: 한도 3개를 넘었습니다"),
    .init(note: "G3 보기: Jira 제목을 작은따옴표로 묶음(링크 읽기 줄)", text: "'주식 상한가' · 상한 3개", want: "'주식 상한가' · 한도 3개"),
    .init(note: "G3 보기: 끼운 값·따옴표 없이도 낱말 가운데(상한가)는 바꾸지 않음", text: "주식 상한가 알림", want: "주식 상한가 알림"),
    .init(note: "끼운 값의 앞뒤 빈칸·빈 값은 무시", text: "카드 묶음 카드", keep: ["  카드 묶음 ", "", " "], want: "카드 묶음 질문"),
    .init(note: "끼운 값이 같은 글에 두 번, 끼운 값 바로 뒤의 낱말은 바꿈", text: "단위 판정 정리 · 판정 정리 단위", keep: ["판정 정리"], want: "할 일 판정 정리 · 판정 정리 할 일"),
    .init(note: "모델이 쓴 까닭(끼운 값) 뒤의 보드 꼬리 글만", text: "시나리오가 카드 버튼만 봅니다 (보드가 반례 파일 a.txt 을 버리는 작업 트리에 넣고 판정을 돌려 통과를 확인했습니다.)",
          keep: ["시나리오가 카드 버튼만 봅니다"],
          want: "시나리오가 카드 버튼만 봅니다 (보드가 반례 파일 a.txt 을 버리는 작업 폴더에 넣고 확인 방법을 돌려 통과를 확인했습니다.)"),

    // 묶은 조각
    .init(note: "「」 안의 제목은 그대로", text: "「카드 정리」 단위가 단위 상한에 가깝습니다", want: "「카드 정리」 할 일이 할 일 한도에 가깝습니다"),
    .init(note: "닫히지 않은 「 는 그 줄 끝까지(줄인 제목)", text: "「아주 긴 카드 제목…\n카드", want: "「아주 긴 카드 제목…\n질문"),
    .init(note: "⟦ ⟧ 믿지 않는 자료 표시 안은 그대로", text: "⟦카드 내용⟧ 카드", want: "⟦카드 내용⟧ 질문"),
    .init(note: "백틱 안은 그대로", text: "판정 명령 `pytest -k 카드` 가 실패했습니다", want: "확인 방법 `pytest -k 카드` 가 실패했습니다"),
    .init(note: "큰따옴표 안은 그대로", text: "\"판정 기준\" 판정", want: "\"판정 기준\" 확인 방법"),
    .init(note: "“ ” 안은 그대로", text: "“승격 차례” 승격 차례", want: "“승격 차례” 합치는 순서"),
    .init(note: "닫히지 않은 큰따옴표는 묶지 않음", text: "\"카드 3 판정", want: "\"질문 3 확인 방법"),
    .init(note: "다른 줄에서 닫히는 작은따옴표는 묶지 않음", text: "'카드\n카드'", want: "'질문\n질문'"),
    .init(note: "영어 생략 부호는 따옴표로 보지 않음", text: "don't 카드 3 can't", want: "don't 질문 3 can't"),
    .init(note: "따옴표로 묶은 보드 상태 이름은 꼬리표 글", text: "넘으면 '상한에서 멈춤'으로 남습니다", want: "넘으면 '한도에서 멈춤'으로 남습니다"),

    // 줄 단위
    .init(note: "인용 줄은 그대로", text: "> 카드는 승인받기\n하네스를 읽음", want: "> 카드는 승인받기\n프로젝트 규칙을 읽음"),
    .init(note: "앞 빈칸 뒤 > 도 인용 줄", text: "  > 판정 기준\n판정", want: "  > 판정 기준\n확인 방법"),
    .init(note: "코드 울타리 안은 그대로", text: "```\n판정\n```\n판정", want: "```\n판정\n```\n확인 방법"),
    .init(note: "닫히지 않은 코드 울타리는 끝까지", text: "판정\n```sh\n판정", want: "확인 방법\n```sh\n판정"),

    // 경로·파일 꼴 낱말
    .init(note: "G3 보기: src/카드/… 경로는 그대로", text: "읽지 않은 파일 · src/카드/목록.tsx", want: "읽지 않은 파일 · src/카드/목록.tsx"),
    .init(note: "G3 보기: 경로 앞뒤의 꼬리표 글만", text: "판정 파일 src/카드/a.ts 를 고침", want: "확인 방법 파일 src/카드/a.ts 를 고침"),
    .init(note: "G3 보기: 빈칸이 든 경로 docs/판정 기준.md", text: "판정 파일 docs/판정 기준.md 를 읽음", want: "확인 방법 파일 docs/판정 기준.md 를 읽음"),
    .init(note: "파일:줄 번호(경로 조각 뒤는 첫머리로 봄)", text: "CLAUDE.md:12 카드", want: "CLAUDE.md:12 질문"),
    .init(note: "한글 이름 파일", text: "카드.md 카드", want: "카드.md 질문"),
    .init(note: "점 파일", text: ".mcp.json·판정", want: ".mcp.json·확인 방법"),
    .init(note: "주소", text: "https://x.atlassian.net/wiki/카드 카드", want: "https://x.atlassian.net/wiki/카드 질문"),
    .init(note: "~ 로 시작하는 자리", text: "~/카드 카드", want: "~/카드 질문"),
    .init(note: "가운뎃점·괄호로 가른 조각마다 본다", text: "판정(src/판정/a.py)·판정", want: "확인 방법(src/판정/a.py)·확인 방법"),
    .init(note: "문장 끝 마침표가 붙은 경로", text: "카드: docs/카드.md.", want: "질문: docs/카드.md."),
    .init(note: "판 번호는 파일이 아님", text: "판정 3.4.0", want: "확인 방법 3.4.0"),

    // 한 낱말 줄은 정한 구절일 때만(디버거 1)
    .init(note: "디버거 1: 「」 안 제목은 그대로, 고정 구절만", text: "「카드 결제 단위 테스트」 의 판정 명령이 일하기 전부터 통과합니다",
          want: "「카드 결제 단위 테스트」 의 확인 방법이 일하기 전부터 통과합니다"),
    .init(note: "디버거 1: 묶지 않은 같은 제목도 그대로", text: "카드 결제 단위 테스트 보강", want: "카드 결제 단위 테스트 보강"),
    .init(note: "디버거 1: 이상한(낱말 가운데 상한)", text: "이상한 금액이 들어오면", want: "이상한 금액이 들어오면"),
    .init(note: "디버거 1: 원천징수(원천 뒤에 다른 낱말)", text: "원천징수 금액도 다릅니다", want: "원천징수 금액도 다릅니다"),
    .init(note: "디버거 1: 온도 단위를(정한 앞말·풀이말이 아님)", text: "온도 단위를 섭씨로", want: "온도 단위를 섭씨로"),
    .init(note: "디버거 1: 트럼프 카드 게임의 승격 규칙(정한 뒷말이 아님)", text: "트럼프 카드 게임의 승격 규칙", want: "트럼프 카드 게임의 승격 규칙"),
    .init(note: "디버거 1: 카드사마다", text: "카드사마다 수수료가 다릅니다", want: "카드사마다 수수료가 다릅니다"),
    .init(note: "정한 구절: 단위 + 숫자", text: "단위 3/5 하는 중", want: "할 일 3/5 하는 중"),
    .init(note: "정한 구절: 앞말(다음·이) + 조사", text: "이 단위를 마치면 다음 단위로 갑니다", want: "이 할 일을 마치면 다음 할 일로 갑니다"),
    .init(note: "정한 구절: 첫머리 + 조사, 풀이말", text: "판정이 통과했습니다. 판정을 돌려 봅니다", want: "확인 방법이 통과했습니다. 확인 방법을 돌려 봅니다"),
    .init(note: "정한 구절: 수가 붙은 앞말·시간 한도", text: "(30분 상한) 시간 상한에 닿아 멈췄습니다", want: "(30분 한도) 시간 한도에 닿아 멈췄습니다"),
    .init(note: "정한 구절: 가운뎃점 목록", text: "도는 단위가 없습니다(단위 사이·멈출 선) · 판정·하네스", want: "도는 할 일이 없습니다(할 일 사이·한도선) · 확인 방법·프로젝트 규칙"),
    .init(note: "정한 구절: 끼운 값 바로 뒤", text: "로그인 화면 단위가 단위 상한에 가깝습니다", keep: ["로그인 화면"], want: "로그인 화면 할 일이 할 일 한도에 가깝습니다"),
    .init(note: "정한 구절: 영문 키 뒤 띄어 쓴 조사", text: "c1 가 단위의 수용 기준입니다", want: "c1 가 할 일의 수용 기준입니다"),
    .init(note: "판정 + 하다 꼴", text: "판정합니다 · 판정한 뒤 · 판정할 때", want: "확인합니다 · 확인한 뒤 · 확인할 때"),
    .init(note: "경로 카드(보드 화면의 카드)는 바꾸지 않음", text: "경로 카드에서 열었습니다", want: "경로 카드에서 열었습니다"),
    .init(note: "디버거 9: 세트 이어 쓰기", text: "다음 출발의 세트 이어 쓰기에 넘깁니다", want: "다음 출발의 자율주행 지시 다시 쓰기에 넘깁니다"),
    .init(note: "미리 돌리기 카드", text: "(판정 미리 돌리기 카드로)", want: "(확인 방법 미리 돌려 보기 질문으로)"),
]

@Suite("자율주행 화면 낱말 바꿈") struct ScreenWordsTests {
    @Test("꼬리표 글만 바꾸고 끼운 값·인용·경로는 그대로", arguments: screenRows)
    func 표(_ r: ScreenWordsRow) {
        #expect(apScreenWords(r.text, keep: r.keep) == r.want)
    }

    @Test("두 번 거쳐도 같다", arguments: screenRows)
    func 두번(_ r: ScreenWordsRow) {
        let once = apScreenWords(r.text, keep: r.keep)
        #expect(apScreenWords(once, keep: r.keep) == once)
    }

    @Test("표의 새 낱말에는 옛 낱말이 들어 있지 않다")
    func 표꼴() {
        let olds = apScreenTable.map(\.0)
        for (_, new) in apScreenTable { #expect(!olds.contains { new.contains($0) }, "\(new)") }
    }
}
