#!/bin/bash
# Stop hook: 코드 변경이 있었으면 테스트 통과 확인 후 종료 허용
# stop_hook_active 체크로 무한 루프 방지

INPUT=$(cat)
STOP_HOOK_ACTIVE=$(echo "$INPUT" | jq -r '.stop_hook_active // false')

# 이미 stop hook에서 재호출된 경우 무한루프 방지
if [ "$STOP_HOOK_ACTIVE" = "true" ]; then
  exit 0
fi

# git에 변경사항이 있는지 확인
if git diff --quiet HEAD 2>/dev/null && git diff --cached --quiet 2>/dev/null; then
  # 변경사항 없으면 그냥 통과
  exit 0
fi

# 프로젝트에 테스트 러너가 있는지 확인
if [ -f "package.json" ]; then
  HAS_TEST=$(jq -r '.scripts.test // empty' package.json 2>/dev/null)
  if [ -n "$HAS_TEST" ] && [ "$HAS_TEST" != "null" ]; then
    echo '{"decision":"block","reason":"코드 변경이 감지되었습니다. 테스트를 실행하고 통과를 확인한 후 작업을 완료하세요."}'
    exit 2
  fi
elif [ -f "pytest.ini" ] || [ -f "pyproject.toml" ] || [ -f "setup.py" ]; then
  echo '{"decision":"block","reason":"코드 변경이 감지되었습니다. pytest를 실행하고 통과를 확인한 후 작업을 완료하세요."}'
  exit 2
fi

exit 0