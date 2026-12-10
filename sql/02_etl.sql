-- Execute no psql, a partir da pasta raiz do projeto:
-- psql -U postgres -d lojatudo -f sql/02_etl.sql
-- O comando \copy lê arquivos CSV locais. No DBeaver, use Import Data
-- para as quatro tabelas staging, caso \copy não esteja disponível.
TRUNCATE TABLE staging.itens_pedido_raw,staging.pedidos_raw,staging.produtos_raw,staging.clientes_raw;
\copy staging.clientes_raw FROM 'dados/clientes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.produtos_raw FROM 'dados/produtos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.pedidos_raw FROM 'dados/pedidos.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.itens_pedido_raw FROM 'dados/itens_pedido.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
BEGIN;
TRUNCATE TABLE dw.fato_vendas, dw.dim_tempo, dw.dim_produto, dw.dim_cliente RESTART IDENTITY CASCADE;
INSERT INTO dw.dim_cliente(cliente_id,nome,email,cidade)
SELECT cliente_id::INTEGER,
       COALESCE(NULLIF(TRIM(nome),''),'NÃO INFORMADO'),
       COALESCE(NULLIF(LOWER(TRIM(email)),''),'nao-informado-'||cliente_id||'@exemplo.invalid'),
       UPPER(TRANSLATE(COALESCE(NULLIF(TRIM(cidade),''),'NÃO INFORMADA'),
         'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ',
         'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC'))
FROM staging.clientes_raw
WHERE NULLIF(TRIM(cliente_id),'') IS NOT NULL;
INSERT INTO dw.dim_produto(produto_id,nome,categoria,preco_catalogo)
SELECT produto_id::INTEGER,COALESCE(NULLIF(TRIM(nome),''),'NÃO INFORMADO'),
 COALESCE(NULLIF(TRIM(categoria),''),'SEM CATEGORIA'),
 REPLACE(REPLACE(TRIM(preco),'.',''),',','.')::NUMERIC(12,2)
FROM staging.produtos_raw WHERE NULLIF(TRIM(produto_id),'') IS NOT NULL;
WITH datas AS (
 SELECT CASE
   WHEN TRIM(data_pedido) ~ '^\d{4}-\d{2}-\d{2}$' THEN TO_DATE(TRIM(data_pedido),'YYYY-MM-DD')
   WHEN TRIM(data_pedido) ~ '^\d{2}/\d{2}/\d{4}$' THEN TO_DATE(TRIM(data_pedido),'DD/MM/YYYY')
   ELSE NULL END AS data
 FROM staging.pedidos_raw
)
INSERT INTO dw.dim_tempo(tempo_sk,data_completa,dia,mes,ano,trimestre)
SELECT DISTINCT TO_CHAR(data,'YYYYMMDD')::INTEGER,data,
 EXTRACT(DAY FROM data)::SMALLINT,EXTRACT(MONTH FROM data)::SMALLINT,
 EXTRACT(YEAR FROM data)::SMALLINT,EXTRACT(QUARTER FROM data)::SMALLINT
FROM datas WHERE data IS NOT NULL;
WITH pedidos_limpos AS (
 SELECT pedido_id::INTEGER AS pedido_id,cliente_id::INTEGER AS cliente_id,
 CASE
  WHEN TRIM(data_pedido) ~ '^\d{4}-\d{2}-\d{2}$' THEN TO_DATE(TRIM(data_pedido),'YYYY-MM-DD')
  WHEN TRIM(data_pedido) ~ '^\d{2}/\d{2}/\d{4}$' THEN TO_DATE(TRIM(data_pedido),'DD/MM/YYYY')
  ELSE NULL END AS data
 FROM staging.pedidos_raw
)
INSERT INTO dw.fato_vendas(pedido_id,cliente_sk,produto_sk,tempo_sk,quantidade,preco_unitario,valor_total)
SELECT p.pedido_id,c.cliente_sk,pr.produto_sk,t.tempo_sk,
 i.quantidade::INTEGER,
 REPLACE(REPLACE(TRIM(i.preco_unitario),'.',''),',','.')::NUMERIC(12,2),
 i.quantidade::INTEGER*REPLACE(REPLACE(TRIM(i.preco_unitario),'.',''),',','.')::NUMERIC(12,2)
FROM staging.itens_pedido_raw i
JOIN pedidos_limpos p ON p.pedido_id=i.pedido_id::INTEGER
JOIN dw.dim_cliente c ON c.cliente_id=p.cliente_id
JOIN dw.dim_produto pr ON pr.produto_id=i.produto_id::INTEGER
JOIN dw.dim_tempo t ON t.data_completa=p.data
WHERE p.data IS NOT NULL AND i.quantidade::INTEGER>0;
COMMIT;
-- Verificação:
SELECT COUNT(*) AS itens_carregados,SUM(valor_total) AS faturamento FROM dw.fato_vendas;
