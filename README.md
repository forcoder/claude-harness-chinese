# claude-harness

Claude Code를 위한 하네스 엔지니어링 설정입니다.

프롬프트 엔지니어링을 넘어, AI 에이전트의 **전체 운영 환경**(도구, 피드백 루프, 수명주기, 안전 게이트, 오케스트레이션)을 설계합니다.

---

## 왜 하네스 엔지니어링인가?

| 단계 | 시기 | 초점 |
|------|------|------|
| 프롬프트 엔지니어링 | 2022-2024 | 단일 입력 최적화 |
| 컨텍스트 엔지니어링 | 2025 | 동적 컨텍스트 구성 |
| **하네스 엔지니어링** | **2026~** | **시스템 전체 운영 설계** |

모델 성능이 상향 평준화되면서, 차별화는 모델이 아니라 **모델을 둘러싼 시스템**에서 나옵니다.

---

## 아키텍처

```
┌─────────────────────────────────────────────────┐
│                 Main Agent (Opus)                │
│          계획 · 판단 · 위임 · 조율               │
│                                                  │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐          │
│  │Reflexion│ │ 백프레셔  │ │ 다중경로  │          │
│  │  Loop   │ │  원칙    │ │  탐색    │          │
│  └────┬────┘ └─────┬────┘ └────┬─────┘          │
│       │            │           │                 │
│  ┌────▼────────────▼───────────▼─────┐           │
│  │       서브에이전트 오케스트레이션     │           │
│  └────┬────┬────┬────┬────┬──────────┘           │
└───────┼────┼────┼────┼────┼──────────────────────┘
        │    │    │    │    │
   ┌────▼┐┌─▼──┐┌▼───┐┌▼──┐┌▼────────┐
   │auto ││code││inst││res││evaluator│
   │-dev ││-rev││all ││ear││(반성    │
   │     ││iew ││er  ││ch ││ 평가자) │
   └─────┘└────┘└────┘└───┘└─────────┘
   Sonnet  Sonnet Sonnet Sonnet Sonnet
```

---

## 에이전트 구성

| 에이전트 | 역할 | 도구 | 특징 |
|---------|------|------|------|
| **auto-dev** | 코드 구현, 리팩토링, 버그 수정 | Read, Write, Edit, Bash, Glob, Grep | TDD + Reflexion 내장, 최대 50턴 |
| **code-reviewer** | 코드 리뷰, 보안/품질 점검 | Read, Glob, Grep (읽기 전용) | 코드 수정 권한 없음 |
| **installer** | 패키지 설치, MCP 등록, 환경 설정 | Read, Write, Bash, Glob, Grep | 설치 후 자동 검증 |
| **researcher** | 기술 조사, 아키텍처 분석 | Read, Glob, Grep, WebSearch, WebFetch | 외부 조사 가능 |
| **evaluator** | 에이전트 출력 평가, 반성 피드백 | Read, Glob, Grep (읽기 전용) | Reflexion 평가자 |

---

## 핵심 메커니즘

### 1. Reflexion 패턴 (자기개선 루프)

프롬프트 기반으로 강화학습과 유사한 자기개선을 달성합니다.

```
[행동 수행] → [결과 평가] → [실패 시 반성] → [메모리 저장] → [다음 시도에 반영]
     ↑__________________________________________________|
```

- 실패 시: 근본 원인 분석 → `reflexion-log.md`에 기록 → 전략 변경 후 재시도
- 성공 시: 비자명한 패턴이면 feedback 메모리에 기록
- evaluator 에이전트가 다차원 평가(정확성/테스트/코드/부작용/효율성) 수행

### 2. 백프레셔 원칙

> "성공은 침묵, 실패만 상세"

- 성공 시: 변경 파일 목록 + 한 줄 요약 (최대 5줄)
- 실패 시: 에러 내용 + 반성 분석 + 다음 전략을 상세히 반환
- 서브에이전트 = 컨텍스트 방화벽: 독립 컨텍스트에서 처리, 압축 요약만 반환

### 3. 다중 경로 탐색

복잡한 문제에서 단일 경로 대신 복수 접근법을 시도합니다.

- **트리거**: 2회 연속 같은 유형 실패 / 아키텍처 결정 필요
- **방법**: worktree 격리 환경에서 2-3개 접근법 병렬 실행
- **선택**: evaluator 평가 → 최적 경로 채택, 나머지 폐기

### 4. TDD 필수 프로세스

모든 코드 변경은 반드시 이 순서를 따릅니다:

```
실패 테스트 작성 → 실패 확인 → 실패 테스트 커밋 → 코드 구현 → 테스트 통과 → 구현 커밋
```

### 5. 세션 시작 프로토콜

매 세션 시작 시 자동 실행:

```
환경 확인 → git 히스토리 → 메모리 로드 → 진행 상태 파악 → 기준선 테스트
```

---

## 파일 구조

```
claude-harness/
├── CLAUDE.md          # 전역 하네스 설정 (세션 프로토콜, Reflexion, 백프레셔, TDD)
├── settings.json      # hooks (자동 피드백 루프) + permissions
├── agents/
│   ├── auto-dev.md    # 풀스택 개발 에이전트 (Reflexion 내장)
│   ├── code-reviewer.md  # 읽기 전용 코드 리뷰 에이전트
│   ├── evaluator.md   # Reflexion 평가 에이전트
│   ├── installer.md   # 환경 설정/패키지 설치 에이전트
│   └── researcher.md  # 기술 조사/분석 에이전트
└── README.md
```

## 설치

`~/.claude/` 디렉토리에 파일을 배치합니다:

```bash
# 클론
git clone https://github.com/susia101/claude-harness.git

# 심볼릭 링크 또는 복사
cp claude-harness/CLAUDE.md ~/.claude/CLAUDE.md
cp claude-harness/settings.json ~/.claude/settings.json
cp claude-harness/agents/*.md ~/.claude/agents/
```

또는 직접 `~/.claude/` 에서 관리:

```bash
cd ~/.claude
git init
git remote add origin https://github.com/susia101/claude-harness.git
```

---

## 토큰 사용량

전체 하네스 설정의 정적 토큰 비용:

| 구성 요소 | 토큰 |
|----------|------|
| CLAUDE.md | ~3,200 |
| auto-dev | ~2,000 |
| evaluator | ~1,100 |
| code-reviewer | ~630 |
| installer | ~750 |
| researcher | ~680 |
| **총합** | **~8,360** |

Claude Code 1M 컨텍스트의 **0.8%** 만 사용합니다. Reflexion에 의한 재시도 감소와 백프레셔에 의한 불필요 출력 제거로 실행 시 토큰은 오히려 절약됩니다.

---

## 참고 자료

- [Effective Harnesses for Long-Running Agents — Anthropic](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- [Harness Engineering — OpenAI](https://openai.com/index/harness-engineering/)
- [Building AI Coding Agents for the Terminal (arxiv)](https://arxiv.org/html/2603.05344v1)
- [Reflexion: Language Agents with Verbal Reinforcement Learning (arxiv)](https://arxiv.org/abs/2303.11366)
- [DeepSeek-R1: Incentivizing Reasoning via RL (arxiv)](https://arxiv.org/abs/2501.12948)

---

## 라이선스

MIT
