--  Banco Lamar Auto-Peças
create database if not exists lamar;
use lamar;
SET NAMES utf8mb4;

CREATE TABLE categoria (
id INT NOT NULL AUTO_INCREMENT,
nome VARCHAR(100) NOT NULL,
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id)
);

-- DADOS OBRIGATORIOS PARA APLICACAO
CREATE TABLE permissao (
id INT NOT NULL AUTO_INCREMENT,
nome VARCHAR(45) NOT NULL,
PRIMARY KEY (id),
CONSTRAINT uk_permissao_nome UNIQUE (nome)
);

CREATE TABLE status (
id INT NOT NULL AUTO_INCREMENT,
nome VARCHAR(45) NOT NULL,
PRIMARY KEY (id),
CONSTRAINT uk_status_nome UNIQUE (nome)
);

CREATE TABLE tipo (
id INT NOT NULL AUTO_INCREMENT,
nome VARCHAR(45) NOT NULL,
PRIMARY KEY (id),
CONSTRAINT uk_tipo_nome UNIQUE (nome)
);

INSERT INTO permissao (id, nome) VALUES
(1, 'ROLE_ADMIN'),
(2, 'ROLE_USER');

INSERT INTO tipo (id, nome) VALUES
(1, 'ENTRADA'),
(2, 'SAIDA'),
(3, 'AJUSTE'),
(4, 'COTACAO');

INSERT INTO status (id, nome) VALUES
(1, 'PENDENTE'),
(2, 'CONCLUIDO'),
(3, 'CONCLUIDO PARCIALMENTE'),
(4, 'CANCELADO'),
(5, 'CONCLUIDO COM ATRASO'),
(6, 'CONCLUIDO COMPLETAMENTE');

CREATE TABLE endereco (
id INT NOT NULL AUTO_INCREMENT,
cep VARCHAR(10),
logradouro VARCHAR(150),
numero VARCHAR(20),
complemento VARCHAR(100),
bairro VARCHAR(100),
cidade VARCHAR(100),
uf VARCHAR(2),
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id)
);

CREATE TABLE marca (
id INT NOT NULL AUTO_INCREMENT,
nome_empresa VARCHAR(45),
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id)
);


CREATE TABLE periodo (
id INT NOT NULL AUTO_INCREMENT,
data_criacao DATETIME,
anotacao VARCHAR(180),
qtd_pecas INT,
fechado BOOLEAN NOT NULL DEFAULT FALSE,
data_fechamento DATETIME,
PRIMARY KEY (id)
);


CREATE TABLE usuario (
id BIGINT NOT NULL AUTO_INCREMENT,
nome VARCHAR(150) NOT NULL,
email VARCHAR(100) NOT NULL UNIQUE,
senha VARCHAR(255) NOT NULL,
data_cadastro DATETIME,
permissao_id INT,
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id),
CONSTRAINT fk_usuario_permissao FOREIGN KEY (permissao_id) REFERENCES permissao (id),
CONSTRAINT fk_usuario_desativado_por FOREIGN KEY (desativado_por) REFERENCES usuario (id)
);

CREATE TABLE cliente (
id INT NOT NULL AUTO_INCREMENT,
cpf_cnpj VARCHAR(18) UNIQUE,
nome_empresa VARCHAR(100) NOT NULL,
nome_contato VARCHAR(150),
telefone VARCHAR(20),
email VARCHAR(100),
observacoes TEXT,
data_cadastro DATETIME,
endereco_id INT,
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id),
CONSTRAINT fk_cliente_endereco FOREIGN KEY (endereco_id) REFERENCES endereco (id)
);

CREATE TABLE fornecedor (
id INT NOT NULL AUTO_INCREMENT,
razao_social VARCHAR(150),
cnpj VARCHAR(18) UNIQUE,
nome_contato VARCHAR(100),
nome_empresa VARCHAR(100),
telefone VARCHAR(20),
email VARCHAR(100),
observacoes TEXT,
data_cadastro DATETIME,
endereco_id INT,
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id),
CONSTRAINT fk_fornecedor_endereco FOREIGN KEY (endereco_id) REFERENCES endereco (id)
);


CREATE TABLE fornecedor_categoria (
fornecedor_id INT NOT NULL,
categoria_id INT NOT NULL,
PRIMARY KEY (fornecedor_id, categoria_id),
CONSTRAINT fk_fc_fornecedor FOREIGN KEY (fornecedor_id) REFERENCES fornecedor (id),
CONSTRAINT fk_fc_categoria FOREIGN KEY (categoria_id) REFERENCES categoria (id)
);


CREATE TABLE fornecedor_marca (
fornecedor_id INT NOT NULL,
marca_id INT NOT NULL,
PRIMARY KEY (fornecedor_id, marca_id),
CONSTRAINT fk_fm_fornecedor FOREIGN KEY (fornecedor_id) REFERENCES fornecedor (id),
CONSTRAINT fk_fm_marca FOREIGN KEY (marca_id) REFERENCES marca (id)
);


CREATE TABLE item (
id INT NOT NULL AUTO_INCREMENT,
codigo_interno VARCHAR(50) NOT NULL,
marca VARCHAR(50),
ano INT,
descricao TEXT,
localizacao VARCHAR(100),
ncm VARCHAR(20),
inscricao_nacional VARCHAR(20),
data_cadastro DATETIME,
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id)
);

CREATE TABLE codigo_associado (
id INT NOT NULL AUTO_INCREMENT,
codigo VARCHAR(255) NOT NULL,
fk_fornecedor INT,
fk_cliente INT,
ativo BOOLEAN NOT NULL DEFAULT TRUE,
desativado_por BIGINT,
PRIMARY KEY (id),
CONSTRAINT fk_codigo_fornecedor FOREIGN KEY (fk_fornecedor) REFERENCES fornecedor (id),
CONSTRAINT fk_codigo_cliente FOREIGN KEY (fk_cliente) REFERENCES cliente (id)
);

ALTER TABLE categoria ADD CONSTRAINT fk_categoria_desativado_por
FOREIGN KEY (desativado_por) REFERENCES usuario (id);
ALTER TABLE endereco ADD CONSTRAINT fk_endereco_desativado_por
FOREIGN KEY (desativado_por) REFERENCES usuario (id);
ALTER TABLE marca ADD CONSTRAINT fk_marca_desativado_por
FOREIGN KEY (desativado_por) REFERENCES usuario (id);
ALTER TABLE cliente ADD CONSTRAINT fk_cliente_desativado_por
FOREIGN KEY (desativado_por) REFERENCES usuario (id);
ALTER TABLE fornecedor ADD CONSTRAINT fk_fornecedor_desativado_por
FOREIGN KEY (desativado_por) REFERENCES usuario (id);
ALTER TABLE item ADD CONSTRAINT fk_item_desativado_por
FOREIGN KEY (desativado_por) REFERENCES usuario (id);
ALTER TABLE codigo_associado ADD CONSTRAINT fk_codigo_associado_desativado_por
FOREIGN KEY (desativado_por) REFERENCES usuario (id);

CREATE TABLE item_codigo_associado (
fk_item INT NOT NULL,
fk_codigo_associado INT NOT NULL,
PRIMARY KEY (fk_item, fk_codigo_associado),
CONSTRAINT fk_ica_item FOREIGN KEY (fk_item) REFERENCES item (id),
CONSTRAINT fk_ica_codigo FOREIGN KEY (fk_codigo_associado) REFERENCES codigo_associado (id)
);

CREATE TABLE item_similar (
fk_item INT NOT NULL,
fk_item_similar INT NOT NULL,
PRIMARY KEY (fk_item, fk_item_similar),
CONSTRAINT fk_is_item FOREIGN KEY (fk_item) REFERENCES item (id),
CONSTRAINT fk_is_item_similar FOREIGN KEY (fk_item_similar) REFERENCES item (id)
);


CREATE TABLE movimentacao_estoque (
id INT NOT NULL AUTO_INCREMENT,
fk_usuario BIGINT NOT NULL,
total_gasto_impostos DECIMAL(10,2) CHECK (total_gasto_impostos >= 0),
preco_frete DECIMAL(10,2) CHECK (preco_frete >= 0),
data_movimentacao DATETIME,
data_entrega_prevista DATE,
data_entrega DATE,
observacoes TEXT,
tipo_id INT,
status_id INT,
cliente_id INT,
fornecedor_id INT,
movimentacao_original INT,
numero_nota_fiscal VARCHAR(45),
periodo_id INT NOT NULL,
PRIMARY KEY (id),
CONSTRAINT fk_mov_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario (id),
CONSTRAINT fk_mov_tipo FOREIGN KEY (tipo_id) REFERENCES tipo (id),
CONSTRAINT fk_mov_status FOREIGN KEY (status_id) REFERENCES status (id),
CONSTRAINT fk_mov_cliente FOREIGN KEY (cliente_id) REFERENCES cliente (id),
CONSTRAINT fk_mov_fornecedor FOREIGN KEY (fornecedor_id) REFERENCES fornecedor (id),
CONSTRAINT fk_mov_original FOREIGN KEY (movimentacao_original) REFERENCES movimentacao_estoque (id),
CONSTRAINT fk_mov_periodo FOREIGN KEY (periodo_id) REFERENCES periodo (id)
);


CREATE TABLE itens_na_movimentacao (
id INT NOT NULL AUTO_INCREMENT,
movimentacao_estoque_id INT NOT NULL,
item_id INT NOT NULL,
qtd INT NOT NULL CHECK (qtd > 0),
preco_unitario DECIMAL(10,2) NOT NULL CHECK (preco_unitario >= 0),
PRIMARY KEY (id),
UNIQUE KEY uq_mov_item (movimentacao_estoque_id, item_id),
CONSTRAINT fk_inm_movimentacao FOREIGN KEY (movimentacao_estoque_id) REFERENCES movimentacao_estoque (id),
CONSTRAINT fk_inm_item FOREIGN KEY (item_id) REFERENCES item (id)
);

-- Registro de idempotência do consumidor de etiquetas quando usa o banco lamar.
CREATE TABLE IF NOT EXISTS solicitacao_etiqueta (
id VARCHAR(36) NOT NULL,
item_id INT NOT NULL,
status VARCHAR(20) NOT NULL,
mensagem_erro VARCHAR(1000),
tentativas INT NOT NULL,
criada_em DATETIME(6) NOT NULL,
atualizada_em DATETIME(6) NOT NULL,
finalizada_em DATETIME(6),
PRIMARY KEY (id)
);

-- =====================================================================
-- DADOS DE TESTE / DEMONSTRACAO
-- Os dados obrigatórios (permissao, tipo, status) estão no topo do script.
-- Rode em um banco recém-criado.
--
-- Historico adicional de janeiro/2020 a outubro/2026, com dados simulados.
-- Movimentações originais até dezembro/2026, com corte em 08/12/2026.
-- O último período fica aberto e contém exemplos de todos os estados operacionais.
--
-- CPF/CNPJ de clientes e fornecedores: números fictícios com dígitos
-- verificadores válidos. Itens: ncm com 8 dígitos e inscricao_nacional
-- (GTIN/EAN-13) com dígito verificador válido, ambos só números.
-- =====================================================================
START TRANSACTION;

-- ---------------------------------------------------------------------
-- USUARIOS (todos com a mesma senha do admin)
-- ---------------------------------------------------------------------
INSERT INTO usuario (id, nome, email, senha, data_cadastro, permissao_id, ativo, desativado_por) VALUES
(1, 'Admin',          'admin@teste.com',           '$2a$10$0/TKTGxdREbWaWjWYhwf6e9P1fPOAMMNqEnZgOG95jnSkHSfkkIrC', '2025-12-01 08:00:00', 1, TRUE, NULL),
(2, 'Carla Mendes',   'carla.mendes@teste.com',    '$2a$10$0/TKTGxdREbWaWjWYhwf6e9P1fPOAMMNqEnZgOG95jnSkHSfkkIrC', '2026-01-02 08:30:00', 2, TRUE, NULL),
(3, 'Rafael Souza',   'rafael.souza@teste.com',    '$2a$10$0/TKTGxdREbWaWjWYhwf6e9P1fPOAMMNqEnZgOG95jnSkHSfkkIrC', '2026-01-02 08:45:00', 2, TRUE, NULL),
(4, 'Beatriz Lima',   'beatriz.lima@teste.com',    '$2a$10$0/TKTGxdREbWaWjWYhwf6e9P1fPOAMMNqEnZgOG95jnSkHSfkkIrC', '2026-01-05 10:00:00', 1, TRUE, NULL),
(5, 'Lucas Pereira',  'lucas.pereira@teste.com',   '$2a$10$0/TKTGxdREbWaWjWYhwf6e9P1fPOAMMNqEnZgOG95jnSkHSfkkIrC', '2026-02-10 09:15:00', 2, TRUE, NULL);

-- usuário desativado (para testar a tela de usuários)
INSERT INTO usuario (id, nome, email, senha, data_cadastro, permissao_id, ativo, desativado_por) VALUES
(6, 'Marcos Teixeira', 'marcos.teixeira@teste.com', '$2a$10$0/TKTGxdREbWaWjWYhwf6e9P1fPOAMMNqEnZgOG95jnSkHSfkkIrC', '2026-03-01 11:00:00', 2, FALSE, 1);

-- ---------------------------------------------------------------------
-- PERIODOS (um por mês; o saldo dos fechados é calculado após os lançamentos)
-- ---------------------------------------------------------------------
INSERT INTO periodo (id, data_criacao, anotacao, qtd_pecas, fechado, data_fechamento) VALUES
(1,  '2025-12-01 08:00:00', 'Dezembro/2025 - início da operação', NULL, TRUE, '2025-12-31 18:00:00'),
(2,  '2026-01-01 08:00:00', 'Janeiro - reposição inicial do ano', NULL, TRUE, '2026-01-31 18:00:00'),
(3,  '2026-02-01 08:00:00', 'Fevereiro - freios e velas',          NULL, TRUE, '2026-02-28 18:00:00'),
(4,  '2026-03-01 08:00:00', 'Março - baterias e embreagens',      NULL, TRUE, '2026-03-31 18:00:00'),
(5,  '2026-04-01 08:00:00', 'Abril - amortecedores e pivôs',       NULL, TRUE, '2026-04-30 18:00:00'),
(6,  '2026-05-01 08:00:00', 'Maio - freios e embreagens',          NULL, TRUE, '2026-05-31 18:00:00'),
(7,  '2026-06-01 08:00:00', 'Junho - baterias, correias e filtros',NULL, TRUE, '2026-06-30 18:00:00'),
(8,  '2026-07-01 08:00:00', 'Julho - suspensão e discos',         NULL, TRUE, '2026-07-31 18:00:00'),
(9,  '2026-08-01 08:00:00', 'Agosto - motor e elétrica',          NULL, TRUE, '2026-08-31 18:00:00'),
(10, '2026-09-01 08:00:00', 'Setembro - freios e embreagens',     NULL, TRUE, '2026-09-30 18:00:00'),
(11, '2026-10-01 08:00:00', 'Outubro - reposições e balcão',       NULL, TRUE, '2026-10-31 18:00:00'),
(12, '2026-11-01 08:00:00', 'Novembro - manutenção de frotas',     NULL, TRUE, '2026-11-30 18:00:00'),
(13, '2026-12-01 08:00:00', 'Dezembro/2026 - período atual',      NULL, FALSE, NULL);

-- ---------------------------------------------------------------------
-- ENDEREÇOS (1-10 clientes, 11-17 fornecedores)
-- ---------------------------------------------------------------------
INSERT INTO endereco (id, cep, logradouro, numero, complemento, bairro, cidade, uf, ativo) VALUES
(1, '01516-000', 'Avenida do Estado', '5120', NULL, 'Cambuci', 'São Paulo', 'SP', TRUE),
(2, '13013-000', 'Avenida Francisco Glicério', '1850', NULL, 'Centro', 'Campinas', 'SP', TRUE),
(3, '30170-130', 'Avenida do Contorno', '4520', 'Loja 3', 'Funcionários', 'Belo Horizonte', 'MG', TRUE),
(4, '21012-350', 'Avenida Brasil', '9800', NULL, 'Penha Circular', 'Rio de Janeiro', 'RJ', TRUE),
(5, '90040-130', 'Avenida Farrapos', '1520', NULL, 'Floresta', 'Porto Alegre', 'RS', TRUE),
(6, '89218-000', 'Rua Dr. João Colin', '1200', NULL, 'Costa e Silva', 'Joinville', 'SC', TRUE),
(7, '11060-001', 'Avenida Ana Costa', '210', NULL, 'Gonzaga', 'Santos', 'SP', TRUE),
(8, '12230-000', 'Rua das Acácias', '87', NULL, 'Jardim Satélite', 'São José dos Campos', 'SP', TRUE),
(9, '86010-000', 'Avenida Higienópolis', '900', NULL, 'Centro', 'Londrina', 'PR', TRUE),
(10, '41720-200', 'Avenida Luís Viana Filho', '2200', 'Galpão 4', 'Paralela', 'Salvador', 'BA', TRUE),
(11, '02030-000', 'Avenida Cruzeiro do Sul', '2500', NULL, 'Canindé', 'São Paulo', 'SP', TRUE),
(12, '20040-901', 'Avenida Rio Branco', '156', 'Sala 1204', 'Centro', 'Rio de Janeiro', 'RJ', TRUE),
(13, '74435-070', 'Avenida Anhanguera', '7250', 'Galpão 2', 'Setor Aeroviário', 'Goiânia', 'GO', TRUE),
(14, '07011-000', 'Avenida Salgado Filho', '900', NULL, 'Centro', 'Guarulhos', 'SP', TRUE),
(15, '41820-020', 'Avenida Tancredo Neves', '1632', 'Torre Sul, sala 710', 'Caminho das Árvores', 'Salvador', 'BA', TRUE),
(16, '18075-110', 'Avenida Itavuvu', '3500', NULL, 'Jardim Vera Cruz', 'Sorocaba', 'SP', TRUE),
(17, '14015-000', 'Avenida Presidente Vargas', '700', 'Bloco B', 'Jardim Sumaré', 'Ribeirão Preto', 'SP', TRUE);

-- ---------------------------------------------------------------------
-- CLIENTES (o 10 está inativo, para testar soft delete)
-- ---------------------------------------------------------------------
INSERT INTO cliente (id, nome_empresa, nome_contato, cpf_cnpj, telefone, email, observacoes, data_cadastro, endereco_id, ativo, desativado_por) VALUES
(1, 'Oficina do Jhow', 'Jhonatan Silva', '18.452.736/0001-66', '(11) 98877-6655', 'contato@oficinadojhow.com.br', 'Oficina de pequeno porte; compra principalmente suspensão e freios', '2025-12-01 10:00:00', 1, TRUE, NULL),
(2, 'Auto Center Silva', 'Roberto Silva', '27.391.845/0001-01', '(19) 3232-1010', 'compras@autocentersilva.com.br', 'Paga sempre à vista e exige nota fiscal', '2026-01-08 09:00:00', 2, TRUE, NULL),
(3, 'Mecânica Mineira', 'Fernanda Alves', '33.618.920/0001-27', '(31) 3333-2020', 'fernanda@mecanicamineira.com.br', 'Prefere entrega em horário comercial', '2026-01-15 14:30:00', 3, TRUE, NULL),
(4, 'Frota Rápida Transportes', 'Paulo Ribeiro', '41.205.583/0001-74', '(21) 2525-3030', 'compras@frotarapida.com.br', 'Frota de 35 caminhões; compra em grandes volumes com prazo de 28 dias', '2026-02-03 11:00:00', 4, TRUE, NULL),
(5, 'Oficina Gaúcha', 'Tiago Becker', '52.937.104/0001-20', '(51) 3030-4040', 'tiago@oficinagaucha.com.br', NULL, '2026-02-20 16:00:00', 5, TRUE, NULL),
(6, 'Retífica Joinville', 'Marta Schmidt', '60.481.729/0001-59', '(47) 3434-5050', 'marta@retificajoinville.com.br', 'Retífica de motores; cliente desde 2026', '2026-03-05 10:30:00', 6, TRUE, NULL),
(7, 'Auto Elétrica Santos', 'Ricardo Nogueira', '71.846.205/0001-30', '(13) 3222-7788', 'ricardo@autoeletricasantos.com.br', 'Compra velas, baterias e lâmpadas', '2026-03-18 09:30:00', 7, TRUE, NULL),
(8, 'Carlos Ferreira - Mecânico Autônomo', 'Carlos Eduardo Ferreira', '385.927.146-64', '(12) 99123-4567', 'carlos.ferreira.mec@gmail.com', 'Pessoa física; atende em domicílio', '2026-03-27 15:20:00', 8, TRUE, NULL),
(9, 'Estrela do Sul Mecânica e Posto', 'Ana Paula Rocha', '83.617.452/0001-44', '(43) 3344-9090', 'financeiro@estreladosulauto.com.br', 'Pagamento em boleto com prazo de 15 dias', '2026-04-02 11:10:00', 9, TRUE, NULL),
(10, 'Via Norte Locadora de Veículos', 'Marcelo Dias', '94.275.831/0001-10', '(71) 3500-1200', 'frota@vianorte.com.br', 'Cliente inativado: contrato de manutenção encerrado', '2026-02-12 10:00:00', 10, FALSE, 1);

-- ---------------------------------------------------------------------
-- FORNECEDORES
-- ---------------------------------------------------------------------
INSERT INTO fornecedor (id, razao_social, cnpj, nome_contato, nome_empresa, telefone, email, observacoes, data_cadastro, endereco_id, ativo) VALUES
(1, 'Distribuidora de Peças Brasil LTDA', '09.318.476/0001-40', 'Marcos Oliveira', 'Peças & Cia', '(11) 4002-8922', 'vendas@pecasecia.com.br', 'Fornecedor principal de amortecedores e suspensão; prazo médio de entrega de 5 dias', '2025-12-01 10:00:00', 11, TRUE),
(2, 'Importadora Global S.A.', '14.762.805/0001-87', 'Ana Costa', 'Global Imports', '(21) 3344-5566', 'vendas@globalimports.com.br', 'Peças importadas da Ásia; pedido mínimo de R$ 5.000,00', '2025-12-18 10:30:00', 12, TRUE),
(3, 'Auto Peças Goiás Distribuidora LTDA', '22.850.174/0001-86', 'Juliana Rocha', 'Goiás Auto Parts', '(62) 3344-7788', 'vendas@goiasautoparts.com.br', 'Especializada em freios e embreagens', '2026-01-10 09:00:00', 13, TRUE),
(4, 'Paulista Filtros e Lubrificantes LTDA', '31.906.285/0001-58', 'Carlos Menezes', 'Paulista Filtros', '(11) 2468-1357', 'comercial@paulistafiltros.com.br', 'Filtros de óleo, ar e combustível', '2026-01-12 15:00:00', 14, TRUE),
(5, 'Nordeste Auto Distribuidora LTDA', '45.173.962/0001-80', 'Patrícia Gomes', 'Nordeste Auto', '(71) 3355-9900', 'patricia@nordesteauto.com.br', 'Baterias e correias; entrega em até 7 dias', '2026-01-20 11:30:00', 15, TRUE),
(6, 'Interior Peças e Componentes LTDA', '56.280.417/0001-00', 'Eduardo Martins', 'Interior Peças', '(15) 3232-4545', 'eduardo@interiorpecas.com.br', 'Suspensão e transmissão', '2026-02-02 10:15:00', 16, TRUE),
(7, 'Ribeirão Eletro Automotiva LTDA', '68.394.051/0001-89', 'Renata Faria', 'Ribeirão Eletro', '(16) 3636-7878', 'renata@ribeiraoeletro.com.br', 'Peças elétricas e iluminação', '2026-02-15 14:00:00', 17, TRUE);

-- ---------------------------------------------------------------------
-- CATEGORIAS E MARCAS
-- ---------------------------------------------------------------------
INSERT INTO categoria (id, nome, ativo) VALUES
(1, 'Peças Automotivas',      TRUE),
(2, 'Ferramentas',            TRUE),
(3, 'Eletrônicos',            TRUE),
(4, 'Suspensão',              TRUE),
(5, 'Freios',                 TRUE),
(6, 'Filtros e Lubrificantes',TRUE),
(7, 'Motor e Transmissão',    TRUE),
(8, 'Elétrica e Iluminação',  TRUE);

INSERT INTO marca (id, nome_empresa, ativo) VALUES
(1,  'Cofap',   TRUE),
(2,  'Monroe',  TRUE),
(3,  'Fram',    TRUE),
(4,  'Bosch',   TRUE),
(5,  'NGK',     TRUE),
(6,  'TRW',     TRUE),
(7,  'Cobreq',  TRUE),
(8,  'Mahle',   TRUE),
(9,  'Sachs',   TRUE),
(10, 'Nakata',  TRUE),
(11, 'Gates',   TRUE);

INSERT INTO fornecedor_categoria (fornecedor_id, categoria_id) VALUES
(1,1),(1,4),
(2,1),(2,3),(2,6),(2,7),(2,8),
(3,1),(3,5),(3,7),
(4,6),
(5,1),(5,7),(5,8),
(6,1),(6,4),
(7,3),(7,8);

INSERT INTO fornecedor_marca (fornecedor_id, marca_id) VALUES
(1,1),(1,2),(1,10),
(2,4),(2,5),(2,8),
(3,6),(3,7),(3,9),
(4,3),(4,8),
(5,4),(5,11),
(6,1),(6,10),
(7,4),(7,5);

-- ---------------------------------------------------------------------
-- ITENS (peças) com NCM e inscrição nacional (GTIN)
-- Itens 16 e 22 sem código de barras (NULL) de propósito
-- ---------------------------------------------------------------------
INSERT INTO item (id, codigo_interno, marca, ano, descricao, localizacao, ncm, inscricao_nacional, data_cadastro, ativo) VALUES
(1, 'AMOR-001', 'Cofap', 2022, 'Amortecedor Dianteiro Direito Pressurizado - Gol G5/G6 2009-2016', 'Prateleira A1', '87088000', '7899105000113', '2025-12-01 11:00:00', TRUE),
(2, 'AMOR-002', 'Monroe', 2022, 'Amortecedor Dianteiro Direito Pressurizado - Gol G5/G6 2009-2016', 'Prateleira A1', '87088000', '7899172000221', '2025-12-01 11:05:00', TRUE),
(3, 'FILT-099', 'Fram', 2023, 'Filtro de Óleo do Motor - Onix/Prisma 1.0 e 1.4 2013-2019', 'Corredor B', '84212300', '7896043100332', '2025-12-20 09:10:00', TRUE),
(4, 'PAST-001', 'Cobreq', 2023, 'Jogo de Pastilhas de Freio Dianteiras - Corolla 2015-2019', 'Prateleira C2', '87083090', '7898133500442', '2025-12-22 10:00:00', TRUE),
(5, 'PAST-002', 'TRW', 2022, 'Jogo de Pastilhas de Freio Dianteiras - Corolla 2015-2019', 'Prateleira C2', '87083090', '7892409600553', '2025-12-22 10:05:00', TRUE),
(6, 'DISC-001', 'TRW', 2023, 'Par de Discos de Freio Ventilados Dianteiros 256mm - Onix 2013-2019', 'Prateleira C3', '87083090', '7892409600669', '2025-12-22 10:10:00', TRUE),
(7, 'VELA-001', 'NGK', 2024, 'Vela de Ignição Iridium - Civic/HR-V 1.8 Flex', 'Gaveta D1', '85111000', '7895587200775', '2025-12-23 08:30:00', TRUE),
(8, 'BAT-001', 'Bosch', 2023, 'Bateria 60Ah 12V Selada Livre de Manutenção', 'Depósito E1', '85071000', '7893321000889', '2025-12-23 08:40:00', TRUE),
(9, 'CORR-001', 'Gates', 2022, 'Kit Correia Dentada com Tensor - Palio/Uno 1.0 8V Fire', 'Prateleira F2', '40103500', '7896284900999', '2025-12-23 08:50:00', TRUE),
(10, 'FILT-100', 'Mahle', 2023, 'Filtro de Ar do Motor - Gol/Voyage/Saveiro 1.0 e 1.6 2009-2016', 'Corredor B', '84213100', '7894612701102', '2025-12-26 11:00:00', TRUE),
(11, 'EMBR-001', 'Sachs', 2022, 'Kit de Embreagem (platô, disco e rolamento) - Strada/Palio 1.4 Fire', 'Depósito E2', '87089300', '7897058401216', '2025-12-26 11:10:00', TRUE),
(12, 'PIVO-001', 'Nakata', 2023, 'Pivô de Suspensão Inferior - Gol/Parati/Saveiro G3 e G4', 'Prateleira A3', '87088000', '7891946301329', '2025-12-26 11:20:00', TRUE),
(13, 'FILT-101', 'Fram', 2024, 'Filtro de Combustível Linha Flex - Ka/Fiesta 1.0 e 1.6', 'Corredor B', '84212300', '7896043101438', '2026-01-05 09:00:00', TRUE),
(14, 'LAMP-001', 'Bosch', 2024, 'Lâmpada Halógena H7 12V 55W para Farol', 'Gaveta D3', '85392110', '7893321001541', '2026-01-05 09:10:00', TRUE),
(15, 'TERM-001', 'Nakata', 2023, 'Terminal de Direção Axial - Onix/Prisma 2013-2019', 'Prateleira A4', '87089490', '7891946301657', '2026-01-14 09:20:00', TRUE),
(16, 'BIEL-001', 'Nakata', 2022, 'Bieleta da Barra Estabilizadora Dianteira - HB20 2013-2019', 'Prateleira A4', '87088000', NULL, '2026-01-14 09:30:00', TRUE),
(17, 'BOMB-001', 'Mahle', 2023, 'Bomba de Água do Motor - Gol/Fox 1.0 e 1.6 8V', 'Prateleira F1', '84133010', '7894612701874', '2026-01-21 10:10:00', TRUE),
(18, 'RADI-001', 'Mahle', 2022, 'Radiador de Arrefecimento com Ar Condicionado - Corolla 1.8', 'Depósito E3', '87089100', '7894612701980', '2026-01-21 10:25:00', TRUE),
(19, 'CILM-001', 'TRW', 2023, 'Cilindro Mestre de Freio - Palio/Siena 1.0 e 1.4', 'Prateleira C4', '87083090', '7892409602090', '2026-02-04 14:00:00', TRUE),
(20, 'PALH-001', 'Bosch', 2024, 'Palheta Limpador de Para-brisa Aerofit 21 polegadas', 'Gaveta D4', '85124000', '7893321002203', '2026-02-04 14:15:00', TRUE),
(21, 'VELA-002', 'NGK', 2023, 'Vela de Ignição Convencional - Gol/Uno/Palio 1.0 8V', 'Gaveta D1', '85111000', '7895587202311', '2026-02-18 09:40:00', TRUE),
(22, 'COXI-001', 'Cofap', 2022, 'Coxim do Motor Dianteiro Lado Direito - Gol G5 1.0/1.6', 'Prateleira A5', '40169990', NULL, '2026-02-18 09:55:00', TRUE),
(23, 'JUNT-001', 'Mahle', 2023, 'Jogo de Juntas do Motor Completo - Palio/Siena 1.0 8V Fire', 'Gaveta D5', '84841000', '7894612702536', '2026-03-10 11:00:00', TRUE),
(24, 'BAT-002', 'Bosch', 2024, 'Bateria 70Ah 12V Selada Livre de Manutenção', 'Depósito E1', '85071000', '7893321002647', '2026-03-10 11:20:00', TRUE);

INSERT INTO item_similar (fk_item, fk_item_similar) VALUES
(1, 2), (2, 1),
(4, 5), (5, 4);

-- Códigos associados (códigos de fornecedor/cliente para as peças)
INSERT INTO codigo_associado (id, codigo, fk_fornecedor, fk_cliente, ativo) VALUES
(1, 'COF-AMR-9001',   1,    NULL, TRUE),
(2, 'MON-AMR-4402',   1,    NULL, TRUE),
(3, 'FRA-PH-5555',    4,    NULL, TRUE),
(4, 'TRW-GDB-1190',   3,    NULL, TRUE),
(5, 'NGK-BKR6E',      7,    NULL, TRUE),
(6, 'CLI-SILVA-0031', NULL, 2,    TRUE);

INSERT INTO item_codigo_associado (fk_item, fk_codigo_associado) VALUES
(1, 1), (2, 2), (3, 3), (5, 4), (7, 5), (1, 6);

-- ---------------------------------------------------------------------
-- MOVIMENTACOES
-- tipo:   1 ENTRADA | 2 SAIDA | 3 AJUSTE | 4 COTACAO
-- status: 1 PENDENTE | 2 CONCLUIDO | 4 CANCELADO | 5 CONCLUIDO COM ATRASO
--         3 CONCLUIDO PARCIALMENTE | 6 CONCLUIDO COMPLETAMENTE (só cotação)
-- Janeiro a outubro: lotes originais de cotação, compra e venda.
-- A numeração destes períodos é deslocada ao final deste lote.
-- ---------------------------------------------------------------------
INSERT INTO movimentacao_estoque
(id, fk_usuario, total_gasto_impostos, preco_frete, data_movimentacao, data_entrega_prevista, data_entrega, observacoes, tipo_id, status_id, cliente_id, fornecedor_id, movimentacao_original, numero_nota_fiscal, periodo_id)
VALUES
-- JANEIRO (período 1)
(1,  2, NULL,    NULL,   '2026-01-05 09:30:00', NULL,         NULL,         'Cotação de amortecedores e pastilhas',          4, 6, 1,    NULL, NULL, NULL,           1),
(2,  1, 1100.00, 350.00, '2026-01-06 10:00:00', '2026-01-14', '2026-01-11', 'Reposição de amortecedores',                     1, 2, NULL, 1,    NULL, 'NF-2026-0001', 1),
(3,  2, 620.00,  0.00,   '2026-01-12 14:20:00', '2026-01-20', '2026-01-20', 'Venda gerada pela cotação 1',                    2, 2, 1,    NULL, 1,    'NF-2026-0002', 1),
-- FEVEREIRO (período 2)
(4,  3, NULL,    NULL,   '2026-02-03 09:15:00', NULL,         NULL,         'Cotação de freios e velas',                     4, 6, 2,    NULL, NULL, NULL,           2),
(5,  1, 800.00,  280.00, '2026-02-04 10:30:00', '2026-02-12', '2026-02-12', 'Compra de discos e pastilhas',                   1, 2, NULL, 3,    NULL, 'NF-2026-0003', 2),
(6,  3, 1050.00, 150.00, '2026-02-19 16:00:00', '2026-02-19', '2026-02-20', 'Entrega atrasada por falta de transportadora',   2, 5, 2,    NULL, 4,    'NF-2026-0004', 2),
-- MARÇO (período 3)
(7,  2, NULL,    NULL,   '2026-03-02 11:00:00', NULL,         NULL,         'Cotação de baterias, correias e embreagens',    4, 3, 3,    NULL, NULL, NULL,           3),
(8,  4, 950.00,  0.00,   '2026-03-03 09:40:00', '2026-03-10', '2026-03-10', 'Compra de baterias e correias',                   1, 2, NULL, 5,    NULL, 'NF-2026-0005', 3),
(9,  2, 1180.00, 200.00, '2026-03-11 16:10:00', '2026-03-17', '2026-03-16', 'Venda parcial: correias ficaram de fora',        2, 2, 3,    NULL, 7,    'NF-2026-0006', 3),
-- ABRIL (período 4)
(10, 5, NULL,    NULL,   '2026-04-06 10:20:00', NULL,         NULL,         'Cotação de suspensão para frota',               4, 6, 4,    NULL, NULL, NULL,           4),
(11, 1, 900.00,  300.00, '2026-04-07 09:00:00', '2026-04-15', '2026-04-14', 'Compra de amortecedores e pivôs',                1, 2, NULL, 1,    NULL, 'NF-2026-0007', 4),
(12, 5, 1260.00, 0.00,   '2026-04-15 13:45:00', '2026-04-22', '2026-04-22', 'Venda gerada pela cotação 10',                   2, 2, 4,    NULL, 10,   'NF-2026-0008', 4),
-- MAIO (período 5)
(13, 3, NULL,    NULL,   '2026-05-04 10:00:00', NULL,         NULL,         'Cotação de embreagens e freios',                4, 3, 5,    NULL, NULL, NULL,           5),
(14, 4, 780.00,  220.00, '2026-05-05 08:50:00', '2026-05-13', '2026-05-12', 'Compra de embreagens e freios',                  1, 2, NULL, 3,    NULL, 'NF-2026-0009', 5),
(15, 3, 1050.00, 180.00, '2026-05-13 14:30:00', '2026-05-19', '2026-05-19', 'Venda parcial: menos pastilhas e sem filtros',   2, 2, 5,    NULL, 13,   'NF-2026-0010', 5),
-- JUNHO (período 6)
(16, 2, NULL,    NULL,   '2026-06-02 09:20:00', NULL,         NULL,         'Cotação de baterias, correias e filtros',       4, 6, 6,    NULL, NULL, NULL,           6),
(17, 1, 1050.00, 400.00, '2026-06-03 11:15:00', '2026-06-11', '2026-06-10', 'Compra de importados',                           1, 2, NULL, 2,    NULL, 'NF-2026-0011', 6),
(18, 2, 1420.00, 0.00,   '2026-06-11 15:40:00', '2026-06-18', '2026-06-22', 'Atraso na separação do pedido',                  2, 5, 6,    NULL, 16,   'NF-2026-0012', 6),
-- JULHO (período 7)
(19, 5, NULL,    NULL,   '2026-07-01 10:10:00', NULL,         NULL,         'Cotação de discos e amortecedores',             4, 3, 1,    NULL, NULL, NULL,           7),
(20, 4, 1000.00, 350.00, '2026-07-02 09:30:00', '2026-07-10', '2026-07-14', 'Fornecedor atrasou a entrega',                   1, 5, NULL, 6,    NULL, 'NF-2026-0013', 7),
(21, 5, 1300.00, 160.00, '2026-07-15 14:00:00', '2026-07-17', '2026-07-16', 'Venda parcial: sem pivôs e com menos amortecedores', 2, 2, 1, NULL, 19, 'NF-2026-0014', 7),
-- AGOSTO (período 8)
(22, 3, NULL,    NULL,   '2026-08-03 09:45:00', NULL,         NULL,         'Cotação grande de motor e elétrica',            4, 6, 3,    NULL, NULL, NULL,           8),
(23, 1, 1450.00, 450.00, '2026-08-04 10:00:00', '2026-08-12', '2026-08-11', 'Reposição de baterias e correias',               1, 2, NULL, 5,    NULL, 'NF-2026-0015', 8),
(24, 3, 2100.00, 0.00,   '2026-08-12 13:20:00', '2026-08-20', '2026-08-19', 'Venda gerada pela cotação 22',                   2, 2, 3,    NULL, 22,   'NF-2026-0016', 8),
-- SETEMBRO (período 9)
(25, 2, NULL,    NULL,   '2026-09-02 10:30:00', NULL,         NULL,         'Cotação de freios e embreagem',                 4, 3, 2,    NULL, NULL, NULL,           9),
(26, 4, 1380.00, 330.00, '2026-09-03 09:10:00', '2026-09-11', '2026-09-10', 'Compra de freios e embreagens',                  1, 2, NULL, 3,    NULL, 'NF-2026-0017', 9),
(27, 2, 2050.00, 250.00, '2026-09-10 15:15:00', '2026-09-18', '2026-09-17', 'Venda parcial: sem filtros de óleo',             2, 2, 2,    NULL, 25,   'NF-2026-0018', 9),
-- OUTUBRO: os pedidos 32 e 36 passaram para novembro no fechamento.
(28, 2, NULL,    NULL,   '2026-10-26 10:00:00', NULL,         NULL,         'Cliente desistiu da cotação de baterias e discos', 4, 4, 4, NULL, NULL, NULL,         10),
(29, 3, NULL,    NULL,   '2026-10-05 09:30:00', NULL,         NULL,         'Cotação de suspensão (fechada parcialmente)',   4, 3, 5,    NULL, NULL, NULL,           10),
(30, 2, NULL,    NULL,   '2026-10-03 11:00:00', NULL,         NULL,         'Cotação de correias e velas (fechada completa)',4, 6, 6,    NULL, NULL, NULL,           10),
(31, 3, NULL,    NULL,   '2026-10-14 16:00:00', NULL,         NULL,         'Cliente desistiu da cotação',                   4, 4, 1,    NULL, NULL, NULL,           10),
(32, 1, 600.00,  280.00, '2026-10-22 09:00:00', '2026-11-05', '2026-11-04', 'Compra de embreagens e cilindros entregue em novembro', 1, 2, NULL, 3, NULL, 'NF-2026-0019', 12),
(33, 4, 1180.00, 300.00, '2026-10-02 10:00:00', '2026-10-10', '2026-10-09', 'Compra de amortecedores entregue no prazo',      1, 2, NULL, 1,    NULL, 'NF-2026-0020', 10),
(34, 1, 950.00,  0.00,   '2026-10-04 09:40:00', '2026-10-12', '2026-10-16', 'Compra de filtros entregue com atraso',          1, 5, NULL, 4,    NULL, 'NF-2026-0021', 10),
(35, 4, NULL,    NULL,   '2026-10-08 10:20:00', '2026-10-20', NULL,         'Compra de lâmpadas cancelada pelo fornecedor',   1, 4, NULL, 7,    NULL, NULL,           10),
(36, 2, 480.00,  90.00,  '2026-10-27 14:00:00', '2026-11-04', '2026-11-05', 'Venda de balcão retirada com um dia de atraso',  2, 5, 3,    NULL, NULL, 'NF-2026-0024', 12),
(37, 2, 1250.00, 0.00,   '2026-10-17 10:30:00', '2026-10-20', '2026-10-19', 'Venda gerada pela cotação 30',                   2, 2, 6,    NULL, 30,   'NF-2026-0022', 10),
(38, 3, 1030.00, 140.00, '2026-10-13 15:00:00', '2026-10-21', '2026-10-26', 'Venda parcial gerada pela cotação 29 (atrasada)',2, 5, 5,    NULL, 29,   'NF-2026-0023', 10),
(39, 5, NULL,    NULL,   '2026-10-15 11:30:00', '2026-10-23', NULL,         'Venda cancelada a pedido do cliente',           2, 4, 2,    NULL, NULL, NULL,           10);

UPDATE movimentacao_estoque SET periodo_id = periodo_id + 1 WHERE id BETWEEN 1 AND 39 AND periodo_id <= 10;

-- ---------------------------------------------------------------------
-- ITENS NAS MOVIMENTACOES
-- Compras usam preço de custo; vendas e cotações usam preço de venda.
-- Cotação "completa" = saída com os mesmos itens/quantidades; "parcial" = menos.
-- ---------------------------------------------------------------------
INSERT INTO itens_na_movimentacao (movimentacao_estoque_id, item_id, qtd, preco_unitario) VALUES
-- Jan
(1, 1, 20, 210.00), (1, 4, 30, 135.00),
(2, 1, 60, 150.00),
(3, 1, 20, 210.00), (3, 4, 30, 135.00),
-- Fev
(4, 6, 25, 295.00), (4, 5, 40, 115.00), (4, 7, 40, 65.00),
(5, 6, 30, 190.00), (5, 5, 45, 70.00),
(6, 6, 25, 295.00), (6, 5, 40, 115.00), (6, 7, 40, 65.00),
-- Mar
(7, 8, 20, 520.00), (7, 9, 15, 390.00), (7, 11, 8, 720.00),
(8, 8, 22, 340.00), (8, 9, 6, 260.00),
(9, 8, 20, 520.00), (9, 11, 8, 720.00),
-- Abr
(10, 1, 30, 210.00), (10, 2, 30, 215.00), (10, 3, 60, 32.00), (10, 12, 40, 78.00),
(11, 1, 35, 150.00), (11, 2, 35, 155.00), (11, 12, 45, 45.00),
(12, 1, 30, 210.00), (12, 2, 30, 215.00), (12, 3, 60, 32.00), (12, 12, 40, 78.00),
-- Mai
(13, 11, 10, 720.00), (13, 4, 40, 135.00), (13, 5, 40, 115.00), (13, 13, 50, 40.00),
(14, 11, 12, 480.00), (14, 4, 45, 85.00),  (14, 5, 30, 70.00),
(15, 11, 10, 720.00), (15, 4, 40, 135.00), (15, 5, 25, 115.00),
-- Jun
(16, 8, 20, 520.00), (16, 9, 15, 390.00), (16, 10, 50, 42.00), (16, 14, 40, 50.00),
(17, 8, 24, 340.00), (17, 10, 60, 24.00), (17, 14, 45, 28.00),
(18, 8, 20, 520.00), (18, 9, 15, 390.00), (18, 10, 50, 42.00), (18, 14, 40, 50.00),
-- Jul
(19, 6, 30, 295.00), (19, 1, 30, 210.00), (19, 2, 30, 215.00), (19, 12, 40, 78.00),
(20, 1, 32, 150.00), (20, 12, 20, 45.00),
(21, 6, 30, 295.00), (21, 1, 30, 210.00), (21, 2, 20, 215.00),
-- Ago
(22, 11, 12, 720.00), (22, 8, 18, 520.00), (22, 9, 14, 390.00), (22, 7, 80, 65.00), (22, 14, 50, 50.00),
(23, 8, 20, 340.00), (23, 9, 15, 260.00),
(24, 11, 12, 720.00), (24, 8, 18, 520.00), (24, 9, 14, 390.00), (24, 7, 80, 65.00), (24, 14, 50, 50.00),
-- Set
(25, 6, 30, 295.00), (25, 5, 50, 115.00), (25, 4, 50, 135.00), (25, 11, 15, 720.00), (25, 3, 100, 32.00),
(26, 6, 32, 190.00), (26, 5, 52, 70.00),  (26, 4, 42, 85.00),  (26, 11, 16, 480.00),
(27, 6, 30, 295.00), (27, 5, 50, 115.00), (27, 4, 40, 135.00), (27, 11, 15, 720.00),
-- Out: cotações
(28, 8, 5, 520.00),  (28, 6, 8, 295.00),
(29, 1, 35, 210.00), (29, 2, 35, 215.00), (29, 12, 45, 78.00),
(30, 9, 18, 390.00), (30, 10, 50, 42.00), (30, 7, 80, 65.00),
(31, 14, 30, 50.00), (31, 13, 30, 40.00),
-- Out: entradas
(32, 11, 10, 480.00), (32, 19, 12, 162.00),
(33, 1, 38, 150.00),  (33, 2, 38, 155.00),
(34, 10, 52, 24.00),
(35, 14, 40, 28.00),
-- Out: saídas
(36, 4, 15, 135.00), (36, 5, 10, 115.00),
(37, 9, 18, 390.00),  (37, 10, 50, 42.00), (37, 7, 80, 65.00),
(38, 1, 35, 210.00),  (38, 2, 20, 215.00),
(39, 6, 5, 295.00),   (39, 3, 20, 32.00);

INSERT INTO movimentacao_estoque
(id, fk_usuario, total_gasto_impostos, preco_frete, data_movimentacao, data_entrega_prevista, data_entrega, observacoes, tipo_id, status_id, cliente_id, fornecedor_id, movimentacao_original, numero_nota_fiscal, periodo_id)
VALUES
-- Dezembro/2025: abertura do estoque e primeiro atendimento.
(40, 1, 460.00, 170.00, '2025-12-02 09:00:00', '2025-12-05', '2025-12-04', 'Primeira compra para abertura do estoque', 1, 2, NULL, 1, NULL, 'NF-2025-0001', 1),
(41, 1, NULL, NULL, '2025-12-04 14:00:00', NULL, NULL, 'Cotação de amortecedores para revisão de Gol', 4, 6, 1, NULL, NULL, NULL, 1),
(42, 1, 160.00, 0.00, '2025-12-05 09:00:00', '2025-12-06', '2025-12-06', 'Primeira venda com retirada no balcão', 2, 2, 1, NULL, 41, 'NF-2025-0002', 1),
-- Reposições do histórico, separadas por fornecedor.
(43, 1, 240.00, 95.00, '2026-01-10 10:00:00', '2026-01-13', '2026-01-11', 'Pastilhas para reposição da seção de freios', 1, 2, NULL, 3, NULL, 'NF-2026-0025', 2),
(44, 1, 90.00, 45.00, '2026-01-13 09:00:00', '2026-01-16', '2026-01-15', 'Filtros de óleo para a linha Onix', 1, 2, NULL, 4, NULL, 'NF-2026-0026', 2),
(45, 1, 115.00, 85.00, '2026-02-16 09:00:00', '2026-02-19', '2026-02-19', 'Velas de ignição para o balcão', 1, 2, NULL, 7, NULL, 'NF-2026-0027', 3),
(46, 4, 250.00, 95.00, '2026-03-03 10:10:00', '2026-03-10', '2026-03-09', 'Kits de embreagem da linha Fiat', 1, 2, NULL, 3, NULL, 'NF-2026-0028', 4),
(47, 1, 80.00, 50.00, '2026-04-08 09:10:00', '2026-04-14', '2026-04-13', 'Filtros de óleo para a revisão da frota', 1, 2, NULL, 4, NULL, 'NF-2026-0029', 5),
(48, 1, 280.00, 180.00, '2026-06-03 13:00:00', '2026-06-10', '2026-06-09', 'Reposição de kits de correia dentada', 1, 2, NULL, 5, NULL, 'NF-2026-0030', 7),
(49, 4, 365.00, 150.00, '2026-07-02 10:20:00', '2026-07-13', '2026-07-13', 'Discos ventilados para o estoque de freios', 1, 2, NULL, 3, NULL, 'NF-2026-0031', 8),
(50, 1, 370.00, 180.00, '2026-08-04 11:00:00', '2026-08-11', '2026-08-10', 'Reposição de embreagens Sachs', 1, 2, NULL, 3, NULL, 'NF-2026-0032', 9),
(51, 1, 300.00, 120.00, '2026-08-05 09:00:00', '2026-08-11', '2026-08-11', 'Velas e lâmpadas para a seção elétrica', 1, 2, NULL, 7, NULL, 'NF-2026-0033', 9),
(52, 1, 280.00, 150.00, '2026-10-04 10:00:00', '2026-10-12', '2026-10-14', 'Correias recebidas após atraso da transportadora', 1, 5, NULL, 5, NULL, 'NF-2026-0034', 11),
(53, 1, 170.00, 80.00, '2026-10-04 10:15:00', '2026-10-12', '2026-10-15', 'Reposição de velas entregue com atraso', 1, 5, NULL, 7, NULL, 'NF-2026-0035', 11),
-- Novembro: ampliação do estoque, manutenção de frotas e pedidos de balcão.
(54, 4, 123.00, 85.00, '2026-11-03 09:00:00', '2026-11-09', '2026-11-06', 'Reposição de filtros de combustível e de ar', 1, 2, NULL, 4, NULL, 'NF-2026-0036', 12),
(55, 1, 252.00, 120.00, '2026-11-04 09:00:00', '2026-11-10', '2026-11-09', 'Reposição de terminais, bieletas e coxins', 1, 2, NULL, 6, NULL, 'NF-2026-0037', 12),
(56, 4, 330.00, 160.00, '2026-11-05 10:00:00', '2026-11-12', '2026-11-12', 'Lote de arrefecimento e juntas de motor', 1, 2, NULL, 2, NULL, 'NF-2026-0038', 12),
(57, 1, 280.00, 120.00, '2026-11-06 10:00:00', '2026-11-13', '2026-11-16', 'Lote de baterias, velas e palhetas retido no transporte', 1, 5, NULL, 7, NULL, 'NF-2026-0039', 12),
(58, 5, NULL, NULL, '2026-11-16 15:00:00', NULL, NULL, 'Cotação para a manutenção preventiva da frota', 4, 6, 4, NULL, NULL, NULL, 12),
(59, 5, 290.00, 95.00, '2026-11-18 09:00:00', '2026-11-24', '2026-11-23', 'Venda dos itens aprovados para a manutenção da frota', 2, 2, 4, NULL, 58, 'NF-2026-0040', 12),
(60, 6, 45.00, 0.00, '2026-04-20 11:00:00', '2026-04-21', '2026-04-21', 'Venda anterior à desativação do cliente e do operador', 2, 2, 10, NULL, NULL, 'NF-2026-0041', 5),
-- Dezembro/2026 (aberto): pendências transferidas e casos para os filtros da tela atual.
(61, 5, NULL, NULL, '2026-11-27 10:00:00', NULL, NULL, 'Cotação transferida de novembro, aguardando aprovação', 4, 1, 9, NULL, NULL, NULL, 13),
(62, 3, NULL, NULL, '2026-12-01 09:20:00', NULL, NULL, 'Cotação cancelada após revisão do orçamento', 4, 4, 8, NULL, NULL, NULL, 13),
(63, 2, NULL, NULL, '2026-12-02 10:00:00', NULL, NULL, 'Cotação de arrefecimento aprovada parcialmente', 4, 3, 6, NULL, NULL, NULL, 13),
(64, 3, NULL, NULL, '2026-12-02 14:00:00', NULL, NULL, 'Cotação de elétrica aprovada integralmente', 4, 6, 7, NULL, NULL, NULL, 13),
(65, 1, 210.00, 90.00, '2026-12-07 09:00:00', '2026-12-14', NULL, 'Reposição de componentes para o fim de ano', 1, 1, NULL, 6, NULL, NULL, 13),
(66, 4, 154.00, 60.00, '2026-12-01 09:30:00', '2026-12-04', '2026-12-04', 'Filtros para as revisões de fim de ano', 1, 2, NULL, 4, NULL, 'NF-2026-0042', 13),
(67, 1, 320.00, 110.00, '2026-12-01 10:00:00', '2026-12-04', '2026-12-07', 'Lote de baterias e velas entregue com atraso', 1, 5, NULL, 7, NULL, 'NF-2026-0043', 13),
(68, 4, NULL, NULL, '2026-12-02 09:00:00', '2026-12-09', NULL, 'Reposição cancelada: fornecedor sem previsão', 1, 4, NULL, 3, NULL, NULL, 13),
(69, 5, 95.00, 45.00, '2026-12-08 10:00:00', '2026-12-10', NULL, 'Venda de balcão aguardando expedição', 2, 1, 5, NULL, NULL, NULL, 13),
(70, 3, 135.00, 0.00, '2026-12-03 11:00:00', '2026-12-07', '2026-12-07', 'Conversão integral da cotação de elétrica', 2, 2, 7, NULL, 64, 'NF-2026-0044', 13),
(71, 2, 100.00, 60.00, '2026-12-03 14:00:00', '2026-12-07', '2026-12-08', 'Venda parcial: o cliente adiou a compra dos radiadores', 2, 5, 6, NULL, 63, 'NF-2026-0045', 13),
(72, 3, NULL, NULL, '2026-12-04 11:00:00', '2026-12-09', NULL, 'Venda cancelada antes da separação', 2, 4, 2, NULL, NULL, NULL, 13),
(73, 4, 240.00, 100.00, '2026-07-03 09:20:00', '2026-07-14', '2026-07-13', 'Reposição complementar de amortecedores Monroe', 1, 2, NULL, 1, NULL, 'NF-2026-0046', 8);

INSERT INTO itens_na_movimentacao (movimentacao_estoque_id, item_id, qtd, preco_unitario) VALUES
(40, 1, 24, 145.00), (40, 2, 12, 150.00),
(41, 1, 8, 205.00), (41, 2, 4, 210.00),
(42, 1, 8, 205.00), (42, 2, 4, 210.00),
(43, 4, 50, 85.00), (44, 3, 80, 18.00), (45, 7, 50, 38.00),
(46, 11, 9, 480.00), (47, 3, 70, 18.00), (48, 9, 18, 260.00),
(49, 6, 32, 190.00), (50, 11, 13, 480.00),
(51, 7, 90, 38.00), (51, 14, 55, 28.00), (52, 9, 19, 260.00), (53, 7, 82, 38.00),
(54, 10, 40, 25.00), (54, 13, 60, 22.00),
(55, 15, 25, 43.00), (55, 16, 30, 29.00), (55, 22, 18, 110.00),
(56, 17, 20, 128.00), (56, 18, 12, 285.00), (56, 23, 16, 112.00),
(57, 20, 30, 31.00), (57, 21, 60, 15.00), (57, 24, 15, 405.00),
(58, 13, 24, 40.00), (58, 15, 10, 74.00), (58, 19, 6, 245.00), (58, 20, 12, 56.00),
(59, 13, 24, 40.00), (59, 15, 10, 74.00), (59, 19, 6, 245.00), (59, 20, 12, 56.00),
(60, 1, 2, 210.00), (60, 3, 10, 32.00),
(61, 16, 8, 52.00), (61, 22, 4, 178.00),
(62, 23, 2, 182.00), (62, 21, 8, 26.00),
(63, 17, 7, 195.00), (63, 18, 4, 425.00), (63, 23, 3, 182.00),
(64, 21, 24, 26.00), (64, 24, 4, 615.00),
(65, 15, 20, 44.00), (65, 16, 30, 30.00),
(66, 3, 45, 19.00), (66, 13, 35, 23.00),
(67, 21, 40, 16.00), (67, 24, 12, 412.00),
(68, 11, 10, 492.00), (68, 19, 10, 165.00),
(69, 16, 6, 52.00), (69, 22, 4, 178.00),
(70, 21, 24, 26.00), (70, 24, 4, 615.00),
(71, 17, 7, 195.00), (71, 23, 3, 182.00),
(72, 3, 12, 33.00), (72, 20, 8, 56.00),
(73, 2, 22, 155.00);

-- Historico simulado para demonstracao, sem rotulos nos campos exibidos.
-- Os registros anteriores ao cadastro sao historicos migrados, vinculados
-- ao administrador atual; nao representam acessos desses usuarios no passado.
-- Desloca os periodos originais em 71 meses, preservando suas referencias.
SET @historico_fk_checks = @@FOREIGN_KEY_CHECKS;
SET FOREIGN_KEY_CHECKS = 0;
UPDATE periodo SET id = id + 71 ORDER BY id DESC;
UPDATE movimentacao_estoque SET periodo_id = periodo_id + 71;
SET FOREIGN_KEY_CHECKS = @historico_fk_checks;

CREATE TEMPORARY TABLE historico_meses (
    indice INT PRIMARY KEY,
    inicio DATE NOT NULL,
    demanda DECIMAL(10,4) NOT NULL,
    inflacao DECIMAL(10,4) NOT NULL
);
INSERT INTO historico_meses
WITH RECURSIVE meses AS (
    SELECT 0 AS indice, DATE('2020-01-01') AS inicio
    UNION ALL
    SELECT indice + 1, DATE_ADD(inicio, INTERVAL 1 MONTH)
    FROM meses WHERE inicio < '2026-10-01'
)
SELECT indice, inicio,
       (1 + indice * 0.004)
       * CASE WHEN YEAR(inicio) = 2020 AND MONTH(inicio) BETWEEN 3 AND 6 THEN 0.48
              WHEN YEAR(inicio) = 2020 THEN 0.78
              WHEN YEAR(inicio) = 2021 THEN 0.92 ELSE 1.0 END
       * CASE WHEN MONTH(inicio) IN (1,2) THEN 0.85
              WHEN MONTH(inicio) IN (9,10,11) THEN 1.18
              WHEN MONTH(inicio) = 12 THEN 1.10 ELSE 1.0 END
       * (0.70 + MOD(indice * 7 + 3, 11) * 0.06),
       POWER(1.055, indice / 12.0)
FROM meses;

INSERT INTO periodo (id, data_criacao, anotacao, qtd_pecas, fechado, data_fechamento)
SELECT indice + 1, TIMESTAMP(inicio, '08:00:00'),
       CONCAT('Fechamento historico ', DATE_FORMAT(inicio, '%Y-%m')),
       0, TRUE, TIMESTAMP(LAST_DAY(inicio), '18:00:00')
FROM historico_meses WHERE indice < 71 ORDER BY indice;

CREATE TEMPORARY TABLE historico_catalogo (
    item_id INT PRIMARY KEY,
    codigo VARCHAR(50) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    fornecedor_id INT NOT NULL,
    descricao VARCHAR(150) NOT NULL,
    ncm VARCHAR(20) NOT NULL,
    custo DECIMAL(10,2) NOT NULL,
    demanda_base INT NOT NULL
);
INSERT INTO historico_catalogo VALUES
(25,'AMOR-025','Cofap',1,'Amortecedor dianteiro linha popular','87088000',110.00,14),
(26,'LAMP-026','Bosch',2,'Lampada H7 linha popular','85392110',18.00,30),
(27,'DISC-027','TRW',3,'Disco de freio ventilado linha leve','87083090',140.00,12),
(28,'FILT-028','Fram',4,'Filtro de oleo linha popular','84212300',14.00,40),
(29,'CORR-029','Gates',5,'Kit correia dentada linha leve','40103500',180.00,10),
(30,'PIVO-030','Nakata',6,'Pivo de suspensao linha leve','87088000',34.00,22);

INSERT INTO item
(id, codigo_interno, marca, ano, descricao, localizacao, ncm, data_cadastro, ativo)
SELECT item_id, codigo, marca, 2020, descricao,
       CONCAT('Prateleira ', fornecedor_id), ncm, '2020-01-01 08:00:00', TRUE
FROM historico_catalogo;
INSERT INTO codigo_associado (id, codigo, fk_fornecedor, ativo)
SELECT fornecedor_id + 6, CONCAT('FOR-', fornecedor_id, '-', codigo), fornecedor_id, TRUE
FROM historico_catalogo;
INSERT INTO item_codigo_associado (fk_item, fk_codigo_associado)
SELECT item_id, fornecedor_id + 6 FROM historico_catalogo;

CREATE TEMPORARY TABLE historico_operacoes (
    id INT PRIMARY KEY,
    indice INT NOT NULL,
    item_id INT NOT NULL,
    fornecedor_id INT NOT NULL,
    etapa INT NOT NULL,
    quantidade INT NOT NULL,
    data_movimentacao DATETIME NOT NULL
);
INSERT INTO historico_operacoes
SELECT 1000 + m.indice * 24 + (c.fornecedor_id - 1) * 4 + e.etapa,
       m.indice, c.item_id, c.fornecedor_id, e.etapa,
       GREATEST(1, ROUND(c.demanda_base * m.demanda
           * (1 + MOD(m.indice + c.item_id, 5) * 0.05))),
       TIMESTAMP(DATE_ADD(m.inicio, INTERVAL
           CASE e.etapa WHEN 0 THEN 1 WHEN 1 THEN 6 WHEN 2 THEN 8 ELSE 20 END DAY),
           '09:00:00')
FROM historico_meses m CROSS JOIN historico_catalogo c
CROSS JOIN (SELECT 0 AS etapa UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3) e;

INSERT INTO movimentacao_estoque
(id, fk_usuario, total_gasto_impostos, preco_frete, data_movimentacao,
 data_entrega_prevista, data_entrega, observacoes, tipo_id, status_id,
 cliente_id, fornecedor_id, movimentacao_original, numero_nota_fiscal, periodo_id)
SELECT o.id,
       CASE WHEN o.data_movimentacao < '2026-01-02 08:30:00' THEN 1 ELSE 2 END,
       CASE WHEN o.etapa IN (0,2) THEN 0.00 END,
       CASE o.etapa WHEN 0 THEN ROUND(45 * m.inflacao, 2) WHEN 2 THEN 15.00 END,
       o.data_movimentacao,
       CASE WHEN o.etapa IN (0,2) THEN DATE_ADD(DATE(o.data_movimentacao), INTERVAL 3 DAY) END,
       CASE WHEN o.etapa IN (0,2) THEN DATE_ADD(DATE(o.data_movimentacao), INTERVAL
           CASE WHEN MOD(o.indice + o.fornecedor_id, 9) = 0 THEN 5 ELSE 3 END DAY) END,
       CASE o.etapa WHEN 0 THEN 'Reposicao mensal de estoque'
            WHEN 1 THEN 'Cotacao de manutencao preventiva'
            WHEN 2 THEN 'Venda dos itens aprovados na cotacao'
            ELSE 'Cotacao cancelada pelo cliente' END,
       CASE o.etapa WHEN 0 THEN 1 WHEN 2 THEN 2 ELSE 4 END,
       CASE WHEN o.etapa = 3 THEN 4
            WHEN o.etapa = 1 THEN IF(MOD(o.indice + o.fornecedor_id, 3) = 0, 3, 6)
            WHEN MOD(o.indice + o.fornecedor_id, 9) = 0 THEN 5 ELSE 2 END,
       CASE WHEN o.etapa <> 0 THEN 1 + MOD(o.indice + o.fornecedor_id, 9) END,
       CASE WHEN o.etapa = 0 THEN o.fornecedor_id END,
       CASE WHEN o.etapa = 2 THEN o.id - 1 END,
       CASE WHEN o.etapa IN (0,2) THEN CONCAT('NF-H-', o.id) END,
       o.indice + 1
FROM historico_operacoes o JOIN historico_meses m ON m.indice = o.indice
ORDER BY o.id;

INSERT INTO itens_na_movimentacao (movimentacao_estoque_id, item_id, qtd, preco_unitario)
SELECT o.id, o.item_id,
       o.quantidade
       + CASE WHEN o.etapa = 0 AND o.indice = 0 THEN c.demanda_base * 2
              WHEN o.etapa = 1 AND MOD(o.indice + o.fornecedor_id, 3) = 0
                   THEN GREATEST(1, ROUND(o.quantidade * 0.20)) ELSE 0 END,
       ROUND(c.custo * m.inflacao * CASE WHEN o.etapa = 0 THEN 1.0 ELSE 1.45 END, 2)
FROM historico_operacoes o
JOIN historico_catalogo c ON c.item_id = o.item_id
JOIN historico_meses m ON m.indice = o.indice
ORDER BY o.id;

UPDATE movimentacao_estoque mov
JOIN (
    SELECT movimentacao_estoque_id, SUM(qtd * preco_unitario) AS total
    FROM itens_na_movimentacao WHERE movimentacao_estoque_id >= 1000
    GROUP BY movimentacao_estoque_id
) totais ON totais.movimentacao_estoque_id = mov.id
SET mov.total_gasto_impostos = ROUND(totais.total
    * CASE WHEN mov.tipo_id = 1 THEN 0.12 ELSE 0.08 END, 2)
WHERE mov.id >= 1000 AND mov.tipo_id IN (1,2);

DROP TEMPORARY TABLE historico_operacoes;
DROP TEMPORARY TABLE historico_catalogo;
DROP TEMPORARY TABLE historico_meses;

-- Espelha o fechamento do backend: o saldo positivo de cada peça abre o
-- período seguinte como AJUSTE concluído, sem valor, frete ou nota fiscal.
INSERT INTO movimentacao_estoque
(id, fk_usuario, data_movimentacao, observacoes, tipo_id, status_id, periodo_id)
SELECT 100 + id, 1, data_criacao, CONCAT('Saldo inicial transferido do período ', id - 1), 3, 2, id
FROM periodo WHERE id > 1;

INSERT INTO itens_na_movimentacao (movimentacao_estoque_id, item_id, qtd, preco_unitario)
SELECT ajuste.id, linha.item_id,
       SUM(CASE WHEN mov.tipo_id = 1 THEN linha.qtd ELSE -linha.qtd END), 0.00
FROM movimentacao_estoque ajuste
JOIN movimentacao_estoque mov ON mov.periodo_id < ajuste.periodo_id
JOIN itens_na_movimentacao linha ON linha.movimentacao_estoque_id = mov.id
WHERE ajuste.tipo_id = 3 AND mov.tipo_id IN (1, 2) AND mov.status_id IN (2, 5)
GROUP BY ajuste.id, linha.item_id
HAVING SUM(CASE WHEN mov.tipo_id = 1 THEN linha.qtd ELSE -linha.qtd END) > 0;

UPDATE periodo p
JOIN (
    SELECT mov.periodo_id,
           SUM(CASE WHEN mov.tipo_id = 2 THEN -linha.qtd ELSE linha.qtd END) AS saldo
    FROM movimentacao_estoque mov
    JOIN itens_na_movimentacao linha ON linha.movimentacao_estoque_id = mov.id
    WHERE mov.tipo_id IN (1, 2, 3) AND mov.status_id IN (2, 5)
    GROUP BY mov.periodo_id
) estoque ON estoque.periodo_id = p.id
SET p.qtd_pecas = estoque.saldo
WHERE p.fechado = TRUE;

-- Um registro de etiqueta por período, sem publicar na fila ou enviar e-mails.
INSERT INTO solicitacao_etiqueta
(id, item_id, status, mensagem_erro, tentativas, criada_em, atualizada_em, finalizada_em)
SELECT CONCAT('ede00000-0000-4000-8000-', LPAD(mov.periodo_id, 12, '0')),
       MIN(linha.item_id),
       CASE mov.periodo_id WHEN 80 THEN 'ERRO' WHEN 84 THEN 'PROCESSANDO' ELSE 'CONCLUIDA' END,
       CASE WHEN mov.periodo_id = 80 THEN 'Falha temporária ao enviar o e-mail de demonstração.' END,
       CASE WHEN mov.periodo_id IN (80, 83) THEN 2 ELSE 1 END,
       TIMESTAMP(mov.data_entrega, '14:00:00'),
       TIMESTAMP(mov.data_entrega, '14:00:30'),
       CASE WHEN mov.periodo_id <> 84 THEN TIMESTAMP(mov.data_entrega, '14:00:30') END
FROM movimentacao_estoque mov
JOIN itens_na_movimentacao linha ON linha.movimentacao_estoque_id = mov.id
WHERE mov.id IN (40, 43, 45, 46, 47, 14, 48, 49, 51, 26, 33, 57, 71)
GROUP BY mov.periodo_id, mov.data_entrega;

COMMIT;