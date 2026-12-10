-- PostgreSQL. Executar como administrador do banco lojatudo.
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dw;
CREATE TABLE IF NOT EXISTS staging.clientes_raw (cliente_id TEXT,nome TEXT,email TEXT,cidade TEXT);
CREATE TABLE IF NOT EXISTS staging.produtos_raw (produto_id TEXT,nome TEXT,categoria TEXT,preco TEXT);
CREATE TABLE IF NOT EXISTS staging.pedidos_raw (pedido_id TEXT,cliente_id TEXT,data_pedido TEXT);
CREATE TABLE IF NOT EXISTS staging.itens_pedido_raw (pedido_id TEXT,produto_id TEXT,quantidade TEXT,preco_unitario TEXT);
CREATE TABLE IF NOT EXISTS dw.dim_cliente (
 cliente_sk BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 cliente_id INTEGER NOT NULL UNIQUE, nome VARCHAR(150) NOT NULL,
 email VARCHAR(200) NOT NULL, cidade VARCHAR(120) NOT NULL
);
CREATE TABLE IF NOT EXISTS dw.dim_produto (
 produto_sk BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 produto_id INTEGER NOT NULL UNIQUE, nome VARCHAR(150) NOT NULL,
 categoria VARCHAR(100) NOT NULL, preco_catalogo NUMERIC(12,2) NOT NULL
);
CREATE TABLE IF NOT EXISTS dw.dim_tempo (
 tempo_sk INTEGER PRIMARY KEY, data_completa DATE NOT NULL UNIQUE,
 dia SMALLINT NOT NULL, mes SMALLINT NOT NULL, ano SMALLINT NOT NULL,
 trimestre SMALLINT NOT NULL
);
-- Granularidade: uma linha por item de pedido.
CREATE TABLE IF NOT EXISTS dw.fato_vendas (
 venda_sk BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 pedido_id INTEGER NOT NULL, cliente_sk BIGINT NOT NULL REFERENCES dw.dim_cliente(cliente_sk),
 produto_sk BIGINT NOT NULL REFERENCES dw.dim_produto(produto_sk),
 tempo_sk INTEGER NOT NULL REFERENCES dw.dim_tempo(tempo_sk),
 quantidade INTEGER NOT NULL CHECK(quantidade>0),
 preco_unitario NUMERIC(12,2) NOT NULL CHECK(preco_unitario>=0),
 valor_total NUMERIC(14,2) NOT NULL CHECK(valor_total>=0),
 UNIQUE(pedido_id,produto_sk)
);
-- Substitua as senhas antes de executar. Não use senhas reais no GitHub.
DO $$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='user_etl') THEN
   CREATE ROLE user_etl LOGIN PASSWORD 'ALTERAR_SENHA_ETL';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='user_analista') THEN
   CREATE ROLE user_analista LOGIN PASSWORD 'ALTERAR_SENHA_ANALISTA';
 END IF;
END $$;
REVOKE ALL ON SCHEMA staging FROM PUBLIC;
REVOKE ALL ON SCHEMA dw FROM PUBLIC;
GRANT USAGE ON SCHEMA staging,dw TO user_etl;
GRANT SELECT,INSERT,UPDATE,DELETE ON ALL TABLES IN SCHEMA staging,dw TO user_etl;
GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA dw TO user_etl;
GRANT USAGE ON SCHEMA dw TO user_analista;
GRANT SELECT ON ALL TABLES IN SCHEMA dw TO user_analista;
ALTER DEFAULT PRIVILEGES IN SCHEMA dw GRANT SELECT ON TABLES TO user_analista;
