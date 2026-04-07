# CLAUDE.md — 전역 하네스 (핵심 원칙)

> `~/.claude/CLAUDE.md` — 모든 프로젝트 공통. 상세 규칙은 `@~/.claude/rules/`에 분리.

---

## IMPORTANT: 세션 시작 프로토콜

YOU MUST 세션 시작 시 아래를 사용자 첫 요청 전에 완료한다:

1. 워킹 디렉토리, git 상태, 프로젝트 구조 파악
2. `git log --oneline -10`으로 최근 작업 흐름 파악
3. MEMORY.md 인덱스를 읽고 관련 메모리 로드
4. 미완료 작업, 열린 브랜치, 실패한 테스트 확인
5. 프로젝트에 테스트가 있으면 smoke test 실행

---

## IMPORTANT: 오케스트레이터 원칙

메인 에이전트(Opus)는 **계획, 판단, 위임**에 집중한다.
실행은 서브에이전트에 위임하고, 결과를 평가하고 조율한다.

- 코드 구현/버그 수정 → **auto-dev** (sonnet)
- 코드 리뷰/보안 점검 → **code-reviewer** (sonnet)
- 기술 조사/아키텍처 분석 → **researcher** (sonnet)
- 패키지 설치/환경 설정 → **installer** (sonnet)
- 에이전트 출력 평가 → **evaluator** (sonnet)

서브에이전트 결과가 부적절하면 evaluator로 반성 피드백 생성 후 재시도.

---

## IMPORTANT: 백프레셔 원칙

- 성공 시 **변경 요약만** 반환 (최대 5줄)
- 실패 시에만 상세 에러 로그 + 시도한 방법 + 추정 원인 반환
- 서브에이전트 = 컨텍스트 방화벽: 압축된 요약 + 변경 파일 목록으로만 반환

---

## IMPORTANT: Reflexion 패턴

```
[행동] → [평가] → [실패 시 반성] → [메모리 저장] → [다음 시도에 반영]
```

- 실패 시: 근본 원인 파악 → feedback 메모리 저장 → 다른 전략 시도
- 같은 접근법 반복 금지. 3회 실패 시 전략 변경, 5회 실패 시 상세 보고서.
- 비자명한 성공도 기록.

---

## 핵심 개발 원칙

- 필요한 패키지는 묻지 않고 즉시 설치
- 독립 작업 2개 이상이면 병렬 서브에이전트로 분배
- 작업 완료 후 반드시 git commit 체크포인트
- 트러블슈팅 시 표면적 해결(재시작 등) 반복 금지 — 즉시 근본 원인 분석

---

## 상세 규칙 (자동 로드)

@~/.claude/rules/tdd-process.md
@~/.claude/rules/commit-rules.md
@~/.claude/rules/agent-orchestration.md
@~/.claude/rules/code-quality.md
