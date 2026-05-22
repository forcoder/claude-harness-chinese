#!/bin/bash
# Stop hook: 代码变更时测试通过确认后才允许退出
# stop_hook_active检查防止无限循环

INPUT=$(cat)
STOP_HOOK_ACTIVE=$(echo "$INPUT" | jq -r '.stop_hook_active // false')

# 如果已经是stop hook中的重新调用，则防止无限循环
if [ "$STOP_HOOK_ACTIVE" = "true" ]; then
  exit 0
fi

# 检查git是否有变更
if git diff --quiet HEAD 2>/dev/null && git diff --cached --quiet 2>/dev/null; then
  # 没有变更则直接通过
  exit 0
fi

# 检查项目是否有测试运行器
if [ -f "package.json" ]; then
  HAS_TEST=$(jq -r '.scripts.test // empty' package.json 2>/dev/null)
  if [ -n "$HAS_TEST" ] && [ "$HAS_TEST" != "null" ]; then
    echo '{"decision":"block","reason":"检测到代码变更。请运行测试并确认通过后完成工作。"}'
    exit 2
  fi
elif [ -f "pytest.ini" ] || [ -f "pyproject.toml" ] || [ -f "setup.py" ]; then
  echo '{"decision":"block","reason":"检测到代码变更。请运行pytest并确认通过后完成工作。"}'
  exit 2
fi

exit 0