#!/usr/bin/env bash
# .claude/hooks/gate-on-stop.sh  (Stop)
# Roda o gate (pnpm check) quando o Claude tenta encerrar. exit 2 = obriga o Claude a continuar e corrigir.
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

# Sem jq não dá para ler stop_hook_active, e o gate poderia prender o Claude em loop. Deixa parar.
if ! command -v jq >/dev/null 2>&1; then
  echo "gate-on-stop: jq não encontrado; gate pulado." >&2
  exit 0
fi

INPUT=$(cat)
if [ "$(printf '%s' "$INPUT" | jq -r '.stop_hook_active')" = "true" ]; then
  exit 0   # já insistimos uma vez; deixa parar e você olha
fi

# Árvore de trabalho limpa (nada modificado, staged ou novo): não há o que validar.
if [ -z "$(git status --porcelain)" ]; then
  exit 0
fi

if ! OUT=$(pnpm -s check 2>&1); then
  echo "O gate (pnpm check) falhou. Corrija antes de encerrar:" >&2
  printf '%s\n' "$OUT" | tail -40 >&2
  exit 2
fi
exit 0
