# ADR 0001: Stack tecnológica do MVP

- **Status:** aceito
- **Data:** 2026-12-17

## Contexto

O Pulso precisa cumprir a spec do MVP ([docs/spec.md](../spec.md)) com um time pequeno:
cadastro de monitores por usuário, checagens agendadas com prazo (CA-05), regras
de concorrência e idempotência (CA-08, CA-10), alerta por e-mail e uma status page
pública rápida (p95 < 500 ms, 90 dias de histórico). Queremos um único repositório,
um único deploy e ambientes de teste por PR.

## Decisão

| Camada | Escolha | Porquê |
| --- | --- | --- |
| Framework | Next.js 16 (App Router) + TypeScript strict | Front, rotas de API e server actions num deploy só. |
| Estilo | Tailwind CSS 4 | Utilitários no próprio JSX, sem CSS solto para manter; integrado ao Next.js. |
| Gerenciador de pacotes | pnpm | Instalação rápida, lockfile determinístico e dependências estritas, sem acesso a pacote não declarado. |
| Banco de dados | Postgres no Neon | Postgres gerenciado com branch de banco por PR, que vira ambiente de testes. |
| ORM e migrações | Drizzle ORM + Drizzle Kit | Schema em TypeScript e migrações em SQL legível, revisadas no diff. |
| Autenticação | Better Auth | Sessões no nosso banco via adapter do Drizzle; o time do Auth.js recomenda o Better Auth para projetos novos. |
| Agendamento | Inngest (cron + eventos) | Retentativa, concorrência por chave e passos duráveis prontos. |
| E-mail | Resend | API simples com chave de idempotência. |
| Erros | Sentry | Erros com release e stack trace, mais monitor de cron para o agendador. |
| Testes | Vitest + Playwright | Testes de unidade e integração rápidos; ponta a ponta no navegador. |
| CI/CD | GitHub Actions + Vercel | Checks obrigatórios no PR, preview por PR e produção controlada. |

## Relação com a spec

| Critério | Como a stack atende |
| --- | --- |
| CA-01, CA-03 | Server actions do Next.js validam o cadastro e o limite com Drizzle. |
| CA-02 | Validação de URL e resolução de DNS na lógica pura em `src/lib`, rodando no runtime Node. |
| CA-04 | Sessão do Better Auth fornece o dono; toda consulta do Drizzle filtra por ele. |
| CA-05 | Cron do Inngest dispara as checagens devidas; monitor de cron do Sentry alerta se o agendador parar. |
| CA-06 | Checagem com `fetch` sem seguir redirect e timeout de 10 s; resultado gravado no Postgres. |
| CA-07, CA-09 | Regra de abertura e fechamento de incidente como lógica pura testada com Vitest. |
| CA-08 | Concorrência por chave (id do monitor) no Inngest, reforçada por restrição única no Postgres. |
| CA-10 | Passos duráveis do Inngest e chave de idempotência do Resend por evento de incidente. |
| CA-11, CA-12 | Server component em `/s/{slug}` consultando o Postgres; cálculo de uptime em `src/lib`. |

## Consequências

- Dependemos de quatro serviços gerenciados (Neon, Inngest, Resend, Sentry) além da
  Vercel. Cada um exige conta, chave em variável de ambiente e configuração por ambiente.
- A garantia de CA-08 e CA-10 não fica só no serviço externo: o banco mantém
  restrições únicas para que uma falha do serviço não gere incidente ou e-mail duplicado.
- Migrações nos branches do Neon ficam a cargo do GitHub Actions: a cada push em um PR,
  o workflow cria (ou reaproveita) o branch do Neon do PR e aplica as migrações
  versionadas com `drizzle-kit migrate` antes dos testes do ambiente de desenvolvimento.
  Ninguém aplica migração manualmente; `drizzle-kit push` segue proibido.
- Gerar a migração continua com o desenvolvedor: ao mudar o schema, ele roda
  `drizzle-kit generate` e commita o SQL, que é revisado no diff. No PR, o workflow
  roda `drizzle-kit generate` antes do `migrate`; se surgir arquivo SQL novo, a migração
  não foi commitada e o workflow falha, devolvendo o PR para revisão com a mensagem
  "o schema mudou, mas os arquivos SQL da migração não foram gerados e commitados".
- Pendente: como as migrações chegam ao banco de produção após o merge na `main`
  será definido em outro ADR.
- O Neon pode suspender o compute ocioso. Precisamos medir a latência da status page
  com o banco frio frente ao requisito de p95 < 500 ms.
- Trocar qualquer item desta tabela exige um novo ADR que substitua este.
