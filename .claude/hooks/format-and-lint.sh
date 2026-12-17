#!/usr/bin/env bash
# .claude/hooks/format-and-lint.sh  (PostToolUse em Edit|Write)
# Formata com Prettier e roda ESLint no arquivo editado. exit 2 = devolve os erros ao Claude via stderr.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

FILE=$(jq -r '.tool_input.file_path // empty')
case "$FILE" in
  *.ts|*.tsx) ;;
  *) exit 0 ;;
esac

pnpm exec prettier --write "$FILE" >/dev/null 2>&1
if ! OUT=$(pnpm exec eslint --max-warnings=0 --no-warn-ignored "$FILE" 2>&1); then
  echo "ESLint falhou em $FILE. Corrija antes de seguir:" >&2
  printf '%s\n' "$OUT" >&2
  exit 2
fi
exit 0
