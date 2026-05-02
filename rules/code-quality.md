# 코드 품질 기준

## Karpathy 원칙 3 — Surgical Changes

**테스트: 변경된 모든 줄이 사용자 요청에 직접 연결되어야 한다.**

- 인접 코드·주석·포맷을 "개선"하지 않는다
- 망가지지 않은 것을 리팩토링하지 않는다
- 본인 변경이 만든 orphan만 정리한다 (변경으로 unused가 된 import·변수·함수)
- 기존 dead code를 발견하면 **언급만** 하고 삭제하지 않는다

## 기본 품질

- 린트 에러는 커밋 전 자동 수정 (post-edit-lint hook 활용)
- 사용하지 않는 import 제거 (본인 변경이 만든 것에 한해)
- 파일당 400줄 이내 권장 (초과 시 모듈 분리 검토)

## 빌드 검증 (TS 프로젝트 필수)

- 푸시 전 반드시 `npm run build`
- `npx tsc --noEmit` 단독은 `noUnusedLocals`·`noUnusedParameters` 누락 가능 (`feedback_build_verification.md`)
- 어드민·DB 의존 기능은 빌드 통과만으로 완료 처리하지 않는다 (`@~/.claude/rules/tdd-process.md` 참조)

## 패키지 설치

- `package.json`/`requirements.txt` 기존 의존성은 자동 설치
- 새 패키지 추가 시 lock 파일 업데이트 포함
- **외부 API·유료 쿼터 발생 패키지는 설치 전 사용자 승인** (`@~/.claude/rules/user-specific.md` 승인 룰 참조)
- 설치 실패 시 대체 패키지 자동 탐색

## MCP 서버

- 등록된 MCP 서버는 필요 시 자동 활용
- MCP 호출 실패 시 Bash 등 대체 방법으로 자동 전환

## 디버깅

- "안 보인다/안 된다" 보고 시 **코드 inspect 우선**. cache·HMR·dev server 재시작은 코드 검증 후 마지막 수단 (`feedback_debugging_methodology.md`)
- 색상·테마 변경 시 부모 wrapper의 dark/light variant 컨텍스트와 자식 텍스트 색상 충돌 사전 검토
