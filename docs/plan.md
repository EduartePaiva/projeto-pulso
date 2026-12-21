# Pulso: plano do MVP em fatias verticais

Fontes: [spec.md](spec.md) (CA-01..CA-12), [ADR 0001](adr/0001-stack-tecnologica.md).

## O que é uma fatia vertical

Cada etapa entrega uma funcionalidade pequena **de ponta a ponta**: tela, servidor,
banco (quando houver), testes, CI e deploy. Ao final de cada etapa o Pulso funciona em
produção, mesmo que faça pouco. Não construímos "a camada de banco" e depois "a camada
de servidor": cada fatia atravessa todas as camadas, e a seguinte amplia o que já está no ar.

### Regras de toda etapa

- `pnpm check` verde localmente e no CI.
- Deploy feito: preview no PR e produção após o merge.
- Pelo menos um teste exercita a camada nova; os nomes dos testes citam o CA.
- Nenhuma troca de biblioteca ou padrão sem ADR novo.

### Fluxo por etapa

1. Escrever o plano da fatia em `docs/plans/NN-nome.md` antes do código.
2. Implementar com `/fatia docs/plans/NN-nome.md` (teste primeiro, um commit por tarefa).
3. Revisar com `/revisar`.
4. Abrir o PR, esperar o CI e o preview ficarem verdes e fazer o merge.

Cada etapa abaixo traz **Objetivo**, **CAs**, **Camadas**, **Entregáveis** e **Pronto quando**.

---

## Etapa 0: spec, ADRs e plano *(concluída)*

- **Objetivo:** definir o que construir e com quê.
- **Entregáveis:** `docs/spec.md`, `docs/adr/0001-stack-tecnologica.md`, `docs/plan.md`.

## Etapa 1: harness e CI

- **Objetivo:** todo PR passa por um gate automático e ganha uma URL de preview.
- **Camadas:** infra.
- **Entregáveis:**
  - AGENTS.md, hooks do Claude Code e skills `fatia`/`revisar` *(feito)*.
  - Workflow do GitHub Actions rodando `pnpm check` e `pnpm build` em todo PR.
  - Projeto na Vercel com preview por PR e produção na `main`.
  - Branch protection na `main` exigindo o check.
- **Pronto quando:** um PR trivial mostra o check verde e uma URL de preview.

## Etapa 2: fatia 1, checar URL agora

- **Objetivo:** a função central do Pulso, no modo mais cru: digitar uma URL, clicar e ver o resultado.
- **CAs:** CA-02, CA-06 (sem gravar o resultado).
- **Camadas:** tela (campo + botão + resultado), servidor (server action), lógica em `src/lib`, deploy.
- **Entregáveis:**
  - `validateUrl` em `src/lib`: só http(s); resolve o DNS e rejeita IP privado, loopback e link-local.
    Obrigatório já aqui: o botão é público e, sem isso, o deploy abriria SSRF para a rede interna.
  - `checkUrl` em `src/lib`: `fetch` sem seguir redirect, timeout de 10 s; sucesso = 200 a 399;
    timeout, DNS, TLS e rede viram falha com o erro classificado; mede a latência.
  - Testes Vitest de ambas citando o CA; um teste Playwright do botão.
- **Pronto quando:** em produção, checar `https://example.com` mostra status e latência, e
  `http://127.0.0.1` é rejeitado com mensagem de erro no campo.

## Etapa 3: fatia 2, banco (Drizzle + Neon)

- **Objetivo:** a checagem manual passa a ser gravada e listada.
- **CAs:** CA-06 (gravação de status, latência e erro).
- **Camadas:** banco (schema, migração), servidor (gravação), tela (últimas checagens), CI.
- **Entregáveis:**
  - Neon configurado; Drizzle em `src/db` com tabela `checks`.
  - Workflow do PR: cria ou reaproveita o branch do Neon, roda `drizzle-kit generate`
    (falha se surgir SQL não commitado) e `drizzle-kit migrate`.
  - **ADR 0002:** como as migrações chegam à produção após o merge (pendência do ADR 0001).
- **Pronto quando:** o preview do PR usa o próprio branch do Neon e a produção recebe a
  migração pelo processo do ADR 0002.

## Etapa 4: fatia 3, autenticação (Better Auth)

- **Objetivo:** cada dado tem um dono; só quem está logado usa o app.
- **Camadas:** banco (tabelas do Better Auth), servidor (sessão, proteção de rotas), tela (cadastro, login, logout).
- **Entregáveis:**
  - Cadastro e login por e-mail e senha; sessão no banco via adapter do Drizzle.
  - Rotas protegidas em `/app/*`; a checagem de URL passa a exigir login e a gravar o dono.
- **Pronto quando:** um e2e cobre cadastro, login e logout, e uma rota protegida
  redireciona o visitante anônimo para o login.

## Etapa 5: fatia 4, CRUD de monitores

- **Objetivo:** o usuário cadastra o que quer monitorar.
- **CAs:** CA-01, CA-02, CA-03, CA-04.
- **Camadas:** banco (`monitors`), servidor (server actions), tela (lista e formulário).
- **Entregáveis:**
  - Tabela `monitors`: nome, URL, intervalo (60, 300 ou 900 s), público, status (começa "pendente").
  - Criar, listar, editar e apagar; erros de validação no campo (reusa `validateUrl`).
  - Limite de 20 monitores por conta com a mensagem "limite de 20 monitores".
  - Toda consulta filtra pelo dono da sessão.
- **Pronto quando:** testes de integração provam o isolamento entre dois usuários (CA-04)
  e um e2e cobre o cadastro de um monitor.

## Etapa 6: fatia 5, agendador (Inngest)

- **Objetivo:** os monitores são checados sozinhos, no prazo.
- **CAs:** CA-05, CA-06.
- **Camadas:** infra (Inngest), servidor (funções), banco (`checks` por monitor), tela (status e última checagem).
- **Entregáveis:**
  - Cron do Inngest busca os monitores devidos e dispara um evento de checagem por monitor.
  - Função de checagem com concorrência por id do monitor; grava em `checks` e atualiza o status.
- **Pronto quando:** em produção, um monitor de 60 s recebe checagens novas com atraso ≤ 60 s.

## Etapa 7: fatia 6, incidentes

- **Objetivo:** falhas seguidas viram incidente; a recuperação o fecha.
- **CAs:** CA-07, CA-08, CA-09.
- **Camadas:** lógica pura em `src/lib`, banco (`incidents`), servidor (função de checagem), tela (lista de incidentes).
- **Entregáveis:**
  - Regra de abrir (N-ésima falha seguida, N = 3 por padrão) e fechar (primeira checagem boa).
  - Tabela `incidents` com índice único parcial "um incidente aberto por monitor".
- **Pronto quando:** os testes da regra citam o CA e um teste de concorrência prova que
  checagens simultâneas não criam incidente duplicado.

## Etapa 8: fatia 7, alertas por e-mail (Resend)

- **Objetivo:** o dono fica sabendo da queda e da volta.
- **CAs:** CA-10.
- **Camadas:** infra (Resend), servidor (passo durável do Inngest), banco (registro de envio).
- **Entregáveis:**
  - E-mail ao abrir e ao fechar o incidente, num passo durável do Inngest.
  - Chave de idempotência por evento no Resend e registro único no banco.
- **Pronto quando:** um teste com retentativa forçada não duplica o e-mail e o e-mail real
  chega no ambiente de preview.

## Etapa 9: fatia 8, status page pública

- **Objetivo:** visitantes anônimos veem a saúde dos serviços.
- **CAs:** CA-11, CA-12.
- **Camadas:** banco (slug da conta), lógica pura (uptime), tela (`/s/{slug}` como server component).
- **Entregáveis:**
  - Slug por conta; marcação de monitor público no formulário.
  - `/s/{slug}` pública com status atual e uptime de 90 dias = checagens ok / total, 2 casas.
  - "sem dados" quando não há checagem no período, nunca 100%.
- **Pronto quando:** a página abre sem login e um e2e anônimo cobre os dois casos.

## Etapa 10: e2e da jornada completa

- **Objetivo:** provar o produto inteiro no navegador.
- **Entregáveis:** teste Playwright no CI contra o preview: cadastro → monitor apontando para
  um alvo de teste controlável → falhas → incidente na tela → status page mostra a queda →
  recuperação fecha o incidente.
- **Pronto quando:** o teste roda verde no CI de todo PR.

## Etapa 11: observabilidade e operação

- **Objetivo:** cumprir os requisitos não funcionais e saber quando algo quebra.
- **Entregáveis:**
  - Sentry com release e stack trace; monitor de cron do agendador (CA-05).
  - Job de retenção que apaga checagens com mais de 90 dias.
  - Medição do p95 da status page com o banco frio do Neon; se passar de 500 ms, cache ou
    ISR (com ADR se mudar o padrão).
  - Checklist de produção: variáveis de ambiente por ambiente, alertas, rollback.
- **Pronto quando:** o p95 medido está abaixo de 500 ms e um agendador parado gera alerta no Sentry.

---

## Cobertura da spec

| Critério | Etapa |
| --- | --- |
| CA-01 | 5 |
| CA-02 | 2 (validação), 5 (no cadastro) |
| CA-03, CA-04 | 5 |
| CA-05 | 6, 11 (monitor de cron) |
| CA-06 | 2 (checagem), 3 (gravação), 6 (agendada) |
| CA-07, CA-08, CA-09 | 7 |
| CA-10 | 8 |
| CA-11, CA-12 | 9 |
| Retenção de 90 dias | 11 |
| Status page p95 < 500 ms | 11 |

## Fora do escopo

Login social, TCP/ping, várias regiões, Slack, domínio próprio, cobrança.
