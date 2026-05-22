#!/bin/bash
# PostToolUse hook: Write/Edit后执行lint
# 项目有linter时才执行

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.filePath // empty')

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# 检查文件扩展名
EXT="${FILE_PATH##*.}"

# Node.js项目中修改JS/TS文件时
if [ -f "package.json" ] && [[ "$EXT" =~ ^(js|jsx|ts|tsx)$ ]]; then
  if [ -f "node_modules/.bin/eslint" ]; then
    node_modules/.bin/eslint --fix "$FILE_PATH" 2>/dev/null
  fi
fi

# Python文件修改时
if [[ "$EXT" == "py" ]]; then
  if command -v ruff &>/dev/null; then
    ruff check --fix "$FILE_PATH" 2>/dev/null
  fi
fi

exit 0