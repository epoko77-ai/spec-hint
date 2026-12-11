# spec-hint

> **모든 AI 답변 끝에 1줄 '권장 모델·추론 강도' 피드백을 붙여주는 초경량(~110-130 tok) 전역 규칙 + Agent Skill**

[English](README.md) · **한국어**

[![Turn-1: ~110 tok](https://img.shields.io/badge/Turn--1-~110_tok-10B981.svg)](#동작-원리)
[![Agents: Claude · Codex · agy](https://img.shields.io/badge/agents-Claude%20%C2%B7%20Codex%20%C2%B7%20agy-6366F1.svg)](#빠른-설치)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<p align="center">
  <img src="assets/demo.gif" alt="spec-hint 15초 데모" width="840" />
  <br />
  <sub>15초 데모 · 한 줄 설치, 4축 자동 판정, 다음 세션 스펙 캘리브레이션</sub>
</p>

```text
[권장 스펙: 경량(Haiku / Flash) / low — 단순 문구 정리 및 단일 파일 요약]
[권장 스펙: 풀스펙(Opus / Pro) / high — 다중 모듈 의존성 분석 및 원인 불명 버그 디버깅]
[권장 스펙: 현행 유지 — 경계 애매]
```

---

## 왜 만들었는가

AI 코딩 도구를 쓰다 보면 매번 두 가지 고민이 생깁니다.
*"이 단순 조회에도 최고 사양 모델 + High 추론을 계속 써야 하나?"*
반대로 비용을 아낀다고 무작정 경량 모델로 내렸다가, 설계나 디버깅에서 헛돌며 오히려 토큰을 더 쓰는 일도 흔합니다.

`spec-hint`는 내 작업 패턴에 맞는 스펙 감각을 잡아주는 **보조바퀴(Calibration Loop)**입니다.
- **품질 무손실**: 기획·설계·디버깅·고위험 작업은 절대 스펙을 낮추거나 검증을 생략하지 않습니다.
- **초경량 Turn-1 무게**: 전역 규칙은 단 **3줄(~110–130토큰)**만 차지합니다.
- **하이브리드 구조**: 매 답변 끝에 1줄 메모를 남기는 **패시브 전역 규칙**과, 필요할 때만 불러 쓰는 **액티브 스킬(`SKILL.md`)**을 분리해 기본 컨텍스트 낭비를 막았습니다.
- **1커맨드 깔끔한 제거**: 1~2주 써보고 감이 잡히면 1줄 명령어로 흔적 없이 끌 수 있습니다.

---

## 빠른 설치

### 한 줄 설치 (macOS / Linux)

설치된 에이전트 폴더(`~/.claude`, `~/.codex`, `~/.gemini`)를 자동 감지하고, 기존 규칙 파일을 자동 백업한 뒤 `<!-- spec-hint:start -->` 마커 블록과 `spec-hint` 스킬을 설치합니다:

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

[rules/spec-hint.ko.md](rules/spec-hint.ko.md) (또는 [rules/spec-hint.en.md](rules/spec-hint.en.md)) 내용을 아래 위치에 그대로 붙여넣으세요:
- **Cursor / Windsurf**: Settings → **User Rules**
- **ChatGPT / Claude 웹**: **맞춤 설정(Custom Instructions)** / **개인화(Preferences)**

### 언제든 깔끔하게 제거

```bash
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/uninstall.sh | bash
# 스킬은 남기고 매 답변 1줄 메모만 끄려면:
./uninstall.sh --rule-only
```

---

## 동작 원리

### 1. 왜 '전역 규칙 + 스킬' 하이브리드인가요?
- **스킬(`SKILL.md`) = 액티브 스킬**: 필요할 때만 AI가 꺼내 읽는 매뉴얼이라, 스킬만 넣어두면 매 답변 끝에 자동으로 메모가 나오지 않습니다.
- **전역 규칙(`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`) = 패시브 스킬**: 모든 대화에 항상 적용됩니다.
- 그래서 매 답변 끝에 1줄을 붙이는 **핵심 3줄만 전역 규칙**에 두고, 상세 판정표와 사전 진단 워크플로는 **스킬(`SKILL.md` + `references/criteria.md`)**로 분리해 평소 토큰 부담을 최소화했습니다.

### 2. 관찰 피드백 루프 & 프롬프트 캐시 보호
잡담이 아닌 작업 답변이 끝날 때 AI가 방금 작업의 난이도를 자가 평가해 ~20토큰짜리 1줄 메모를 덧붙입니다.
- 처음 **1~2주간 관찰용**으로 보면서 본인 업무의 경량/풀스펙 경계를 익히는 데 가장 효과적입니다.
- **세션 중간 모델 전환 비권장**: 대화 도중 모델이나 규칙을 바꾸면 프롬프트 캐시 접두부가 깨질 수 있습니다. 이 메모는 **다음 비슷한 작업을 새 세션으로 열 때** 스펙을 고르는 참고 신호로 활용하세요.

---

## 4축 판정 기준

| 판단 축 | `경량 / low` 쪽 | `풀스펙 / high` 쪽 |
| :--- | :--- | :--- |
| **1. 추론 깊이** | 1~2단계로 바로 답이 나옴 | 여러 가설·트레이드오프 비교, 근본 원인 추적 |
| **2. 문맥 범위** | 단일 파일, 짧은 텍스트 | 여러 모듈·파일 간 의존성 파악 필요 |
| **3. 실패 비용** | 틀려도 바로 보이고 수정 쉬움 | 숨은 버그, 보안·데이터·결제 위험, 큰 재작업 |
| **4. 요구 명확성** | 시키는 대로 실행하면 됨 | 모호해서 설계·구조 판단 필요 |

- **하나라도 높으면** → `풀스펙 / high`
- **넷 다 가벼우면** → `경량 / low`
- **섞여 있거나 애매하면** → `현행 유지 — 경계 애매`

구체적인 작업 예시와 플랫폼별 모델명 표기 기준(Claude Code, Codex CLI, Antigravity, Cursor, 웹앱)은 [references/criteria.md](references/criteria.md)를 참고하세요.

---

## 스킬 온디맨드 활용법

설치 후 에이전트에게 이렇게 요청할 수 있습니다:
- *"작업 시작 전에 spec-hint 기준으로 이 리팩토링에 어떤 스펙이 맞는지 먼저 봐줘"* (사전 스펙 진단)
- *"spec-hint를 3단계(low / medium / high) 모드로 바꿔줘"*
- *"spec-hint 꼬리말 규칙 꺼줘"* (`./uninstall.sh --rule-only` 실행)

---

## 안전성 및 복구

- **마커 범위 한정 수정**: `<!-- spec-hint:start -->` ~ `<!-- spec-hint:end -->` 사이만 관리하며, 기존 사용자 규칙은 한 글자도 건드리지 않습니다.
- **자동 백업**: 기존 규칙 파일을 수정하기 전 `<파일명>.spec-hint.bak.<타임스탬프>` 백업을 자동 생성합니다(`--no-backup`으로 생략 가능).
- **심링크 보호**: 외부 심링크로 연결된 스킬 디렉토리는 덮어쓰거나 원본을 삭제하지 않습니다.
- **멱등성 보장**: 여러 번 실행하거나 `--lang ko` ↔ `--lang en`을 전환해도 중복 블록 없이 깔끔하게 교체됩니다.

---

## 관련 프로젝트

- [context-hygiene](https://github.com/epoko77-ai/context-hygiene) — Claude Code · Codex CLI · Antigravity(`agy`) 통합 Turn-1 컨텍스트 비만 진단 및 프롬프트 캐시 최적화 CLI (모델 강등 0%)

## 라이선스

MIT — [LICENSE](LICENSE) 참조.
