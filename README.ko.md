# spec-hint

> **모든 AI 답변 끝에 정량 DSRA 0~8점 기준으로 3단계(`low / med / high`) + Hard VETO 권장 스펙을 1줄로 붙여주는 초경량(~160 tok) 전역 규칙 + Agent Skill**

[English](README.md) · **한국어**

[![Turn-1: ~160 tok](https://img.shields.io/badge/Turn--1-~160_tok-10B981.svg)](#동작-원리)
[![Rubric: DSRA 0-8 · 3 Tiers](https://img.shields.io/badge/rubric-DSRA%200--8%20%C2%B7%203%20Tiers-F59E0B.svg)](#dsra-8점-채점표--3단계-분기)
[![Agents: Claude · Codex · agy](https://img.shields.io/badge/agents-Claude%20%C2%B7%20Codex%20%C2%B7%20agy-6366F1.svg)](#빠른-설치)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<p align="center">
  <img src="assets/demo.gif" alt="spec-hint 18초 DSRA 데모" width="840" />
  <br />
  <sub>18초 데모 · 한 줄 설치, 3단계 DSRA 채점(low / med / high), Hard VETO 함정 방어</sub>
</p>

```text
# Claude Code (Haiku · Sonnet · Opus)
[권장 스펙: 경량 · Haiku · 1/8 D0S1R0A0 — 단순 오타 수정]
[권장 스펙: 풀스펙 · Opus · 4/8 D1S0R2A1 · VETO — 결제 SQL 수정]

# Codex CLI (GPT-5-mini · GPT-5 · GPT-5-pro)
[권장 스펙: 중간 · GPT-5 · 4/8 D1S1R1A1 — 확정 스펙 테스트]

# Antigravity / agy (Flash · Flash-High · Pro)
[권장 스펙: 경량 · Flash · 1/8 D0S1R0A0 — 단일 파일 조회]
[권장 스펙: 현행 유지 · 3/8 — 경계 애매]
```

---

## 왜 만들었는가

기존의 모호한 모델 선택 팁(*"짧은 작업은 싼 모델, 긴 작업은 비싼 모델"*)은 실전에서 자주 빗나갑니다. **1줄짜리 SQL `WHERE` 수정**이 대형 사고를 낼 수도 있고, **500줄 JSON→YAML 변환**이 사실은 0점짜리 단순 기계 작업일 수도 있기 때문입니다.

`spec-hint`는 감에 의존하던 판단을 **DSRA 0~8점 정량 채점**, **3단계 분기(`low / med / high`)**, **Hard VETO 안전장치**로 바꿉니다.
- **품질 무손실 + Hard VETO**: 보안·인증·결제·DB·동시성·비가역 변경(`R=2`)이 걸리면 총점이 낮아도 무조건 `풀스펙 / high`로 강제 승격합니다.
- **재시도 비용 역전 방지**: 싼 모델이 1번 헛돌아 3턴 교정하면 풀스펙 1샷보다 손해입니다. 1-shot 성공 확신이 `<85%`면 한 단계 올립니다.
- **초경량 Turn-1 무게**: 전역 규칙은 단 **4줄**(`영문 <620B / ~140 tok`, `한국어 <700B / ~180 tok`, 스킬 Turn-1 헤더 `~35 tok` — 단위 테스트로 상한 강제)만 차지하며, 내부 괄호 없는 깔끔한 1줄과 15자 이내 짧은 이유만 출력합니다. 상세 루브릭은 온디맨드 스킬(`SKILL.md`)에 분리했습니다.
- **1커맨드 깔끔한 제거**: 1~2주 관찰 후 감이 잡히면 명령어 한 줄로 꼬리말만 깔끔하게 끌 수 있습니다.

---

## 빠른 설치

### 한 줄 설치 (macOS / Linux)

설치된 에이전트 폴더(`~/.claude`, `~/.codex`, `~/.gemini`)를 자동 감지하고, 기존 규칙 파일을 백업한 뒤 **에이전트별 네이티브 모델명**(`Haiku·Sonnet·Opus`, `GPT-5-mini·GPT-5·GPT-5-pro`, `Flash·Flash-High·Pro`)을 반영한 `<!-- spec-hint:start -->` 마커 블록과 `spec-hint` 스킬을 설치합니다:

```bash
# 한국어 규칙 + 스킬 설치
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/install.sh | bash -s -- --lang ko

# 영어 규칙 + 스킬 설치
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/install.sh | bash
```

### 로컬 클론 및 주요 옵션

```bash
git clone https://github.com/epoko77-ai/spec-hint.git
cd spec-hint

./install.sh --dry-run --lang ko           # 실제 수정 없이 미리보기
./install.sh --lang ko --agents auto       # 감지된 에이전트에 설치
./install.sh --lang ko --agents all        # claude, codex, agy 모두 설치
./install.sh --status                      # 규칙·스킬 설치 상태 확인
```

### 복붙 설치 (Cursor, Windsurf, ChatGPT, Claude 웹)

[rules/spec-hint.ko.md](rules/spec-hint.ko.md) (또는 [rules/spec-hint.en.md](rules/spec-hint.en.md)) 내용을 아래 위치에 붙여넣으세요:
- **Cursor / Windsurf**: Settings → **User Rules**
- **ChatGPT / Claude 웹**: **맞춤 설정(Custom Instructions)** / **개인화(Preferences)**

### 언제든 깔끔하게 제거

```bash
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/uninstall.sh | bash
# 스킬은 남기고 매 답변 1줄 꼬리말만 끄려면:
./uninstall.sh --rule-only
```

---

## DSRA 8점 채점표 & 3단계 분기

모든 작업을 4개 축에서 `0~2점`씩 채점합니다(**총 8점 만점**):

| 축 | `0점` (최소) | `1점` (보통) | `2점` (높음 / 치명) |
| :--- | :--- | :--- | :--- |
| **D — Depth** *(추론 깊이)* | 1단계 직답·기계적 변환 | 정형 패턴 내 2~3단계 구현 | 가설 비교·근본 원인 추적·아키텍처 설계 |
| **S — Scope** *(파급 반경)* | 고립된 단일 파일·짧은 문맥 | 2~3파일 또는 호출부·테스트 확인 | 공용 인터페이스·다중 모듈·초장기 문맥 |
| **R — Risk** *(실패 비용×비가역)* | 틀려도 즉시 보이고 1초 롤백 | 컴파일러·단위 테스트로 포착 | 조용한 버그·보안·인증·결제·DB·외부 상태 |
| **A — Ambiguity** *(모호성)* | 입출력·경로가 전부 명시됨 | 일부 관례·세부 선택만 열려 있음 | 목표만 있고 구조·엣지케이스를 직접 설계 |

### 3단계 분기 기준 + Hard VETO
- **`0~2점 / 8`** (모든 축 ≤ 1) → **`경량 / low`** *(Haiku / mini / Flash)*
- **`3~4점 / 8`** (VETO 없음) → **`중간 / med`** *(Sonnet / standard / Flash-High)*
- **`5~8점 / 8` 또는 Hard VETO** → **`풀스펙 / high`** *(Opus / pro / Pro)*
- **판단 애매** → **`현행 유지 — 경계 애매`**
- **Hard VETO**: **`R=2`**(보안·인증·결제·DB·비가역 외부 상태) 또는 **동시성·원인불명 버그**가 걸리면 총점 합산과 무관하게 무조건 `풀스펙 / high`로 강제 승격합니다.

---

## 함정 사례 (Trap Cases: 길이 ≠ 난이도)

| 작업 | 직관적 착각 | DSRA 채점 | 실제 판정 |
| :--- | :--- | :--- | :--- |
| *`billing_cleanup.sql` 1줄 `WHERE` 수정* | 작아 보임 → `경량` | `4/8 D1S0R2A1` · **`VETO`** | **`풀스펙`** |
| *500줄 JSON 설정을 정렬된 YAML로 변환* | 길어 보임 → `풀스펙` | `0/8 D0S0R0A0` | **`경량`** |
| *18곳이 쓰는 공용 `auth.ts` 인자 1개 수정* | 1파일 같음 → `경량` | `6/8 D1S2R2A1` · **`VETO`** | **`풀스펙`** |
| *스펙 확정된 `formatInvoice()` 테스트 추가* | 애매함 | `4/8 D1S1R1A1` | **`중간`** |

플랫폼별 3단계 모델명과 안티패턴 상세 기준은 [references/criteria.md](references/criteria.md)를 참고하세요.

---

## 동작 원리

- **패시브 전역 규칙 + 액티브 스킬 하이브리드**: 스킬(`SKILL.md`)은 호출될 때만 읽히므로 매 턴 끝에 붙이는 4줄 규칙만 전역 규칙(`CLAUDE.md` / `AGENTS.md` / `GEMINI.md`)에 두고, 상세 판정표와 사전 진단 워크플로는 온디맨드 스킬로 분리했습니다.
- **프롬프트 캐시 보호**: 대화 중간에 모델을 바꾸면 캐시 접두부가 깨집니다. 이 메모는 **다음 비슷한 작업을 새 세션으로 열 때** 스펙을 고르는 참고 신호로 사용하세요.

### 스킬 온디맨드 활용법
- *"작업 시작 전에 spec-hint DSRA 기준으로 이 마이그레이션 스펙 먼저 진단해줘"*
- *"최근 작업 패턴을 spec-hint 기준으로 low / med / high 프리셋으로 정리해줘"*
- *"spec-hint 꼬리말 규칙 꺼줘"* (`./uninstall.sh --rule-only` 실행)

---

## 안전성 및 복구

- **마커 범위 한정 수정**: `<!-- spec-hint:start -->` ~ `<!-- spec-hint:end -->` 사이만 관리하며, 기존 사용자 규칙은 원형 그대로 보존합니다.
- **자동 백업**: 기존 규칙 수정 전 `<파일명>.spec-hint.bak.<타임스탬프>` 백업을 자동 생성합니다(`--no-backup`으로 생략 가능).
- **심링크 보호**: 외부 심링크로 연결된 스킬 디렉토리는 덮어쓰거나 원본을 삭제하지 않습니다.
- **멱등성 보장**: 여러 번 실행하거나 `--lang ko` ↔ `--lang en`을 전환해도 중복 없이 한 블록만 깔끔하게 교체됩니다.

---

## 관련 프로젝트

- [context-hygiene](https://github.com/epoko77-ai/context-hygiene) — Claude Code · Codex CLI · Antigravity(`agy`) 통합 Turn-1 컨텍스트 비만 진단 및 프롬프트 캐시 최적화 CLI (모델 강등 0%)

## 라이선스

MIT — [LICENSE](LICENSE) 참조.
