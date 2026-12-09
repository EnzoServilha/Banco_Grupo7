# Banco_Grupo7

## Base de demonstração

Execute [SCRIPT-Lamar-AutoPecas.sql](./SCRIPT-Lamar-AutoPecas.sql) por inteiro no MySQL 8, em uma instância de desenvolvimento sem um esquema `lamar` preenchido. O script cria as tabelas, insere os dados obrigatórios e carrega registros fictícios. Não é uma migração nem deve ser executado em produção.

A carga simula o uso de dezembro/2025 até **08/12/2026**: há compras, vendas e cotações nos 13 meses; os 12 primeiros períodos estão fechados e dezembro/2026 fica aberto. Todo fechamento transfere o saldo por peça para o período seguinte como um `AJUSTE`. Apenas compras e vendas concluídas, inclusive com atraso, entram no histórico financeiro.

O período aberto tem pedidos pendentes, concluídos, atrasados e cancelados, além de quatro cotações: uma pendente, uma cancelada, uma convertida parcialmente e uma convertida por completo. A carga inclui ainda usuários ativos e desativados, parceiros, catálogo com peças similares e códigos associados e um registro de processamento de etiquetas por período. Os registros de etiquetas são apenas históricos: não publicam mensagens nem enviam e-mails.

Para visualizar todo o histórico no Grafana, selecione o intervalo de **01/12/2025 a 08/12/2026**. As séries externas de produção e importação usam outra base e não são alteradas por este script.
