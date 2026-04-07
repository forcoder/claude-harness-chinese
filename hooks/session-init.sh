#!/bin/bash
# SessionStart hook: 세션 시작 시 컨텍스트 자동 주입
# 이 출력은 Claude에게 additionalContext로 전달됨

echo "=== SESSION START PROTOCOL ==="
echo "YOU MUST complete these before responding to the user:"
echo "1. Check git status and recent history (git log --oneline -10)"
echo "2. Read MEMORY.md index and load relevant memories"
echo "3. Check for open branches, failing tests, incomplete work"
echo "4. Run smoke tests if project has tests"
echo "=== DO NOT SKIP ANY STEP ==="