<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->

# Pulso
SaaS de monitoramento de uptime com status page pública.
Spec: docs/spec.md (critérios CA-01..CA-12). Decisões: docs/adr/. Plano: docs/plan.md.

## Comandos
- Gerenciador de pacotes: pnpm (não use npm/npx/yarn).
- `pnpm dev`: servidor em http://localhost:3000
- `pnpm check`: gate (typecheck + lint + testes). Tarefa só termina com ele verde.
- `pnpm vitest run src/lib/x.test.ts`: um arquivo de teste

## Estrutura
- src/app: rotas do App Router. Server components por padrão.
- src/lib: lógica pura, sem next/*, testável sem servidor. Teste em *.test.ts ao lado.
- src/db: schema e cliente do Drizzle (a partir da aula 4).
- docs/plans: um plano por fatia, escrito antes do código.

## Regras
- TypeScript strict. Proibido `any` e `@ts-ignore`; use `unknown` e estreite.
- Teste primeiro para lógica de domínio; o nome do teste cita o CA.
- Não troque biblioteca nem padrão de docs/adr sem propor um ADR novo.
- Não altere docs/spec.md sem pedir. Se a spec parecer errada, pare e pergunte.
- Commits pequenos, em português, no imperativo, citando o CA.

## Proibido
- Ler ou imprimir arquivos .env*.
- `git push --force`, `drizzle-kit push`, editar migração já aplicada.
