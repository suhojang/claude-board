// 자율주행 가지 기록·합치기 상태 규칙(Sources/AutopilotRules/Branches.swift) 시험.
// 2026-10-29 보드 Autopilot.swift 에서 옮길 때, 옮기기 전 함수(4f57c38)를 같은 입력으로 돌린 덤프의 입력·기대값이다(옮긴 뒤 함수와 줄마다 같았다).
// 진짜 입력은 시험 빌드 뿌리(~/Library/Application Support/Claude Board Dev/autopilot)의 장난감 실행 run.json·기록 저장소 runs.branches 26개를
// 판정에 쓰는 칸만 남기고 경로를 /w/<폴더>/<저장소> 로, 커밋을 7자로 줄인 것이다(줄인 입력도 옮기기 전 함수로 원래 입력과 같은 결과가 나왔다).
// 승격 차례는 그 실행의 프로젝트 설정(projects/<프로젝트>.json promotion), withAutopilot 은 보드가 넘기는 값(Jira 실행이면 스토리 없는 단위가 있는가, 아니면 늘 참).
// 기대값은 옮길 때의 동작 그대로 적었고, 2026-10-29 5-3b 에서 고친 줄(② 지난 실행 표지를 합칠 쪽마다, ④ 스토리 가지를 만들지 않은 스토리와
// 보드 밖에서 지운 가지, ③ 기존 가지끼리 올리는 단계의 경고)은 기대값을 바꾸고 note 에 "5-3b" 와 까닭을 적었다.
// 장난감 줄의 새 기대값은 그 장난감의 기록(진행 상황.md 5-3·여러 저장소 절: 어느 스토리를 어디까지 합치고 어느 것을 버렸나)에서 정했다
import Foundation
import Testing
import AutopilotRules

// 표의 줄 — 시험 결과에 note 가 보인다(BoardRulesTests 와 같은 꼴)
protocol Row: Sendable, CustomTestStringConvertible { var note: String { get } }
extension Row { var testDescription: String { note } }

private func object(_ json: String) -> [String: Any] {
    (try? JSONSerialization.jsonObject(with: Data(json.utf8))) as? [String: Any] ?? [:]
}
// 결과를 키 차례로 적은 JSON 글자로 — 기대값과 글자로 견준다
private func text(_ o: Any) -> String {
    guard let d = try? JSONSerialization.data(withJSONObject: o, options: [.sortedKeys, .withoutEscapingSlashes]) else { return "?" }
    return String(decoding: d, as: UTF8.self)
}
// 승격 차례 줄임 글자: "autopilot>dev autopilot>live@dev live>master@live"(@ 뒤는 after)
private func steps(_ s: String) -> [APStep] {
    s.split(separator: " ").map { t in
        let ft = t.split(separator: "@", maxSplits: 1), fi = ft[0].split(separator: ">", maxSplits: 1)
        return APStep(from: String(fi[0]), into: String(fi[1]), after: ft.count > 1 ? String(ft[1]) : nil)
    }
}

// MARK: - 장난감 기록(줄인 branches)

private let toys: [String: String] = [
    "20261027-1909-zz-ap52-todo": #"{"discarded":[{"repo":"/w/zz-ap52-toys/todo","source":"autopilot"}],"promoted":[],"repos":{"/w/zz-ap52-toys/todo":{}},"stories":{}}"#,
    "20261027-1918-zz-ap52-jira": #"{"discarded":[{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-12"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-12"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-16"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-16"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap52-toys/jira","source":"autopilot"}],"promoted":[],"repos":{"/w/zz-ap52-toys/jira":{}},"stories":{"SHOP-12":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-12/parent/SHOP-12","head":"07fcf0c","merged":[],"repo":"/w/zz-ap52-toys/jira","unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]},"SHOP-16":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"feature/_SHOP-16/parent/SHOP-16","head":"07fcf0c","merged":[],"repo":"/w/zz-ap52-toys/jira","unmerged":[{"task":"feature/_SHOP-16/SHOP-17","why":"미통과"}]},"SHOP-20":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-20/parent/SHOP-20","head":"07fcf0c","merged":[],"repo":"/w/zz-ap52-toys/jira","unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}}"#,
    "20261028-1043-zz-ap53-jira": #"{"discarded":[{"repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap53-toys/jira","source":"autopilot"}],"promoted":[{"at":1793152437.734,"into":"dev","repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-12"},{"at":1793152443.526,"into":"live","repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-12"},{"at":1793152494.429,"into":"master","repo":"/w/zz-ap53-toys/jira","source":"branch:live"}],"repos":{"/w/zz-ap53-toys/jira":{}},"stories":{"SHOP-12":{"base":"68142a1e79b9f2c27e6e6d6998b024e36ec59534","branch":"fix/_SHOP-12/parent/SHOP-12","head":"68142a1","merged":[],"repo":"/w/zz-ap53-toys/jira","unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]},"SHOP-20":{"base":"68142a1e79b9f2c27e6e6d6998b024e36ec59534","branch":"fix/_SHOP-20/parent/SHOP-20","head":"68142a1","merged":[],"repo":"/w/zz-ap53-toys/jira","unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}}"#,
    "merge-check-1": #"{"discarded":[{"repo":"/w/toy/repo","source":"autopilot"}],"promoted":[],"repos":{"/w/toy/repo":{}},"stories":{}}"#,
    "zz-ap51-inplace": #"{"repos":{"/w/zz-ap51-toys/shop":{}},"stories":{}}"#,
    "zz-ap51-jira": #"{"repos":{"/w/zz-ap51-toys/jira":{}},"stories":{"SHOP-12":{"base":"93989f7ae216008b7b9d908f1dfd2f298763fd34","branch":"fix/_SHOP-12/parent/SHOP-12","head":"cb03493","merged":["fix/_SHOP-12/SHOP-13"],"repo":"/w/zz-ap51-toys/jira","unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기(일부러 미통과)」 가 통과하지 못해 시작하지 않습니다."}]},"SHOP-16":{"base":"93989f7ae216008b7b9d908f1dfd2f298763fd34","branch":"feature/_SHOP-16/parent/SHOP-16","head":"2123d05","merged":["feature/_SHOP-16/SHOP-17"],"repo":"/w/zz-ap51-toys/jira","unmerged":[]}}}"#,
    "zz-ap51-judge": #"{"repos":{"/w/zz-ap51-toys/shop":{}},"stories":{}}"#,
    "zz-ap51-long": #"{"repos":{"/w/zz-ap51-toys/blog":{}},"stories":{}}"#,
    "zz-ap51-wt": #"{"repos":{"/w/zz-ap51-toys/todo":{}},"stories":{}}"#,
    "zz-ap52-p1": #"{"discarded":[{"repo":"/w/zz-ap52-toys/todo","source":"autopilot"}],"promoted":[],"repos":{"/w/zz-ap52-toys/todo":{}},"stories":{}}"#,
    "zz-ap52-pj": #"{"discarded":[{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-12"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-12"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-12"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-16"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-16"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap52-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap52-toys/jira","source":"autopilot"}],"promoted":[],"repos":{"/w/zz-ap52-toys/jira":{}},"stories":{"SHOP-12":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-12/parent/SHOP-12","head":"07fcf0c","merged":["fix/_SHOP-12/SHOP-13"],"repo":"/w/zz-ap52-toys/jira","unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]},"SHOP-16":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"feature/_SHOP-16/parent/SHOP-16","head":"07fcf0c","merged":[],"repo":"/w/zz-ap52-toys/jira","unmerged":[{"task":"feature/_SHOP-16/SHOP-17","why":"미통과"}]},"SHOP-20":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-20/parent/SHOP-20","head":"07fcf0c","merged":[],"repo":"/w/zz-ap52-toys/jira","unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}}"#,
    "zz-ap53-cpu": #"{"discarded":[{"repo":"/w/zz-ap53-toys/notes","source":"autopilot"}],"promoted":[],"repos":{"/w/zz-ap53-toys/notes":{}},"stories":{}}"#,
    "zz-ap53-inplace": #"{"promoted":[{"at":1793151315.679,"into":"dev","repo":"/w/shop/shop-core","source":"autopilot"},{"at":1793151315.779,"into":"dev","repo":"/w/shop/shop-web","source":"autopilot"},{"at":1793151466.062,"into":"live","repo":"/w/shop/shop-core","source":"autopilot"},{"at":1793151466.171,"into":"live","repo":"/w/shop/shop-web","source":"autopilot"},{"at":1793151469.738,"into":"master","repo":"/w/shop/shop-core","source":"branch:live"},{"at":1793151469.847,"into":"master","repo":"/w/shop/shop-web","source":"branch:live"}],"repos":{"/w/shop/shop-core":{},"/w/shop/shop-web":{}},"stories":{}}"#,
    "zz-ap53-jira": #"{"discarded":[{"repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-20"},{"repo":"/w/zz-ap53-toys/jira","source":"autopilot"}],"promoted":[{"at":1793151645.249,"into":"dev","repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-16"},{"at":1793151648.79,"into":"live","repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-16"},{"at":1793151683.177,"into":"dev","repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-12"},{"at":1793151708.494,"into":"live","repo":"/w/zz-ap53-toys/jira","source":"story:SHOP-12"},{"at":1793151757.678,"into":"master","repo":"/w/zz-ap53-toys/jira","source":"branch:live"}],"repos":{"/w/zz-ap53-toys/jira":{}},"stories":{"SHOP-12":{"base":"3034f743946807ea94d71e86374fb3e59f40137e","branch":"fix/_SHOP-12/parent/SHOP-12","head":"e9f07ed","merged":["fix/_SHOP-12/SHOP-13"],"repo":"/w/zz-ap53-toys/jira","unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]},"SHOP-16":{"base":"3034f743946807ea94d71e86374fb3e59f40137e","branch":"feature/_SHOP-16/parent/SHOP-16","head":"d15100a","merged":["feature/_SHOP-16/SHOP-17","feature/_SHOP-16/SHOP-18"],"repo":"/w/zz-ap53-toys/jira","unmerged":[]},"SHOP-20":{"base":"3034f743946807ea94d71e86374fb3e59f40137e","branch":"fix/_SHOP-20/parent/SHOP-20","head":"3034f74","merged":[],"repo":"/w/zz-ap53-toys/jira","unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}}"#,
    "zz-ap53-wt": #"{"discarded":[{"repo":"/w/zz-ap53-toys/todo","source":"autopilot"}],"promoted":[],"repos":{"/w/zz-ap53-toys/todo":{}},"stories":{}}"#,
    "zz-ap53-wt2": #"{"promoted":[{"at":1793151235.151,"into":"dev","repo":"/w/zz-ap53-toys/notes","source":"autopilot"},{"at":1793151246.682,"into":"live","repo":"/w/zz-ap53-toys/notes","source":"autopilot"},{"at":1793151250.104,"into":"master","repo":"/w/zz-ap53-toys/notes","source":"branch:live"}],"repos":{"/w/zz-ap53-toys/notes":{}},"stories":{}}"#,
    "zz-ap53-wt3": #"{"discarded":[{"repo":"/w/zz-ap53-toys/todo","source":"autopilot"}],"promoted":[],"repos":{"/w/zz-ap53-toys/todo":{}},"stories":{}}"#,
    "zz-cpu-ap": #"{"discarded":[{"repo":"/w/cpu/toy2","source":"autopilot"}],"promoted":[],"repos":{"/w/cpu/toy2":{}},"stories":{}}"#,
    "zz-cpu-ap2": #"{"discarded":[{"repo":"/w/cpu/toy2","source":"autopilot"}],"promoted":[],"repos":{"/w/cpu/toy2":{}},"stories":{}}"#,
    "zz-cpu-run": #"{"discarded":[{"repo":"/w/cpu/toy","source":"autopilot"}],"promoted":[],"repos":{"/w/cpu/toy":{}},"stories":{}}"#,
    "zz-merge-gui": #"{"discarded":[{"repo":"/w/toy/repo2","source":"autopilot"}],"promoted":[],"repos":{"/w/toy/repo2":{}},"stories":{}}"#,
    "zz-mr-before": #"{"discarded":[{"repo":"/w/shop/shop-core","source":"autopilot"},{"repo":"/w/shop/shop-web","source":"autopilot"},{"repo":"/w/shop/shop-web","source":"story:SHOP-1"},{"repo":"/w/shop/shop-core","source":"story:SHOP-1"},{"repo":"/w/shop/shop-web","source":"story:SHOP-1"},{"repo":"/w/shop/shop-core","source":"story:SHOP-1"},{"repo":"/w/shop/shop-web","source":"story:SHOP-4"},{"repo":"/w/shop/shop-web","source":"story:SHOP-4"},{"repo":"/w/shop/shop-core","source":"story:SHOP-6"},{"repo":"/w/shop/shop-core","source":"story:SHOP-6"}],"promoted":[],"repos":{"/w/shop/shop-core":{},"/w/shop/shop-web":{}},"stories":{"SHOP-1":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-1","head":"3afdae8","merged":[],"repo":"/w/shop/shop-web","unmerged":[{"task":"features/SHOP-3","why":"미통과"},{"task":"features/SHOP-9","why":"미통과"}]},"SHOP-4":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-4","head":"879eaea","merged":["features/SHOP-5"],"repo":"/w/shop/shop-web","unmerged":[]},"SHOP-6":{"base":"f930d27547ac63fd875497a1e487dd43b291333f","branch":"features/parent/SHOP-6","head":"f930d27","merged":[],"repo":"/w/shop/shop-core","unmerged":[{"task":"features/SHOP-7","why":"미통과"},{"task":"features/SHOP-8","why":"건너뜀: 기대는 앞 단위 「만료일 검사(코어)」 가 통과하지 못해 시작하지 않습니다."}]}}}"#,
    "zz-mr-jira": #"{"discarded":[{"repo":"/w/shop/shop-core","source":"story:SHOP-6"},{"repo":"/w/shop/shop-core","source":"story:SHOP-6"},{"repo":"/w/shop/shop-core","source":"autopilot"},{"repo":"/w/shop/shop-web","source":"autopilot"},{"repo":"/w/shop/shop-web","source":"story:SHOP-4"},{"repo":"/w/shop/shop-web","source":"story:SHOP-4"}],"failed":[{"at":1793155257.15,"into":"live","op":"merge","repo":"/w/shop/shop-web","source":"story:SHOP-1"}],"promoted":[{"at":1793155244.736,"into":"dev","repo":"/w/shop/shop-core","source":"story:SHOP-1"},{"at":1793155245.016,"into":"dev","repo":"/w/shop/shop-web","source":"story:SHOP-1"},{"at":1793155256.808,"into":"live","repo":"/w/shop/shop-core","source":"story:SHOP-1"},{"at":1793155260.138,"into":"master","repo":"/w/shop/shop-core","source":"branch:live"},{"at":1793155260.138,"into":"master","repo":"/w/shop/shop-web","source":"branch:live"},{"at":1793155263.43,"into":"live","repo":"/w/shop/shop-core","source":"story:SHOP-1"},{"at":1793155263.672,"into":"live","repo":"/w/shop/shop-web","source":"story:SHOP-1"}],"repos":{"/w/shop/shop-core":{},"/w/shop/shop-web":{}},"stories":{"SHOP-1":{"repos":{"/w/shop/shop-core":{"base":"f930d27547ac63fd875497a1e487dd43b291333f","branch":"features/parent/SHOP-1","head":"9b14bde","merged":["features/SHOP-2","features/SHOP-9"],"unmerged":[]},"/w/shop/shop-web":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-1","head":"4ebe25d","merged":["features/SHOP-3"],"unmerged":[]}}},"SHOP-4":{"repos":{"/w/shop/shop-web":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-4","head":"1a34fd1","merged":["features/SHOP-5"],"unmerged":[]}}},"SHOP-6":{"repos":{"/w/shop/shop-core":{"base":"f930d27547ac63fd875497a1e487dd43b291333f","branch":"features/parent/SHOP-6","head":"f930d27","merged":[],"unmerged":[{"task":"features/SHOP-7","why":"미통과"}]},"/w/shop/shop-web":{"branch":"features/parent/SHOP-6","merged":[],"unmerged":[{"task":"features/SHOP-8","why":"건너뜀: 기대는 앞 단위 「만료일 검사(코어)」 가 통과하지 못해 시작하지 않습니다."}]}}}}}"#,
    "zz-mr-jira2": #"{"discarded":[{"repo":"/w/shop/shop-core","source":"story:SHOP-21"},{"repo":"/w/shop/shop-web","source":"story:SHOP-21"},{"repo":"/w/shop/shop-core","source":"story:SHOP-21"},{"repo":"/w/shop/shop-web","source":"story:SHOP-21"},{"repo":"/w/shop/shop-core","source":"autopilot"},{"repo":"/w/shop/shop-web","source":"autopilot"},{"repo":"/w/shop/shop-web","source":"story:SHOP-14"},{"repo":"/w/shop/shop-web","source":"story:SHOP-14"}],"failed":[{"at":1793156028.982,"into":"live","op":"merge","repo":"/w/shop/shop-web","source":"story:SHOP-11"}],"promoted":[{"at":1793156001.433,"into":"dev","repo":"/w/shop/shop-core","source":"story:SHOP-11"},{"at":1793156001.545,"into":"dev","repo":"/w/shop/shop-web","source":"story:SHOP-11"},{"at":1793156028.713,"into":"live","repo":"/w/shop/shop-core","source":"story:SHOP-11"},{"at":1793156061.999,"into":"live","repo":"/w/shop/shop-core","source":"story:SHOP-11"},{"at":1793156062.09,"into":"live","repo":"/w/shop/shop-web","source":"story:SHOP-11"}],"repos":{"/w/shop/shop-core":{},"/w/shop/shop-web":{}},"stories":{"SHOP-11":{"repos":{"/w/shop/shop-core":{"base":"9b14bde17318c99530a442a8c5a2f38164cbba8d","branch":"features/parent/SHOP-11","head":"5b7764b","merged":["features/SHOP-12"],"unmerged":[]},"/w/shop/shop-web":{"base":"4ebe25df0ca7477f3f10bdd504765700cc9c15db","branch":"features/parent/SHOP-11","head":"8fad31a","merged":["features/SHOP-13"],"unmerged":[]}}},"SHOP-14":{"repos":{"/w/shop/shop-web":{"base":"4ebe25df0ca7477f3f10bdd504765700cc9c15db","branch":"features/parent/SHOP-14","head":"f6f9134","merged":["features/SHOP-15"],"unmerged":[]}}},"SHOP-21":{"repos":{"/w/shop/shop-core":{"base":"9b14bde17318c99530a442a8c5a2f38164cbba8d","branch":"features/parent/SHOP-21","head":"85d9f53","merged":["features/SHOP-22"],"unmerged":[]},"/w/shop/shop-web":{"base":"4ebe25df0ca7477f3f10bdd504765700cc9c15db","branch":"features/parent/SHOP-21","head":"378b7b1","merged":["features/SHOP-23"],"unmerged":[]}}}}}"#,
    "zz-mr-jira3": #"{"discarded":[{"repo":"/w/shop/shop-core","source":"autopilot"},{"repo":"/w/shop/shop-web","source":"autopilot"}],"promoted":[{"at":1793156997.223,"into":"dev","repo":"/w/shop/shop-core","source":"story:SHOP-41"},{"at":1793156997.496,"into":"dev","repo":"/w/shop/shop-web","source":"story:SHOP-41"},{"at":1793157001.213,"into":"live","repo":"/w/shop/shop-core","source":"story:SHOP-41"},{"at":1793157001.467,"into":"live","repo":"/w/shop/shop-web","source":"story:SHOP-41"}],"repos":{"/w/shop/shop-core":{},"/w/shop/shop-web":{}},"stories":{"SHOP-41":{"repos":{"/w/shop/shop-core":{"base":"5b7764ba22717d93f035be308bb17e0ffa1d935b","branch":"features/parent/SHOP-41","head":"c9f4b55","merged":["features/SHOP-42"],"unmerged":[]},"/w/shop/shop-web":{"base":"8fad31a3a517151a6bb69037cc95afff17c28990","branch":"features/parent/SHOP-41","head":"a672aac","merged":["features/SHOP-43"],"unmerged":[]}}}}}"#,
    "zz-mr-old": #"{"discarded":[{"repo":"/w/zz-mr-toys/solo","source":"autopilot"}],"promoted":[{"at":1793156173.444,"into":"dev","repo":"/w/zz-mr-toys/solo","source":"story:SHOP-31"},{"at":1793156181.645,"into":"live","repo":"/w/zz-mr-toys/solo","source":"story:SHOP-31"}],"repos":{"/w/zz-mr-toys/solo":{}},"stories":{"SHOP-31":{"base":"695135148dec74c4cd5647391f6e5225380f3924","branch":"features/parent/SHOP-31","head":"c1ceaa4","merged":["features/SHOP-32","features/SHOP-33"],"repo":"/w/zz-mr-toys/solo","unmerged":[]}}}"#,
]

// MARK: - 합치기·승격에 남은 것이 있는가 (apMergeOpen — 보드 본체의 끝난 실행 줄 "합치기 기다림")

struct OpenRow: Row {
    let note: String
    let branches: String    // branches JSON, 또는 "toy:<실행 id>"
    let steps: String
    let withAutopilot: Bool
    let open: Bool
}

private let openRows: [OpenRow] = [
    .init(note: "가지 기록이 비었음 → 자율주행 가지가 남음", branches: #"{}"#, steps: "", withAutopilot: true, open: true),
    .init(note: "스토리가 없으면 withAutopilot 이 거짓이어도 자율주행 가지를 넣는다", branches: #"{}"#, steps: "", withAutopilot: false, open: true),
    .init(note: "자율주행 가지를 버림 → 남은 것 없음", branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}]}"#, steps: "", withAutopilot: true, open: false),
    .init(note: "승격 차례가 없으면 어디든 합친 줄이 있으면 닿음", branches: #"{"promoted":[{"at":10,"into":"dev","repo":"/r/a","source":"autopilot"}]}"#, steps: "", withAutopilot: true, open: false),
    .init(note: "마지막 자율주행 단계(dev)에 합침 → 남은 것 없음", branches: #"{"promoted":[{"at":10,"into":"dev","repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>dev", withAutopilot: true, open: false),
    .init(note: "dev 에만 합쳤는데 마지막 자율주행 단계는 live → 남음", branches: #"{"promoted":[{"at":10,"into":"dev","repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>dev autopilot>live@dev", withAutopilot: true, open: true),
    .init(note: "live 에 합쳤는데 기존 가지끼리의 마지막 단계(live → master)를 안 함 → 남음", branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: true),
    .init(note: "live 와 master 까지 → 남은 것 없음", branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"autopilot"},{"at":20,"into":"master","repo":"/r/a","source":"branch:live"}]}"#, steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: false),
    .init(note: "버려서 닿은 합칠 쪽이 없으면 master 단계는 보지 않는다", branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>live live>master@live", withAutopilot: true, open: false),
    .init(note: "한 저장소만 합치고 다른 저장소는 못 함(failed) → 단계가 끝나지 않음", branches: #"{"failed":[{"at":11,"into":"live","op":"merge","repo":"/r/b","source":"autopilot"}],"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>live", withAutopilot: true, open: true),
    .init(note: "못 한 뒤 같은 저장소를 다시 합침(at 이 뒤) → 끝남", branches: #"{"failed":[{"at":11,"into":"live","op":"merge","repo":"/r/b","source":"autopilot"}],"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"autopilot"},{"at":12,"into":"live","repo":"/r/b","source":"autopilot"}]}"#, steps: "autopilot>live", withAutopilot: true, open: false),
    .init(note: "다시 합친 시각이 못 한 시각과 같아도 끝남(>=)", branches: #"{"failed":[{"at":11,"into":"live","op":"merge","repo":"/r/b","source":"autopilot"}],"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"autopilot"},{"at":11,"into":"live","repo":"/r/b","source":"autopilot"}]}"#, steps: "autopilot>live", withAutopilot: true, open: false),
    .init(note: "못 하기 전에 합친 줄은 다시 합친 것으로 세지 않는다", branches: #"{"failed":[{"at":11,"into":"live","op":"merge","repo":"/r/b","source":"autopilot"}],"promoted":[{"at":5,"into":"live","repo":"/r/b","source":"autopilot"},{"at":10,"into":"live","repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>live", withAutopilot: true, open: true),
    .init(note: "merge·promote 가 아닌 못 한 일(cleanup)은 단계를 막지 않는다", branches: #"{"failed":[{"at":11,"into":"live","op":"cleanup","repo":"/r/b","source":"autopilot"}],"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>live", withAutopilot: true, open: false),
    .init(note: "시각이 없으면 0 으로 보고 견준다(다시 합친 것으로 셈)", branches: #"{"failed":[{"into":"live","op":"merge","repo":"/r/b","source":"autopilot"}],"promoted":[{"into":"live","repo":"/r/a","source":"autopilot"},{"into":"live","repo":"/r/b","source":"autopilot"}]}"#, steps: "autopilot>live", withAutopilot: true, open: false),
    .init(note: "master 올리기를 한 저장소만 못 함 → 남음", branches: #"{"failed":[{"at":21,"into":"master","op":"promote","repo":"/r/b","source":"branch:live"}],"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"autopilot"},{"at":20,"into":"master","repo":"/r/a","source":"branch:live"}]}"#, steps: "autopilot>live live>master@live", withAutopilot: true, open: true),
    .init(note: "Jira: 한 스토리는 버리고 한 스토리는 live 까지 → 남은 것 없음(스토리 기록에 head — 가지를 만든 스토리)", branches: #"{"discarded":[{"repo":"/r/a","source":"story:S1"}],"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, steps: "autopilot>live", withAutopilot: false, open: false),
    .init(note: "Jira: 스토리 하나가 아직 → 남음", branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, steps: "autopilot>live", withAutopilot: false, open: true),
    .init(note: "스토리는 합쳤지만 withAutopilot 이라 자율주행 가지가 남음", branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S1"}],"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}}}}"#, steps: "autopilot>live", withAutopilot: true, open: true),
    .init(note: "5-3b ④: 어느 저장소에도 스토리 가지를 만들지 않은 스토리(head 없음)는 합칠 쪽이 아니다 → S2 만 live 에 합쳐 남은 것 없음(전에는 S1 이 늘 남음)", branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","merged":[],"unmerged":[{"task":"f/T1","why":"건너뜀"}]},"/r/b":{"branch":"f/S1","merged":[]}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, steps: "autopilot>live", withAutopilot: false, open: false),
    .init(note: "5-3b ④: 옛 꼴(repo 하나)도 head 가 없으면 합칠 쪽이 아니다", branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"stories":{"S1":{"branch":"f/S1","repo":"/r/a","unmerged":[]},"S2":{"branch":"f/S2","head":"h2","repo":"/r/a"}}}"#, steps: "autopilot>live", withAutopilot: false, open: false),
    .init(note: "5-3b ④: 한 저장소에라도 head 가 있으면 합칠 쪽이다", branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1"},"/r/b":{"branch":"f/S1","head":"h1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, steps: "autopilot>live", withAutopilot: false, open: true),
    .init(note: "5-3b ④: 모든 스토리가 가지를 만들지 않았으면 자율주행 가지만 합칠 쪽(스토리가 없을 때와 같다) → 남음", branches: #"{"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1"}}}}}"#, steps: "autopilot>live", withAutopilot: false, open: true),
    .init(note: "5-3b ④: 그 자율주행 가지를 버리면 → 남은 것 없음", branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}],"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1"}}}}}"#, steps: "autopilot>live", withAutopilot: false, open: false),
    .init(note: "5-3b ④: 보드 밖에서 지운 가지를 엔진 discard 가 버린 것으로 적음(left missing) → 남은 것 없음", branches: #"{"discarded":[{"branch":"autopilot/x","left":"missing","repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>dev autopilot>live@dev", withAutopilot: true, open: false),
    .init(note: "stories 가 빈 객체면 자율주행 가지를 넣는다", branches: #"{"stories":{}}"#, steps: "", withAutopilot: false, open: true),
    .init(note: "stories 가 객체가 아니면 스토리 없음으로 본다", branches: #"{"promoted":[{"at":1,"into":"dev","repo":"/r/a","source":"autopilot"}],"stories":["S1"]}"#, steps: "", withAutopilot: false, open: false),
    .init(note: "자율주행 단계 없는 차례(live → master 뿐): 합친 줄은 닿음, master 를 안 함 → 남음", branches: #"{"promoted":[{"at":1,"into":"dev","repo":"/r/a","source":"autopilot"}]}"#, steps: "live>master", withAutopilot: true, open: true),
    .init(note: "자율주행 단계 없는 차례에서 master 까지 함 → 남은 것 없음", branches: #"{"promoted":[{"at":1,"into":"dev","repo":"/r/a","source":"autopilot"},{"at":2,"into":"master","repo":"/r/a","source":"branch:live"}]}"#, steps: "live>master", withAutopilot: true, open: false),
    .init(note: "source 없는 버린 줄은 아무것도 버리지 않는다", branches: #"{"discarded":[{"repo":"/r/a"}]}"#, steps: "", withAutopilot: true, open: true),
    .init(note: "discarded 가 배열이 아니면 버린 것 없음", branches: #"{"discarded":{"source":"autopilot"}}"#, steps: "", withAutopilot: true, open: true),
    .init(note: "into 없는 합친 줄은 빈 가지로 읽혀 dev 단계에 닿지 않음", branches: #"{"promoted":[{"repo":"/r/a","source":"autopilot"}]}"#, steps: "autopilot>dev", withAutopilot: true, open: true),
    // 디버거 5(2026-12-07): 이 실행의 커밋이 없는 합칠 쪽(apSourceEmpty — 실행 끝의 가지 머리 branches.end 가 출발 때 머리와 같음)은 합칠 것이 없어 기다림에 세지 않는다
    .init(note: "디버거 5: 자율주행 가지의 끝 머리가 출발 머리와 같음(이 실행의 커밋 0개, 오류로 일하기 전에 멈춤) → 남은 것 없음(전에는 합치기 기다림)",
          branches: #"{"end":{"/r/a":{"autopilot/x":"c0","dev":"d0","live":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#,
          steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: false),
    .init(note: "디버거 5: 커밋이 하나라도 있으면(끝 머리가 다름) 그대로 남음",
          branches: #"{"end":{"/r/a":{"autopilot/x":"c1","live":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#,
          steps: "autopilot>dev autopilot>live@dev", withAutopilot: true, open: true),
    .init(note: "디버거 5: 저장소 둘 가운데 하나에라도 커밋이 있으면 남음",
          branches: #"{"end":{"/r/a":{"autopilot/x":"a0"},"/r/b":{"autopilot/x":"b1"}},"repos":{"/r/a":{"base":{"branch":"live","head":"a0"},"work":"autopilot/x"},"/r/b":{"base":{"branch":"live","head":"b0"},"work":"autopilot/x"}}}"#,
          steps: "autopilot>dev", withAutopilot: true, open: true),
    .init(note: "디버거 5: 끝 머리가 없으면(끝 정리 전·옛 실행) 커밋 수를 몰라 그대로 남음",
          branches: #"{"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#, steps: "autopilot>dev", withAutopilot: true, open: true),
    .init(note: "디버거 5: 끝 머리에 자율주행 가지가 없으면(이미 지워짐) 모르니 남음 — 버린 것으로 적어야 닫힌다",
          branches: #"{"end":{"/r/a":{"live":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#, steps: "autopilot>dev", withAutopilot: true, open: true),
    .init(note: "디버거 5: 출발 전 자율주행 가지(seed)의 뼈대 커밋이 출발 머리 뒤에 있으면 커밋이 있는 것 → 남음",
          branches: #"{"end":{"/r/a":{"autopilot/x":"s1","live":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"seed":{"base_head":"c0","head":"s1"},"work":"autopilot/x"}}}"#,
          steps: "autopilot>dev", withAutopilot: true, open: true),
    .init(note: "디버거 5: Jira 스토리 가지에 합친 작업이 없음(head == base) → 그 스토리는 합칠 것 없음, 다른 스토리를 live 에 합쳤으면 남은 것 없음",
          branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0"}}},"S2":{"repos":{"/r/a":{"base":"c0","branch":"f/S2","head":"h2"}}}}}"#,
          steps: "autopilot>dev autopilot>live@dev", withAutopilot: false, open: false),
    .init(note: "디버거 5: Jira 스토리 가지에 합친 작업이 있으면(head ≠ base) 그대로 남음",
          branches: #"{"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"h1"}}}}}"#,
          steps: "autopilot>dev", withAutopilot: false, open: true),
    // 2차 최종 검토 G4: 스토리 가지에 합친 작업이 없어도(head == base) 합치지 못한 작업(unmerged)이 있으면 비지 않음 — 그 작업 가지의 커밋은 스토리 버리기가 지운다
    .init(note: "G4: 판정을 통과했지만 스토리 가지에 합치지 못한 작업(엔진이 사람이 합칩니다로 남김)만 있음 → 남음(전에는 합칠 것 없음)",
          branches: #"{"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0","merged":[],"unmerged":[{"task":"f/S1/T1","why":"스토리 가지 머리가 작업 가지의 조상이 아니라(그 사이 스토리 가지가 움직임) 합치지 않았습니다. 사람이 합칩니다"}]}}}}}"#,
          steps: "autopilot>dev", withAutopilot: false, open: true),
    .init(note: "G4: 실패한 작업(미통과)만 있어도 그 작업 가지에 커밋이 남아 남음",
          branches: #"{"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0","unmerged":[{"task":"f/S1/T1","why":"미통과"}]}}}}}"#,
          steps: "autopilot>dev", withAutopilot: false, open: true),
    .init(note: "G4: 건너뛴 작업(시작하지 않아 작업 가지에 커밋 없음)만 있으면 그대로 합칠 것 없음",
          branches: #"{"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0","unmerged":[{"task":"f/S1/T2","why":"건너뜀: 기대는 앞 단위가 통과하지 못해 시작하지 않습니다."}]}}}}}"#,
          steps: "autopilot>dev", withAutopilot: false, open: false),
    .init(note: "장난감 20261027-1909-zz-ap52-todo(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 3단계", branches: "toy:20261027-1909-zz-ap52-todo", steps: "autopilot>dev autopilot>live@dev live>main@live", withAutopilot: true, open: false),
    .init(note: "장난감 20261027-1918-zz-ap52-jira(저장소 1·스토리 3·버린 줄 7) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:20261027-1918-zz-ap52-jira", steps: "autopilot>dev autopilot>live@dev live>main@live", withAutopilot: false, open: false),
    .init(note: "장난감 20261028-1043-zz-ap53-jira(저장소 1·스토리 2·합친 줄 3·버린 줄 3) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:20261028-1043-zz-ap53-jira", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap51-inplace(저장소 1) · 보드가 넘기는 값: 차례 0단계", branches: "toy:zz-ap51-inplace", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-jira(저장소 1·스토리 2) · 보드가 넘기는 값: 차례 0단계 · 자율주행 가지 뺌", branches: "toy:zz-ap51-jira", steps: "", withAutopilot: false, open: true),
    .init(note: "장난감 zz-ap51-judge(저장소 1) · 보드가 넘기는 값: 차례 0단계", branches: "toy:zz-ap51-judge", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-long(저장소 1) · 보드가 넘기는 값: 차례 0단계", branches: "toy:zz-ap51-long", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-wt(저장소 1) · 보드가 넘기는 값: 차례 0단계", branches: "toy:zz-ap51-wt", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap52-p1(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 3단계", branches: "toy:zz-ap52-p1", steps: "autopilot>dev autopilot>live@dev live>main@live", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap52-pj(저장소 1·스토리 3·버린 줄 8) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:zz-ap52-pj", steps: "autopilot>dev autopilot>live@dev live>main@live", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-cpu(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 3단계", branches: "toy:zz-ap53-cpu", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-inplace(저장소 2·합친 줄 6) · 보드가 넘기는 값: 차례 3단계", branches: "toy:zz-ap53-inplace", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-jira(저장소 1·스토리 3·합친 줄 5·버린 줄 3) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:zz-ap53-jira", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-wt(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 3단계", branches: "toy:zz-ap53-wt", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-wt2(저장소 1·합친 줄 3) · 보드가 넘기는 값: 차례 3단계", branches: "toy:zz-ap53-wt2", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-wt3(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 3단계", branches: "toy:zz-ap53-wt3", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: true, open: false),
    .init(note: "장난감 zz-cpu-ap(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 0단계", branches: "toy:zz-cpu-ap", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-cpu-ap2(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 0단계", branches: "toy:zz-cpu-ap2", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-cpu-run(저장소 1·버린 줄 1) · 보드가 넘기는 값: 차례 0단계", branches: "toy:zz-cpu-run", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-mr-before(저장소 2·스토리 3·버린 줄 10) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:zz-mr-before", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: false, open: false),
    .init(note: "장난감 zz-mr-jira(저장소 2·스토리 3·합친 줄 7·못 한 줄 1·버린 줄 6) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:zz-mr-jira", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: false, open: false),
    .init(note: "장난감 zz-mr-jira2(저장소 2·스토리 3·합친 줄 5·못 한 줄 1·버린 줄 8) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:zz-mr-jira2", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: false, open: true),
    .init(note: "장난감 zz-mr-jira3(저장소 2·스토리 1·합친 줄 4·버린 줄 2) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:zz-mr-jira3", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: false, open: true),
    .init(note: "장난감 zz-mr-old(저장소 1·스토리 1·합친 줄 2·버린 줄 1) · 보드가 넘기는 값: 차례 3단계 · 자율주행 가지 뺌", branches: "toy:zz-mr-old", steps: "autopilot>dev autopilot>live@dev live>master@live", withAutopilot: false, open: true),
    .init(note: "장난감 20261027-1909-zz-ap52-todo(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:20261027-1909-zz-ap52-todo", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 20261027-1909-zz-ap52-todo(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:20261027-1909-zz-ap52-todo", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 20261027-1918-zz-ap52-jira(저장소 1·스토리 3·버린 줄 7) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:20261027-1918-zz-ap52-jira", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 20261027-1918-zz-ap52-jira(저장소 1·스토리 3·버린 줄 7) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:20261027-1918-zz-ap52-jira", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 20261028-1043-zz-ap53-jira(저장소 1·스토리 2·합친 줄 3·버린 줄 3) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:20261028-1043-zz-ap53-jira", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 20261028-1043-zz-ap53-jira(저장소 1·스토리 2·합친 줄 3·버린 줄 3) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:20261028-1043-zz-ap53-jira", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 merge-check-1(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:merge-check-1", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 merge-check-1(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:merge-check-1", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap51-inplace(저장소 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap51-inplace", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-inplace(저장소 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap51-inplace", steps: "", withAutopilot: false, open: true),
    .init(note: "장난감 zz-ap51-jira(저장소 1·스토리 2) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap51-jira", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-jira(저장소 1·스토리 2) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap51-jira", steps: "", withAutopilot: false, open: true),
    .init(note: "장난감 zz-ap51-judge(저장소 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap51-judge", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-judge(저장소 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap51-judge", steps: "", withAutopilot: false, open: true),
    .init(note: "장난감 zz-ap51-long(저장소 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap51-long", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-long(저장소 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap51-long", steps: "", withAutopilot: false, open: true),
    .init(note: "장난감 zz-ap51-wt(저장소 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap51-wt", steps: "", withAutopilot: true, open: true),
    .init(note: "장난감 zz-ap51-wt(저장소 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap51-wt", steps: "", withAutopilot: false, open: true),
    .init(note: "장난감 zz-ap52-p1(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap52-p1", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap52-p1(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap52-p1", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap52-pj(저장소 1·스토리 3·버린 줄 8) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap52-pj", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap52-pj(저장소 1·스토리 3·버린 줄 8) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap52-pj", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-cpu(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap53-cpu", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-cpu(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap53-cpu", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-inplace(저장소 2·합친 줄 6) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap53-inplace", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-inplace(저장소 2·합친 줄 6) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap53-inplace", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-jira(저장소 1·스토리 3·합친 줄 5·버린 줄 3) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap53-jira", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-jira(저장소 1·스토리 3·합친 줄 5·버린 줄 3) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap53-jira", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-wt(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap53-wt", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-wt(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap53-wt", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-wt2(저장소 1·합친 줄 3) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap53-wt2", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-wt2(저장소 1·합친 줄 3) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap53-wt2", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-ap53-wt3(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-ap53-wt3", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-ap53-wt3(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-ap53-wt3", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-cpu-ap(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-cpu-ap", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-cpu-ap(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-cpu-ap", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-cpu-ap2(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-cpu-ap2", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-cpu-ap2(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-cpu-ap2", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-cpu-run(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-cpu-run", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-cpu-run(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-cpu-run", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-merge-gui(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-merge-gui", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-merge-gui(저장소 1·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-merge-gui", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-mr-before(저장소 2·스토리 3·버린 줄 10) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-mr-before", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-mr-before(저장소 2·스토리 3·버린 줄 10) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-mr-before", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-mr-jira(저장소 2·스토리 3·합친 줄 7·못 한 줄 1·버린 줄 6) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-mr-jira", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-mr-jira(저장소 2·스토리 3·합친 줄 7·못 한 줄 1·버린 줄 6) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-mr-jira", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-mr-jira2(저장소 2·스토리 3·합친 줄 5·못 한 줄 1·버린 줄 8) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-mr-jira2", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-mr-jira2(저장소 2·스토리 3·합친 줄 5·못 한 줄 1·버린 줄 8) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-mr-jira2", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-mr-jira3(저장소 2·스토리 1·합친 줄 4·버린 줄 2) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-mr-jira3", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-mr-jira3(저장소 2·스토리 1·합친 줄 4·버린 줄 2) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-mr-jira3", steps: "", withAutopilot: false, open: false),
    .init(note: "장난감 zz-mr-old(저장소 1·스토리 1·합친 줄 2·버린 줄 1) · 차례 없음 · 자율주행 가지 넣음", branches: "toy:zz-mr-old", steps: "", withAutopilot: true, open: false),
    .init(note: "장난감 zz-mr-old(저장소 1·스토리 1·합친 줄 2·버린 줄 1) · 차례 없음 · 자율주행 가지 뺌", branches: "toy:zz-mr-old", steps: "", withAutopilot: false, open: false),
]

@Suite("자율주행 합치기 상태: 남은 단계") struct MergeOpenTests {
    @Test("버리지도 마지막 자율주행 단계에 합치지도 않은 합칠 쪽, 또는 안 한 마지막 기존 가지 단계가 있으면 남았다", arguments: openRows)
    func 표(_ r: OpenRow) {
        let br = r.branches.hasPrefix("toy:") ? object(toys[String(r.branches.dropFirst(4))] ?? "") : object(r.branches)
        #expect(!br.isEmpty || r.branches == "{}", "장난감 기록을 찾지 못했다")
        #expect(apMergeOpen(br, steps: steps(r.steps), stories: r.withAutopilot) == r.open)
    }
}

// MARK: - 지난 실행 목록의 합치기 상태 (apMergeMark)

struct MarkRow: Row {
    let note: String
    let branches: String    // branches JSON, 또는 "toy:<실행 id>"
    let mark: APMergeMark?
    let label: String?
    var withAutopilot = true   // 보드가 넘기는 값(Jira 실행이면 스토리 없는 단위가 있는가) — Jira 장난감은 모두 스토리 단위뿐이라 거짓
}

private let markRows: [MarkRow] = [
    .init(note: "repos 가 없으면 가지 기록 없는 실행(nil)", branches: #"{"promoted":[{"into":"dev","source":"autopilot"}]}"#, mark: nil, label: nil),
    .init(note: "repos 가 비었으면 버린 줄이 있어도 nil", branches: #"{"discarded":[{"source":"autopilot"}],"repos":{}}"#, mark: nil, label: nil),
    .init(note: "repos 가 객체가 아니면 nil", branches: #"{"repos":["/r/a"]}"#, mark: nil, label: nil),
    .init(note: "가지는 있고 합친 줄·버린 줄이 없으면 합치기 기다림", branches: #"{"repos":{"/r/a":{}}}"#, mark: .waiting, label: "합치기 기다림"),
    .init(note: "빈 promoted·discarded 도 합치기 기다림", branches: #"{"discarded":[],"promoted":[],"repos":{"/r/a":{}}}"#, mark: .waiting, label: "합치기 기다림"),
    .init(note: "버린 줄이 있으면 버림", branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .discarded, label: "버림"),
    .init(note: "5-3b ②: 합칠 쪽이 아닌 버린 줄(스토리 기록이 없는 story:S1)은 세지 않는다 → master 까지 올림(전에는 실행 전체가 버림)", branches: #"{"discarded":[{"repo":"/r/a","source":"story:S1"}],"promoted":[{"into":"master","repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .promoted("master"), label: "master 까지 올림"),
    .init(note: "5-3b ②: 버린 줄은 source 가 있는 객체만 센다(전에는 무엇이든 하나 있으면 버림)", branches: #"{"discarded":["x"],"repos":{"/r/a":{}}}"#, mark: .waiting, label: "합치기 기다림"),
    .init(note: "5-3b ②: 한 스토리는 live 에 합치고 한 스토리는 버림 → 섞임", branches: #"{"discarded":[{"repo":"/r/a","source":"story:S1"}],"promoted":[{"into":"live","repo":"/r/a","source":"story:S2"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, mark: .mixed(promoted: 1, discarded: 1, waiting: 0), label: "합침 1 · 버림 1", withAutopilot: false),
    .init(note: "5-3b ②: 합침·버림·기다림이 섞임", branches: #"{"discarded":[{"repo":"/r/a","source":"story:S1"}],"promoted":[{"into":"dev","repo":"/r/a","source":"story:S2"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}},"S3":{"repos":{"/r/a":{"branch":"f/S3","head":"h3"}}}}}"#, mark: .mixed(promoted: 1, discarded: 1, waiting: 1), label: "합침 1 · 버림 1 · 기다림 1", withAutopilot: false),
    .init(note: "5-3b ②: 버림과 기다림만", branches: #"{"discarded":[{"repo":"/r/a","source":"story:S1"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, mark: .mixed(promoted: 0, discarded: 1, waiting: 1), label: "버림 1 · 기다림 1", withAutopilot: false),
    .init(note: "5-3b ②: 모든 스토리를 합침 → 마지막으로 받은 가지(기존 가지끼리 올린 master 까지)", branches: #"{"promoted":[{"into":"live","repo":"/r/a","source":"story:S1"},{"into":"live","repo":"/r/a","source":"story:S2"},{"into":"master","repo":"/r/a","source":"branch:live"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, mark: .promoted("master"), label: "master 까지 올림", withAutopilot: false),
    .init(note: "5-3b ②: Jira 단위만 있는 실행의 쓰이지 않은 자율주행 가지를 지운 줄은 세지 않는다", branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}],"promoted":[{"into":"live","repo":"/r/a","source":"story:S1"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}}}}"#, mark: .promoted("live"), label: "live 에 합침", withAutopilot: false),
    .init(note: "5-3b ②: 스토리 없는 단위가 있는 Jira 실행은 자율주행 가지도 합칠 쪽 — 그 가지만 버림 → 섞임", branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}],"promoted":[{"into":"live","repo":"/r/a","source":"story:S1"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1"}}}}}"#, mark: .mixed(promoted: 1, discarded: 1, waiting: 0), label: "합침 1 · 버림 1", withAutopilot: true),
    .init(note: "5-3b ②④: 가지를 만들지 않은 스토리는 세지 않는다", branches: #"{"promoted":[{"into":"live","repo":"/r/a","source":"story:S2"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1"}}},"S2":{"repos":{"/r/a":{"branch":"f/S2","head":"h2"}}}}}"#, mark: .promoted("live"), label: "live 에 합침", withAutopilot: false),
    .init(note: "5-3b ④: 보드 밖에서 지운 가지를 버린 것으로 적은 줄(left missing)도 버림", branches: #"{"discarded":[{"branch":"autopilot/x","left":"missing","repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .discarded, label: "버림"),
    .init(note: "discarded 가 배열이 아니면 버린 것 없음", branches: #"{"discarded":{"source":"autopilot"},"repos":{"/r/a":{}}}"#, mark: .waiting, label: "합치기 기다림"),
    .init(note: "dev 에 합침", branches: #"{"promoted":[{"into":"dev","repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .promoted("dev"), label: "dev 에 합침"),
    .init(note: "마지막으로 받은 가지가 master 면 까지 올림", branches: #"{"promoted":[{"into":"dev","repo":"/r/a","source":"autopilot"},{"into":"master","repo":"/r/a","source":"branch:dev"}],"repos":{"/r/a":{}}}"#, mark: .promoted("master"), label: "master 까지 올림"),
    .init(note: "main 도 까지 올림", branches: #"{"promoted":[{"into":"main","repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .promoted("main"), label: "main 까지 올림"),
    .init(note: "마지막은 promoted 의 차례로 고른다(시각이 아니다)", branches: #"{"promoted":[{"at":20,"into":"master","repo":"/r/a","source":"autopilot"},{"at":10,"into":"dev","repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .promoted("dev"), label: "dev 에 합침"),
    .init(note: "into 가 없는 줄은 건너뛰고 그 앞 줄", branches: #"{"promoted":[{"into":"live","repo":"/r/a","source":"autopilot"},{"repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .promoted("live"), label: "live 에 합침"),
    .init(note: "into 가 있는 줄이 없으면 합치기 기다림", branches: #"{"promoted":[{"repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .waiting, label: "합치기 기다림"),
    .init(note: "가지 이름은 대소문자를 가린다(Master 는 에 합침)", branches: #"{"promoted":[{"into":"Master","repo":"/r/a","source":"autopilot"}],"repos":{"/r/a":{}}}"#, mark: .promoted("Master"), label: "Master 에 합침"),
    .init(note: "여러 저장소 스토리: 버린 줄이 있는 스토리는 합친 줄이 있어도 버림(엔진은 합친 뒤 버리지 않아 생기지 않는 꼴)", branches: #"{"discarded":[{"repo":"/r/b","source":"story:S1"}],"promoted":[{"into":"dev","repo":"/r/a","source":"story:S1"},{"into":"live","repo":"/r/a","source":"story:S1"}],"repos":{"/r/a":{},"/r/b":{}},"stories":{"S1":{"repos":{"/r/a":{"branch":"f/S1","head":"h1","merged":["T1","T2"]},"/r/b":{"branch":"f/S1","unmerged":["T3"]}}}}}"#, mark: .discarded, label: "버림", withAutopilot: false),
    // 디버거 5(2026-12-07): 이 실행의 커밋이 없는 합칠 쪽은 기다림으로 세지 않는다 — 모두 그렇고 버린 것도 없으면 합칠 것 없음
    .init(note: "디버거 5: 자율주행 가지에 이 실행의 커밋이 없음 → 합칠 것 없음(전에는 합치기 기다림). 다시 재현 N2: 글은 끝 기록만 보므로 \"끝날 때 커밋 없음\"",
          branches: #"{"end":{"/r/a":{"autopilot/x":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#, mark: .nothing, label: "끝날 때 커밋 없음"),
    .init(note: "디버거 5: 커밋이 없어도 버렸으면 버림",
          branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}],"end":{"/r/a":{"autopilot/x":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#, mark: .discarded, label: "버림"),
    .init(note: "디버거 5: 커밋이 있으면 그대로 합치기 기다림",
          branches: #"{"end":{"/r/a":{"autopilot/x":"c1"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#, mark: .waiting, label: "합치기 기다림"),
    .init(note: "디버거 5: Jira 의 빈 스토리는 세지 않고 다른 스토리로 정함 → live 에 합침",
          branches: #"{"promoted":[{"into":"live","repo":"/r/a","source":"story:S2"}],"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0"}}},"S2":{"repos":{"/r/a":{"base":"c0","branch":"f/S2","head":"h2"}}}}}"#,
          mark: .promoted("live"), label: "live 에 합침", withAutopilot: false),
    .init(note: "디버거 5: Jira 의 빈 스토리와 기다리는 스토리 → 합치기 기다림",
          branches: #"{"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0"}}},"S2":{"repos":{"/r/a":{"base":"c0","branch":"f/S2","head":"h2"}}}}}"#,
          mark: .waiting, label: "합치기 기다림", withAutopilot: false),
    .init(note: "G4: 합치지 못한 작업이 있는 스토리는 합칠 것 없음이 아니라 합치기 기다림",
          branches: #"{"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0","unmerged":[{"task":"f/S1/T1","why":"미통과"}]}}}}}"#,
          mark: .waiting, label: "합치기 기다림", withAutopilot: false),
    .init(note: "G4: 건너뛴 작업만 있으면 합칠 것 없음(다시 재현 N2: 글은 끝날 때 커밋 없음)",
          branches: #"{"repos":{"/r/a":{}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0","unmerged":[{"task":"f/S1/T2","why":"건너뜀: 시작하지 않음"}]}}}}}"#,
          mark: .nothing, label: "끝날 때 커밋 없음", withAutopilot: false),
    .init(note: "장난감 20261027-1909-zz-ap52-todo(저장소 1·버린 줄 1)", branches: "toy:20261027-1909-zz-ap52-todo", mark: .discarded, label: "버림"),
    .init(note: "장난감 20261027-1918-zz-ap52-jira(저장소 1·스토리 3·버린 줄 7) · 스토리 셋 모두 버림", branches: "toy:20261027-1918-zz-ap52-jira", mark: .discarded, label: "버림", withAutopilot: false),
    .init(note: "장난감 20261028-1043-zz-ap53-jira(저장소 1·스토리 2·합친 줄 3·버린 줄 3) · 5-3b ②: SHOP-12 는 live·master 까지, SHOP-20 은 버림(전에는 버림)", branches: "toy:20261028-1043-zz-ap53-jira", mark: .mixed(promoted: 1, discarded: 1, waiting: 0), label: "합침 1 · 버림 1", withAutopilot: false),
    .init(note: "장난감 merge-check-1(저장소 1·버린 줄 1)", branches: "toy:merge-check-1", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-ap51-inplace(저장소 1)", branches: "toy:zz-ap51-inplace", mark: .waiting, label: "합치기 기다림"),
    .init(note: "장난감 zz-ap51-jira(저장소 1·스토리 2) · 두 스토리 모두 기다림", branches: "toy:zz-ap51-jira", mark: .waiting, label: "합치기 기다림", withAutopilot: false),
    .init(note: "장난감 zz-ap51-judge(저장소 1)", branches: "toy:zz-ap51-judge", mark: .waiting, label: "합치기 기다림"),
    .init(note: "장난감 zz-ap51-long(저장소 1)", branches: "toy:zz-ap51-long", mark: .waiting, label: "합치기 기다림"),
    .init(note: "장난감 zz-ap51-wt(저장소 1)", branches: "toy:zz-ap51-wt", mark: .waiting, label: "합치기 기다림"),
    .init(note: "장난감 zz-ap52-p1(저장소 1·버린 줄 1)", branches: "toy:zz-ap52-p1", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-ap52-pj(저장소 1·스토리 3·버린 줄 8) · 스토리 셋 모두 버림", branches: "toy:zz-ap52-pj", mark: .discarded, label: "버림", withAutopilot: false),
    .init(note: "장난감 zz-ap53-cpu(저장소 1·버린 줄 1)", branches: "toy:zz-ap53-cpu", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-ap53-inplace(저장소 2·합친 줄 6)", branches: "toy:zz-ap53-inplace", mark: .promoted("master"), label: "master 까지 올림"),
    .init(note: "장난감 zz-ap53-jira(저장소 1·스토리 3·합친 줄 5·버린 줄 3) · 5-3b ②: SHOP-16·SHOP-12 는 live·master 까지, SHOP-20 은 버림(전에는 버림)", branches: "toy:zz-ap53-jira", mark: .mixed(promoted: 2, discarded: 1, waiting: 0), label: "합침 2 · 버림 1", withAutopilot: false),
    .init(note: "장난감 zz-ap53-wt(저장소 1·버린 줄 1)", branches: "toy:zz-ap53-wt", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-ap53-wt2(저장소 1·합친 줄 3)", branches: "toy:zz-ap53-wt2", mark: .promoted("master"), label: "master 까지 올림"),
    .init(note: "장난감 zz-ap53-wt3(저장소 1·버린 줄 1)", branches: "toy:zz-ap53-wt3", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-cpu-ap(저장소 1·버린 줄 1)", branches: "toy:zz-cpu-ap", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-cpu-ap2(저장소 1·버린 줄 1)", branches: "toy:zz-cpu-ap2", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-cpu-run(저장소 1·버린 줄 1)", branches: "toy:zz-cpu-run", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-merge-gui(저장소 1·버린 줄 1)", branches: "toy:zz-merge-gui", mark: .discarded, label: "버림"),
    .init(note: "장난감 zz-mr-before(저장소 2·스토리 3·버린 줄 10) · 스토리 셋 모두 버림", branches: "toy:zz-mr-before", mark: .discarded, label: "버림", withAutopilot: false),
    .init(note: "장난감 zz-mr-jira(저장소 2·스토리 3·합친 줄 7·못 한 줄 1·버린 줄 6) · 5-3b ②: SHOP-1 은 두 저장소 live·master 까지, SHOP-4·SHOP-6 은 버림(전에는 버림)", branches: "toy:zz-mr-jira", mark: .mixed(promoted: 1, discarded: 2, waiting: 0), label: "합침 1 · 버림 2", withAutopilot: false),
    .init(note: "장난감 zz-mr-jira2(저장소 2·스토리 3·합친 줄 5·못 한 줄 1·버린 줄 8) · 5-3b ②: SHOP-11 은 두 저장소 live 까지, SHOP-14·SHOP-21 은 버림(전에는 버림)", branches: "toy:zz-mr-jira2", mark: .mixed(promoted: 1, discarded: 2, waiting: 0), label: "합침 1 · 버림 2", withAutopilot: false),
    .init(note: "장난감 zz-mr-jira3(저장소 2·스토리 1·합친 줄 4·버린 줄 2) · 5-3b ②: SHOP-41 을 두 저장소 live 에 합침, 버린 줄은 쓰이지 않은 자율주행 가지뿐(전에는 버림)", branches: "toy:zz-mr-jira3", mark: .promoted("live"), label: "live 에 합침", withAutopilot: false),
    .init(note: "장난감 zz-mr-old(저장소 1·스토리 1·합친 줄 2·버린 줄 1) · 5-3b ②: SHOP-31 을 live 에 합침, 버린 줄은 쓰이지 않은 자율주행 가지뿐(전에는 버림)", branches: "toy:zz-mr-old", mark: .promoted("live"), label: "live 에 합침", withAutopilot: false),
]

@Suite("자율주행 합치기 상태: 지난 실행 표지") struct MergeMarkTests {
    @Test("가지 기록 없음은 nil, 합칠 쪽마다 버림·합침·기다림 — 모두 같으면 그것(합침은 마지막으로 받은 가지), 섞이면 섞인 수", arguments: markRows)
    func 표(_ r: MarkRow) {
        let br = r.branches.hasPrefix("toy:") ? object(toys[String(r.branches.dropFirst(4))] ?? "") : object(r.branches)
        #expect(!br.isEmpty, "장난감 기록을 찾지 못했다")
        let m = apMergeMark(br, stories: r.withAutopilot)
        #expect(m == r.mark)
        #expect(m?.label == r.label)
    }
}

// MARK: - 스토리 기록 읽기 (apStoryRepos — 엔진·보드가 함께 쓴다)

struct StoryRow: Row {
    let note: String
    let story: String       // stories.<키> 의 JSON("nil" 은 값 없음), 또는 "toy:<실행 id>:<스토리 키>"
    let repos: String       // 결과를 키 차례 JSON 으로
}

private let storyRows: [StoryRow] = [
    .init(note: "값 없음 → 빈 결과", story: #"nil"#, repos: #"{}"#),
    .init(note: "객체가 아님 → 빈 결과", story: #""x""#, repos: #"{}"#),
    .init(note: "빈 객체 → 빈 결과", story: #"{}"#, repos: #"{}"#),
    .init(note: "옛 꼴인데 repo 가 빈 글자 → 빈 결과", story: #"{"branch":"f/S1","repo":""}"#, repos: #"{}"#),
    .init(note: "옛 꼴(스토리 하나에 저장소 하나)은 repo 를 떼고 그 저장소 하나로", story: #"{"base":"live","branch":"f/S1","head":"h1","merged":["T1"],"repo":"/r/a","unmerged":[]}"#, repos: #"{"/r/a":{"base":"live","branch":"f/S1","head":"h1","merged":["T1"],"unmerged":[]}}"#),
    .init(note: "새 꼴(repos)은 저장소마다 그대로", story: #"{"repos":{"/r/a":{"branch":"f/S1","head":"h1"},"/r/b":{"branch":"f/S1"}}}"#, repos: #"{"/r/a":{"branch":"f/S1","head":"h1"},"/r/b":{"branch":"f/S1"}}"#),
    .init(note: "새 꼴에서 객체가 아닌 저장소 칸은 뺀다", story: #"{"repos":{"/r/a":{"branch":"f/S1"},"/r/b":"x"}}"#, repos: #"{"/r/a":{"branch":"f/S1"}}"#),
    .init(note: "repos 가 빈 객체면 repo 가 있어도 빈 결과(새 꼴이 먼저)", story: #"{"repo":"/r/a","repos":{}}"#, repos: #"{}"#),
    .init(note: "repos 가 객체가 아니면 옛 꼴로 읽어 repos 칸까지 그대로 남긴다", story: #"{"branch":"f/S1","repo":"/r/a","repos":"x"}"#, repos: #"{"/r/a":{"branch":"f/S1","repos":"x"}}"#),
    .init(note: "장난감 20261027-1918-zz-ap52-jira 스토리 SHOP-12(옛 꼴)", story: "toy:20261027-1918-zz-ap52-jira:SHOP-12", repos: #"{"/w/zz-ap52-toys/jira":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-12/parent/SHOP-12","head":"07fcf0c","merged":[],"unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]}}"#),
    .init(note: "장난감 20261027-1918-zz-ap52-jira 스토리 SHOP-16(옛 꼴)", story: "toy:20261027-1918-zz-ap52-jira:SHOP-16", repos: #"{"/w/zz-ap52-toys/jira":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"feature/_SHOP-16/parent/SHOP-16","head":"07fcf0c","merged":[],"unmerged":[{"task":"feature/_SHOP-16/SHOP-17","why":"미통과"}]}}"#),
    .init(note: "장난감 20261027-1918-zz-ap52-jira 스토리 SHOP-20(옛 꼴)", story: "toy:20261027-1918-zz-ap52-jira:SHOP-20", repos: #"{"/w/zz-ap52-toys/jira":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-20/parent/SHOP-20","head":"07fcf0c","merged":[],"unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}"#),
    .init(note: "장난감 20261028-1043-zz-ap53-jira 스토리 SHOP-12(옛 꼴)", story: "toy:20261028-1043-zz-ap53-jira:SHOP-12", repos: #"{"/w/zz-ap53-toys/jira":{"base":"68142a1e79b9f2c27e6e6d6998b024e36ec59534","branch":"fix/_SHOP-12/parent/SHOP-12","head":"68142a1","merged":[],"unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]}}"#),
    .init(note: "장난감 20261028-1043-zz-ap53-jira 스토리 SHOP-20(옛 꼴)", story: "toy:20261028-1043-zz-ap53-jira:SHOP-20", repos: #"{"/w/zz-ap53-toys/jira":{"base":"68142a1e79b9f2c27e6e6d6998b024e36ec59534","branch":"fix/_SHOP-20/parent/SHOP-20","head":"68142a1","merged":[],"unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}"#),
    .init(note: "장난감 zz-ap51-jira 스토리 SHOP-12(옛 꼴)", story: "toy:zz-ap51-jira:SHOP-12", repos: #"{"/w/zz-ap51-toys/jira":{"base":"93989f7ae216008b7b9d908f1dfd2f298763fd34","branch":"fix/_SHOP-12/parent/SHOP-12","head":"cb03493","merged":["fix/_SHOP-12/SHOP-13"],"unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기(일부러 미통과)」 가 통과하지 못해 시작하지 않습니다."}]}}"#),
    .init(note: "장난감 zz-ap51-jira 스토리 SHOP-16(옛 꼴)", story: "toy:zz-ap51-jira:SHOP-16", repos: #"{"/w/zz-ap51-toys/jira":{"base":"93989f7ae216008b7b9d908f1dfd2f298763fd34","branch":"feature/_SHOP-16/parent/SHOP-16","head":"2123d05","merged":["feature/_SHOP-16/SHOP-17"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-ap52-pj 스토리 SHOP-12(옛 꼴)", story: "toy:zz-ap52-pj:SHOP-12", repos: #"{"/w/zz-ap52-toys/jira":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-12/parent/SHOP-12","head":"07fcf0c","merged":["fix/_SHOP-12/SHOP-13"],"unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]}}"#),
    .init(note: "장난감 zz-ap52-pj 스토리 SHOP-16(옛 꼴)", story: "toy:zz-ap52-pj:SHOP-16", repos: #"{"/w/zz-ap52-toys/jira":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"feature/_SHOP-16/parent/SHOP-16","head":"07fcf0c","merged":[],"unmerged":[{"task":"feature/_SHOP-16/SHOP-17","why":"미통과"}]}}"#),
    .init(note: "장난감 zz-ap52-pj 스토리 SHOP-20(옛 꼴)", story: "toy:zz-ap52-pj:SHOP-20", repos: #"{"/w/zz-ap52-toys/jira":{"base":"07fcf0c7077fa0980507364dc636b1274e50fe9f","branch":"fix/_SHOP-20/parent/SHOP-20","head":"07fcf0c","merged":[],"unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}"#),
    .init(note: "장난감 zz-ap53-jira 스토리 SHOP-12(옛 꼴)", story: "toy:zz-ap53-jira:SHOP-12", repos: #"{"/w/zz-ap53-toys/jira":{"base":"3034f743946807ea94d71e86374fb3e59f40137e","branch":"fix/_SHOP-12/parent/SHOP-12","head":"e9f07ed","merged":["fix/_SHOP-12/SHOP-13"],"unmerged":[{"task":"fix/_SHOP-12/SHOP-14","why":"미통과"},{"task":"fix/_SHOP-12/SHOP-15","why":"건너뜀: 기대는 앞 단위 「품절 상품이 합계에 들어가는 문제 고치기」 가 통과하지 못해 시작하지 않습니다."}]}}"#),
    .init(note: "장난감 zz-ap53-jira 스토리 SHOP-16(옛 꼴)", story: "toy:zz-ap53-jira:SHOP-16", repos: #"{"/w/zz-ap53-toys/jira":{"base":"3034f743946807ea94d71e86374fb3e59f40137e","branch":"feature/_SHOP-16/parent/SHOP-16","head":"d15100a","merged":["feature/_SHOP-16/SHOP-17","feature/_SHOP-16/SHOP-18"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-ap53-jira 스토리 SHOP-20(옛 꼴)", story: "toy:zz-ap53-jira:SHOP-20", repos: #"{"/w/zz-ap53-toys/jira":{"base":"3034f743946807ea94d71e86374fb3e59f40137e","branch":"fix/_SHOP-20/parent/SHOP-20","head":"3034f74","merged":[],"unmerged":[{"task":"fix/_SHOP-20/SHOP-21","why":"미통과"}]}}"#),
    .init(note: "장난감 zz-mr-before 스토리 SHOP-1(옛 꼴)", story: "toy:zz-mr-before:SHOP-1", repos: #"{"/w/shop/shop-web":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-1","head":"3afdae8","merged":[],"unmerged":[{"task":"features/SHOP-3","why":"미통과"},{"task":"features/SHOP-9","why":"미통과"}]}}"#),
    .init(note: "장난감 zz-mr-before 스토리 SHOP-4(옛 꼴)", story: "toy:zz-mr-before:SHOP-4", repos: #"{"/w/shop/shop-web":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-4","head":"879eaea","merged":["features/SHOP-5"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-mr-before 스토리 SHOP-6(옛 꼴)", story: "toy:zz-mr-before:SHOP-6", repos: #"{"/w/shop/shop-core":{"base":"f930d27547ac63fd875497a1e487dd43b291333f","branch":"features/parent/SHOP-6","head":"f930d27","merged":[],"unmerged":[{"task":"features/SHOP-7","why":"미통과"},{"task":"features/SHOP-8","why":"건너뜀: 기대는 앞 단위 「만료일 검사(코어)」 가 통과하지 못해 시작하지 않습니다."}]}}"#),
    .init(note: "장난감 zz-mr-jira 스토리 SHOP-1(새 꼴)", story: "toy:zz-mr-jira:SHOP-1", repos: #"{"/w/shop/shop-core":{"base":"f930d27547ac63fd875497a1e487dd43b291333f","branch":"features/parent/SHOP-1","head":"9b14bde","merged":["features/SHOP-2","features/SHOP-9"],"unmerged":[]},"/w/shop/shop-web":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-1","head":"4ebe25d","merged":["features/SHOP-3"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-mr-jira 스토리 SHOP-4(새 꼴)", story: "toy:zz-mr-jira:SHOP-4", repos: #"{"/w/shop/shop-web":{"base":"3afdae8da6fac8170625164b9fe01753fb7ce793","branch":"features/parent/SHOP-4","head":"1a34fd1","merged":["features/SHOP-5"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-mr-jira 스토리 SHOP-6(새 꼴)", story: "toy:zz-mr-jira:SHOP-6", repos: #"{"/w/shop/shop-core":{"base":"f930d27547ac63fd875497a1e487dd43b291333f","branch":"features/parent/SHOP-6","head":"f930d27","merged":[],"unmerged":[{"task":"features/SHOP-7","why":"미통과"}]},"/w/shop/shop-web":{"branch":"features/parent/SHOP-6","merged":[],"unmerged":[{"task":"features/SHOP-8","why":"건너뜀: 기대는 앞 단위 「만료일 검사(코어)」 가 통과하지 못해 시작하지 않습니다."}]}}"#),
    .init(note: "장난감 zz-mr-jira2 스토리 SHOP-11(새 꼴)", story: "toy:zz-mr-jira2:SHOP-11", repos: #"{"/w/shop/shop-core":{"base":"9b14bde17318c99530a442a8c5a2f38164cbba8d","branch":"features/parent/SHOP-11","head":"5b7764b","merged":["features/SHOP-12"],"unmerged":[]},"/w/shop/shop-web":{"base":"4ebe25df0ca7477f3f10bdd504765700cc9c15db","branch":"features/parent/SHOP-11","head":"8fad31a","merged":["features/SHOP-13"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-mr-jira2 스토리 SHOP-14(새 꼴)", story: "toy:zz-mr-jira2:SHOP-14", repos: #"{"/w/shop/shop-web":{"base":"4ebe25df0ca7477f3f10bdd504765700cc9c15db","branch":"features/parent/SHOP-14","head":"f6f9134","merged":["features/SHOP-15"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-mr-jira2 스토리 SHOP-21(새 꼴)", story: "toy:zz-mr-jira2:SHOP-21", repos: #"{"/w/shop/shop-core":{"base":"9b14bde17318c99530a442a8c5a2f38164cbba8d","branch":"features/parent/SHOP-21","head":"85d9f53","merged":["features/SHOP-22"],"unmerged":[]},"/w/shop/shop-web":{"base":"4ebe25df0ca7477f3f10bdd504765700cc9c15db","branch":"features/parent/SHOP-21","head":"378b7b1","merged":["features/SHOP-23"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-mr-jira3 스토리 SHOP-41(새 꼴)", story: "toy:zz-mr-jira3:SHOP-41", repos: #"{"/w/shop/shop-core":{"base":"5b7764ba22717d93f035be308bb17e0ffa1d935b","branch":"features/parent/SHOP-41","head":"c9f4b55","merged":["features/SHOP-42"],"unmerged":[]},"/w/shop/shop-web":{"base":"8fad31a3a517151a6bb69037cc95afff17c28990","branch":"features/parent/SHOP-41","head":"a672aac","merged":["features/SHOP-43"],"unmerged":[]}}"#),
    .init(note: "장난감 zz-mr-old 스토리 SHOP-31(옛 꼴)", story: "toy:zz-mr-old:SHOP-31", repos: #"{"/w/zz-mr-toys/solo":{"base":"695135148dec74c4cd5647391f6e5225380f3924","branch":"features/parent/SHOP-31","head":"c1ceaa4","merged":["features/SHOP-32","features/SHOP-33"],"unmerged":[]}}"#),
]

@Suite("자율주행 가지 기록: 스토리 저장소별") struct StoryReposTests {
    @Test("새 꼴 repos 는 저장소마다, 옛 꼴 repo 는 그 저장소 하나로", arguments: storyRows)
    func 표(_ r: StoryRow) {
        let v: Any?
        if r.story.hasPrefix("toy:") {
            let p = r.story.dropFirst(4).split(separator: ":", maxSplits: 1).map(String.init)
            v = (object(toys[p[0]] ?? "")["stories"] as? [String: Any])?[p[1]]
            #expect(v != nil, "장난감 기록을 찾지 못했다")
        } else {
            v = r.story == "nil" ? nil : try? JSONSerialization.jsonObject(with: Data(r.story.utf8), options: .fragmentsAllowed)
        }
        #expect(text(apStoryRepos(v)) == r.repos)
    }
}

// MARK: - 버리기 기록 (apDiscardRows — 엔진 finish discard)
// 2026-10-29 5-3b 에서 엔진 cmdFinish 에서 옮길 때 옮기기 전 식(46d9a0f)과 같은 입력으로 돌린 덤프가 같았다. 기대값은 지금 동작 그대로다

struct DiscardRow: Row {
    let note: String
    let fate: APRefFate
    let isSource: Bool
    var recorded = false     // 그 가지에 버린 줄이 이미 있음
    let discarded: String?   // 키 차례 JSON, nil 이면 적지 않음
    let failed: String?
}

private let discardRows: [DiscardRow] = [
    .init(note: "지운 합칠 쪽 가지 → 버린 줄", fate: .deleted(head: "abc1234"), isSource: true,
          discarded: #"{"at":5,"branch":"f/S1","head":"abc1234","repo":"/r/a","source":"story:S1"}"#, failed: nil),
    .init(note: "지운 작업 가지도 버린 줄", fate: .deleted(head: "def5678"), isSource: false,
          discarded: #"{"at":5,"branch":"f/S1","head":"def5678","repo":"/r/a","source":"story:S1"}"#, failed: nil),
    .init(note: "지우지 못함 → 못 한 줄", fate: .failed("잠금 파일"), isSource: true,
          discarded: nil, failed: #"{"at":5,"branch":"f/S1","op":"discard","repo":"/r/a","source":"story:S1","why":"잠금 파일"}"#),
    .init(note: "5-3b ④: 이미 없는 합칠 쪽 가지(보드 밖에서 지움)도 버린 줄로 적는다(전에는 적지 않아 합치기 기다림이 남음)", fate: .missing, isSource: true,
          discarded: #"{"at":5,"branch":"f/S1","left":"missing","repo":"/r/a","source":"story:S1"}"#, failed: nil),
    .init(note: "5-3b ④: 같은 이름으로 다시 만든 합칠 쪽 가지는 남기되 버린 줄로 적는다", fate: .foreign, isSource: true,
          discarded: #"{"at":5,"branch":"f/S1","left":"foreign","repo":"/r/a","source":"story:S1"}"#, failed: nil),
    .init(note: "같은 이름으로 다시 만든 작업 가지는 적지 않는다", fate: .foreign, isSource: false, discarded: nil, failed: nil),
    .init(note: "5-3b ④: 이미 버린 줄이 있는 가지가 없으면 다시 적지 않는다(버리기를 다시 눌러도 줄이 늘지 않게)", fate: .missing, isSource: true, recorded: true, discarded: nil, failed: nil),
    .init(note: "이미 버린 줄이 있는 남긴 가지도 다시 적지 않는다", fate: .foreign, isSource: true, recorded: true, discarded: nil, failed: nil),
    .init(note: "이미 버린 줄이 있어도 지운 가지는 적는다(같은 이름으로 다시 생겼다가 지움)", fate: .deleted(head: "abc1234"), isSource: true, recorded: true,
          discarded: #"{"at":5,"branch":"f/S1","head":"abc1234","repo":"/r/a","source":"story:S1"}"#, failed: nil),
    .init(note: "이미 없는 작업 가지는 적지 않는다", fate: .missing, isSource: false, discarded: nil, failed: nil),
]

@Suite("자율주행 버리기 기록") struct DiscardRowsTests {
    @Test("지운 가지는 버린 줄, 지우지 못한 가지는 못 한 줄", arguments: discardRows)
    func 표(_ r: DiscardRow) {
        let x = apDiscardRows(source: "story:S1", repo: "/r/a", branch: "f/S1", fate: r.fate, isSource: r.isSource, recorded: r.recorded, at: 5)
        #expect(x.discarded.map(text) == r.discarded)
        #expect(x.failed.map(text) == r.failed)
    }
}

// MARK: - 출발 가지에만 있던 커밋 경고 (apCarriesBase — 보드 합치기·승격 시트)
// 2026-10-29 5-3b 에서 보드 readGit 에서 옮길 때 옮기기 전 식과 같은 입력(합칠 쪽 셋 × after 다섯 × 출발 가지 다섯)으로 돌린 덤프가 같았다

struct CarriesRow: Row {
    let note: String
    let source: String
    let after: String?
    let base: String?
    let want: Bool
}

private let carriesRows: [CarriesRow] = [
    .init(note: "② live ← 자율주행 가지(after dev), 출발 가지 dev → 센다", source: "autopilot", after: "dev", base: "dev", want: true),
    .init(note: "스토리 가지도 같다", source: "story:S1", after: "dev", base: "dev", want: true),
    .init(note: "① dev ← 자율주행 가지(after 없음) → 세지 않는다", source: "autopilot", after: nil, base: "dev", want: false),
    .init(note: "② 인데 출발 가지가 live → 세지 않는다", source: "autopilot", after: "dev", base: "live", want: false),
    .init(note: "출발 가지를 모름 → 세지 않는다", source: "autopilot", after: "dev", base: nil, want: false),
    .init(note: "5-3b ③: ③ master ← live(after live)는 출발 가지가 live 여도 세지 않는다(전에는 앞 실행의 커밋까지 셈)", source: "branch:live", after: "live", base: "live", want: false),
    .init(note: "기존 가지끼리 올리는 단계는 출발 가지와 상관없이 세지 않는다", source: "branch:dev", after: "dev", base: "dev", want: false),
    .init(note: "③ 인데 출발 가지가 dev → 세지 않는다", source: "branch:live", after: "live", base: "dev", want: false),
]

@Suite("자율주행 합치기·승격: 출발 가지에만 있던 커밋 경고") struct CarriesBaseTests {
    @Test("이 실행의 가지를 합치는 단계에서 앞 단계 가지가 출발 가지면 센다", arguments: carriesRows)
    func 표(_ r: CarriesRow) {
        #expect(apCarriesBase(source: r.source, after: r.after, base: r.base) == r.want)
    }
}

// MARK: - finish 의 뿌리 (apFinishRoot — 엔진 finish --dev, 5-3b ⑨)

struct FinishRootRow: Row {
    let note: String
    let flag: Bool
    let runDev: Bool?
    let dev: Bool
    let refuse: Bool
}

private let finishRootRows: [FinishRootRow] = [
    .init(note: "시험 빌드 실행에 --dev → 시험 빌드 뿌리", flag: true, runDev: true, dev: true, refuse: false),
    .init(note: "시험 빌드 실행에 --dev 가 없어도 run.json 을 따른다(보드·옛 손 명령)", flag: false, runDev: true, dev: true, refuse: false),
    .init(note: "설치판 실행 → 설치판 뿌리", flag: false, runDev: false, dev: false, refuse: false),
    .init(note: "설치판 실행에 --dev → 거부(다른 뿌리의 승격 차례·기록으로 가지를 움직이지 않게)", flag: true, runDev: false, dev: false, refuse: true),
    .init(note: "run.json 에 dev 가 없는 옛 실행은 --dev 를 따른다", flag: true, runDev: nil, dev: true, refuse: false),
    .init(note: "옛 실행에 --dev 가 없으면 설치판 뿌리", flag: false, runDev: nil, dev: false, refuse: false),
]

@Suite("자율주행 finish 의 뿌리") struct FinishRootTests {
    @Test("뿌리는 그 실행이 출발한 뿌리, --dev 는 맞는지만 본다", arguments: finishRootRows)
    func 표(_ r: FinishRootRow) {
        let x = apFinishRoot(flag: r.flag, runDev: r.runDev)
        #expect(x.dev == r.dev)
        #expect(x.refuse == r.refuse)
    }
}

// MARK: - 합칠 쪽이 지금 비었는가 (apSourceEmptyNow — 2차 최종 검토 B1)

struct EmptyNowRow: Row {
    let note: String
    let recorded: Bool
    let live: APSourceLive?
    let want: APEmptyNow
}

private let emptyNowRows: [EmptyNowRow] = [
    .init(note: "셋이 다 맞음(적어 둔 끝 머리가 같음·지금 커밋 0·작업 폴더 빔) → 합칠 것 없음", recorded: true, live: APSourceLive(commits: 0, dirty: false), want: .empty),
    .init(note: "적어 둔 값부터 커밋이 있음 → 보통의 합치기(지금 값은 보지 않음)", recorded: false, live: APSourceLive(commits: 0, dirty: false), want: .recorded),
    .init(note: "끝 뒤 커밋: 끝난 뒤 사람이 자율주행 가지에서 실패한 할 일을 고쳐 커밋 2개 → 비지 않음(합치기 단추를 둔다)", recorded: true, live: APSourceLive(commits: 2, dirty: false), want: .laterCommits(2)),
    .init(note: "커밋 안 한 변경: 첫 할 일 도중 멈춰 작업 폴더에 모델이 커밋하지 않은 변경이 남음 → 비지 않음(버리기가 함께 지움)", recorded: true, live: APSourceLive(commits: 0, dirty: true), want: .uncommitted),
    .init(note: "끝 뒤 커밋과 커밋 안 한 변경이 함께면 커밋을 먼저 알림", recorded: true, live: APSourceLive(commits: 1, dirty: true), want: .laterCommits(1)),
    .init(note: "모름: 가지를 아직 읽지 않음(읽는 중) → 비지 않은 것으로", recorded: true, live: nil, want: .unknown),
    .init(note: "모름: 커밋을 세지 못함(가지가 없음·rev-list 실패) → 비지 않은 것으로", recorded: true, live: APSourceLive(commits: nil, dirty: false), want: .unknown),
    .init(note: "모름: 작업 폴더 status 가 실패 → 비지 않은 것으로", recorded: true, live: APSourceLive(commits: 0, dirty: nil), want: .unknown),
    .init(note: "커밋을 몰라도 작업 폴더에 변경이 있으면 그 까닭", recorded: true, live: APSourceLive(commits: nil, dirty: true), want: .uncommitted),
]

@Suite("자율주행 합칠 것 없음: 지금 git 과 함께") struct EmptyNowTests {
    @Test("적어 둔 값·지금 센 커밋·작업 폴더가 모두 비었을 때만 빈 것, 하나라도 아니거나 모르면 아님", arguments: emptyNowRows)
    func 표(_ r: EmptyNowRow) {
        let x = apSourceEmptyNow(recorded: r.recorded, live: r.live)
        #expect(x == r.want)
        #expect(x.isEmpty == (r.want == .empty))
        // 끝 기록은 비었는데 지금 비지 않은 까닭은 버리면 무엇이 사라지는지 알린다(모름·보통 합치기는 따로 알리지 않음)
        switch r.want {
        case .laterCommits, .uncommitted: #expect(x.why?.contains("사라집니다") == true)
        default: #expect(x.why == nil)
        }
    }
}

// MARK: - 제한 시간을 둔 git 읽기 → 지금 값 (apStatusDirty·apRevCount — 2차 최종 검토 2 N1)

struct GitReadRow: Row {
    let note: String
    let status: APGitRead     // 작업 폴더 git status --porcelain
    let count: APGitRead      // rev-list --count
    let dirty: Bool?
    let commits: Int?
    let want: APEmptyNow      // 끝 기록이 비었을 때(recorded 참) 판정
}

private let gitReadRows: [GitReadRow] = [
    .init(note: "둘 다 끝남·빈 status·0개 → 합칠 것 없음", status: .done(code: 0, out: ""), count: .done(code: 0, out: "0\n"),
          dirty: false, commits: 0, want: .empty),
    .init(note: "status 에 추적하지 않는 파일 → 커밋 안 한 변경", status: .done(code: 0, out: "?? new.txt\n"), count: .done(code: 0, out: "0"),
          dirty: true, commits: 0, want: .uncommitted),
    .init(note: "시간 넘음: 작업 폴더의 FIFO(.gitignore)를 git status 가 열고 멈춤 → 끊고 모름(빈 것으로 보지 않음)",
          status: .timedOut, count: .done(code: 0, out: "0"), dirty: nil, commits: 0, want: .unknown),
    .init(note: "시간 넘음: 중첩 폴더 .git/HEAD 가 FIFO → 모름", status: .timedOut, count: .done(code: 0, out: "0"), dirty: nil, commits: 0, want: .unknown),
    .init(note: "띄우지 못함·기다리지 못함(waitpid ECHILD, 3차 사소함) → 모름", status: .failed, count: .done(code: 0, out: "0"), dirty: nil, commits: 0, want: .unknown),
    .init(note: "3차 사소함: 읽지 못한 폴더(chmod 000)는 status 가 경고를 표준 오류로만 내고 0 으로 끝남(git 2.50 실측) → 깨끗이 아니라 모름",
          status: .done(code: 0, out: "", err: "warning: could not open directory 'secret/': Permission denied\n"), count: .done(code: 0, out: "0"),
          dirty: nil, commits: 0, want: .unknown),
    .init(note: "3차 사소함: 표준 오류가 있으면 출력에 변경이 있어도 모름(다 읽었는지 모름)",
          status: .done(code: 0, out: "?? new.txt\n", err: "warning: could not open directory 'secret/': Permission denied\n"), count: .done(code: 0, out: "0"),
          dirty: nil, commits: 0, want: .unknown),
    .init(note: "3차 사소함: 표준 오류가 빈칸·줄바꿈뿐이면 그대로", status: .done(code: 0, out: "", err: "\n"), count: .done(code: 0, out: "0", err: " "),
          dirty: false, commits: 0, want: .empty),
    .init(note: "3차 사소함: rev-list 가 0 으로 끝나도 표준 오류가 있으면 커밋 모름",
          status: .done(code: 0, out: ""), count: .done(code: 0, out: "0\n", err: "warning: refname 'x' is ambiguous.\n"), dirty: false, commits: nil, want: .unknown),
    .init(note: "status 가 0 아닌 종료(끊긴 뒤 출력 일부가 남아도) → 모름", status: .done(code: 137, out: " M a.txt"), count: .done(code: 0, out: "0"),
          dirty: nil, commits: 0, want: .unknown),
    .init(note: "rev-list 시간 넘음 → 커밋 모름 → 모름", status: .done(code: 0, out: ""), count: .timedOut, dirty: false, commits: nil, want: .unknown),
    .init(note: "rev-list 출력이 숫자가 아님 → 모름", status: .done(code: 0, out: ""), count: .done(code: 0, out: "x"), dirty: false, commits: nil, want: .unknown),
    .init(note: "rev-list 시간 넘음이어도 작업 폴더에 변경이 있으면 그 까닭", status: .done(code: 0, out: " M a.txt"), count: .timedOut,
          dirty: true, commits: nil, want: .uncommitted),
    .init(note: "끝 뒤 커밋 3개", status: .done(code: 0, out: ""), count: .done(code: 0, out: "3\n"), dirty: false, commits: 3, want: .laterCommits(3)),
]

@Suite("자율주행 합칠 것 없음: 제한 시간을 둔 git 읽기") struct GitReadTests {
    @Test("시간 넘음·띄우지 못함·0 아닌 종료·표준 오류는 모두 모름이고, 모르면 빈 것으로 보지 않는다", arguments: gitReadRows)
    func 표(_ r: GitReadRow) {
        #expect(apStatusDirty(r.status) == r.dirty)
        #expect(apRevCount(r.count) == r.commits)
        #expect(apSourceEmptyNow(recorded: true, live: APSourceLive(commits: apRevCount(r.count), dirty: apStatusDirty(r.status))) == r.want)
    }
    @Test("제한 시간은 10초, 끊겼을 때 글은 모름을 알리고 긴 줄표를 쓰지 않는다")
    func 시간() {
        #expect(apLiveGitSeconds == 10)
        #expect(apLiveGitLateText.contains("10초") && apLiveGitLateText.contains("없는지 몰라"))
        #expect(!apLiveGitLateText.contains("—"))
    }
}

// MARK: - 정리 기다림 (apCleanupOpen — 2차 최종 검토 G3)

struct CleanupRow: Row {
    let note: String
    let branches: String
    let steps: String
    let withAutopilot: Bool
    let open: Bool
}

private let cleanupRows: [CleanupRow] = [
    .init(note: "커밋 0개로 끝난 실행(첫 할 일에서 claude 가 뜨지 못한 오류 등): 합칠 것은 없고 가지가 남음 → 정리 기다림",
          branches: #"{"end":{"/r/a":{"autopilot/x":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#,
          steps: "autopilot>dev autopilot>live@dev", withAutopilot: true, open: true),
    .init(note: "버렸으면 정리할 것 없음",
          branches: #"{"discarded":[{"repo":"/r/a","source":"autopilot"}],"end":{"/r/a":{"autopilot/x":"c0"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#,
          steps: "autopilot>dev", withAutopilot: true, open: false),
    .init(note: "커밋이 있으면 정리 기다림이 아니라 합치기 기다림(apMergeOpen 쪽)",
          branches: #"{"end":{"/r/a":{"autopilot/x":"c1"}},"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#,
          steps: "autopilot>dev", withAutopilot: true, open: false),
    .init(note: "끝 머리를 모르면(끝 정리 전·옛 실행) 커밋이 있다고 봐 합치기 기다림 쪽",
          branches: #"{"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}}}"#, steps: "autopilot>dev", withAutopilot: true, open: false),
    .init(note: "가지 기록이 없는 실행(git 저장소가 아님)은 정리할 가지가 없음", branches: #"{}"#, steps: "", withAutopilot: true, open: false),
    .init(note: "Jira: 한 스토리를 live 에 합쳤고 다른 스토리는 합친 작업 없이 남음 → 그 스토리 가지 정리 기다림",
          branches: #"{"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0"}}},"S2":{"repos":{"/r/a":{"base":"c0","branch":"f/S2","head":"h2"}}}}}"#,
          steps: "autopilot>dev autopilot>live@dev", withAutopilot: false, open: true),
    .init(note: "Jira: 빈 스토리를 버렸으면 정리할 것 없음",
          branches: #"{"discarded":[{"repo":"/r/a","source":"story:S1"}],"promoted":[{"at":10,"into":"live","repo":"/r/a","source":"story:S2"}],"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0"}}},"S2":{"repos":{"/r/a":{"base":"c0","branch":"f/S2","head":"h2"}}}}}"#,
          steps: "autopilot>dev autopilot>live@dev", withAutopilot: false, open: false),
    .init(note: "G4 와 함께: 합치지 못한 작업이 있는 스토리는 정리가 아니라 합치기 기다림",
          branches: #"{"repos":{"/r/a":{"base":{"branch":"live","head":"c0"},"work":"autopilot/x"}},"stories":{"S1":{"repos":{"/r/a":{"base":"c0","branch":"f/S1","head":"c0","unmerged":[{"task":"f/S1/T1","why":"미통과"}]}}}}}"#,
          steps: "autopilot>dev", withAutopilot: false, open: false),
]

@Suite("자율주행 정리 기다림") struct CleanupOpenTests {
    @Test("합칠 것은 남지 않았고 버리지도 합치지도 않은 빈 합칠 쪽이 있으면 정리 기다림", arguments: cleanupRows)
    func 표(_ r: CleanupRow) {
        let br = object(r.branches)
        #expect(apCleanupOpen(br, steps: steps(r.steps), stories: r.withAutopilot) == r.open)
        // 정리 기다림과 합치기 기다림은 함께 참이 되지 않는다
        if r.open { #expect(!apMergeOpen(br, steps: steps(r.steps), stories: r.withAutopilot)) }
    }
}
