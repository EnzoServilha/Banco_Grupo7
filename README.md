# Banco_Grupo7

## Base de demonstração

Execute [SCRIPT-Lamar-AutoPecas.sql](./SCRIPT-Lamar-AutoPecas.sql) por inteiro no MySQL 8, em uma instância de desenvolvimento sem um esquema `lamar` preenchido. O script cria as tabelas, insere os dados obrigatórios e carrega registros fictícios. Não é uma migração nem deve ser executado em produção.

A carga simula o uso de janeiro/2020 até **08/12/2026**. O complemento acrescenta compras, vendas e cotacoes em todos os meses de janeiro/2020 a outubro/2026, com seis pecas adicionais, sazonalidade, queda em 2020 e recuperacao gradual. Os registros originais de dezembro/2025 a dezembro/2026 sao preservados; os IDs dos periodos e suas referencias sao deslocados em 71 para manter a ordem cronologica.

Ha 84 periodos mensais: os 83 primeiros estao fechados e dezembro/2026 fica aberto. Todo fechamento transfere o saldo por peça para o período seguinte como um `AJUSTE`. Apenas compras e vendas concluídas, inclusive com atraso, entram no histórico financeiro. O complemento nao inclui rotulos de simulacao nos campos exibidos. Movimentos anteriores aos cadastros representam historicos migrados, nao acessos reais de usuarios naquele periodo.

A demanda inclui um fator mensal determinista de 0.70 a 1.30, alem da sazonalidade e do choque de 2020, gerando quedas e recuperacoes acentuadas. Essas oscilacoes sao cenarios de demonstracao, nao estimativas de volatilidade do mercado real.

O período aberto tem pedidos pendentes, concluídos, atrasados e cancelados, além de quatro cotações: uma pendente, uma cancelada, uma convertida parcialmente e uma convertida por completo. A carga inclui ainda usuários ativos e desativados, parceiros, catálogo com peças similares e códigos associados e um registro de processamento de etiquetas por período. Os registros de etiquetas são apenas históricos: não publicam mensagens nem enviam e-mails.

Para visualizar todo o histórico no Grafana, selecione o intervalo de **01/01/2020 a 08/12/2026**. As séries externas de produção e importação usam outra base e não são alteradas por este script.

Validacao com Docker e Node.js, usando um MySQL descartavel sem portas publicadas:

```powershell
node --test .\tests\seed-history.test.cjs
```
