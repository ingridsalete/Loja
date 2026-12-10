-- 1. Faturamento total por mês e ano.
SELECT t.ano,t.mes,ROUND(SUM(f.valor_total),2) AS faturamento
FROM dw.fato_vendas f JOIN dw.dim_tempo t ON t.tempo_sk=f.tempo_sk
GROUP BY t.ano,t.mes ORDER BY t.ano,t.mes;

-- 2. Cinco produtos mais vendidos em quantidade e receita gerada.
SELECT p.nome,SUM(f.quantidade) AS unidades,SUM(f.valor_total) AS receita
FROM dw.fato_vendas f JOIN dw.dim_produto p ON p.produto_sk=f.produto_sk
GROUP BY p.produto_sk,p.nome ORDER BY unidades DESC,receita DESC LIMIT 5;

-- 3. Média do gasto total por cliente, agrupada por cidade.
-- Considera somente clientes com mais de um pedido distinto.
WITH gastos_cliente AS (
 SELECT c.cliente_sk,c.cidade,COUNT(DISTINCT f.pedido_id) AS compras,
 SUM(f.valor_total) AS gasto
 FROM dw.dim_cliente c JOIN dw.fato_vendas f ON f.cliente_sk=c.cliente_sk
 GROUP BY c.cliente_sk,c.cidade
 HAVING COUNT(DISTINCT f.pedido_id)>1
)
SELECT cidade,ROUND(AVG(gasto),2) AS media_gasto_por_cliente,
 COUNT(*) AS clientes_elegiveis
FROM gastos_cliente GROUP BY cidade ORDER BY cidade;

-- 4. Categoria com maior crescimento absoluto de faturamento no último
-- trimestre com vendas comparado ao trimestre imediatamente anterior.
WITH referencia AS (
 SELECT MAX(ano*4+trimestre) AS periodo FROM dw.dim_tempo
 JOIN dw.fato_vendas USING(tempo_sk)
), comparativo AS (
 SELECT p.categoria,
 SUM(CASE WHEN t.ano*4+t.trimestre=r.periodo THEN f.valor_total ELSE 0 END) AS atual,
 SUM(CASE WHEN t.ano*4+t.trimestre=r.periodo-1 THEN f.valor_total ELSE 0 END) AS anterior
 FROM dw.fato_vendas f JOIN dw.dim_produto p USING(produto_sk)
 JOIN dw.dim_tempo t USING(tempo_sk) CROSS JOIN referencia r
 WHERE t.ano*4+t.trimestre IN(r.periodo,r.periodo-1)
 GROUP BY p.categoria
)
SELECT categoria,atual,anterior,atual-anterior AS crescimento_absoluto,
 ROUND(100*(atual-anterior)/NULLIF(anterior,0),2) AS crescimento_percentual
FROM comparativo ORDER BY crescimento_absoluto DESC LIMIT 1;
-- Percentual NULL significa base anterior zero (não divisível).

-- 5. Clientes cadastrados sem compras.
SELECT c.nome,c.email FROM dw.dim_cliente c
WHERE NOT EXISTS(SELECT 1 FROM dw.fato_vendas f WHERE f.cliente_sk=c.cliente_sk)
ORDER BY c.nome;
