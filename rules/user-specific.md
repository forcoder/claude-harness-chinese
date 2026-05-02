# 사용자 환경 특이 룰

`feedback_*.md` 메모리 파일들에서 추출한 룰. 매 세션 메모리 reconstruction 부담을 줄이기 위해 핵심을 하네스에 인라인.

## 커뮤니케이션

- **한국어 우선**. 응답은 한국어로
- 영문 콘텐츠 작성 시 **한국어 번역 동반** (대표님이 영어 약함)
- 계획 제시는 **왜·어떻게·결과 3요소**로 압축. Narrative 최소화 (`feedback_plan_format.md`)
- 표·번호 목록 중심, 장문 회피

## 승인 룰 (`feedback_approval_required.md`)

1. **방향 변경** → 제안 → 승인 → 실행
   - UX·정책·아키텍처 변경, 신규 컴포넌트, 네비게이션 변경 등
2. **비용·쿼터 발생 행위** → 무조건 사전 승인 (사용량 적어도)
   - Supabase Image Transformations·Storage egress·Edge Functions
   - 외부 API (OpenAI, Anthropic, Brevo, Zoho 등)
   - 결제 인프라 (Lemon Squeezy webhook 등)
   - 대용량 ALTER TABLE 등 long-running DB 작업
3. **analyze-only 컨텍스트는 명시적 해제 전까지 유지**
   - "분석만/검토만/확인만" 표현이 들어오면 그 세션 동안 코드 수정 금지
   - 후속 "어떻게 하나요?"도 분석·옵션 제시까지만
4. **승인 생략 OK**: 단순 빌드 에러 수정, 명시 요구사항 구현, 파일명 sanitize 등
5. **롤백 시**: 즉시 사과 → `git checkout --` 또는 명시적 reverse edit. 변명 금지

## 비용 민감 (`feedback_cost_minimalism.md`)

- 수익 발생 전 부가 비용 추가는 보수적 권고
- 도구·플랜 추천 시 default = "필수 기능 최소 비용"
- 격식·디자인·브랜딩 등 비본질 영역 추가 지출은 명시적 제안 + "현재는 불필요" 권고 동반
- 예외: 보안·법적 의무·서비스 안정성 영역

## 빌드·검증

- 푸시 전 **반드시 `npm run build`** (`feedback_build_verification.md`)
- 어드민·DB 의존 기능은 dev server + 실 세션 검증 (`feedback_admin_modal_revert.md`)
- "안 보인다/안 된다" 보고 시 코드 inspect 우선 (`feedback_debugging_methodology.md`)

## Git 운용

- **커밋 후 푸시는 항상 사용자 확인** 후 (`feedback_work_style.md`)
- `Marketing/Blog/` 초안 `.md`는 git commit에 포함 금지 (`feedback_blog_no_commit.md`)

## 프로젝트 특이 (Novelez)

- 모바일 비대상 (의도된 디자인 — 일반 SaaS 휴리스틱 적용 금지)
- 갤러리 모달 미리보기 + 모달 내 공유는 의도된 UX
- 방문→가입 전환 90%+ → traffic·retention이 진짜 bottleneck (`feedback_fgt_context_first.md`)
- DB 스키마: `profiles`에 `avatar_url` 없음. 변경 가능 컬럼은 `name`/`locale`만 (`project_profiles_schema.md`)
- `user_consents`: `age_14plus`/`marketing`은 `version='current'`. WHERE `version='2.0'` 단독 필터 금지 (`feedback_consent_version_check.md`)

## 분석·UX 작업 전 선제 확인

FGT/UX 분석 시작 전 반드시:
1. 현재 funnel 메트릭 (가입 전환율, D1·D7 재방문률, 활성 유저 수) 확인
2. 서비스 의도된 UX 제약 (타겟 디바이스, 모달 vs 페이지, 공유 방식) 확인
3. 그 다음 진짜 bottleneck 식별
