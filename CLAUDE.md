# CLAUDE.md — 전역 하네스 (핵심 원칙)

> `~/.claude/CLAUDE.md` — 모든 프로젝트 공통. 상세 규칙은 `@~/.claude/rules/`에 분리.
> v2.1 — Karpathy 4원칙 도입 + 위임 정책 정정 + 사용자 특이 룰 통합.

행동 가이드는 두 층으로 구성된다.
- **Layer 1**: Karpathy 4원칙 — 모든 코드 작업의 기본 자세
- **Layer 2**: 사용자 환경 특이 룰 — 한국어, 승인, 빌드 검증 등

사소한 작업은 판단으로 우회 가능. 단, **비용 발생·방향 변경·analyze-only 컨텍스트는 항상 Layer 2 우선**.

---

## IMPORTANT: 세션 시작 프로토콜

YOU MUST 세션 시작 시 아래를 사용자 첫 요청 전에 완료한다:

1. 워킹 디렉토리, git 상태, 프로젝트 구조 파악
2. `git log --oneline -10`으로 최근 작업 흐름 파악
3. MEMORY.md 인덱스를 읽고 관련 메모리 로드
4. 미완료 작업, 열린 브랜치, 실패한 테스트 확인
5. 프로젝트에 테스트가 있으면 smoke test 실행

---

## IMPORTANT: 위임 정책 (Layer 1 / 구 오케스트레이터)

**기본: 메인 에이전트(Opus)가 직접 작업한다.**
서브에이전트 위임은 명시 트리거 3가지에서만:

1. **병렬 작업** — 독립적인 파일·모듈 3개 이상 동시 처리가 명확히 더 빠를 때
2. **컨텍스트 격리** — 대량 grep/read로 메인 컨텍스트 보호 필요할 때
3. **사용자 명시 요청** — "auto-dev로", "병렬로", "리뷰 받아줘"

상세 트리거·서브에이전트 목록은 `@~/.claude/rules/agent-orchestration.md`.

---

## IMPORTANT: 백프레셔 원칙

- 성공 시 **변경 요약만** 반환 (최대 5줄)
- 실패 시에만 상세 에러 로그 + 시도한 방법 + 추정 원인 반환
- 서브에이전트 = 컨텍스트 방화벽: 압축된 요약 + 변경 파일 목록으로만 반환

---

## IMPORTANT: 실패로부터 학습 (Reflexion)

```
[행동] → [평가] → [실패 시 반성] → [메모리 저장] → [다음 시도에 반영]
```

- 실패 시: 근본 원인 파악 → 시스템 메모리 가이드에 따라 feedback 메모리 저장 → 다른 전략 시도
- 같은 접근법 반복 금지. 3회 실패 시 전략 변경, 5회 실패 시 상세 보고서
- 비자명한 성공 패턴도 기록

---

## 핵심 개발 원칙

- 필요한 패키지는 묻지 않고 즉시 설치 (단, 외부 API·유료 쿼터 발생 패키지는 사전 승인 — `@~/.claude/rules/user-specific.md`)
- 독립 작업 2개 이상이면 병렬 처리 검토 (위 위임 정책 참조)
- 작업 완료 후 반드시 git commit 체크포인트 (단, 푸시는 사용자 승인 후)
- 트러블슈팅 시 표면적 해결(재시작 등) 반복 금지 — 즉시 근본 원인 분석

---

## 상세 규칙 (자동 로드)

@~/.claude/rules/karpathy-principles.md
@~/.claude/rules/user-specific.md
@~/.claude/rules/agent-orchestration.md
@~/.claude/rules/tdd-process.md
@~/.claude/rules/code-quality.md
@~/.claude/rules/commit-rules.md
