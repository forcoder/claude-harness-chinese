#!/usr/bin/env bash
# apply.sh — claude-harness 레포를 ~/.claude/에 동기화
#
# 사용법:
#   cd ~/claude-harness && git pull && ./apply.sh
#
# 동작:
#   1. ~/.claude/CLAUDE.md를 날짜 백업
#   2. CLAUDE.md, rules/*.md, hooks/*.sh를 ~/.claude/에 동기화
#   3. hooks/*.sh에 실행 권한 부여
#   4. settings.json은 자동 덮어쓰지 않음 — 차이가 있으면 알림만 (기기별 권한 보존)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"
DATE_TAG="$(date +%Y-%m-%d)"

echo "[apply] source: ${SCRIPT_DIR}"
echo "[apply] target: ${CLAUDE_DIR}"
echo

# 1. 디렉토리 보장
mkdir -p "${CLAUDE_DIR}/rules" "${CLAUDE_DIR}/hooks"

# 2. CLAUDE.md 백업 + 교체
if [[ -f "${CLAUDE_DIR}/CLAUDE.md" ]]; then
  BACKUP="${CLAUDE_DIR}/CLAUDE.md.backup-${DATE_TAG}"
  cp "${CLAUDE_DIR}/CLAUDE.md" "${BACKUP}"
  echo "[apply] CLAUDE.md backup → ${BACKUP}"
fi
cp "${SCRIPT_DIR}/CLAUDE.md" "${CLAUDE_DIR}/CLAUDE.md"
echo "[apply] CLAUDE.md synced"

# 3. rules/ 동기화
cp "${SCRIPT_DIR}"/rules/*.md "${CLAUDE_DIR}/rules/"
RULES_COUNT=$(ls -1 "${CLAUDE_DIR}/rules"/*.md 2>/dev/null | wc -l | tr -d ' ')
echo "[apply] rules/ synced (${RULES_COUNT} files)"

# 4. hooks/ 동기화 + 실행 권한
cp "${SCRIPT_DIR}"/hooks/*.sh "${CLAUDE_DIR}/hooks/"
chmod +x "${CLAUDE_DIR}/hooks"/*.sh
HOOKS_COUNT=$(ls -1 "${CLAUDE_DIR}/hooks"/*.sh 2>/dev/null | wc -l | tr -d ' ')
echo "[apply] hooks/ synced (${HOOKS_COUNT} files, +x)"

# 5. settings.json 차이 안내 (자동 덮어쓰지 않음)
if [[ -f "${CLAUDE_DIR}/settings.json" ]] && [[ -f "${SCRIPT_DIR}/settings.json" ]]; then
  if ! diff -q "${CLAUDE_DIR}/settings.json" "${SCRIPT_DIR}/settings.json" >/dev/null 2>&1; then
    echo
    echo "[알림] settings.json에 차이가 있습니다. 자동 덮어쓰지 않았습니다."
    echo "       기기별 권한·환경 변경분이 있을 수 있으니 수동 검토 권장:"
    echo "         diff ${CLAUDE_DIR}/settings.json ${SCRIPT_DIR}/settings.json"
    echo "       강제 덮어쓰려면:"
    echo "         cp ${SCRIPT_DIR}/settings.json ${CLAUDE_DIR}/settings.json"
  fi
fi

echo
echo "[apply] 완료. 다음 새 Claude Code 세션부터 새 하네스가 적용됩니다."
