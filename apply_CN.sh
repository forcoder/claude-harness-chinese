#!/usr/bin/env bash
# apply.sh — claude-harness仓库同步到~/.claude/
#
# 使用方法:
#   cd ~/claude-harness && git pull && ./apply.sh
#
# 行为:
#   1. ~/.claude/CLAUDE.md按日期备份
#   2. CLAUDE.md, rules/*.md, hooks/*.sh同步到~/.claude/
#   3. hooks/*.sh授权可执行
#   4. settings.json不自动覆盖-仅提示差异（保留设备特定权限）

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"
DATE_TAG="$(date +%Y-%m-%d)"

echo "[apply] source: ${SCRIPT_DIR}"
echo "[apply] target: ${CLAUDE_DIR}"
echo

# 1. 目录保证
mkdir -p "${CLAUDE_DIR}/rules" "${CLAUDE_DIR}/hooks"

# 2. CLAUDE.md备份+替换
if [[ -f "${CLAUDE_DIR}/CLAUDE.md" ]]; then
  BACKUP="${CLAUDE_DIR}/CLAUDE.md.backup-${DATE_TAG}"
  cp "${CLAUDE_DIR}/CLAUDE.md" "${BACKUP}"
  echo "[apply] CLAUDE.md backup → ${BACKUP}"
fi
cp "${SCRIPT_DIR}/CLAUDE_CN.md" "${CLAUDE_DIR}/CLAUDE.md"
echo "[apply] CLAUDE.md synced"

# 3. rules/同步
cp "${SCRIPT_DIR}"/rules/*_CN.md "${CLAUDE_DIR}/rules/"
RULES_COUNT=$(ls -1 "${CLAUDE_DIR}/rules"/*_CN.md 2>/dev/null | wc -l | tr -d ' ')
echo "[apply] rules/ synced (${RULES_COUNT} files)"

# 4. hooks/同步+可执行权限
cp "${SCRIPT_DIR}"/hooks/*_CN.sh "${CLAUDE_DIR}/hooks/"
chmod +x "${CLAUDE_DIR}/hooks"/*.sh
HOOKS_COUNT=$(ls -1 "${CLAUDE_DIR}/hooks"/*_CN.sh 2>/dev/null | wc -l | tr -d ' ')
echo "[apply] hooks/ synced (${HOOKS_COUNT} files, +x)"

# 5. settings.json差异提示（不自动覆盖）
if [[ -f "${CLAUDE_DIR}/settings.json" ]] && [[ -f "${SCRIPT_DIR}/settings_CN.json" ]]; then
  if ! diff -q "${CLAUDE_DIR}/settings.json" "${SCRIPT_DIR}/settings_CN.json" >/dev/null 2>&1; then
    echo
    echo "[通知] settings.json有差异。未自动覆盖。"
    echo "       可能有设备特定的权限·环境变更，建议手动审查:"
    echo "         diff ${CLAUDE_DIR}/settings.json ${SCRIPT_DIR}/settings_CN.json"
    echo "       强制覆盖则:"
    echo "         cp ${SCRIPT_DIR}/settings_CN.json ${CLAUDE_DIR}/settings.json"
  fi
fi

echo
echo "[apply] 完成。从下一个新的Claude Code会话开始新适配生效。"