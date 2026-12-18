---
name: fatia
description: Implementa uma fatia do docs/plan.md a partir do plano em docs/plans/
argument-hint: "[arquivo-do-plano]"
disable-model-invocation: true
---

Implemente o plano em $ARGUMENTS seguindo o AGENTS.md.

1. Leia o plano e os CAs citados em docs/spec.md. Se algo estiver ambíguo,
   pare e pergunte antes de editar.
2. Para cada tarefa do plano: escreva o teste (falhando), rode, implemente,
   rode de novo. Um commit por tarefa, citando o CA.
3. Ao final rode `pnpm check` e mostre a saída.
4. Escreva um resumo: arquivos tocados, decisões que não estavam no plano,
   e o que você não conseguiu verificar.