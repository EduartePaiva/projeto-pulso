# Pulso: spec do MVP

## Problema
Times pequenos descobrem a queda pelo cliente. Queremos alerta em até
5 minutos e status page pública sem ação humana.

## Usuário
Dono da conta (uma pessoa). Visitante anônimo da status page.

## Critérios de aceite
### Monitores
CA-01 Dado um usuário logado, quando cadastra nome, URL http(s) e intervalo
      (60, 300 ou 900 s), então o monitor aparece na lista com status "pendente".
CA-02 URL que não seja http(s), ou que resolva para IP privado, é rejeitada
      com mensagem de erro no campo.
CA-03 O 21º monitor de uma conta é rejeitado com "limite de 20 monitores".
CA-04 Um usuário nunca lê, edita ou apaga monitor de outro usuário.
### Checagem
CA-05 Cada monitor ativo é checado no máximo 60 s depois do horário previsto.
CA-06 Sucesso = resposta com status 200 a 399 em até 10 s, sem seguir redirect.
      Timeout, erro de DNS, TLS ou rede = falha. Cada checagem grava status,
      latência e erro.
### Incidente
CA-07 Dado limiar N (padrão 3), a N-ésima falha seguida abre um incidente.
CA-08 Existe no máximo um incidente aberto por monitor, mesmo com checagens
      concorrentes.
CA-09 A primeira checagem boa com incidente aberto fecha o incidente.
### Alerta
CA-10 Abrir e fechar incidente envia um e-mail ao dono, exatamente uma vez
      por evento, mesmo com retentativas.
### Status page
CA-11 /s/{slug} é pública e mostra cada monitor marcado como público com
      status atual e uptime de 90 dias = checagens ok / total, 2 casas.
CA-12 Monitor sem checagem no período mostra "sem dados", não 100%.

## Não funcionais
- Resultados guardados por 90 dias. Status page responde em < 500 ms (p95).

## Fora do escopo
Login social, TCP/ping, várias regiões, Slack, domínio próprio, cobrança.