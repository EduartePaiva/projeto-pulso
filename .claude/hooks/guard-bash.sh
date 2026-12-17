#!/usr/bin/env bash
# .claude/hooks/guard-bash.sh  (PreToolUse em Bash)
# Bloqueia comandos proibidos pelo AGENTS.md. exit 2 = bloqueia e explica ao Claude via stderr.

# Fail closed: sem jq não dá para inspecionar o comando, então bloqueia tudo.
if ! command -v jq >/dev/null 2>&1; then
  echo "guard-bash: jq não encontrado; comando bloqueado por segurança." >&2
  echo "Peça ao usuário para instalar: winget install jqlang.jq" >&2
  exit 2
fi

CMD=$(jq -r '.tool_input.command // empty')

if printf '%s\n' "$CMD" | grep -Eq 'drizzle-kit (push|drop)'; then
  echo "Bloqueado pelo harness: '$CMD'. Veja AGENTS.md, seção Proibido." >&2
  echo "Migração: use pnpm db:generate e pnpm db:migrate." >&2
  exit 2
fi

if printf '%s\n' "$CMD" | grep -Eq 'git push .*(--force[a-z-]*|-f)( |$)|\.env'; then
  echo "Bloqueado pelo harness: '$CMD'. Veja AGENTS.md, seção Proibido." >&2
  exit 2
fi
exit 0
