# Pulso

**Saiba que o seu site caiu antes que os seus clientes percebam.**

O Pulso vigia os seus sites. Ele acessa cada um sozinho, a cada poucos minutos. Se um site
parar de responder, você recebe um e-mail; quando ele voltar, recebe outro. Seus clientes
também podem acompanhar a situação numa página pública.

> **Situação:** em desenvolvimento. O serviço ainda não está disponível para uso.

## O problema

Quando o site de uma empresa pequena sai do ar, quem costuma perceber primeiro é o cliente:
ele tenta comprar, não consegue e manda uma mensagem reclamando. Até alguém da empresa
descobrir, o problema já pode estar acontecendo há horas.

O Pulso inverte essa ordem: **você fica sabendo em poucos minutos, sem precisar olhar nada.**

## Como funciona

1. **Você cadastra o endereço do site.** Por exemplo, `https://minhaloja.com.br`, e escolhe de
   quanto em quanto tempo ele deve ser testado: a cada 1, 5 ou 15 minutos.
2. **O Pulso testa o site sozinho.** Em cada teste ele acessa o endereço e anota se o site
   respondeu e quanto tempo levou.
3. **Se o site cair, você recebe um e-mail.** Uma única falha pode ser só uma instabilidade
   passageira, então o Pulso só avisa depois de **3 falhas seguidas**. Assim você não recebe
   alarmes falsos.
4. **Quando o site voltar, você recebe outro e-mail.** Você fica sabendo quando a queda começou
   e quando terminou.
5. **Uma página pública mostra a situação.** Qualquer pessoa pode abrir a sua página de status
   e ver se os seus sites estão no ar agora e quanto tempo ficaram no ar nos últimos 90 dias
   (por exemplo, "99,87%").

### Exemplo

> Às 14h00 a sua loja virtual sai do ar. Os testes das 14h00, 14h01 e 14h02 falham, e às
> 14h02 chega no seu e-mail o aviso "Minha loja caiu". Enquanto isso, a página de status
> mostra a loja como fora do ar, e os clientes que a consultarem sabem que você já está
> ciente. Às 14h20 o site volta, e você recebe "Minha loja voltou".

## O que o Pulso faz e o que não faz

| Faz | Não faz |
| --- | --- |
| Verifica se o site responde, e com que rapidez | Analisar o conteúdo, o SEO ou a segurança da página |
| Avisa por e-mail quando o site cai e quando volta | Avisar por Slack, SMS ou WhatsApp |
| Mostra uma página pública com a situação dos sites | Funcionar com o seu próprio domínio na página pública |
| Guarda o histórico dos últimos 90 dias | Testar a partir de vários países |

## Palavras que você vai encontrar

| Termo | O que significa |
| --- | --- |
| **Monitor** | Um site que você pediu ao Pulso para vigiar. Cada conta pode ter até 20. |
| **Checagem** | Um teste: o Pulso acessou o site agora e ele respondeu (ou não). |
| **Incidente** | Uma queda confirmada, com hora de início e de fim. |
| **Alerta** | O e-mail que avisa que o site caiu ou voltou. |
| **Status page** | A página pública que mostra a situação dos seus sites. |
| **Uptime** | A porcentagem do tempo em que o site ficou no ar. |

---

## Para desenvolvedores

Aplicação web em **Next.js 16 + TypeScript**, com Postgres (Neon + Drizzle), autenticação
(Better Auth), agendamento das checagens (Inngest) e envio de e-mail (Resend). Deploy na Vercel.

**Comece por aqui:**

- [docs/spec.md](docs/spec.md): o que o produto deve fazer (critérios de aceite CA-01 a CA-12).
- [docs/plan.md](docs/plan.md): o plano de construção, em etapas.
- [docs/adr/](docs/adr/): as decisões técnicas e os motivos de cada uma.
- [AGENTS.md](AGENTS.md): regras do projeto (vale para pessoas e para agentes de IA).

**Para rodar:**

```bash
pnpm install
pnpm dev      # http://localhost:3000
pnpm check    # typecheck + lint + testes; precisa estar verde antes de entregar
```

Use sempre **pnpm** (não npm nem yarn). Escreva os testes antes da lógica de domínio e cite o CA
no nome do teste.
