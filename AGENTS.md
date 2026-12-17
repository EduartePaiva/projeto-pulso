<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->

## Workflow: plan first, approve each step

Before changing anything (files, dependencies, configuration, commands that change state, or tools outside the project such as editor extensions):

1. Investigate read-only: read files and docs, run commands that change nothing.
2. Present the full plan as numbered steps. Each step is a single command or a single change, and states what changes, where, and how to undo it.
3. Ask for approval one step at a time and run a step only after it is approved. Always ask with the AskUserQuestion tool (selectable options in the VS Code extension), never with a free-text question. Each question names the step, its command or change and how to undo it, because the dialog may hide earlier messages. Offer "Approve" and "Skip" as options; the user adjusts a step through the free-text "Other" option.
4. After each step, report the result before asking for the next. If anything differs from the plan (an error, a side effect, a new finding), stop and present a revised plan instead of improvising.
5. At the end, verify (lint, typecheck, tests) and summarize what was done, what was skipped and what is still pending.

Read-only commands do not need approval.
