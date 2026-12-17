# Pulso — Spec do MVP

O Pulso é um SaaS de monitoramento de uptime com status page pública, para times pequenos sem SRE.
Esta spec registra só o que foi decidido na entrevista inicial. O que ainda não foi decidido está em "Pendências", no fim do documento.

## 1. Escopo

Entra no MVP:
- Monitores HTTP(S).
- Uma conta por pessoa.
- Checagens a partir de uma única região.
- Incidentes abertos e fechados automaticamente.
- Alertas por e-mail ao dono da conta.
- Uma status page pública por conta.

Fica fora do MVP:
- Checagens TCP, ping e por palavra-chave.
- Times, convites e papéis.
- Várias regiões e confirmação entre regiões.
- Canais de alerta além do e-mail, e alertas para outros destinatários.
- Mais de uma status page por conta, e domínio próprio.

## 2. Entidades

### Account
Conta e usuário são a mesma entidade.

| Campo | Descrição |
|---|---|
| id | |
| email | Login e destino dos alertas |
| status_page_slug | Único entre todas as contas; define a URL pública |
| created_at | |

### Monitor
| Campo | Descrição |
|---|---|
| id | |
| account_id | FK para Account |
| url | URL HTTP ou HTTPS |
| interval_minutes | 1, 5 ou 15 |
| failure_threshold | Número de falhas seguidas que abre um incidente (N ≥ 1) |
| timeout_seconds | Tempo limite da requisição |
| state | `unknown` (ainda sem checagem), `up` ou `down` |
| consecutive_failures | Contador de falhas seguidas |
| next_check_at | Quando o agendador deve checar de novo |
| created_at | |

### CheckResult
| Campo | Descrição |
|---|---|
| id | |
| monitor_id | FK para Monitor |
| checked_at | |
| ok | Booleano |
| status_code | Nulo quando não houve resposta |
| latency_ms | Nulo quando não houve resposta |
| error_kind | `timeout`, `network`, `http_status` ou nulo |

### Incident
| Campo | Descrição |
|---|---|
| id | |
| monitor_id | FK para Monitor |
| opened_at | |
| closed_at | Nulo enquanto estiver aberto |

Regra: cada monitor tem no máximo um incidente aberto por vez.

## 3. Ciclo da checagem

1. O agendador seleciona os monitores com `next_check_at <= agora`.
2. O worker faz a requisição HTTP sem seguir redirects, respeitando `timeout_seconds`.
3. A checagem é classificada:
   - **Sucesso:** status de 200 a 399, o que inclui um 3xx, já que o redirect não é seguido.
   - **Falha:**
     - `timeout`: o tempo limite estourou;
     - `network`: erro de DNS, de conexão ou de TLS;
     - `http_status`: status fora de 200–399.
4. O worker grava um CheckResult.
5. O worker atualiza o monitor (ver seção 4) e define `next_check_at = checked_at + interval_minutes`.

## 4. Máquina de estados do incidente

| Situação | Ação |
|---|---|
| Checagem falha | `consecutive_failures += 1` |
| Falha e `consecutive_failures == failure_threshold`, sem incidente aberto | Abre um Incident, `state = down`, envia e-mail de abertura |
| Checagem com sucesso | `consecutive_failures = 0`, `state = up` |
| Sucesso com incidente aberto | Preenche `closed_at`, envia e-mail de fechamento |

- O incidente fecha na primeira checagem bem-sucedida.
- Enquanto `consecutive_failures` estiver abaixo de N e não houver incidente aberto, `state` não muda para `down`.

## 5. Alertas

- O único canal é o e-mail, enviado para `Account.email`.
- Cada incidente gera dois e-mails: um quando abre e outro quando fecha.

## 6. Status page

- Uma página por conta, em `/<status_page_slug>`, pública e sem login.
- A página mostra, por monitor, o estado atual e o uptime dos últimos 90 dias.
- O uptime é calculado como `checagens ok / total de checagens` na janela de 90 dias.

## 7. Limites e retenção

- Cada conta pode ter no máximo 20 monitores. Uma tentativa de criar o 21º é rejeitada.
- Os CheckResults são apagados depois de 90 dias. Essa janela é a mesma do cálculo de uptime.
- Volume no pior caso, com 20 monitores checados a cada 1 min: cerca de 28,8 mil checagens por dia por conta, ou 2,6 milhões em 90 dias.

## 8. Pendências

- Stack: linguagem, banco de dados, fila ou agendador, e provedor de e-mail.
- Valor padrão e limites de `timeout_seconds` e `failure_threshold`.
- Como o usuário se autentica.
- Se a status page mostra todos os monitores da conta ou só os escolhidos pelo usuário.
- Se a status page mostra o histórico de incidentes.
- Por quanto tempo os Incidents são guardados.
