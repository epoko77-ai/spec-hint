# spec-hint

> **모든 AI 답변 끝에 2차원 `모델 체급 × 추론 강도` 권장 스펙을 1줄로 붙여주는 초경량(~160 tok) 전역 규칙 + Agent Skill**

[English](README.md) · **한국어**

[![Turn-1: ~160 tok](https://img.shields.io/badge/Turn--1-~160_tok-10B981.svg)](#동작-원리)
[![2D: Model x Effort](https://img.shields.io/badge/2D-Model_%C3%97_Effort-F59E0B.svg)](#2차원-분기-모델-체급--추론-강도)
[![Catalog: 2026-12](https://img.shields.io/badge/catalog-2026--12-6366F1.svg)](#2026-12-플랫폼별-최신-모델-라인업-modelsjson)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<p align="center">
  <img src="assets/demo.gif" alt="spec-hint 18초 2D 데모" width="840" />
  <br />
  <sub>18초 데모 · 한 줄 설치, 2D 모델×추론 분기, Hard VETO 함정 방어</sub>
</p>

```text
# Antigravity / agy (Hydrogen · Neon · Carbon)
[권장 스펙: Hydrogen · low · D0S1R0A0 — 단순 오타 수정]
[권장 스펙: Carbon · medium · D1S2R1A2 — 다중 모듈 설계]

# Codex CLI (GPT-6 Luna · GPT-6.2 Sol · GPT-6.2 Astra)
[권장 스펙: GPT-6.2 Sol · high · D2S1R1A0 — 단일 모듈 로직 버그]

# Claude Code (Haiku 5.5 · Sonnet 5.5 · Opus 5.5)
[권장 스펙: Opus 5.5 · xhigh · D2S2R2A1 · VETO — 인증 동시성 수정]
[권장 스펙: 현행 유지 · D1S1R1A0 — 경계 애매]
```

---

## 왜 2차원 (`모델 체급 × 추론 강도`) 인가요?

단순히 "작은 모델 / 큰 모델"만 나누면 실무에서 어긋납니다. 최신 AI 툴은 **모델 체급**과 **추론 강도(`low / medium / high / xhigh`)**를 독립적으로 조절할 수 있습니다.
- **범위는 넓지만 추론이 단순할 때** (`D0S2R0A1`): **주력 모델 + `low`** — 오버싱킹으로 느려지는 걸 방지
- **범위는 좁지만 로직이 까다로울 때** (`D2S1R1A0`): **주력 모델 + `high`** — 헤비 모델 비용 없이 깊은 추론 확보
- **보안·결제·DB·동시성 (`VETO`)**: **헤비 모델** 강제 승격 (`D=2 + VETO`면 **`xhigh`**) — 조용한 대형 사고 원천 차단
- **모델 업데이트 대응**: [models.json](models.json) 1곳에서 최신 모델 카탈로그를 중앙 관리하며, 새 모델이 출시되면 `models.json`만 갱신하면 됩니다.

---

## 빠른 설치

### 한 줄 설치 (macOS / Linux)

`~/.claude` (또는 `~/CLAUDE.md`), `~/.codex`, `~/.gemini`를 자동 감지해 기존 규칙을 백업한 뒤, [models.json](models.json)의 **에이전트별 최신 네이티브 모델 3티어**를 자동 주입해 설치합니다:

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

[rules/spec-hint.ko.md](rules/spec-hint.ko.md) (또는 [rules/spec-hint.en.md](rules/spec-hint.en.md)) 내용을 Settings → **User Rules** / **맞춤 설정**에 붙여넣으세요.

### 언제든 깔끔하게 제거

```bash
curl -fsSL https://raw.githubusercontent.com/epoko77-ai/spec-hint/main/uninstall.sh | bash
# 스킬은 남기고 매 답변 1줄 꼬리말만 끄려면:
./uninstall.sh --rule-only
```

---

## 2차원 분기: `모델 체급 × 추론 강도`

4개 축을 각각 `0~2점`으로 채점합니다(**D** 깊이 · **S** 파급 · **R** 위험×비가역 · **A** 모호성):

| 차원 | 기준 축 | 판정 규칙 |
| :--- | :--- | :--- |
| **모델 체급** | `S + R + A` (`0~6점`) + `VETO` | `0~1` → **소형(Light)** · `2~4` → **주력(Workhorse)** · `5~6` 또는 **VETO** → **헤비(Heavy)** |
| **추론 강도** | `D` (`0~2점`) + `VETO` | `0` → `low` · `1` → `medium` · `2` → `high` · `2 + VETO` → `xhigh` |
| **재시도 역전 방지** | 1-shot 성공 확신 `< 85%` | +1단계 상향 (싼 턴 3번 재시도보다 깔끔한 1샷이 이득) |
| **Hard VETO** | `R=2` 또는 동시성·원인불명 버그 | 총점 무관 **헤비 모델** 강제 승격 (`D=2 + VETO`는 `xhigh`) |

---

## 2026-12 플랫폼별 최신 모델 라인업 (`models.json`)

| 플랫폼 | 소형 (`S+R+A: 0~1`) | 주력 (`S+R+A: 2~4`) | 헤비 (`S+R+A: 5~6` / `VETO`) | 추론 강도 |
| :--- | :--- | :--- | :--- | :--- |
| **Claude Code** | **Haiku 5.5** *(초고속 · effort 지원)* | **Sonnet 5.5** *(일상 코딩 올라운더)* | **Opus 5.5** *(아키텍처·대규모 리팩토링)* | `low · medium · high · xhigh` |
| **Codex CLI** | **GPT-6 Luna** *(대량·반복 고속 처리)* | **GPT-6.2 Sol** *(Astra 1/5 비용 주력)* | **GPT-6.2 Astra** *(플래그십 보안·고난도)* | `low · medium · high · xhigh` |
| **Antigravity (`agy`)** | **Hydrogen** *(고속 일상 실행)* | **Neon** *(Carbon 기반 고효율 주력)* | **Carbon** *(최상위 헤비·장기 리서치)* | `low · medium · high · xhigh` |

---

## 함정 사례 (Trap Cases: 길이 ≠ 난이도)

| 작업 | 직관적 착각 | 2D DSRA | 실제 판정 |
| :--- | :--- | :--- | :--- |
| *`billing_cleanup.sql` 1줄 `WHERE` 수정* | 소형 + `low` | `D1S0R2A1` · **`VETO`** | **`헤비 · medium`** |
| *500줄 JSON 설정을 정렬된 YAML로 변환* | 헤비 + `high` | `D0S0R0A0` | **`소형 · low`** |
| *`parser.ts` 페이지네이션 미묘한 버그 수정* | 헤비 모델 필수? | `D2S1R1A0` | **`주력 · high`** |
| *4개 서비스 인증 토큰 갱신 레이스 컨디션* | 일반 버그 수정? | `D2S2R2A1` · **`VETO`** | **`헤비 · xhigh`** |

상세 축 정의와 안티패턴은 [references/criteria.md](references/criteria.md)를 참고하세요.

---

## 동작 원리

- **초경량 Turn-1 무게**: 전역 규칙은 단 **4줄**(`영문 <680B`, `한국어 <760B`, 스킬 Turn-1 헤더 `<350B` — 단위 테스트로 상한 강제)만 차지하며, 내부 괄호 없는 깔끔한 1줄과 15자 이내 짧은 이유만 출력합니다.
- **프롬프트 캐시 보호**: 대화 도중 모델을 바꾸면 캐시 접두부가 깨집니다. 이 메모는 **다음 비슷한 작업을 새 세션으로 열 때** 참고용으로 활용하세요.
- **안전성**: `<!-- spec-hint:start/end -->` 마커 범위만 수정하며, 자동 백업·심링크 보호·멱등성을 보장합니다.

## 관련 프로젝트

- [context-hygiene](https://github.com/epoko77-ai/context-hygiene) — Claude Code · Codex CLI · Antigravity(`agy`) 통합 Turn-1 컨텍스트 비만 진단 및 프롬프트 캐시 최적화 CLI

## 라이선스

MIT — [LICENSE](LICENSE) 참조.
