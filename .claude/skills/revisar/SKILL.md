---
name: revisar
description: Revisa o diff da branch atual contra a spec e os ADRs
disable-model-invocation: true
allowed-tools: Read Grep Bash(git diff *)
---

Rode `git diff main...HEAD`. Para cada arquivo, procure:
- CA da spec sem teste correspondente
- acesso a dado sem filtrar pelo dono (CA-04)
- efeito colateral sem idempotência (e-mail, incidente)
- entrada do usuário usada sem validação (URL, slug)
- desvio de um ADR
Responda com uma lista: arquivo:linha, problema, gravidade (bloqueia/nit).
Não edite nada.