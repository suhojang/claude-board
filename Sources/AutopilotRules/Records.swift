// 자율주행 규칙(AutopilotRules) — 실행 기록 저장소(SQLite)의 표 꼴(설계 5장 7절). 엔진(쓰는 쪽)이 열 때 이 글로 만들고 판을 올린다.
// 2026-10-30 5단계 ⑪-3 에서 엔진 RecordsDB 의 상수를 그대로 옮겼다(옮기기 커밋, 같은 글자). 판을 올리는 SQL 과 옛 판 저장소를 여는 시험은
// 규칙 라이브러리에 두어 Tests/AutopilotRulesTests 가 SQLite 로 직접 건다(라이브러리는 Foundation 만, SQLite 는 엔진·보드·시험이)
import Foundation

public let apRecordsVersion: Int32 = 5
// 기록 저장소 판(user_version)이 여는 쪽이 아는 판보다 새롭다 — 엔진 RecordsDB 가 열 때 다시 하지 않고 던진다(글은 전에 쓰던 글 그대로).
// 다시 뜬 엔진이 같은 경로 자리를 다시 잡을 때는 이것을 따로 가른다(2차 최종 검토 3 K1, apReclaimPaths): 도는 실행의 엔진은 출발 때 고정한 사본
// (pinned/claude-autopilot)이라 보드를 업데이트해도 그 판 그대로이고, 이 실행으로는 저장소를 다시 쓸 수 없다
public struct APRecordsNewer: Error, Equatable, Sendable, CustomStringConvertible {
    public let found: Int32   // 저장소 판
    public let known: Int32   // 여는 쪽이 아는 판
    public init(found: Int32, known: Int32) { self.found = found; self.known = known }
    public var description: String { "저장소 판(\(found))이 이 엔진이 아는 판(\(known))보다 새롭습니다. 보드를 업데이트하세요" }
}
public let apRecordsTables = ["projects", "runs", "units", "queue_items", "cards", "carry", "sets", "tickets", "imports", "judge_misses",
                                 "path_claims", "stopline_slots", "unit_commits"]
public let apRecordsSchemaV1 = """
CREATE TABLE projects (id TEXT PRIMARY KEY, name TEXT NOT NULL, root TEXT UNIQUE, kind TEXT, repos TEXT, created REAL, updated REAL);
CREATE TABLE runs (id TEXT PRIMARY KEY, project_id TEXT, title TEXT, source TEXT, continues TEXT, state TEXT, reason TEXT, model TEXT,
  effort TEXT, dev INTEGER, started REAL, ended REAL, units_total INTEGER, units_done INTEGER, units_failed INTEGER, units_capped INTEGER,
  units_stopped INTEGER, active_sec REAL, cost_usd REAL, weekly_pp REAL, worktree TEXT, branches TEXT, harness TEXT, set_id TEXT,
  epic TEXT, run_dir TEXT, origin TEXT, updated REAL);
CREATE INDEX runs_project ON runs(project_id);
CREATE TABLE units (run_id TEXT NOT NULL, n INTEGER NOT NULL, unit_id TEXT, title TEXT, kind TEXT, source_key TEXT, story_key TEXT,
  task_key TEXT, branch TEXT, status TEXT, merged TEXT, est_min REAL, est_basis TEXT, active_sec REAL, cost_usd REAL, weekly_pp REAL,
  turns INTEGER, tries INTEGER, check_exit INTEGER, denials TEXT, result TEXT, model TEXT, started REAL, ended REAL, PRIMARY KEY (run_id, n));
CREATE INDEX units_source ON units(source_key);
CREATE TABLE queue_items (project_id TEXT NOT NULL, source_key TEXT NOT NULL, title TEXT, kind TEXT, grp TEXT, est_min REAL, est_basis TEXT,
  depends TEXT, needs TEXT, state TEXT, done_run TEXT, done_unit INTEGER, origin TEXT, story_key TEXT, task_key TEXT, note TEXT,
  added REAL, updated REAL, PRIMARY KEY (project_id, source_key));
CREATE TABLE cards (run_id TEXT NOT NULL, card_id TEXT NOT NULL, def TEXT, answer TEXT, policy INTEGER, answered REAL, PRIMARY KEY (run_id, card_id));
CREATE TABLE carry (id TEXT PRIMARY KEY, run_id TEXT, unit_n INTEGER, kind TEXT, title TEXT, why TEXT, state TEXT, used_run TEXT);
CREATE INDEX carry_run ON carry(run_id);
CREATE TABLE sets (id TEXT PRIMARY KEY, project_id TEXT, digest TEXT UNIQUE, instruction TEXT, spec TEXT, stack TEXT, checks TEXT, harness TEXT,
  worktree_files TEXT, parent_id TEXT, origin TEXT, created REAL);
CREATE TABLE tickets (project_id TEXT NOT NULL, key TEXT NOT NULL, kind TEXT, parent_key TEXT, title TEXT, url TEXT, source_key TEXT,
  created_run TEXT, created REAL, PRIMARY KEY (project_id, key));
CREATE TABLE imports (path TEXT NOT NULL, sha256 TEXT NOT NULL, rows INTEGER, at REAL, PRIMARY KEY (path, sha256));
"""

// 판 2(5단계 ⑪-3, 2026-10-30): 판정 놓침 표(설계 5장 7절). 실행·단위·신호 종류·판정 경로와 지문·짧은 까닭·쓰인 세트·상태(open·used·fixed)
public let apRecordsSchemaV2 = """
CREATE TABLE judge_misses (id TEXT PRIMARY KEY, project_id TEXT, run_id TEXT, unit_n INTEGER, unit_id TEXT, source_key TEXT, title TEXT,
  signal TEXT, side TEXT, judge TEXT, judge_digest TEXT, why TEXT, set_id TEXT, state TEXT, created REAL, used_run TEXT);
CREATE INDEX judge_misses_project ON judge_misses(project_id, state);
"""

// 판 3(6단계 ⑫-6, 2026-10-30): 여러 실행 함께 돌리기의 자리 표 둘(설계 5장 7절, 규칙 Multirun.swift).
// path_claims — 출발할 때 잡는 저장소 경로 자리(접은 경로 key 하나에 실행 하나, 끝 정리를 마치면 지움). stopline_slots — 새 단위 앞에서 잡는 멈출 선 자리
// (실행마다 한 줄, kind hold 단위가 도는 중·wait 기다리는 차례, pp·used 주간 %p, beat 가 15분 지나면 죽은 엔진의 자리)
public let apRecordsSchemaV3 = """
CREATE TABLE path_claims (key TEXT PRIMARY KEY, path TEXT NOT NULL, run_id TEXT NOT NULL, run_dir TEXT, label TEXT, pid INTEGER, claimed REAL);
CREATE INDEX path_claims_run ON path_claims(run_id);
CREATE TABLE stopline_slots (run_id TEXT PRIMARY KEY, project_id TEXT, unit_n INTEGER, kind TEXT NOT NULL, pp REAL, used REAL, pid INTEGER,
  since REAL, beat REAL);
"""

// 판 4(7단계 ⑫-7a, 2026-10-30): 가져오기 줄의 칸 넷(설계 5장 7절) — queue_items 에 원천 지문 digest(제목·본문의 FNV-1a 64), 본문 요약 summary(바뀐 본문을
// 다음 가져오기에서 줄로 견줌), 원천 source(todo·list·legacy), 단위 정의 def(같은 항목이 다시 오면 새 단위를 만들지 않고 이 정의로 잇는다)
public let apRecordsSchemaV4 = """
ALTER TABLE queue_items ADD COLUMN digest TEXT;
ALTER TABLE queue_items ADD COLUMN summary TEXT;
ALTER TABLE queue_items ADD COLUMN source TEXT;
ALTER TABLE queue_items ADD COLUMN def TEXT;
"""

// 판 5(다듬기 ⑬-2, 2026-11-05): 단위 커밋 기록(설계 5장 7절, 규칙 UnitCommits.swift). 실행·단위(finish 병합은 단위 없음)·저장소·커밋 이름·종류
// (unit 단위가 만든 커밋·story_merge 스토리로 합친 병합·finish_merge 합치기 병합·promote 승격 병합)·든 가지·합칠 쪽·때. 승격 뒤 되돌림을 커밋으로만 짝짓는다
public let apRecordsSchemaV5 = """
CREATE TABLE unit_commits (run_id TEXT NOT NULL, unit_n INTEGER, repo TEXT NOT NULL, sha TEXT NOT NULL, kind TEXT NOT NULL, ref TEXT, source TEXT, at REAL,
  PRIMARY KEY (run_id, repo, sha, kind));
CREATE INDEX unit_commits_sha ON unit_commits(repo, sha);
"""

// 판 올리기 차례: 판 n 으로 올리는 SQL. 엔진이 열 때 지금 판보다 높은 것을 차례로(한 transaction 안에서, 잠금을 잡은 뒤 판을 다시 보고) 건다
public let apRecordsMigrations: [(version: Int32, sql: String)] = [(1, apRecordsSchemaV1), (2, apRecordsSchemaV2), (3, apRecordsSchemaV3), (4, apRecordsSchemaV4), (5, apRecordsSchemaV5)]
public func apRecordsSteps(from v: Int32) -> [(version: Int32, sql: String)] { apRecordsMigrations.filter { $0.version > v } }
