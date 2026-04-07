#!/bin/bash
# PostToolUse hook: Write/Edit 후 린트 실행
# 프로젝트에 린터가 있을 때만 실행

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.filePath // empty')

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# 파일 확장자 확인
EXT="${FILE_PATH##*.}"

# Node.js 프로젝트에서 JS/TS 파일 수정 시
if [ -f "package.json" ] && [[ "$EXT" =~ ^(js|jsx|ts|tsx)$ ]]; then
  if [ -f "node_modules/.bin/eslint" ]; then
    node_modules/.bin/eslint --fix "$FILE_PATH" 2>/dev/null
  fi
fi

# Python 파일 수정 시
if [[ "$EXT" == "py" ]]; then
  if command -v ruff &>/dev/null; then
    ruff check --fix "$FILE_PATH" 2>/dev/null
  fi
fi

exit 0