const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { after, before, test } = require('node:test');
const { setTimeout } = require('node:timers/promises');

const root = path.resolve(__dirname, '..', '..');
const container = `lamar-seed-test-${process.pid}`;
const seed = fs.readFileSync(path.join(root, 'Banco_Grupo7', 'SCRIPT-Lamar-AutoPecas.sql'), 'utf8');
const dump = fs.readFileSync(path.join(root, 'AnaliseDados_Grupo7', 'Grafana', 'dumpBd.sql'), 'utf8');
let created = false;

function docker(args, input) {
  const result = spawnSync('docker', args, {
    input, encoding: 'utf8', maxBuffer: 4 * 1024 * 1024,
  });
  if (result.error) throw result.error;
  assert.equal(result.status, 0, result.stderr || result.stdout);
  return result.stdout.trim();
}

function sql(database, statement) {
  return docker(['exec', '-i', container, 'mysql', '-uroot', '--batch', '--skip-column-names',
    '--default-character-set=utf8mb4', '--max-allowed-packet=64M', database],
  Buffer.from(statement, 'utf8'));
}

before(async () => {
  docker(['run', '-d', '--name', container, '--network', 'none',
    '-e', 'MYSQL_ALLOW_EMPTY_PASSWORD=yes', 'mysql:8.0']);
  created = true;
  let ready = false;
  for (let attempt = 0; attempt < 90; attempt++) {
    const logs = docker(['logs', '--tail', '30', container]);
    if (logs.includes('MySQL init process done')) {
      const ping = spawnSync('docker', ['exec', container, 'mysqladmin', '-uroot', 'ping']);
      if (ping.status === 0) {
        ready = true;
        break;
      }
    }
    await setTimeout(1000);
  }
  assert.ok(ready, 'Disposable MySQL did not become ready');
  const start = seed.indexOf('-- Historico simulado para demonstracao, sem rotulos');
  const end = seed.indexOf('-- Espelha o fechamento do backend:', start);
  assert.ok(start >= 0 && end > start);
  const baseline = (seed.slice(0, start) + seed.slice(end))
    .replace(/^create database if not exists lamar;/mi, 'create database baseline;')
    .replace(/^use lamar;/mi, 'use baseline;')
    .replace(/WHEN 80 THEN/g, 'WHEN 9 THEN')
    .replace(/WHEN 84 THEN/g, 'WHEN 13 THEN')
    .replace(/periodo_id = 80/g, 'periodo_id = 9')
    .replace(/periodo_id IN \(80, 83\)/g, 'periodo_id IN (9, 12)')
    .replace(/periodo_id <> 84/g, 'periodo_id <> 13');
  docker(['exec', '-i', container, 'mysql', '-uroot'], Buffer.from(baseline, 'utf8'));
  docker(['exec', '-i', container, 'mysql', '-uroot'], Buffer.from(seed, 'utf8'));
  sql('lamar', 'CREATE DATABASE externa;');
  sql('externa', dump);
}, { timeout: 120000 });

after(() => {
  if (created) docker(['rm', '-f', '-v', container]);
});

test('preserves original operations, item lines and label states', () => {
  const movements = `SELECT JSON_ARRAY(m.id, m.fk_usuario, m.total_gasto_impostos,
    m.preco_frete, m.data_movimentacao, m.data_entrega_prevista, m.data_entrega,
    m.observacoes, m.tipo_id, m.status_id, m.cliente_id, m.fornecedor_id,
    m.movimentacao_original, m.numero_nota_fiscal, p.data_criacao)
    FROM movimentacao_estoque m JOIN periodo p ON p.id = m.periodo_id
    WHERE m.id <= 73 ORDER BY m.id;`;
  assert.equal(sql('lamar', movements), sql('baseline', movements));
  const lines = `SELECT movimentacao_estoque_id, item_id, qtd, preco_unitario
    FROM itens_na_movimentacao WHERE movimentacao_estoque_id <= 73
    ORDER BY movimentacao_estoque_id, item_id;`;
  assert.equal(sql('lamar', lines), sql('baseline', lines));
  const labels = `SELECT item_id, status, mensagem_erro, tentativas,
    criada_em, atualizada_em, finalizada_em FROM solicitacao_etiqueta ORDER BY criada_em;`;
  assert.equal(sql('lamar', labels), sql('baseline', labels));
});

test('covers every month since 2020 with oscillating sales and valid stock closure', () => {
  assert.equal(sql('lamar', `SELECT COUNT(*), MIN(DATE(data_criacao)),
    MAX(DATE(data_criacao)), SUM(fechado = 0) FROM periodo;`),
  '84\t2020-01-01\t2026-12-01\t1');
  assert.equal(sql('lamar', 'SELECT id FROM periodo WHERE fechado = 0;'), '84');
  assert.equal(sql('lamar', `SELECT COUNT(DISTINCT DATE_FORMAT(data_criacao, '%Y-%m'))
    FROM periodo;`), '84');
  assert.equal(sql('lamar', `SELECT COUNT(DISTINCT DATE_FORMAT(data_movimentacao, '%Y-%m'))
    FROM movimentacao_estoque WHERE id >= 1000 AND tipo_id = 2;`), '82');
  assert.equal(sql('lamar', `SELECT COUNT(*) FROM movimentacao_estoque m
    LEFT JOIN periodo p ON p.id = m.periodo_id
    LEFT JOIN movimentacao_estoque original ON original.id = m.movimentacao_original
    WHERE p.id IS NULL OR (m.movimentacao_original IS NOT NULL AND original.id IS NULL);`), '0');
  assert.equal(sql('lamar', `SELECT COUNT(*) FROM (
    SELECT m.periodo_id, i.item_id,
      SUM(IF(m.tipo_id = 2, -i.qtd, i.qtd)) AS saldo
    FROM movimentacao_estoque m JOIN itens_na_movimentacao i ON i.movimentacao_estoque_id = m.id
    WHERE m.tipo_id IN (1,2,3) AND m.status_id IN (2,5) AND i.item_id >= 25
    GROUP BY m.periodo_id, i.item_id HAVING saldo < 0
  ) saldos;`), '0');
  assert.equal(sql('lamar', `SELECT COUNT(*) FROM periodo p JOIN (
    SELECT m.periodo_id, SUM(IF(m.tipo_id = 2, -i.qtd, i.qtd)) AS saldo
    FROM movimentacao_estoque m JOIN itens_na_movimentacao i ON i.movimentacao_estoque_id = m.id
    WHERE m.tipo_id IN (1,2,3) AND m.status_id IN (2,5) GROUP BY m.periodo_id
  ) s ON s.periodo_id = p.id WHERE p.fechado = 1 AND p.qtd_pecas <> s.saldo;`), '0');
  const sales = sql('lamar', `SELECT SUM(i.qtd * i.preco_unitario)
    FROM movimentacao_estoque m JOIN itens_na_movimentacao i ON i.movimentacao_estoque_id = m.id
    WHERE m.id >= 1000 AND m.tipo_id = 2
    GROUP BY DATE_FORMAT(m.data_movimentacao, '%Y-%m') ORDER BY MIN(m.data_movimentacao);`)
    .split('\n').map(Number);
  const changes = sales.slice(1).map((value, index) => value / sales[index] - 1);
  assert.ok(changes.filter(value => value < -0.20).length >= 10, 'Expected repeated monthly drops over 20%');
  assert.ok(changes.filter(value => value > 0.20).length >= 10, 'Expected repeated monthly recoveries over 20%');
  assert.equal(sql('lamar', `SELECT COUNT(*) FROM movimentacao_estoque
    WHERE id >= 1000 AND observacoes LIKE '%SIMULAD%';`), '0');
});

test('extends external data through October with oscillations and correct annual proration', () => {
  const inserts = dump.match(/^INSERT\b[\s\S]*?;(?=\r?$)/gm);
  assert.ok(inserts.every(statement => !/[^\x00-\x7f]/.test(statement)));
  assert.equal(sql('externa', `SELECT COUNT(DISTINCT CAST(mes AS UNSIGNED)),
    MIN(CAST(mes AS UNSIGNED)), MAX(CAST(mes AS UNSIGNED))
    FROM importacao WHERE ano = 2026;`), '10\t1\t10');
  assert.equal(sql('externa', `SELECT COUNT(*) FROM importacao
    WHERE ano = 2026 AND CAST(mes AS UNSIGNED) >= 8
    AND (valor_us_fob < 0 OR quilograma_liquido < 0 OR quantidade_estatistica < 0);`), '0');
  const totals = sql('externa', `SELECT SUM(valor_us_fob) FROM importacao
    WHERE ano = 2026 AND CAST(mes AS UNSIGNED) BETWEEN 8 AND 10
    GROUP BY CAST(mes AS UNSIGNED) ORDER BY CAST(mes AS UNSIGNED);`).split('\n').map(Number);
  assert.ok(totals[1] / totals[0] > 1.25, 'September must recover significantly');
  assert.ok(totals[2] / totals[1] < 0.85, 'October must fall significantly');
  assert.equal(sql('externa', 'SELECT COUNT(*) FROM producao_nacional WHERE ano = 2026;'),
    sql('externa', 'SELECT COUNT(*) FROM producao_nacional WHERE ano = 2023;'));
  assert.equal(sql('externa', `SELECT COUNT(*) FROM producao_nacional
    WHERE ano = 2026 AND quantidade_estatistica = '-';`),
  sql('externa', `SELECT COUNT(*) FROM producao_nacional
    WHERE ano = 2023 AND quantidade_estatistica = '-';`));
  assert.equal(sql('externa', `SELECT COUNT(*) FROM producao_nacional p
    JOIN producao_nacional b ON b.codigo_ncm = p.codigo_ncm AND b.ano = 2020
    JOIN producao_nacional origem ON origem.codigo_ncm = p.codigo_ncm AND origem.ano = 2023
    WHERE p.ano = 2026 AND ABS(CAST(p.valor_usd AS DECIMAL(30,2)) -
      ROUND(CAST(REPLACE(origem.valor_usd, ',', '.') AS DOUBLE) *
        POWER(CAST(REPLACE(origem.valor_usd, ',', '.') AS DOUBLE) /
          CAST(REPLACE(b.valor_usd, ',', '.') AS DOUBLE), 1e0) * 10 / 12e0, 2)) > 0.01;`), '0');
  const originalDump = dump.slice(0, dump.indexOf('-- Complemento SIMULADO'));
  sql('lamar', 'CREATE DATABASE externa_original;');
  sql('externa_original', originalDump);
  assert.equal(sql('externa', `SELECT COUNT(*) FROM importacao
    WHERE ano <> 2026 OR CAST(mes AS UNSIGNED) <= 7;`),
  sql('externa_original', 'SELECT COUNT(*) FROM importacao;'));
  assert.equal(sql('externa', `SELECT SUM(valor_us_fob), SUM(quantidade_estatistica)
    FROM importacao WHERE ano <> 2026 OR CAST(mes AS UNSIGNED) <= 7;`),
  sql('externa_original', 'SELECT SUM(valor_us_fob), SUM(quantidade_estatistica) FROM importacao;'));
});
